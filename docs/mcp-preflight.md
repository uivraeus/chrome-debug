# MCP Chrome 9222 Preflight

Run this before building agent workflows that depend on Chrome DevTools MCP attach mode.

## Why

Networking between host, devcontainer, and WSL/Windows can differ across machines.
This preflight confirms the assumption that the container can reach Chrome remote debugging on port 9222.

## Run in VS Code

Use one of these tasks:

- MCP preflight: Chrome 9222 (auto target)
- MCP preflight: Chrome 9222 (172.17.0.1)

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
"C:\Program Files\Google\Chrome\Application\chrome.exe" --remote-debugging-port=9222 --user-data-dir="%TEMP%\chrome-profile-mcp"
```

Then rerun the preflight task.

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
