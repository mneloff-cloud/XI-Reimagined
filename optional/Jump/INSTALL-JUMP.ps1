$ErrorActionPreference = 'Stop'
$root = (Read-Host 'Ashita folder').Trim([char]34)
if (!(Test-Path (Join-Path $root 'addons\aether\field_shortcuts.lua'))) { throw 'Install Aether 0.7.31 or newer first and select the Ashita folder.' }
if (!(Test-Path -LiteralPath (Join-Path $root 'addons/aether/xi_focus.lua') -PathType Leaf)) { throw 'Missing xi_focus.lua. Install Aether 0.7.31 or newer first.' }
$source = 'https://raw.githubusercontent.com/NaturalGhast/xihq/9c23868f41b89ab66ea2923c7d88521303827975/'
$files = [ordered]@{
 'modules/jump/init.lua' = '74cc7fe393c4b526f3ba5a674f4109224b376d89'
 'modules/jump/probe.lua' = '48e3d77467659a2973420cee26634925d6179c74'
 'modules/jump/hop.lua' = 'b6b4f540508a8c9fe1b8350c78229cea38b5dbd8'
 'lib/navfloor.lua' = 'de2356beec5417ab2a059a50f93e3b8ec228457f'
 'lib/debug.lua' = 'f2d9435a5ab10bce9d34fa4d78800dba4b0f84aa'
 'lib/safemode.lua' = '6308f1544f17b9149f6c47963eb8bb183c5b78fc'
 'lib/xifoworld.lua' = '2228c24d005d46aeb847681c1e2c7b0643cc43ce'
 'LICENSE' = '94a9ed024d3859793618152ea559a168bbcbb5e2'
}
$stage = Join-Path $env:TEMP ('xijump-' + [Guid]::NewGuid().ToString('N'))
try {
 foreach ($item in $files.GetEnumerator()) {
  $dest = Join-Path $stage $item.Key
  New-Item -ItemType Directory -Path (Split-Path $dest) -Force | Out-Null
  $remote = if ($item.Key -eq 'LICENSE') { 'LICENSE' } else { 'addon/xihq/' + $item.Key }
  Invoke-WebRequest -UseBasicParsing -Uri ($source + $remote) -OutFile $dest
  [byte[]]$bytes = [IO.File]::ReadAllBytes($dest)
  [byte[]]$head = [Text.Encoding]::ASCII.GetBytes(('blob ' + $bytes.Length + [char]0))
  $sha = [Security.Cryptography.SHA1]::Create()
  $hash = ([BitConverter]::ToString($sha.ComputeHash([byte[]]($head + $bytes)))).Replace('-','').ToLowerInvariant()
  $sha.Dispose()
  if ($hash -ne $item.Value) { throw "Source integrity check failed: $($item.Key)" }
  Write-Host "Verified $($item.Key)"
 }
 $target = Join-Path $root 'addons\xijump'
 if (Test-Path -LiteralPath $target) {
  $backup = Join-Path $root ('xi-jump-backup-' + [Guid]::NewGuid().ToString('N'))
  Copy-Item -LiteralPath $target -Destination $backup -Recurse
  Write-Host "Previous xijump folder saved to $backup"
 }
 New-Item -ItemType Directory -Path $target -Force | Out-Null
 $wrapper = Join-Path $PSScriptRoot 'addons\xijump\xijump.lua'
 $wrapperDest = Join-Path $target 'xijump.lua'
 if (!(Test-Path -LiteralPath $wrapper -PathType Leaf)) { throw 'Missing xijump.lua. Extract the complete ZIP before running the installer.' }
 $sourceFull = [IO.Path]::GetFullPath($wrapper)
 $targetFull = [IO.Path]::GetFullPath($wrapperDest)
 if ([String]::Equals($sourceFull, $targetFull, [StringComparison]::OrdinalIgnoreCase)) {
  Write-Host 'Wrapper already in destination; skipping self-copy.'
 } else {
  Copy-Item -LiteralPath $wrapper -Destination $wrapperDest -Force
 }
 $up = Join-Path $target 'upstream'
 New-Item -ItemType Directory -Path $up -Force | Out-Null
 Copy-Item (Join-Path $stage '*') $up -Recurse -Force
 Write-Host 'Installed, not loaded. In game: /addon load xijump then /xijump on.'
} finally { if (Test-Path $stage) { Remove-Item $stage -Recurse -Force } }
