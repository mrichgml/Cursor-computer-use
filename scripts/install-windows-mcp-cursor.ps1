<#
.SYNOPSIS
  Install Windows-MCP for Cursor on Windows and merge the windows-desktop MCP server.

.DESCRIPTION
  - Installs uv if missing (user scope via the Astral install script)
  - Smoke-checks `uvx windows-mcp`
  - Merges windows-desktop into %USERPROFILE%\.cursor\mcp.json (does not remove other servers)
  - Prefers an absolute uvx.exe path so Rider / the My Machines worker do not depend on PATH
  - Backs up mcp.json before writing
  - Does not print the merged mcp.json (other servers may contain credentials)
  - Does NOT modify Claude Desktop config

.NOTES
  Dual-stack: leave Claude Desktop computer-use config alone.
  Stdio only. Does not install a Windows service.
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
  [switch]$SkipUvInstall,
  [switch]$SkipSmoke,
  [string]$McpPath = $(Join-Path $env:USERPROFILE ".cursor\mcp.json")
)

$ErrorActionPreference = "Stop"

function Write-Step([string]$Message) {
  Write-Host "==> $Message" -ForegroundColor Cyan
}

function Ensure-Directory([string]$Path) {
  if (-not (Test-Path -LiteralPath $Path)) {
    if ($WhatIfPreference) {
      Write-Host "WhatIf: create directory $Path"
      return
    }
    New-Item -ItemType Directory -Path $Path -Force | Out-Null
  }
}

function Get-UvCommand {
  $cmd = Get-Command uv -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  $candidates = @(
    (Join-Path $env:USERPROFILE ".local\bin\uv.exe"),
    (Join-Path $env:USERPROFILE ".cargo\bin\uv.exe")
  )
  foreach ($c in $candidates) {
    if (Test-Path -LiteralPath $c) { return $c }
  }
  return $null
}

function Get-UvxCommand {
  $cmd = Get-Command uvx -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  $candidates = @(
    (Join-Path $env:USERPROFILE ".local\bin\uvx.exe"),
    (Join-Path $env:USERPROFILE ".cargo\bin\uvx.exe")
  )
  foreach ($c in $candidates) {
    if (Test-Path -LiteralPath $c) { return $c }
  }
  return $null
}

function ConvertTo-HashtableDeep {
  param($InputObject)

  if ($null -eq $InputObject) { return $null }

  if ($InputObject -is [System.Collections.IDictionary]) {
    $hash = @{}
    foreach ($key in $InputObject.Keys) {
      $hash[$key] = ConvertTo-HashtableDeep $InputObject[$key]
    }
    return $hash
  }

  if ($InputObject -is [System.Collections.IEnumerable] -and -not ($InputObject -is [string])) {
    $list = New-Object System.Collections.ArrayList
    foreach ($item in $InputObject) {
      [void]$list.Add((ConvertTo-HashtableDeep $item))
    }
    return ,$list.ToArray()
  }

  if ($InputObject -is [pscustomobject]) {
    $hash = @{}
    foreach ($prop in $InputObject.PSObject.Properties) {
      $hash[$prop.Name] = ConvertTo-HashtableDeep $prop.Value
    }
    return $hash
  }

  return $InputObject
}

function Read-McpRoot([string]$Path) {
  if (-not (Test-Path -LiteralPath $Path)) {
    return @{ mcpServers = @{} }
  }

  $raw = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
  if ([string]::IsNullOrWhiteSpace($raw)) {
    return @{ mcpServers = @{} }
  }

  try {
    $parsed = $raw | ConvertFrom-Json
  } catch {
    throw "mcp.json is not valid JSON: $Path. Fix the file (often a missing comma) and re-run."
  }

  $root = ConvertTo-HashtableDeep $parsed
  if ($root -isnot [hashtable]) {
    throw "mcp.json root must be a JSON object: $Path"
  }
  if (-not $root.ContainsKey("mcpServers") -or $null -eq $root.mcpServers) {
    $root.mcpServers = @{}
  } elseif ($root.mcpServers -isnot [hashtable]) {
    $root.mcpServers = ConvertTo-HashtableDeep $root.mcpServers
  }
  return $root
}

Write-Step "Windows-MCP + Cursor mcp.json"

# --- uv ---
$uv = Get-UvCommand
if (-not $uv) {
  if ($SkipUvInstall) {
    throw "uv not found and -SkipUvInstall was set."
  }
  Write-Step "Installing uv (user scope)"
  if ($WhatIfPreference) {
    Write-Host "WhatIf: irm https://astral.sh/uv/install.ps1 | iex"
  } else {
    irm https://astral.sh/uv/install.ps1 | iex
    $env:Path = "$env:USERPROFILE\.local\bin;$env:Path"
    $uv = Get-UvCommand
    if (-not $uv) { throw "uv install finished but uv.exe was not found on PATH." }
  }
} else {
  Write-Host "uv: $uv"
}

$uvx = Get-UvxCommand
if (-not $uvx -and -not $WhatIfPreference) {
  throw "uvx not found after uv is available. Open a new shell or add %USERPROFILE%\.local\bin to PATH."
}
if ($uvx) { Write-Host "uvx: $uvx" }

# --- smoke Windows-MCP ---
if (-not $SkipSmoke) {
  Write-Step "Smoke: uvx windows-mcp --help"
  if (-not $WhatIfPreference) {
    & $uvx windows-mcp --help
    if ($LASTEXITCODE -ne 0) {
      & $uvx windows-mcp serve --help
    }
  }
} else {
  Write-Host "Skipping windows-mcp smoke (-SkipSmoke)."
}

# --- mcp.json merge ---
$cursorDir = Split-Path -Parent $McpPath
Ensure-Directory $cursorDir

$uvxForConfig = if ($uvx) { $uvx } else { Join-Path $env:USERPROFILE ".local\bin\uvx.exe" }
$serverEntry = @{
  command = $uvxForConfig
  args    = @("windows-mcp", "serve")
}

Write-Step "Merge windows-desktop into $McpPath"
if ($WhatIfPreference) {
  Write-Host "WhatIf: backup existing mcp.json if present, then merge windows-desktop (other servers kept; file contents not printed)"
} else {
  if ($PSCmdlet.ShouldProcess($McpPath, "Merge windows-desktop MCP server")) {
    if (Test-Path -LiteralPath $McpPath) {
      $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
      $backup = "$McpPath.bak-windows-desktop-$stamp"
      Copy-Item -LiteralPath $McpPath -Destination $backup -Force
      Write-Host "Backup: $backup"
    }

    $root = Read-McpRoot $McpPath
    $root.mcpServers["windows-desktop"] = $serverEntry

    $json = $root | ConvertTo-Json -Depth 20
    $utf8 = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($McpPath, $json + "`n", $utf8)
    Write-Host "Wrote $McpPath (windows-desktop merged; other servers preserved; contents not printed)"
  }
}

Write-Step "Claude Desktop config: not modified (dual-stack)"
Write-Step "Next: Rider Pass custom MCP servers; trust MCP via Cursor CLI agent; restart My Machines worker"
Write-Host "Done."
