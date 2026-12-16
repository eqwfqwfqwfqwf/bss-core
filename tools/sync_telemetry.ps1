<#
.SYNOPSIS
  Sync local Atlas BSS Flight Recorder NDJSON logs (atlas1/telemetry/*.jsonl) to your private GitHub log repo
  using the already-authenticated `gh` CLI — ZERO tokens inside Roblox!

.EXAMPLE
  .\tools\sync_telemetry.ps1 -SourceDir "C:\Path\To\Executor\workspace\atlas1\telemetry"
  .\tools\sync_telemetry.ps1 -SourceDir "C:\Path\To\Executor\workspace\atlas1\telemetry" -Watch -IntervalSec 180
#>
param(
  [Parameter(Mandatory = $true)]
  [string]$SourceDir,

  [string]$Repo = "eqwfqwfqwfqwf/bss-logs",
  [string]$Branch = "main",
  [switch]$Watch,
  [int]$IntervalSec = 180
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
  Write-Error "GitHub CLI (gh) is not installed or not in PATH."
  exit 1
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$cacheDir = Join-Path $repoRoot ".telemetry_cache"
if (-not (Test-Path $cacheDir)) {
  New-Item -ItemType Directory -Path $cacheDir | Out-Null
}
$statePath = Join-Path $cacheDir "sync_state.json"

function Load-SyncState {
  if (Test-Path $statePath) {
    try {
      $raw = Get-Content -Path $statePath -Raw -Encoding UTF8
      $obj = $raw | ConvertFrom-Json
      $ht = @{}
      foreach ($p in $obj.PSObject.Properties) {
        $ht[$p.Name] = @{ offset = [int64]$p.Value.offset; seq = [int]$p.Value.seq }
      }
      return $ht
    } catch {
      return @{}
    }
  }
  return @{}
}

function Save-SyncState($state) {
  $json = $state | ConvertTo-Json -Depth 4
  Set-Content -Path $statePath -Value $json -Encoding UTF8
}

function Upload-Chunk([string]$relPath, [byte[]]$bytes, [string]$commitMsg) {
  $b64 = [Convert]::ToBase64String($bytes)
  $payload = @{
    message = $commitMsg
    content = $b64
    branch  = $Branch
  } | ConvertTo-Json -Compress
  $tmpFile = [System.IO.Path]::GetTempFileName()
  try {
    [System.IO.File]::WriteAllText($tmpFile, $payload, [System.Text.UTF8Encoding]::new($false))
    $out = gh api --method PUT "repos/$Repo/contents/$relPath" --input $tmpFile --jq .content.path 2>&1
    if ($LASTEXITCODE -ne 0) {
      Write-Warning "Failed to upload ${relPath}: $out"
      return $false
    }
    Write-Output "[uploaded] $out ($($bytes.Length) bytes)"
    return $true
  } finally {
    if (Test-Path $tmpFile) { Remove-Item $tmpFile -Force -ErrorAction SilentlyContinue }
  }
}

function Sync-Once {
  if (-not (Test-Path $SourceDir)) {
    Write-Warning "SourceDir not found: $SourceDir"
    return
  }
  $state = Load-SyncState
  $files = Get-ChildItem -Path $SourceDir -Filter "*.jsonl" -File | Sort-Object LastWriteTimeUtc
  $changed = $false

  foreach ($f in $files) {
    $key = $f.Name
    $entry = if ($state.ContainsKey($key)) { $state[$key] } else { @{ offset = [int64]0; seq = 1 } }
    $fileLen = $f.Length
    if ($fileLen -le $entry.offset) { continue }

    $fs = [System.IO.File]::Open($f.FullName, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
      $fs.Seek($entry.offset, [System.IO.SeekOrigin]::Begin) | Out-Null
      $toRead = [int]($fileLen - $entry.offset)
      $buf = New-Object byte[] $toRead
      $read = $fs.Read($buf, 0, $toRead)
    } finally {
      $fs.Close()
    }
    if ($read -le 0) { continue }

    # Trim to last complete newline so partial writes never upload torn JSON lines
    $lastNl = -1
    for ($i = $read - 1; $i -ge 0; $i--) {
      if ($buf[$i] -eq 10) { $lastNl = $i; break }
    }
    if ($lastNl -lt 0) { continue }
    $sendLen = $lastNl + 1
    $slice = New-Object byte[] $sendLen
    [Array]::Copy($buf, 0, $slice, 0, $sendLen)

    $sid = $f.BaseName -replace '_p\d+$', ''
    $datePart = if ($sid -match '^(\d{4})(\d{2})(\d{2})_') { "$($Matches[1])-$($Matches[2])-$($Matches[3])" } else { (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd") }
    $chunkName = ("pc_chunk_{0:D4}.jsonl" -f $entry.seq)
    $relPath = "sessions/$datePart/$sid/$chunkName"

    if (Upload-Chunk $relPath $slice "telemetry(pc-sync): $sid $chunkName") {
      $entry.offset = $entry.offset + $sendLen
      $entry.seq = $entry.seq + 1
      $state[$key] = $entry
      $changed = $true
    }
  }

  if ($changed) {
    Save-SyncState $state
  }
}

if ($Watch) {
  Write-Output "Watching $SourceDir -> $Repo (every ${IntervalSec}s). Press Ctrl+C to stop."
  while ($true) {
    Sync-Once
    Start-Sleep -Seconds $IntervalSec
  }
} else {
  Sync-Once
}
