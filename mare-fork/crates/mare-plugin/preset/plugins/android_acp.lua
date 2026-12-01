-- android_acp: ACP client that connects to Android YL Private Agents over WebSocket.
--
-- This plugin connects to an Android device running the YL Private Agents ACP server
-- (WebSocket on port 8765) and proxies ACP commands between the mare TUI and Android.
--
-- Protocol: JSON-RPC 2.0 over WebSocket (ACP v1)
--   - mare sends: session/new, session/prompt, session/cancel, session/list, etc.
--   - Android responds: session/update notifications, responses, errors
--
-- Configuration:
--   android_acp.url = "ws://192.168.1.100:8765"  -- Android ACP WebSocket URL
--   android_acp.reconnect_ms = 5000               -- Reconnect delay on disconnect
--
-- Usage in init.lua:
--   mare.plugin("android_acp", { url = "ws://192.168.1.100:8765" })

return {
	name = "android_acp",
	tags = { "minimal" },
	provide = { "android_acp" },
	config_schema = {
		url = {
			type = "string",
			default = "ws://localhost:8765",
			desc = "Android ACP WebSocket URL (ws://<android-ip>:8765)",
		},
		reconnect_ms = {
			type = "integer",
			default = 5000,
			desc = "Reconnect delay in milliseconds when connection drops.",
		},
		enabled = {
			type = "boolean",
			default = true,
			desc = "Enable Android ACP client connection.",
		},
	},
	apply = function(ctx, cfg)
		if not cfg.enabled then
			return
		end

		local lib = require("mare_lib")
		local A = {
			ws = nil,           -- WebSocket connection
			connected = false,
			pending = {},       -- request_id -> {resolve, reject}
			next_id = 1,
			url = cfg.url,
			reconnect_ms = cfg.reconnect_ms,
		}

		-- Send an ACP request and wait for response
		local function acp_request(method, params)
			if not A.connected or not A.ws then
				return nil, "android_acp: not connected to Android"
			end

			local id = A.next_id
			A.next_id = A.next_id + 1
			local request = {
				jsonrpc = "2.0",
				id = id,
				method = method,
				params = params or {},
			}

			local promise = lib.promise()
			A.pending[id] = promise

			local ok, err = A.ws.send(mare.json.encode(request))
			if not ok then
				A.pending[id] = nil
				return nil, "android_acp: send failed: " .. tostring(err)
			end

			return promise:await()
		end

		-- Notification handler (incoming events from Android)
		local function handle_notification(msg)
			local method = msg.method
			local params = msg.params or {}

			if method == "session/update" then
				-- Stream events: turnStarted, tokenDelta, turnEnded, etc.
				ctx.bus:emit("android/session/update", params)
			elseif method == "session/request_permission" then
				-- Android asks for tool approval
				ctx.bus:emit("android/session/request_permission", params)
			elseif method == "error" then
				ctx.bus:emit("android/error", params)
			else
				ctx.bus:emit("android/notification/" .. method, params)
			end
		end

		-- Response handler (incoming responses to our requests)
		local function handle_response(msg)
			local id = msg.id
			local promise = A.pending[id]
			if not promise then
				return -- Unknown response ID
			end
			A.pending[id] = nil

			if msg.error then
				promise:reject(msg.error)
			else
				promise:resolve(msg.result)
			end
		end

		-- WebSocket message loop
		local function ws_loop()
			while A.connected and A.ws do
				local ok, result, reason = A.ws.recv({ idle_ms = 1000 })
				if not ok then
					if reason == "aborted" then
						break
					elseif reason == "transport: idle timeout waiting for websocket" then
						-- Idle timeout, just continue (keep connection alive)
						goto continue
					else
						-- Connection lost, schedule reconnect
						A.connected = false
						A.ws = nil
						ctx.bus:emit("android/disconnected", { reason = reason })
						lib.sleep_ms(A.reconnect_ms)
						if A.connected == false then
							-- Try to reconnect
							local ok2, err2 = pcall(connect_ws)
							if not ok2 then
								ctx.bus:emit("android/reconnect_failed", { error = err2 })
							end
						end
						goto continue
					end
				end

				if result then
					local ok2, msg = pcall(mare.json.decode, result)
					if ok2 then
						if msg.id then
							handle_response(msg)
						elseif msg.method then
							handle_notification(msg)
						end
					end
				end

				::continue::
			end
		end

		-- Connect to Android ACP server
		function connect_ws()
			local ok, ws = pcall(function()
				return mare.http.websocket({
					url = A.url,
					timeout_ms = 30000,
				})
			end)

			if not ok or not ws then
				return nil, "android_acp: websocket connect failed: " .. tostring(ok and ws or "unknown")
			end

			A.ws = ws
			A.connected = true
			ctx.bus:emit("android/connected", { url = A.url })

			-- Send initialize
			local init_result, init_err = acp_request("initialize", {
				protocolVersion = "1",
				capabilities = {
					prompts = { embeddedContext = true, images = true, httpMcp = true },
					sessions = { list = true, resume = true, load = true, close = true },
				},
			})

			if not init_result then
				ctx.bus:emit("android/init_failed", { error = init_err })
			else
				ctx.bus:emit("android/initialized", { result = init_result })
			end

			-- Start message loop (non-blocking via lib.spawn)
			lib.spawn(ws_loop)
			return true
		end

		-- Expose ACP client API to other plugins and Lua
		local service = {}

		-- Connect to Android
		function service.connect(_, _)
			return connect_ws()
		end

		-- Disconnect from Android
		function service.disconnect(_, _)
			if A.ws then
				A.ws.send(mare.json.encode({ jsonrpc = "2.0", method = "session/close" }))
				A.ws = nil
			end
			A.connected = false
			return { connected = false }
		end

		-- Check connection status
		function service.status(_, _)
			return { connected = A.connected, url = A.url }
		end

		-- Create a new session on Android
		function service.session_new(_, caller, name, cwd)
			return acp_request("session/new", {
				name = name or "New Session",
				cwd = cwd or lib.cwd(),
			})
		end

		-- List sessions on Android
		function service.session_list(_, caller, filter_cwd)
			return acp_request("session/list", {
				cwd = filter_cwd,
			})
		end

		-- Send a prompt to Android
		function service.session_prompt(_, caller, session_id, text)
			return acp_request("session/prompt", {
				sessionId = session_id,
				inputs = { { content = text } },
			})
		end

		-- Cancel a running turn on Android
		function service.session_cancel(_, caller, session_id)
			return acp_request("session/cancel", {
				sessionId = session_id,
			})
		end

		-- Set session config (model, effort)
		function service.session_set_config(_, caller, session_id, model, effort)
			return acp_request("session/set_config_option", {
				sessionId = session_id,
				model = model,
				effort = effort,
			})
		end

		-- Android-specific tools: phone control
		function service.phone_control(_, caller, command, args)
			return acp_request("tool/phone_control", {
				command = command,
				args = args or {},
			})
		end

		-- Android-specific tools: reminder
		function service.reminder(_, caller, action, reminder_data)
			return acp_request("tool/reminder", {
				action = action or "create",
				data = reminder_data or {},
			})
		end

		-- Android-specific tools: contacts
		function service.contacts(_, caller, action, query)
			return acp_request("tool/contacts", {
				action = action or "search",
				query = query or "",
			})
		end

		-- Expose as mare.android_acp service
		lib.service(ctx, "android_acp", service)

		-- Auto-connect on startup
		lib.spawn(function()
			local ok, err = connect_ws()
			if not ok then
				ctx.bus:emit("android/connect_failed", { error = err })
			end
		end)
	end,
}
