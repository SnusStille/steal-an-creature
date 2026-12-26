# Connecting the Mac to Roblox Studio

The command in the supplied JSON starts a local process. It needs to run on the Mac that has Studio installed. This cloud checkout runs on a separate Linux machine. There is no need to share passwords, cookies or public ports.

Open the downloaded StealACreature.rbxl in Studio. In a Mac terminal with Codex CLI installed, start from the project directory and run the helper below. It checks the StudioMCP path, preserves an existing entry and registers the command if it is missing.

```bash
bash tools/connect-studio.command
```

The equivalent registration command for a new entry is

```bash
codex mcp add Roblox_Studio -- /Applications/RobloxStudio.app/Contents/MacOS/StudioMCP
```

Alternatively use **Settings → MCP servers** in the local Codex app and add the stdio command with the name Roblox_Studio. In a **new local session** check `/mcp` and accept any connection prompt in Studio. Ask Codex to read the open place name and confirm that `Workspace.Bloomwake.Nodes.Door7` exists before editing. A listed server alone does not confirm the place is connected. The cloud thread does not acquire access to this process.

Save manual edits in a separate place file. Rojo builds scripts and the Lune builder generates geometry from source. Running that pipeline replaces the project-root place.
