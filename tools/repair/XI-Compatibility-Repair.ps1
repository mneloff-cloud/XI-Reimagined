param([string]$Ashita = $PSScriptRoot)
$ErrorActionPreference='Stop'
try {
 $Ashita=(Resolve-Path -LiteralPath $Ashita).Path
 $dat=Join-Path (Split-Path $Ashita -Parent) 'Game\SquareEnix\FINAL FANTASY XI\ROM\119\51.DAT'
 if (!(Test-Path $dat)) { $dat=Read-Host 'Enter full path to ROM\119\51.DAT' }
 $sha=(Get-FileHash -LiteralPath $dat -Algorithm SHA256).Hash.ToLowerInvariant()
 if ((Get-Item -LiteralPath $dat).Length -ne 4315296 -or $sha -ne '3c3f0503e5e5b3b43c111514052b8975822c292108f5e928afc3db6c68d2bcae') { throw "Unknown DAT fingerprint $sha. New compatibility review required. No changes made." }
 $paths=@('config\xirml\data\contracts\en-US.json','config\config\xirml\data\contracts\en-US.json','plugins\xirml\data\contracts\en-US.json')
 $found=0
 $pending=@()
 $old='df44e6c084723258fd8dc952f6289b39b6b6a39285f2ac1ad4f6d968569e523b'
 foreach ($rel in $paths) {
  $p=Join-Path $Ashita $rel
  if (!(Test-Path $p)) { continue }
  $raw=[IO.File]::ReadAllText($p); $j=$raw|ConvertFrom-Json
  $found++
  $d=$j.provenance.dat
  if ($d.bytes -ne 4315296 -or ($d.path -and $d.path.Replace('\','/') -ne 'ROM/119/51.DAT')) { throw "Unexpected contract in $p" }
  if ($d.sha256 -ceq $sha -and $d.fnv1a64 -ceq 'b14a48303b1de895') { continue }
  if ($d.sha256 -cne $old -or $d.fnv1a64 -cne 'bad9bd62337089fd' -or
      [regex]::Matches($raw,$old).Count -ne 1 -or [regex]::Matches($raw,'bad9bd62337089fd').Count -ne 1) { throw "Unrecognized contract in $p. No changes made." }
  $new=$raw.Replace($old,$sha).Replace('bad9bd62337089fd','b14a48303b1de895')
  $check=($new|ConvertFrom-Json).provenance.dat
  if ($check.sha256 -cne $sha -or $check.fnv1a64 -cne 'b14a48303b1de895') { throw "Verification failed for $p" }
  $pending+=@{Path=$p;Text=$new;Relative=$rel}
 }
 if (!$found) { throw 'No XIRML contracts found.' }
 if (!$pending.Count) { Write-Host 'Already current. No changes.'; return }
 $backup=Join-Path $Ashita ('rollback\compat-'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
 foreach ($x in $pending) { $b=Join-Path $backup $x.Relative; New-Item -ItemType Directory -Force (Split-Path $b)|Out-Null; Copy-Item -LiteralPath $x.Path -Destination $b }
 try { foreach ($x in $pending) { [IO.File]::WriteAllText($x.Path,$x.Text,(New-Object Text.UTF8Encoding($false))) } } catch { foreach ($x in $pending) { Copy-Item -LiteralPath (Join-Path $backup $x.Relative) -Destination $x.Path -Force }; throw }
 Write-Host "Repair complete. Backup: $backup"
} catch { Write-Host $_ -ForegroundColor Red; exit 1 }
