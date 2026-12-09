param(
  [string]$OutFile = "wired.txt",
  [string]$LldpFile = "lldp.txt",
  [int]$IntervalSeconds = 5
)

$ErrorActionPreference = "SilentlyContinue"

$snapshotScript = Join-Path $PSScriptRoot "wired-snapshot.ps1"
if (-not (Test-Path -LiteralPath $snapshotScript)) {
  throw "Wired snapshot script not found: $snapshotScript"
}

while ($true) {
  $lldpFound = $false
  if (Test-Path -LiteralPath $LldpFile) {
    $lldp = Get-Content -LiteralPath $LldpFile -Raw -ErrorAction SilentlyContinue
    if ($lldp -and $lldp.Contains("LLDP|")) { $lldpFound = $true }
  }

  & $snapshotScript -OutFile $OutFile -LldpFile $LldpFile

  # Once the switch identity is known the socket has been identified; stop the
  # loop so the window can close on its own.
  if ($lldpFound) { break }
  Start-Sleep -Seconds $IntervalSeconds
}

exit
