"""Optional, source-checked controller navigation patch for Kxteel's Journal.
Does not replace Journal, its data, settings, or Forever's era changes.
Upstream: https://github.com/Kxteel/ffxi-journal, V0.4.7 source layout.
"""
import argparse, pathlib, re, shutil, sys, time, tempfile
MARK='-- XI REIMAGINED JOURNAL CONTROLLER V1'

def patch(src):
    if MARK in src: return src
    def once(old,new):
        nonlocal src
        if src.count(old)!=1: raise ValueError('Unrecognized Journal ui.lua: '+old[:90].replace('\n',' '))
        src=src.replace(old,new,1)
    def at_function(name,body):
        nonlocal src
        pattern=r'(local function '+re.escape(name)+r'\s*\([^)]*\)\s*\n)'
        src,n=re.subn(pattern,lambda m:m.group(1)+body,src,count=1)
        if n!=1: raise ValueError('Missing function '+name)
    once('local sheetx = { standalone = false, w = nil, h = nil }', '''local sheetx = { standalone = false, w = nil, h = nil }
-- XI REIMAGINED JOURNAL CONTROLLER V1
-- Keep controller state on the module to avoid Lua's 200-local limit.
M.tvnav = { index = 1, scroll = false, page = 0, pad = {}, lastX = -100 }
function M.tvnav.selected()
    if not controller then return nil end
    if sheet_kind == 'Mission' then return controller.GetSelectedMission() end
    return controller.GetSelectedQuest()
end
function M.tvnav.reset()
    M.tvnav.index = 1; M.tvnav.scroll = true; M.tvnav.page = 0; M.tvnav.renderedId = nil
end
function M.tvnav.move(direction)
    local item = M.tvnav.selected()
    local n = item and #(item.steps or {}) or 0
    if n > 0 then
        M.tvnav.index = math.max(1, math.min(n, M.tvnav.index + direction))
        M.tvnav.scroll = true
    end
end
function M.tvnav.toggle()
    local item = M.tvnav.selected()
    if not item or not item.id or not controller.ToggleStepMark or not item.steps
        or not item.steps[M.tvnav.index] then return end
    if tostring(item.status or ''):lower() == 'completed' then return end
    if M.tvnav.completed or M.tvnav.renderedId ~= item.id then return end
    controller.ToggleStepMark(sheet_kind, item.id, item.name, item.steps, M.tvnav.index)
end
function M.tvnav.auxiliary()
    return progress_open or (controller.GetActiveOpen and controller.GetActiveOpen())
        or (controller.GetSettingsOpen and controller.GetSettingsOpen())
        or (controller.GetGuideOpen and controller.GetGuideOpen())
        or (controller.GetCampsOpen and controller.GetCampsOpen())
        or (controller.GetFameOpen and controller.GetFameOpen())
end
''')
    at_function('controller_vertical', '''    if sheet_open then M.tvnav.move(direction); return end
    if controller and M.tvnav.auxiliary() then return end
''')
    at_function('controller_horizontal', '''    if sheet_open then M.tvnav.page = M.tvnav.page + direction; return end
    if controller and M.tvnav.auxiliary() then return end
''')
    at_function('controller_confirm', '''    if sheet_open then M.tvnav.toggle(); return end
    if controller and M.tvnav.auxiliary() then return end
''')
    once('    -- Same as double-clicking the row with the mouse: open the sheet.\n    open_sheet(', '''    -- Same as double-clicking the row with the mouse: open the sheet.
    M.tvnav.reset()
    open_sheet(''')
    # Handle X in a standalone sheet as well as the normal list.
    at_function('controller_toggle_pin', '''    if sheet_open and controller and controller.ToggleItemPin then
        local item = M.tvnav.selected()
        if item then controller.ToggleItemPin(sheet_kind, item) end
        return
    end
''')
    at_function('controller_cancel', '''    if sheet_open then
        sheet_open = false; M.tvnav.reset(); reset_repeat(); return
    end
    if progress_open then progress_open = false; reset_repeat(); return end
''')
    # Standalone sheet needs controller ownership and hold-to-repeat, too.
    at_function('controller_enabled', '    if sheet_open and controller then return true end\n')
    # The upstream xinput event has an exclusive A/B/X block. Add Y without changing bindings.
    once('        if e.button == BUTTON_A then\n            controller_confirm()', '''        if e.button == 8 or e.button == 9 then -- LB / RB: page jump
            local direction = e.button == 8 and -1 or 1
            if sheet_open then M.tvnav.page = M.tvnav.page + direction
            else for i = 1, 5 do controller_vertical(direction) end end
            e.blocked = true; return
        end
        if e.button == 15 then -- Y / Triangle
            if sheet_open then
                local item = M.tvnav.selected()
                if item and controller.ToggleCompassTarget then controller.ToggleCompassTarget(sheet_kind, item) end
            elseif controller and not M.tvnav.auxiliary() then
                close_popups(); controller.SetJournalMode(controller.GetJournalMode() == 1 and 2 or 1)
            end
            e.blocked = true; return
        end
        if e.button == BUTTON_A then
            controller_confirm()''')
    once("""    'journal_ui_xinput_button',
    function(e)
        if not controller_enabled() then""", """    'journal_ui_xinput_button',
    function(e)
        M.tvnav.lastX = os.clock()
        if not controller_enabled() then""")
    once("""ashita.events.register(
    'key_data',
    'journal_ui_key_data',""", """-- DirectInput mapping matching the Aether controller bridge. XInput takes priority.
ashita.events.register('dinput_button', 'xi_journal_tv_dinput', function(e)
    local id, value = tonumber(e.button), tonumber(e.state)
    if not id or value == nil or os.clock() - M.tvnav.lastX < 0.30 then return end
    local active = controller_enabled()
    if id == 32 then
        local direction = ({[0]=DPAD.UP,[9000]=DPAD.RIGHT,[18000]=DPAD.DOWN,[27000]=DPAD.LEFT})[value]
        if active or M.tvnav.pad[32] ~= nil then e.blocked = true end
        if active and direction ~= nil and M.tvnav.pad[32] ~= direction then
            controller_move(direction); controller_repeat_button=direction; controller_repeat_time=os.clock()+controller_repeat_delay
        elseif direction == nil and M.tvnav.pad[32] ~= nil then
            controller_repeat_button=nil; controller_repeat_time=0
        end
        M.tvnav.pad[32]=active and direction or nil; return
    end
    if id ~= 48 and id ~= 49 and id ~= 50 and id ~= 51 then return end
    if value ~= 128 then
        if M.tvnav.pad[id] then e.blocked=true; M.tvnav.pad[id]=nil end
        return
    end
    if not active then return end
    e.blocked=true; if M.tvnav.pad[id] then return end; M.tvnav.pad[id]=true
    if id==49 then controller_confirm()
    elseif id==50 then controller_cancel()
    elseif id==48 then controller_toggle_pin()
    elseif sheet_open then
        local item=M.tvnav.selected(); if item and controller.ToggleCompassTarget then controller.ToggleCompassTarget(sheet_kind,item) end
    elseif controller and not M.tvnav.auxiliary() then
        close_popups(); controller.SetJournalMode(controller.GetJournalMode()==1 and 2 or 1)
    end
end)

ashita.events.register(
    'key_data',
    'journal_ui_key_data',""")
    # Record selected objective and draw a focus indicator in the original sheet, not a second overlay.
    once("            for i, text in ipairs(steps) do\n                local state = 'pending'", '''            M.tvnav.completed = status == 'completed'; M.tvnav.renderedId = selected.id
            M.tvnav.index = math.max(1, math.min(math.max(1, #steps), M.tvnav.index))
            local marks = {}
            if controller.GetStepMarks and selected.id then
                marks = controller.GetStepMarks(kind, selected.id, selected.name, steps) or {}
            end
            imgui.TextColored(colors.gold, 'D-pad: objective / page   A: mark   X: pin   Y: compass   B: back')
            if M.tvnav.page ~= 0 and imgui.SetScrollY and imgui.GetScrollY then
                imgui.SetScrollY(math.max(0, imgui.GetScrollY() + M.tvnav.page * math.max(100, height * 0.65)))
                M.tvnav.page = 0
            end
            for i, text in ipairs(steps) do
                local state = 'pending' ''')
    once("                if status == 'completed'\n                    or (step and i < step) then", "                if status == 'completed'\n                    or marks[i] == true or (step and i < step) then")
    once('''                draw_sheet_step(
                    i,
                    text,
                    state
                )''','''                if i == M.tvnav.index then
                    imgui.TextColored(colors.gold, '> SELECTED OBJECTIVE  ' .. tostring(i))
                end
                draw_sheet_step(i, text, state)
                if i == M.tvnav.index and M.tvnav.scroll then
                    if imgui.SetScrollHereY then imgui.SetScrollHereY(0.35) end
                    M.tvnav.scroll = false
                end''')
    # The toolbar legend is cosmetic. Forever builds can format or call
    # this function differently; never refuse an otherwise compatible patch
    # because of the legend. Keep every functional input/source check above.
    pattern = r'(?m)^([ \t]*)draw_journal_toolbar\s*\(\s*is_mission_mode\s*\)[ \t]*;?[ \t]*$'
    i = src.find('local function draw_journal()')
    j = src.find('local function controller_vertical(', i) if i >= 0 else -1
    if i >= 0 and j > i:
        block = src[i:j]
        hits = list(re.finditer(pattern, block))
        if len(hits) == 1:
            m = hits[0]
            legend = "imgui.TextColored(colors.gold, 'D-pad: Browse | A: Open | B: Back | X: Pin | Y: Tab')"
            block = block[:m.end()] + "\n" + m.group(1) + legend + block[m.end():]
            src = src[:i] + block + src[j:]
    # Ensure the exact expected original input hook remains present.
    if "'journal_ui_xinput_button'" not in src: raise ValueError('Missing expected XInput hook')
    return src

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--ashita',required=True);ap.add_argument('--check',action='store_true');a=ap.parse_args()
    root=pathlib.Path(a.ashita)/'addons'/'journal'; path=root/'ui.lua'
    if not (root/'journal.lua').is_file() or not path.is_file(): raise ValueError('Journal not found: '+str(root))
    if not __import__('re').search(r"""(?m)^addon[.]version\s*=\s*['"]0[.]3[.]7['"]""",(path.parent/'journal.lua').read_text(encoding='utf-8-sig')):
        raise ValueError('Legacy Controller V2 requires legacy source reporting 0.3.7. For 0.4.5 use the new integration.')
    original=path.read_bytes();src=original.decode('utf-8-sig').replace('\r\n','\n'); new=patch(src)
    if new==src: print('Journal controller patch already installed. No changes.'); return
    if a.check: print('Source layout recognized; no files changed.'); return
    backup=path.with_name('ui.lua.pre-xi-controller-'+time.strftime('%Y%m%d-%H%M%S')+'-'+str(time.time_ns())+'.bak');shutil.copy2(path,backup)
    data=new.replace('\n','\r\n' if b'\r\n' in original else '\n').encode('utf-8-sig' if original.startswith(b'\xef\xbb\xbf') else 'utf-8')
    with tempfile.NamedTemporaryFile(dir=root,delete=False) as stage:
        temp=pathlib.Path(stage.name)
        stage.write(data)
    try:
        if path.read_bytes()!=original or backup.read_bytes()!=original:
            raise ValueError('Journal changed during backup. Close Ashita and try again.')
        temp.replace(path)
    finally:
        if temp.exists(): temp.unlink()
    print('Installed Journal controller navigation (V2 installer). Backup: '+str(backup))
if __name__=='__main__':
    try: main()
    except Exception as e: print('NOT INSTALLED: '+str(e));sys.exit(1)
