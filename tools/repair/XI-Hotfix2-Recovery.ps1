param([string]$Ashita=$PSScriptRoot,[switch]$Restore)
$ErrorActionPreference='Stop'
try {
 if (!(Test-Path (Join-Path $Ashita 'addons'))) { $Ashita=Read-Host 'Enter Ashita folder' }
 if (!(Test-Path (Join-Path $Ashita 'addons'))) { throw 'Invalid Ashita folder' }
 $Ashita=(Resolve-Path -LiteralPath $Ashita).Path
 $root=Join-Path $Ashita 'rollback\XI-Hotfix2'
 $m=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'hotfix-manifest.json') -Raw | ConvertFrom-Json
 if ($Restore) {
  $dirs=@(Get-ChildItem -LiteralPath $root -Directory | Sort-Object Name -Descending)
  if (!$dirs.Count) { throw 'No recovery backup found' }
  $b=$dirs[0].FullName
  $entries=@(Get-Content -LiteralPath (Join-Path $b 'restore.json') -Raw | ConvertFrom-Json)
  foreach($e in $entries) {
   if (!($m | Where-Object { $_.path -ceq $e.path -and $_.before -eq $e.before -and $_.after -eq $e.after })) { throw 'Unknown rollback entry' }
   $p=Join-Path $Ashita $e.path; if ((Get-FileHash -LiteralPath $p).Hash.ToLowerInvariant() -ne $e.after) { throw "File changed since repair: $p. Restore manually from $b" }; if ((Get-FileHash -LiteralPath (Join-Path $b $e.path)).Hash.ToLowerInvariant() -ne $e.before) { throw 'Backup checksum mismatch' } }
  foreach($e in $entries) { Copy-Item -LiteralPath (Join-Path $b $e.path) -Destination (Join-Path $Ashita $e.path) -Force }
  Write-Host "Restored $b"; exit 0
 }
 $dat=Join-Path (Split-Path $Ashita -Parent) 'Game\SquareEnix\FINAL FANTASY XI\ROM\119\51.DAT'
 if (!(Test-Path -LiteralPath $dat)) { $dat=Read-Host 'Enter full path to ROM/119/51.DAT' }
 if ((Get-FileHash -LiteralPath $dat).Hash.ToLowerInvariant() -ne '3c3f0503e5e5b3b43c111514052b8975822c292108f5e928afc3db6c68d2bcae') { throw 'Unknown game build. No changes made.' }
 $enc=New-Object System.Text.UTF8Encoding($false,$true)
 $pending=@()
 foreach($e in $m) {
  $p=Join-Path $Ashita $e.path
  if (!(Test-Path -LiteralPath $p)) { Write-Host "Not installed: $($e.path)"; continue }
  $h=(Get-FileHash -LiteralPath $p).Hash.ToLowerInvariant()
  if ($h -eq $e.after) { Write-Host "Already fixed: $($e.path)"; continue }
  if ($h -ne $e.before) { Write-Warning "Unknown source version: $($e.path). Skipped."; continue }
  if ($e.path -like '*xijump*' -and (Read-Host 'Jump fallback is offline only and may affect collision. Apply? Type YES') -cne 'YES') { continue }
  $raw=$enc.GetString([IO.File]::ReadAllBytes($p)); $new=$raw.Replace($e.old,$e.new).Replace($e.oldVersion,$e.newVersion)
  $bytes=$enc.GetBytes($new); $sha=[Security.Cryptography.SHA256]::Create(); $hash=([BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-','').ToLowerInvariant(); $sha.Dispose()
  if ($hash -ne $e.after) { throw 'Output checksum mismatch. No changes made.' }
  $pending+=@{path=$e.path;before=$e.before;after=$e.after;bytes=$bytes}
 }
 if (!$pending.Count) { Write-Host 'No matching files need repair.'; exit 0 }
 $b=Join-Path $root (Get-Date -Format 'yyyyMMdd-HHmmss-fff')
 foreach($e in $pending) { $dest=Join-Path $b $e.path; New-Item -ItemType Directory -Force (Split-Path $dest)|Out-Null; Copy-Item -LiteralPath (Join-Path $Ashita $e.path) -Destination $dest }
 ConvertTo-Json -InputObject @($pending|ForEach-Object { @{path=$_.path;before=$_.before;after=$_.after} }) | Set-Content -LiteralPath (Join-Path $b 'restore.json') -Encoding UTF8
 try { foreach($e in $pending) { [IO.File]::WriteAllBytes((Join-Path $Ashita $e.path),$e.bytes) } } catch { foreach($e in $pending) { Copy-Item -LiteralPath (Join-Path $b $e.path) -Destination (Join-Path $Ashita $e.path) -Force }; throw }
 Write-Host "Repair complete. Backup: $b"
} catch { Write-Host $_ -ForegroundColor Red; exit 1 }
