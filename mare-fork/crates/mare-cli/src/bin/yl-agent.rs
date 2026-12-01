//! The `yl-agent` binary: everything lives in the `yl_agent_cli` library (so the TUI can be driven
//! in-process by the e2e tests).

fn main() -> anyhow::Result<()> {
    yl_agent_cli::main()
}
