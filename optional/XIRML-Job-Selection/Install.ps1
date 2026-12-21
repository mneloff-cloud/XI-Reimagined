$ErrorActionPreference = 'Stop'
$forever = Read-Host 'Enter Forever installation folder'
$root = Join-Path $forever 'Ashita\config\xirml'
$ini = Join-Path $root 'settings.ini'
$contract = Join-Path $root 'data\contracts\en-US.json'
$template = Join-Path $root 'ui\templates\aether-job-select.rml'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$i = [IO.File]::ReadAllText($ini)
$c = [IO.File]::ReadAllText($contract)
$pattern = '("id"\s*:\s*"jobcselu"\s*,\s*"document"\s*:\s*")[^"]+(")'
if ([regex]::Matches($c,$pattern).Count -ne 1) { throw 'Job contract not found uniquely. Nothing changed.' }
$c = [regex]::Replace($c,$pattern,'${1}aether-job-select.rml${2}')
if ($i -match '(?m)^template\.jobcselu\s*=') { $i = [regex]::Replace($i,'(?m)^template\.jobcselu\s*=.*$','template.jobcselu = aether-job-select.rml') } else { $i = [regex]::Replace($i,'(?m)^\[xirml\]\r?$','[xirml]'+"`r`n"+'template.jobcselu = aether-job-select.rml') }
$backup = Join-Path $root ('job-select-backup-'+(Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $backup | Out-Null
Copy-Item $ini,$contract -Destination $backup
if (Test-Path $template) { Copy-Item $template $backup }
Copy-Item (Join-Path $PSScriptRoot 'aether-job-select.rml') $template -Force
[IO.File]::WriteAllText($contract,$c,$utf8)
[IO.File]::WriteAllText($ini,$i,$utf8)
Write-Host "Installed. Backup: $backup"
