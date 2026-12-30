# Chrome debugging in the devcontainer

The devcontainer runs [`install-tools.sh`](../scripts/install-tools.sh) when
the container is created. It installs APT packages and stable
[Chrome for Testing](https://googlechromelabs.github.io/chrome-for-testing/),
including the Linux dependencies specified in the Chrome download. Both Linux
amd64 and arm64 are supported natively. Recreating the devcontainer installs the
latest stable version available at that time. Chrome for Testing does not
update itself.

## Manual debugging

Pick a configuration in **Run and Debug**, then press F5. Both start the test
server.

- **Launch test-101 in Chrome** opens the Chrome installed on your own machine.
- **Launch test-101 in container Chrome (WSLg)** opens Chrome for Testing inside
  the container. It needs a display forwarded to the container, such as WSLg
  (`guiApplications` must not be `false` in `.wslconfig`). Restart WSL after
  changing that setting.

## Agent-driven debugging

The MCP servers are defined in [`.mcp.json`](../.mcp.json).

1. Run the **Serve test-101** task.
2. In VS Code Chat, enable and trust the `chrome-devtools-headless` MCP server.
   Run **Chat: Open Customizations** and select **MCP Servers** to find it.
3. Ask the agent:

   ```text
   Open http://127.0.0.1:8000, take a screenshot, list console messages, and summarize any rendering issues.
   ```

The MCP server launches the installed Chrome headlessly with an isolated
profile. It starts Chrome when a browser tool is first used. MCP usage
statistics and CrUX lookups are disabled.

### Working together in a visible window

With a forwarded display (such as WSLg, see above), use the
`chrome-devtools-headed` server instead. It opens a visible window that you and
the agent share. Name that server in your request so the agent doesn't use the
headless one, and tell it when you have changed something on the page.

This browser is separate from the ones started with F5.

## Troubleshooting

For MCP errors, run **MCP: List Servers**, select the server you are using,
and choose **Show Output**. The first run needs network access for `npx` to
download the server. Chrome also needs a working Linux sandbox; container or
host security policies may prevent it from launching with `No usable sandbox`.
In particular, the host and container must allow Chrome to create its
sandbox namespaces. The devcontainer's Docker-in-Docker feature makes the
container privileged, which permits this. See the upstream
[troubleshooting guide](https://github.com/ChromeDevTools/chrome-devtools-mcp/blob/main/docs/troubleshooting.md).
