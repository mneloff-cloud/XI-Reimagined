# XI: Reimagined - guided Windows setup preview
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
try {
Write-Host 'XI: Reimagined | Guided setup preview'
Write-Host 'Fresh installation only. Close the game and stop Forever. Back up your world separately.'
if ((Read-Host 'Confirm fresh install, game/server stopped and world backed up (YES)') -cne 'YES') { return }
$edition = Read-Host 'Forever launcher version (0.5.0 or 0.5.7)'
switch ($edition) {
 '0.5.0' { $bundle='XI-Reimagined-Forever-0.5.0-Legacy.zip'; $hunt='XI-Hunts-0.5.6.1-Forever-0.5.0-Guild-R2.zip' }
 '0.5.7' { $bundle='XI-Reimagined-Forever-0.5.7-Current.zip'; $hunt='XI-Hunts-0.5.7.1-Forever-0.5.7-Guild-R2.zip' }
 default { throw 'Unsupported edition. No changes made.' }
}
$d=New-Object System.Windows.Forms.FolderBrowserDialog
$d.Description='Select the Ashita folder used by Forever'
if ($d.ShowDialog() -ne 'OK') { return }
$a=$d.SelectedPath
foreach ($p in @('addons','config','plugins','plugins/xirml.dll','config/xirml/settings.ini','config/xirml/data/contracts/en-US.json','config/xirml/ui/templates')) {
 if (!(Test-Path -LiteralPath (Join-Path $a $p))) { throw "Missing $p. Install compatible XIRML first: https://github.com/sruon/xirml/releases" }
}
& py -3 --version
if ($LASTEXITCODE -ne 0) { throw 'Python 3.9+ with Windows py launcher is required.' }
$work=Join-Path ([Environment]::GetFolderPath('Desktop')) ('XI-Reimagined-Setup-'+(Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $work | Out-Null
$base='https://raw.githubusercontent.com/mneloff-cloud/XI-Reimagined/main/releases'
function Get-Zip($url,$name,$hashUrl) {
 $dest=Join-Path $work $name
 Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $dest
 $manifest=(Invoke-WebRequest -UseBasicParsing -Uri $hashUrl).Content
 $line=($manifest -split "\r?\n" | Where-Object { $_ -match ('^[a-fA-F0-9]{64}\s+\*?(?:.*/)?'+[regex]::Escape($name)+'$') } | Select-Object -First 1)
 if (!$line -or (Get-FileHash -Algorithm SHA256 -LiteralPath $dest).Hash -ne ($line.Substring(0,64))) { throw "Checksum missing or mismatched: $name" }
 return $dest
}
$zip=Get-Zip "$base/dual-1/$bundle" $bundle "$base/dual-1/SHA256SUMS.txt"
$r2=Get-Zip "$base/guild-r2/XI-Guild-Journal-R2.zip" 'XI-Guild-Journal-R2.zip' "$base/guild-r2/SHA256SUMS.txt"
$hz=Get-Zip "$base/guild-r2/$hunt" $hunt "$base/guild-r2/SHA256SUMS.txt"
Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $work 'Collection')
Expand-Archive -LiteralPath $r2 -DestinationPath (Join-Path $work 'R2')
$installer=@(Get-ChildItem (Join-Path $work 'Collection') -Recurse -File -Filter INSTALL-AETHER.py | Where-Object { $_.Directory.Name -eq 'Client' })
if ($installer.Count -ne 1) { throw 'Unexpected collection layout; use manual guide.' }
$c=$installer[0].Directory.FullName
$mods=Join-Path $installer[0].Directory.Parent.FullName 'Mods'
$ra=Join-Path $work 'R2/addons'
if (!(Test-Path $mods) -or !(Test-Path $ra) -or !(Test-Path (Join-Path $c 'addons'))) { throw 'Unexpected package layout; no client changes made.' }
Push-Location $c
try { & py -3 INSTALL-AETHER.py --ashita $a; if ($LASTEXITCODE -ne 0) { throw 'Aether compatibility check failed.' } } finally { Pop-Location }
Write-Host "Backup and downloads: $work"
if ((Read-Host 'Apply client files now (YES)') -cne 'YES') { return }
Copy-Item -LiteralPath $a -Destination (Join-Path $work 'Ashita-backup') -Recurse
Push-Location $c
try { & py -3 INSTALL-AETHER.py --ashita $a --apply; if ($LASTEXITCODE -ne 0) { throw 'Aether install failed; restore backup before playing.' } } finally { Pop-Location }
Get-ChildItem (Join-Path $c 'addons') -Directory | Where-Object Name -ne 'aether' | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $a 'addons') -Recurse -Force }
Get-ChildItem $ra -Directory | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $a 'addons') -Recurse -Force }
$ready=Join-Path $work 'Import-in-Forever'
New-Item -ItemType Directory -Path $ready | Out-Null
Get-ChildItem $mods -File -Filter '*.zip' | Where-Object Name -notmatch 'hunt' | Copy-Item -Destination $ready
Copy-Item -LiteralPath $hz -Destination $ready
Write-Host 'Client files copied. Import desired individual ZIPs through Forever Mods, not the collection.'
Write-Host 'Evolution before Sync; Reforged before Display (optional); Hunts then Anatomy last.'
Write-Host 'Optional tools, Voices companion, portrait preparation and addon loading still require their documented setup.'
Start-Process explorer.exe $ready
Start-Process 'https://github.com/mneloff-cloud/XI-Reimagined/blob/main/FOREVER.md'
} catch { Write-Host $_ -ForegroundColor Red; Write-Host 'Stop and consult the manual guide. If files were changed, restore the Ashita backup.' }
finally { Read-Host 'Press Enter to close' | Out-Null }
