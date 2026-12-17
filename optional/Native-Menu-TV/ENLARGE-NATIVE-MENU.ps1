$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$p = Join-Path $root 'config\xirml\ui\templates\aether-action.rml'
if (-not (Test-Path -LiteralPath $p)) { $p = Join-Path ((Read-Host 'Ashita folder').Trim([char]34)) 'config\xirml\ui\templates\aether-action.rml' }
if (-not (Test-Path -LiteralPath $p)) { throw 'Aether action template not found. No files changed.' }
$s = [IO.File]::ReadAllText($p)
$changes = @(
  @('body.contract.menu-column .glass { width: 121dp; border-radius: 3dp; }','body.contract.menu-column .glass { width: 138dp; border-radius: 3dp; }'),
  @('body.contract.menu-column .glass .screen-slot.role-row.action { min-height: 15dp; padding: 0 2dp; border-radius: 2dp; }','body.contract.menu-column .glass .screen-slot.role-row.action { min-height: 17dp; padding: 0 2dp; border-radius: 2dp; }'),
  @('body.contract.menu-column .glass .screen-slot.role-row.action .screen-field { font-size: 10dp; line-height: 12dp; padding: 0 2dp; }','body.contract.menu-column .glass .screen-slot.role-row.action .screen-field { font-size: 11dp; line-height: 14dp; padding: 0 2dp; }'),
  @('body.contract.menu-column .glass .cursor { height: 12dp; }','body.contract.menu-column .glass .cursor { height: 14dp; }')
)
foreach ($pair in $changes) {
  if ($s.Contains($pair[1])) { continue }
  if (-not $s.Contains($pair[0])) { throw 'Unexpected template version. No files changed. Send your aether-action.rml for a targeted fix.' }
  $s = $s.Replace($pair[0],$pair[1])
}
if ($s -ceq [IO.File]::ReadAllText($p)) { Write-Host 'Native action menu already enlarged.'; exit 0 }
$backup = $p + '.before-tv-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.bak'
Copy-Item -LiteralPath $p -Destination $backup
[IO.File]::WriteAllText($p,$s,(New-Object System.Text.UTF8Encoding($false)))
Write-Host 'Native action menu enlarged. Backup:' $backup
