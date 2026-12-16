param([string]$AshitaRoot)
$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($AshitaRoot)) { $AshitaRoot = (Read-Host 'Enter the full path to your Ashita folder').Trim().Trim('"') }
if ([string]::IsNullOrWhiteSpace($AshitaRoot)) { throw 'Ashita path is required.' }
$root = Join-Path $AshitaRoot 'addons\tCrossBar'
$encoding = New-Object System.Text.UTF8Encoding($false)
function Replace-Once([string]$text,[string]$old,[string]$new) {
    $first = $text.IndexOf($old,[StringComparison]::Ordinal)
    if ($first -lt 0 -or $text.IndexOf($old,$first+$old.Length,[StringComparison]::Ordinal) -ge 0) { throw "Unexpected source layout: $old. No files patched." }
    return $text.Substring(0,$first)+$new+$text.Substring($first+$old.Length)
}
function Replace-Pattern([string]$text,[string]$pattern,[string]$replacement,[int]$count=1) {
    $rx = New-Object System.Text.RegularExpressions.Regex($pattern)
    if ($rx.Matches($text).Count -ne $count) { throw "Unexpected source layout: $pattern. No files patched." }
    return $rx.Replace($text,$replacement)
}
try {
    $main = [IO.File]::ReadAllText((Join-Path $root 'tCrossBar.lua'))
    if ($main -notmatch "addon\.version\s*=\s*'2\.21'") { throw 'Expected tCrossBar 2.21. No files patched.' }
    $bp = Join-Path $root 'bindinggui.lua'; $cp = Join-Path $root 'controller.lua'
    $origB = [IO.File]::ReadAllText($bp); $origC = [IO.File]::ReadAllText($cp)
    $b = $origB -replace '\r\n',"`n"; $c = $origC -replace '\r\n',"`n"
    if ($b.Contains('XI TV binding 2') -or $c.Contains('XI TV binding 2')) { throw 'TV v2 is already installed (or partially installed). No files changed.' }
    $v1b = $b.Contains('XI TV binding 1'); $v1c = $c.Contains('XI TV binding 1')
    if ($v1b -ne $v1c) { throw 'The earlier TV patch is only partially installed. No files changed.' }
    # The binding editor's parent and child windows need independent font sizing on older ImGui builds.
    # No changes to input handlers, settings, macro files or the global font atlas.
    $fontStart = @'
            -- XI TV binding 2
            local xiDisplay = imgui.GetIO().DisplaySize;
            local xiScreenW, xiScreenH = tonumber(xiDisplay.x or xiDisplay[1]) or 1280, tonumber(xiDisplay.y or xiDisplay[2]) or 720;
            local xiTarget = math.max(24, math.min(38, math.floor(xiScreenH * 0.037)));
            local xiW = math.floor(math.min(xiScreenW * 0.66, math.max(620, xiScreenH * 0.94)));
            local xiH = math.floor(math.max(260, xiScreenH * 0.62));
            local xiPushed = false;
            if tostring(IMGUI_VERSION or ''):match('^1%.9[2-9]') and imgui.PushFont and imgui.GetFont then
                xiPushed = pcall(function() imgui.PushFont(imgui.GetFont(), xiTarget); end);
            end
            local function xiScaleWindow()
                if imgui.SetWindowFontScale and imgui.GetFontSize then
                    pcall(function()
                        imgui.SetWindowFontScale(1);
                        local current = math.max(1, imgui.GetFontSize());
                        if math.abs(current - xiTarget) > 1 then imgui.SetWindowFontScale(xiTarget / current); end
                    end);
                end
            end
            xiScaleWindow();
'@
    $fontEnd = @'
            if imgui.SetWindowFontScale then pcall(imgui.SetWindowFontScale, 1); end
            if xiPushed then imgui.PopFont(); end
'@
    $begin = "        if (imgui.Begin(string.format('%s v%s Binding', addon.name, addon.version), state.IsOpen, ImGuiWindowFlags_AlwaysAutoResize)) then"
    if ($v1b) {
        $oldBlock = '(?ms)^[ \t]*-- XI TV binding 1\n.*?^[ \t]*if not xiPushed and imgui\.SetWindowFontScale then xiScaled = pcall\(imgui\.SetWindowFontScale, 1\.45\); end'
        $oldEnd = '(?m)^[ \t]*if xiPushed then imgui\.PopFont\(\); elseif xiScaled then imgui\.SetWindowFontScale\(1\); end'
        $b = Replace-Pattern $b $oldBlock $fontStart; $c = Replace-Pattern $c $oldBlock $fontStart
        $b = Replace-Pattern $b $oldEnd $fontEnd; $c = Replace-Pattern $c $oldEnd $fontEnd
    } else {
        $b = Replace-Once $b $begin ($begin+"`n"+$fontStart+"`n"+"            imgui.Text('D-pad up/down: field  |  Left/right: choose');"+"`n"+"            imgui.Text('Confirm: bind  |  Cancel: return  |  Top button: tabs');")
        $start = $b.IndexOf('function exposed:Render()'); $stop = $b.IndexOf('function exposed:Show(', $start)
        if ($start -lt 0 -or $stop -le $start) { throw 'Cannot locate binding render function.' }
        $render = $b.Substring($start,$stop-$start)
        $end = '        end'+"`n"+'        imgui.End();'
        $render = Replace-Once $render $end ($fontEnd+"`n"+$end)
        $b = $b.Substring(0,$start)+$render+$b.Substring($stop)
        $first = "            imgui.Text('Press any macro combination to bind to it.');"
        $c = Replace-Once $c $first ($fontStart+"`n"+"            imgui.Text('Choose a hotbar slot with its normal trigger + button.');")
        $last = "            imgui.Text('Hold binding menu key combination to close this menu.');"
        $c = Replace-Once $c $last ("            imgui.Text('Hold the binding key combination again to exit.');"+"`n"+$fontEnd)
    }
    # Match either stock dimensions or v1 dimensions; use resolution-scaled dimensions in v2.
    $b = Replace-Pattern $b "imgui\.BeginChild\('BindingChild', \{ (?:253, 390|455, 490) \}" "imgui.BeginChild('BindingChild', { xiW, xiH }"
    $b = Replace-Pattern $b "imgui\.BeginChild\('AppearanceChild', \{ (?:253, 235|455, 430) \+ height \}" "imgui.BeginChild('AppearanceChild', { xiW, xiH }"
    $b = Replace-Pattern $b '(?m)^([ \t]*imgui\.BeginChild\(''(?:BindingChild|AppearanceChild)''[^\n]*;?[ \t]*)$' ('$1'+"`n"+'                    xiScaleWindow();') 2
    $b = Replace-Pattern $b '\{ (?:237, 116  |420, 125 )\}' '{ xiW - 28, math.floor(xiH * .26) }'
    $b = Replace-Pattern $b "imgui\.Button\('Cancel', \{ (?:60|110), 0 \}\)" "imgui.Button('Cancel', { math.floor(xiW*.30), 0 })"
    $b = Replace-Pattern $b "imgui\.Button\('Bind', \{ (?:60|110), 0 \}\)" "imgui.Button('Bind', { math.floor(xiW*.30), 0 })"
    $b = Replace-Pattern $b '\{ (?:202|340), imgui\.GetCursorPosY\(\) \}' '{ math.floor(xiW*.70), imgui.GetCursorPosY() }'
    # Keep the initial backup, and take a new timestamped snapshot of the current files.
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'; $backupB = "$bp.xi-tv2-$stamp.bak"; $backupC = "$cp.xi-tv2-$stamp.bak"
    Copy-Item -LiteralPath $bp -Destination $backupB; Copy-Item -LiteralPath $cp -Destination $backupC
    try {
        if ($origB.Contains("`r`n")) { $b = $b -replace '\n',"`r`n" }; if ($origC.Contains("`r`n")) { $c = $c -replace '\n',"`r`n" }
        [IO.File]::WriteAllText($bp,$b,$encoding); [IO.File]::WriteAllText($cp,$c,$encoding)
    } catch { Copy-Item -LiteralPath $backupB -Destination $bp -Force; Copy-Item -LiteralPath $backupC -Destination $cp -Force; throw }
    Write-Host 'TV v2 installed. Macro bindings unchanged. For hotbar icon size use /tc > Scale > Apply.' -ForegroundColor Green
    Write-Host "Rollback backups: $backupB and $backupC"
} catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }
