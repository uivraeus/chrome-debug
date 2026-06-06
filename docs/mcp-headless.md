# Chrome DevTools MCP in Devcontainer (Headless)

This setup runs browser automation and debugging fully inside the devcontainer.

## Goal

Keep regular F5 Chrome debugging unchanged, while enabling MCP-driven browser checks without relying on Windows host networking.

## What changed

- `.vscode/mcp.json` runs `chrome-devtools-mcp` in headless mode via `npx`.
- Host-attach scripts/tasks were removed.
- Existing F5 launch flow in `.vscode/launch.json` remains unchanged.

## Manual validation workflow

1. Run task: `Serve test-101`
2. Open VS Code Chat.
3. Ensure MCP server `chrome-devtools-headless` is enabled and trusted.
4. Run prompt:

```text
Open http://127.0.0.1:8000, take a screenshot, list console messages, and summarize any rendering issues.
```

## If MCP server fails to start

1. Open Command Palette and run: `MCP: List Servers`
2. Select `chrome-devtools-headless`
3. Choose `Show Output`

Common causes:

- Temporary npm/network failure while `npx` fetches the server package.
- Missing system dependencies for headless browser launch in the container image.

If browser launch dependencies are missing, we can add them to `.devcontainer/devcontainer.json` as the final hardening step.
