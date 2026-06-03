# MCP Chrome 9222 Preflight

Run this before building agent workflows that depend on Chrome DevTools MCP attach mode.

## Feasibility on Windows + WSL2 + Dev Containers

This experiment is still feasible.

The key is where MCP servers run:

- Workspace MCP config (.vscode/mcp.json) runs in the remote workspace (your devcontainer).
- User MCP config runs on the local VS Code side (Windows host).

When container-to-host networking is unreliable, prefer local MCP server execution and keep app runtime in the devcontainer.

VS Code port forwarding then acts as the bridge:

1. App runs in container on port 8000.
2. VS Code forwards that port to local localhost.
3. Local MCP-controlled browser opens local forwarded URL.

This avoids exposing Chrome remote debugging across interfaces and avoids WSL2 host routing pitfalls.

## Recommended extension setup

Use this combination:

- Dev Containers extension (core for workspace-in-container).
- Remote - WSL extension (if your repo lives under WSL).
- Copilot Chat with built-in MCP support.

Optional:

- Install MCP servers from the VS Code MCP gallery (@mcp in Extensions).
- For browser automation alternatives, test a Playwright MCP server installed in User scope.

## Recommended operating mode for this repo

For Windows + WSL2 environments:

1. Keep development and tasks in the devcontainer.
2. Configure browser MCP server in User MCP config (local), not workspace MCP config.
3. Use workspace MCP config only when you explicitly want server execution inside the container.

Note: the preflight script in this repository validates the workspace/remote execution path. If you switch to local User-scope MCP, that preflight can be skipped.

## Why

Networking between host, devcontainer, and WSL/Windows can differ across machines.
This preflight confirms the assumption that the container can reach Chrome remote debugging on port 9222.

Important: the Docker bridge default gateway (for example 172.17.0.1) is not universally equivalent to the Windows host in WSL2 setups.
Treat it as one candidate, not a guarantee.

## Run in VS Code

Use one of these tasks:

- MCP preflight: Chrome 9222 (auto target)
- MCP preflight: Chrome 9222 (172.17.0.1)

If auto detection fails, run with an explicit host target:

```bash
./scripts/mcp-preflight.sh <host-ip-or-hostname>
```

Or run directly:

```bash
./scripts/mcp-preflight.sh
```

## Expected result

- PASS indicates the endpoint is reachable and returns valid DevTools metadata.
- The script prints the exact MCP browser URL to use, for example:

```text
PASS: Use MCP browser URL: http://172.17.0.1:9222
```

## If preflight fails

Start Chrome on the host with remote debugging and a separate profile.

Linux example:

```bash
google-chrome --remote-debugging-port=9222 --user-data-dir=/tmp/chrome-profile-mcp
```

Windows example:

```powershell
"C:\Program Files\Google\Chrome\Application\chrome.exe" --remote-debugging-port=9222 --remote-debugging-address=0.0.0.0 --user-data-dir="%TEMP%\chrome-profile-mcp"
```

Then rerun the preflight task.

If it still fails, verify on Windows first:

```powershell
curl http://127.0.0.1:9222/json/version
```

Then identify the host IP that is reachable from the devcontainer and run preflight with that explicit target.

## MCP server attach mode example

Use the URL reported by preflight:

```json
{
  "mcpServers": {
    "chrome-devtools": {
      "command": "npx",
      "args": [
        "-y",
        "chrome-devtools-mcp@latest",
        "--browser-url=http://172.17.0.1:9222"
      ]
    }
  }
}
```

For this repository, workspace MCP configuration is already added at:

- .vscode/mcp.json

That config uses scripts/run-chrome-devtools-mcp.sh to auto-detect the host target.

## Smoke test in VS Code chat

After preflight returns PASS:

1. Open Chat in VS Code.
2. Ensure the chrome-devtools MCP server is enabled and trusted.
3. Run this prompt:

```text
Open http://127.0.0.1:8000, take a screenshot, list console messages, and summarize any rendering issues.
```

Expected outcome:

- A screenshot is produced.
- Console output is returned (or explicitly empty).
- The agent can describe page structure and obvious visual issues.

If tools do not run, check MCP server output via Command Palette:

- MCP: List Servers
- Select chrome-devtools
- Show Output
