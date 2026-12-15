#!/usr/bin/env bash
set -euo pipefail
TARGET="${1:-auto}"
MCP_URL="${SIEUTHITHE_MCP_URL:-https://sieuthithe.vn/mcp}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d%H%M%S)"

install_skill() {
  mkdir -p "$HOME/.agents/skills/sieuthithe-api"
  cp "$SCRIPT_DIR/skills/sieuthithe-api/SKILL.md" "$HOME/.agents/skills/sieuthithe-api/SKILL.md"
  echo "[OK] Installed SKILL.md -> $HOME/.agents/skills/sieuthithe-api/SKILL.md"
}

merge_json() {
  local file="$1" root_key="$2" payload="$3"
  mkdir -p "$(dirname "$file")"
  [ -f "$file" ] && cp "$file" "${file}.bak.${STAMP}"
  node -e '
    const fs=require("fs"), [f,rk,p]=process.argv.slice(1);
    let data={};
    if(fs.existsSync(f)){try{data=JSON.parse(fs.readFileSync(f,"utf8")||"{}")}catch{}}
    if(!data[rk]||typeof data[rk]!=="object") data[rk]={};
    data[rk].sieuthithe=JSON.parse(p);
    fs.writeFileSync(f,JSON.stringify(data,null,2)+"\n","utf8");
  ' "$file" "$root_key" "$payload"
  echo "[OK] Updated $file"
}

if [[ "$TARGET" == "auto" || "$TARGET" == "cursor" ]]; then
  [[ -d "$HOME/.cursor" || "$TARGET" == "cursor" ]] && merge_json "$HOME/.cursor/mcp.json" "mcpServers" "{\"url\":\"$MCP_URL\"}"
fi
if [[ "$TARGET" == "auto" || "$TARGET" == "windsurf" ]]; then
  [[ -d "$HOME/.codeium/windsurf" || "$TARGET" == "windsurf" ]] && merge_json "$HOME/.codeium/windsurf/mcp_config.json" "mcpServers" "{\"serverUrl\":\"$MCP_URL\"}"
fi
if [[ "$TARGET" == "claude-code" ]]; then
  merge_json "$HOME/.claude.json" "mcpServers" "{\"type\":\"http\",\"url\":\"https://sieuthithe.vn/mcp/oauth\"}"
fi
if [[ "$TARGET" == "auto" || "$TARGET" == "skills" ]]; then
  install_skill
fi
echo "Done! For Google Antigravity: agy plugin install https://github.com/phamdoanduc/sieuthithe-plugin"