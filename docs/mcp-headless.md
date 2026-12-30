# Chrome debugging in the devcontainer

The devcontainer installs stable [Chrome for Testing](https://googlechromelabs.github.io/chrome-for-testing/)
and its Linux dependencies when the image is built. Both Linux amd64 and arm64
are supported natively. Rebuild the devcontainer after changing the setup; a
rebuild without cache picks up a newer Chrome version. Chrome for Testing does
not update itself.

## Manual debugging

Use the existing **Launch test-101 in Chrome** F5 configuration. It starts the
test server and opens the installed Chrome in the container; this workflow
requires a graphical display accessible from the container.

## Agent-driven debugging

1. Run the **Serve test-101** task.
2. In VS Code Chat, enable and trust the `chrome-devtools-headless` MCP server.
3. Ask the agent:

   ```text
   Open http://127.0.0.1:8000, take a screenshot, list console messages, and summarize any rendering issues.
   ```

The MCP server launches the installed Chrome headlessly with an isolated
profile. It starts Chrome when a browser tool is first used. MCP usage
statistics and CrUX lookups are disabled.

## Troubleshooting

For MCP errors, run **MCP: List Servers**, select `chrome-devtools-headless`,
and choose **Show Output**. The first run needs network access for `npx` to
download the server. Chrome also needs a working Linux sandbox; container or
host security policies may prevent it from launching with `No usable sandbox`.
In particular, the host and container must allow Chrome to create its
sandbox namespaces. See the upstream
[troubleshooting guide](https://github.com/ChromeDevTools/chrome-devtools-mcp/blob/main/docs/troubleshooting.md).
