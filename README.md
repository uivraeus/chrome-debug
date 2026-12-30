# Chrome debugging in a devcontainer

This repository demonstrates a devcontainer setup for manual and agent-driven
Chrome debugging. The `test-101` web project is a dummy application used to
exercise the setup. The instructions assume the devcontainer is opened in
Visual Studio Code.

When the container is created, the devcontainer runs
[`postCreateCommand.sh`](.devcontainer/postCreateCommand.sh), which fixes home
directory ownership and then runs [`install-tools.sh`](scripts/install-tools.sh).
That script installs APT packages, [Claude Code](https://code.claude.com/docs),
and stable
[Chrome for Testing](https://googlechromelabs.github.io/chrome-for-testing/),
including the Linux dependencies specified in the Chrome download. Both Linux
amd64 and arm64 are supported natively. Recreating the devcontainer installs the
latest stable version available at that time. Chrome for Testing does not
update itself.

Claude Code's settings, sign-in and history live in `~/.claude`, which is
mounted from the `chrome-debug-claude-home` Docker volume so that they survive
container rebuilds. Remove that volume to start fresh.

Container Chrome's visible-window workflows require a graphical display
accessible from the container. On WSL2, WSLg must be enabled. On native Linux,
the container likewise needs access to a graphical display.

Chrome also requires a working Linux sandbox. The devcontainer's
Docker-in-Docker feature makes the container privileged, allowing Chrome to
create its sandbox namespaces. A privileged container has broader access to
the host than a standard container.

## Manual debugging

Pick a configuration in **Run and Debug**, then press F5. Both start the test
server.

- **Launch test-101 in Chrome** opens the Chrome installed on your own machine.
- **Launch test-101 in container Chrome** opens Chrome for Testing inside
  the container and requires a graphical display.

## Agent-driven debugging

The MCP servers are defined in [`.mcp.json`](.mcp.json).

1. Run the **Serve test-101** task.
2. Enable the `chrome-devtools-headless` MCP server in your agent:
   - **Claude Code**: start `claude` in the repository root, or open the VS Code
     extension, and approve the project's MCP servers when prompted. Run `/mcp`
     to check their status.
   - **VS Code Chat**: enable and trust the server. Run
     **Chat: Open Customizations** and select **MCP Servers** to find it.
3. Ask the agent:

   ```text
   Open http://127.0.0.1:8000, take a screenshot, list console messages, and summarize any rendering issues.
   ```

The MCP server launches the installed Chrome headlessly with an isolated
profile. It starts Chrome when a browser tool is first used. MCP usage
statistics and CrUX lookups are disabled.

### Working together in a visible window

With a graphical display accessible from the container, use the
`chrome-devtools-headed` server instead. It opens a visible window that you and
the agent share. Name that server in your request so the agent doesn't use the
headless one, and tell it when you have changed something on the page.

This browser is separate from the ones started with F5.

## Browser profiles and sign-ins

- Both MCP servers use isolated temporary profiles. Sign-ins and other browser
  data normally disappear when the browser closes.
- The F5 configurations use separate debug profiles, which may be reused
  between launches. A sign-in may persist, depending on the site's session
  rules and whether the profile is retained. Recreating the devcontainer can
  remove the container-side profile.

## Troubleshooting

For MCP errors in VS Code Chat, run **MCP: List Servers**, select the server you
are using, and choose **Show Output**. In Claude Code, run `/mcp`. The first run
needs network access for `npx` to download the server. If Chrome fails with
`No usable sandbox`, container or host security policies may be blocking its
sandbox. See the upstream
[troubleshooting guide](https://github.com/ChromeDevTools/chrome-devtools-mcp/blob/main/docs/troubleshooting.md).
