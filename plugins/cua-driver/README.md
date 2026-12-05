# Cua AI Desktop Control Plugin

Antigravity plugin bundling the **Cua Driver** (`cua-driver 0.55.0`) MCP server and skill pack for background Windows GUI automation via UI Automation / accessibility trees and screenshots.

## Included Components

- **MCP Server (`cua-driver`)**: Runs `C:/Users/mma_7/AppData/Local/Programs/Cua/cua-driver/bin/cua-driver.exe mcp` on demand.
- **Skill (`cua-driver`)**: Bundled in `skills/cua-driver/` with Windows guidance (`WINDOWS.md`), workflow patterns (`WORKFLOW.md`), browser automation (`BROWSER.md`), and runtime reference (`RUNTIME.md`).

## Configuration Notes

- **Binary Path**: `%LOCALAPPDATA%\Programs\Cua\cua-driver\bin\cua-driver.exe` (installed without admin elevation via directory junctions under `%USERPROFILE%\.cua-driver`).
- **Telemetry**: Disabled (`cua-driver telemetry disable`).
- **Autostart**: Not registered by default (`-NoAutoStart`); the MCP server launches the daemon on demand. To enable elevated/UWP app automation at logon (requires one-time UAC elevation), run:
  ```powershell
  cua-driver autostart enable
  ```
