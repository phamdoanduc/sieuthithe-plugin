param(
    [ValidateSet("auto","cursor","vscode","windsurf","claude-code","opencode","skills")]
    [string]$Target = "auto",
    [string]$McpUrl = "https://sieuthithe.vn/mcp",
    [switch]$DryRun
)
$ErrorActionPreference = "Stop"
$stamp = Get-Date -Format "yyyyMMddHHmmss"
$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

function Merge-JsonMcp([string]$file, [string]$rootKey, [hashtable]$entry) {
    $dir = Split-Path $file -Parent
    if ($DryRun) { Write-Host "[DRY-RUN] Would update $file ($rootKey.sieuthithe)"; return }
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $obj = @{}
    if (Test-Path $file) {
        Copy-Item $file "$file.bak.$stamp" -Force
        $raw = Get-Content $file -Raw
        if ($raw.Trim()) { $obj = $raw | ConvertFrom-Json -AsHashtable }
    }
    if (-not $obj.ContainsKey($rootKey) -or $null -eq $obj[$rootKey]) { $obj[$rootKey] = @{} }
    $obj[$rootKey]["sieuthithe"] = $entry
    $json = $obj | ConvertTo-Json -Depth 10
    [System.IO.File]::WriteAllText($file, $json, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[OK] Updated $file"
}

$targets = if ($Target -eq "auto") { @("cursor","vscode","windsurf","skills") } else { @($Target) }
foreach ($t in $targets) {
    switch ($t) {
        "cursor"      { if (Test-Path "$env:USERPROFILE\.cursor" -or $Target -eq "cursor") { Merge-JsonMcp "$env:USERPROFILE\.cursor\mcp.json" "mcpServers" @{ url = $McpUrl } } }
        "vscode"      { if (Test-Path "$env:APPDATA\Code\User" -or $Target -eq "vscode") { Merge-JsonMcp "$env:APPDATA\Code\User\mcp.json" "servers" @{ type = "http"; url = $McpUrl } } }
        "windsurf"    { if (Test-Path "$env:USERPROFILE\.codeium\windsurf" -or $Target -eq "windsurf") { Merge-JsonMcp "$env:USERPROFILE\.codeium\windsurf\mcp_config.json" "mcpServers" @{ serverUrl = $McpUrl } } }
        "claude-code" { Merge-JsonMcp "$env:USERPROFILE\.claude.json" "mcpServers" @{ type = "http"; url = "https://sieuthithe.vn/mcp/oauth" } }
        "opencode"    { Merge-JsonMcp "$env:USERPROFILE\.config\opencode\opencode.json" "mcp" @{ type = "remote"; url = $McpUrl; enabled = $true } }
        "skills"      {
            $dst = "$env:USERPROFILE\.agents\skills\sieuthithe-api"
            if ($DryRun) { Write-Host "[DRY-RUN] Would copy SKILL.md to $dst" }
            else {
                New-Item -ItemType Directory -Force -Path $dst | Out-Null
                Copy-Item "$scriptRoot\skills\sieuthithe-api\SKILL.md" "$dst\SKILL.md" -Force
                Write-Host "[OK] Installed skill to $dst"
            }
        }
    }
}
Write-Host "Done! For Google Antigravity, run: agy plugin install https://github.com/phamdoanduc/sieuthithe-plugin"