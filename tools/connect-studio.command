#!/bin/bash
# Run from a local macOS Terminal, never as root.
set -euo pipefail
binary=/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP
if [[ "$(uname -s)" != Darwin || ! -x "$binary" ]]; then
    echo "This helper needs a Mac with StudioMCP at $binary. Open Roblox Studio and check the MCP setup there."
    exit 1
fi
if ! command -v codex >/dev/null 2>&1; then
    echo "Codex CLI is missing from PATH. Add Roblox_Studio in your local Codex MCP settings using $binary."
    exit 1
fi
if codex mcp get Roblox_Studio >/dev/null 2>&1; then
    echo "Roblox_Studio is already registered. No configuration changed."
    if ! codex mcp get Roblox_Studio | grep -F "$binary" >/dev/null; then
        echo "This entry points elsewhere. Review it in your local Codex MCP settings."
        exit 1
    fi
else
    codex mcp add Roblox_Studio -- "$binary"
fi
echo "Open the project in Roblox Studio. Start a new local Codex session and check /mcp. Accept Studio's connection prompt if shown."
echo "This registers a local command. A live connection still needs to be verified in Studio."
