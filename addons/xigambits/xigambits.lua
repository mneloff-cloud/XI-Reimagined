-- XI: Reimagined | Gambit Library 1.1.1 (standalone, controller-first)
addon.name='xigambits'
addon.author='Minzara and Asher'
addon.version='1.1.1'
addon.desc='Controller-only squad gambit file library for Forever Offline.'
require('common')
local imgui=require('imgui')
local bit=require('bit')
local ffi=require('ffi')
local root=AshitaCore:GetInstallPath()
if not root:match('[/\\]$') then root=root..'/' end
local dir=root..'addons/xigambits/'
local lib=assert(loadfile(dir..'library.lua'))()
local core=assert(loadfile(dir..'core.lua'))()
local ui=assert(loadfile(dir..'screen.lua'))()
local owner='xigambits'
local focus,witness,pid
local now=os.time
pcall(function()
    ffi.cdef[[uint32_t __stdcall GetCurrentProcessId(void); unsigned long long __stdcall GetTickCount64(void);]]
    local k=ffi.load('kernel32'); pid=tonumber(k.GetCurrentProcessId())
    now=function() return tonumber(k.GetTickCount64())/1000 end
end)
local function report(s) print('[XI Gambits] '..tostring(s)) end
local function release()
    if focus then pcall(focus.release,owner) end
end
local function owns()
    return focus and witness and not witness.other(owner) and witness.other('__xigambits_probe__')
end
local function hold()
    if not focus then
        focus=assert(loadfile(root..'addons/aether/xi_focus.lua'))()
        witness=assert(loadfile(root..'addons/aether/xi_focus.lua'))()
    end
    return focus.hold(owner) and owns()
end
local function typing()
    local v=AshitaCore:GetChatManager():IsInputOpen()
    return v==nil or v==true or (tonumber(v) or 0)~=0
end
local sig=0
local fromMainMenu=false
local function nativeClear()
    if sig<0x10000 then sig=tonumber(ashita.memory.find('FFXiMain.dll',0,'8B480C85C974??8B510885D274??3B05',16,0)) or 0 end
    if sig<0x10000 then return false end
    local pp=ashita.memory.read_uint32(sig)
    if not pp or pp<0x10000 then return false end
    local obj=ashita.memory.read_uint32(pp)
    if obj==0 then return true end
    -- Only an explicit Aether launch may sit over the two verified main-menu
    -- roots. Do not permit inventory, action lists, unknown windows or combat.
    if not fromMainMenu or not obj or obj<0x10000 then return false end
    local h=ashita.memory.read_uint32(obj+4)
    if not h or h<0x10000 then return false end
    local raw=ashita.memory.read_string(h+0x46,16)
    local id=type(raw)=='string' and raw:gsub('%z',''):lower():match('(%S+)%s*$')
    return id=='menuwind' or id=='socialme'
end
local function context()
    local mm=AshitaCore:GetMemoryManager()
    local me=GetPlayerEntity()
    if not me or tonumber(me.Status)~=0 or tonumber(mm:GetPlayer():GetLoginStatus())~=2 then return nil,'Stand out of combat to manage gambits.' end
    if not nativeClear() then return nil,'Close the native menu first.' end
    local sub=mm:GetTarget():GetIsSubTargetActive()
    if sub==nil or sub==true or (tonumber(sub) or 0)~=0 then return nil,'Finish target selection first.' end
    if typing() then return nil,'Close chat input first.' end
    local party=mm:GetParty()
    local id,zone=tonumber(party:GetMemberServerId(0)),tonumber(party:GetMemberZone(0))
    local name=party:GetMemberName(0)
    if not id or id<=0 or not zone or zone<=0 or type(name)~='string' or name=='' then return nil,'Character unavailable.' end
    local identity=(name:gsub('%z',''):match('^%s*(.-)%s*$'):gsub('[^%w_]','_'))..'_'..string.format('%d',id)
    local mark=io.open(root..'config/addons/xiforever/'..identity..'/gambits.open','r')
    if mark then
        local data=mark:read(200) or ''; mark:close()
        local mpid=tonumber(data:match('pid=(%d+)'))
        if not pid or not mpid or pid==mpid then return nil,'Close the original Gambits window first.' end
    end
    return id,zone
end
local api
local function canonical(ruleText)
    if not api or type(ruleText)~='string' or ruleText=='?' then return nil end
    local r=api.ed.decode_rule(ruleText)
    if not r or not r.target or not r.cond then return nil end
    -- Server assigns row IDs during saving; those are not gambit behavior.
    r.id=nil
    for _,key in ipairs({'rolesIn','rolesOut'}) do
        if r[key] then
            local a={}; for x in r[key]:gmatch('[^%.]+') do a[#a+1]=x end
            table.sort(a); r[key]=table.concat(a,'.')
        end
    end
    return api.ed.encode_rule(r)
end
local function sameRules(a,b)
    if #a~=#b then return false end
    for i=1,#a do
        local x,y=canonical(a[i]),canonical(b[i])
        if not x or not y or x~=y then return false end
    end
    return true
end
local S=core.new({now=now,epoch=os.time,report=report,typing=typing,sameRules=sameRules,
    send=function(cmd)
        assert(#cmd<=120 and cmd:match('^/say !'), 'Invalid command')
        AshitaCore:GetChatManager():QueueCommand(1,cmd)
    end},lib.jobs)
local pendingAt,armedAt,nextContext,nextFocus=0,0,0,0
local captured,down={},{}
local loadQueue,loadNotes,loadIndex
local decodeCache,cacheCount={},0
local nextDecode=0
local swap=false
local function readSwap()
    local f=io.open(root..'config/addons/xi-gambits-pad.txt','r')
    if f then swap=f:read('*l')=='swap'; f:close() end
end
local function saveSwap()
    local f=io.open(root..'config/addons/xi-gambits-pad.txt','w')
    if f then f:write(swap and 'swap' or 'normal'); f:close() end
end
local function reload()
    S.builds={}
    local paths={
        {path=root..'config/addons/xi-gambit-library.txt',label='My library'},
        {path=root..'config/addons/xi-gambit-import.txt',label='Single import'},
        {path=dir..'builds.txt',label='My downloads'},
    }
    if ashita.fs and type(ashita.fs.get_directory)=='function' then
        local ok,files=pcall(ashita.fs.get_directory,dir..'imports/','.*\\.[tT][xX][tT]$',false)
        if ok and type(files)=='table' then
            local names={}
            for _,v in pairs(files) do
                if type(v)=='string' and v:lower():match('%.txt$') and v:match('^[%w _%.%-]+$') and not v:find('..',1,true) then names[#names+1]=v end
            end
            table.sort(names)
            for i=1,math.min(#names,40) do paths[#paths+1]={path=dir..'imports/'..names[i],label=names[i]} end
        end
    end
    paths[#paths+1]={path=dir..'starter-builds.txt',label='Starter builds'}
    loadQueue,loadNotes=lib.collect(paths)
    loadIndex=1; nextDecode=0
    S.loading=#loadQueue>0
    S.libraryNotice=#loadNotes>0 and table.concat(loadNotes,' ') or nil
end
local function loadStep()
    if not S.loading or S:busy() or now()<nextDecode then return end
    nextDecode=now()+.12
    local item=loadQueue[loadIndex]
    if not item then S.loading=false; return end
    local entry=decodeCache[item.code]
    if not entry then
        local ok,value=pcall(lib.decode,api,item)
        entry=ok and value or {name='Invalid build',source=item.source,error='Codec rejected build.',rules={},preview={}}
        if cacheCount>=100 then decodeCache={}; cacheCount=0 end
        decodeCache[item.code]=entry; cacheCount=cacheCount+1
    end
    -- The decoded rule data is immutable; the source label belongs to this file.
    local visible={}; for k,v in pairs(entry) do visible[k]=v end; visible.source=item.source
    S.builds[#S.builds+1]=visible; loadIndex=loadIndex+1
    S.loading=loadIndex<=#loadQueue
end
local function close(reason)
    pendingAt=0; fromMainMenu=false
    if S.active then pcall(S.close,S) end
    S.active=false; S.q=nil; S.wait=nil; S.writeInFlight=false
    release(); loadQueue=nil; S.loading=false
    local t=now()
    for k in pairs(captured) do captured[k]=t+1.5 end
    down={}
    if reason then report(reason) end
end
local function guarded(fn)
    return function(...)
        local ok,err=pcall(fn,...)
        if not ok then
            -- Failsafe: no stuck input ownership even if the UI, codec, or protocol fails.
            pcall(close,'Closed safely: '..tostring(err))
            release()
        end
    end
end
local function open()
    local id,zone=context()
    if not id then report(zone); return end
    if not hold() then release(); report('Another XI menu is open. Close it first.'); return end
    if not api then
        local ok,value=pcall(lib.open,root)
        if not ok then release(); report('Installed Gambits codec unavailable: '..tostring(value)); return end
        api=value
    end
    S:open(id,zone); reload(); armedAt=now()+.45; nextContext=0; nextFocus=0
end
local function row(title,sub,fn,disabled,preview)
    return {title=title,sub=sub,go=fn,disabled=disabled,preview=preview}
end
local function rows()
    local a={}
    if S.closeAsk then
        return {row('Keep waiting','Continue setup automatically.',function() S.closeAsk=false; S.index=S.oldIndex or 1 end),row('Stop and close','Check the ally before trying again.',function() close() end)}
    end
    if S.page=='members' then
        for _,m in ipairs(S.mates) do
            local b=m; a[#a+1]=row(b.name,b.job..'  Lv. '..b.level..(b.sub and b.sub~='-' and ' / '..b.sub or '')..'  |  '..(b.out and 'Called' or 'Not called'),function() S:selectMate(b); S.notice='Choose a build for '..b.name..'.' end,S:busy())
        end
        a[#a+1]=row('Refresh squad','Read current members from Forever',function() S.mates={}; S:readMates('initial') end,S:busy())
        a[#a+1]=row('Controller setup',swap and 'Confirm / Back swapped' or 'Default Confirm / Back',function() S:screen('controls') end,S:busy())
    elseif S.page=='controls' then
        a={row('Default buttons','A / Cross confirms, B / Circle returns',function() swap=false; saveSwap(); S:screen('members') end),
           row('Swap confirm and back','Use if your controller has the opposite mapping',function() swap=true; saveSwap(); S:screen('members') end)}
    elseif S.page=='builds' then
        if S.mate.chosen and S.mate.chosen>0 then
            a[#a+1]=row('Check current gambits','See if the assigned build is active; no new copy',function() S:checkCurrent() end)
        end
        for _,b in ipairs(S.builds) do
            if b.job==S.mate.job then
                local e=b; a[#a+1]=row(e.name,(e.source=='Starter builds' and 'Example build' or 'Your library')..'  |  '..#e.preview..' rules'..(e.error and '  |  Not importable' or ''),function() S:selectBuild(e); S.notice=e.error or 'Choose Use This Build to set up this ally.' end,false,e)
            end
        end
        a[#a+1]=row('Refresh builds',S.loading and 'Reading builds...' or 'Find new downloaded builds',function() reload(); S.index=1 end,S.loading)
        local bad=0; for _,e in ipairs(S.builds) do if not e.job then bad=bad+1 end end
        if bad>0 then a[#a+1]=row('Import issues',bad..' invalid or unsupported code(s)',function() S:screen('issues') end) end
    elseif S.page=='issues' then
        for _,e in ipairs(S.builds) do if not e.job then a[#a+1]=row(e.source,e.error,nil,true,e) end end
    elseif S.page=='preview' then
        local b=S.build
        a={row('Use this build',b.error or ('Set up '..S.mate.name..' automatically'),function() S:startUse() end,b.error~=nil or #b.preview==0 or S.saved~=nil),
           row('View rules','Optional: see what the ally will do',function() S:screen('rules') end,#b.preview==0),
           row('Save copy only','Advanced: save without changing this ally',function() S:screen('confirmSave') end,b.error~=nil or #b.preview==0 or S.saved~=nil)}
    elseif S.page=='rules' then
        local b=S.build
        for i,r in ipairs(b.preview) do
            local idx=i; a[#a+1]=row(string.format('%02d  %s',i,r.title),r.on and r.target or 'Disabled rule',function() S.rule=idx; S:screen('rule') end,false,r)
        end
        a[#a+1]=row('Back to build','Return to setup',function() S:screen('preview') end)
    elseif S.page=='rule' then
        a={row('Previous rule','View earlier priority',function() S.rule=math.max(1,S.rule-1) end,S.rule<=1),
           row('Next rule','View later priority',function() S.rule=math.min(#S.build.preview,S.rule+1) end,S.rule>=#S.build.preview),
           row('Return to build','Keep reviewing this build',function() S:screen('rules'); S.index=S.rule end)}
    elseif S.page=='confirmSave' then
        a={row('Cancel','Go back without saving',function() S:screen('preview'); S.index=3 end),
           row('Create new copy','No existing ruleset will be overwritten.',function() S:startSave() end)}
    elseif S.page=='differentCopy' then
        a={row('Back without saving','Keep the existing saved build',function() S:screen('preview'); S.notice='Choose a different build or check current gambits.' end),
           row('Create separate copy','Only if you want another version of this build',function() S:createDifferent() end)}
    elseif S.page=='working' then
        -- All commands advance automatically after verified replies.
    elseif S.page=='done' then
        a={row('Set up another ally','Return to your squad list',function()
            S.mate=nil; S.build=nil; S.saved=nil; S.assigned=false; S.applied=false; S.stage=nil; S.mates={}; S:screen('members'); S:readMates('initial')
        end),row('Close library','Return to the game / main menu',function() close() end)}
        if S:canActivate() then a[#a+1]=row('Activate now','Optional: briefly recall this ally',function() S:screen('recallConfirm') end) end
    elseif S.page=='recallConfirm' then
        a={row('Wait until next call','Recommended: no extra recall',function() S:screen('done') end),
           row('Activate now','Reapply once, then check the result',function() S:activateNow() end)}
    elseif S.page=='useFailed' then
        a={row('Close and check squad','Do not repeat until you check the result.',function() close() end)}
    elseif S.page=='result' then
        if S.saved then
            a[#a+1]=row(S.assigned and 'Assigned to '..S.mate.name or 'Assign to '..S.mate.name,S.assigned and 'Server confirmed assignment' or 'Select this saved copy for this member',function() S:screen('confirmAssign') end,S:busy() or S.assigned)
            a[#a+1]=row(S.applied and 'Active rules confirmed' or 'Apply now',S.applied and 'Server reports this ruleset running' or (S.mate.out and 'May briefly recall the member' or 'Not called; applies on next call'),function() S:screen('confirmApply') end,S:busy() or not S.assigned or S.applied or not S.mate.out)
            a[#a+1]=row('Done / squad list','Keep saved copy and any confirmed assignment',function() S:screen('members'); S.mate=nil; S.build=nil; S.saved=nil; S.mates={}; S:readMates('initial') end,S:busy())
        elseif not S:busy() then
            a[#a+1]=row('Return to preview','Save was not confirmed; review the status first',function() S:screen('preview') end,S.unknown)
        end
    elseif S.page=='confirmAssign' or S.page=='confirmApply' then
        local assign=S.page=='confirmAssign'
        a={row('Cancel','Leave saved ruleset unchanged',function() S:screen('result') end),
           row(assign and 'Confirm assignment' or 'Confirm apply',assign and 'Changes the chosen set for '..S.mate.name or 'Activate the assigned ruleset',function()
               S:screen('result'); if assign then S:requestAssign() else S:requestApply() end
           end)}
    elseif S.page=='uncertain' then
        a={row('Close and verify in Forever','No retry is sent automatically.',function() close() end)}
    end
    return a
end
local function back()
    if S.closeAsk then S.closeAsk=false; S.index=S.oldIndex or 1; return end
    if S:busy() then S.closeAsk=true; S.oldIndex=S.index; S.index=1; return end
    local from={controls='members',builds='members',issues='builds',preview='builds',rules='preview',rule='rules',confirmSave='preview',confirmAssign='result',confirmApply='result',differentCopy='preview',recallConfirm='done'}
    if from[S.page] then
        local old=S.page; S:screen(from[old])
        if old=='rule' then S.index=S.rule end
        if S.page=='members' then S.mate=nil; S.build=nil; S.notice='Choose an ally to set up.' elseif S.page=='builds' then S.notice='Choose a build for '..S.mate.name..'.' elseif S.page=='preview' then S.notice='Choose Use This Build to set up this ally.' end
    elseif S.page=='result' then S:screen('members'); S.mate=nil; S.build=nil; S.saved=nil; S.mates={}; S:readMates('initial')
    else close() end
end
local function navigate(action)
    if action=='back' then back(); return end
    if action=='save' then
        -- Ignore legacy shortcut; prevent accidentally starting a write.
        return
    end
    local rs=rows(); local n=#rs
    if n==0 then return end
    S.index=math.max(1,math.min(n,S.index))
    if action=='down' then S.index=S.index%n+1
    elseif action=='up' then S.index=(S.index-2)%n+1
    elseif action=='left' then S.index=math.max(1,S.index-5)
    elseif action=='right' then S.index=math.min(n,S.index+5)
    elseif action=='ok' then
        local r=rs[S.index]; if r and r.go and not r.disabled then r.go() end
    end
end
local X={[0]='up',[1]='down',[2]='left',[3]='right',[12]='ok',[13]='back',[15]='save'}
local D={[0]='up',[9000]='right',[18000]='down',[27000]='left'}
local function button(kind,e)
    if e.injected then return end
    local id,st=tonumber(e.button),tonumber(e.state)
    if not id or st==nil then return end
    local key=kind..':'..id
    local action,pressed
    if kind=='x' then action=X[id]; pressed=st==1
    elseif id==32 then action=D[st]; pressed=action~=nil
    else action=({[49]='ok',[50]='back',[51]='save'})[id]; pressed=st==128 end
    if not S.active then
        if not captured[key] then return end
        -- Only release of a previously intercepted press, for at most 1.5 seconds.
        if captured[key] and now()>captured[key] then captured[key]=nil end
        if captured[key] and not pressed then e.blocked=true; captured[key]=nil end
        return
    end
    if (kind=='x' and id>=16) or (kind=='d' and (id<32 or id==54 or id==55)) then return end -- analog states bypass file IO too
    if pressed and action and down[key]~=action and not owns() then close('Controller focus lost.'); return end
    if kind=='d' and id==32 and not pressed and st~=65535 and st~=-1 and st~=4294967295 then e.blocked=true; down[key]=nil; return end
    if not pressed then
        if captured[key] then e.blocked=true; captured[key]=nil end
        down[key]=nil; return
    end
    -- All fresh digital presses owned by this explicit overlay only. No field shortcut is registered.
    e.blocked=true; captured[key]=math.huge
    if not action then return end
    if swap then if action=='ok' then action='back' elseif action=='back' then action='ok' end end
    if down[key]==action then return end; down[key]=action
    if now()<armedAt then return end
    navigate(action)
end
ashita.events.register('command','xigambits_command',guarded(function(e)
    local cmd=tostring(e.command or '')
    if S.active then S:chat(cmd) end
    local head,tail=cmd:lower():match('^%s*(/%S+)%s*(.-)%s*$')
    if head~='/xigambits' then
        if S.active and (head=='/gambits' or head=='/aether' or head=='/menu' or head=='/atlas' or head=='/map' or head=='/journal' or head=='/chronicle') then close('Returning controller to other menu.') end
        return
    end
    e.blocked=true
    if tail=='close' then close()
    elseif tail=='swap' then swap=not swap; saveSwap(); report('Confirm / Back: '..(swap and 'swapped' or 'normal'))
    elseif tail=='' or tail=='open' or tail=='frommenu' then
        if S.active or pendingAt>0 then close()
        else fromMainMenu=tail=='frommenu'; pendingAt=now()+.55 end
    else report('/xigambits opens the library; /xigambits close closes; /xigambits swap reverses confirm/back.') end
end))
local renderRows,renderKey,renderUntil
ashita.events.register('d3d_present','xigambits_render',guarded(function()
    local t=now()
    if not S.active then
        if pendingAt>0 and t>=pendingAt then pendingAt=0; open() end
        if not S.active then return end
    end
    if t>=nextFocus then
        nextFocus=t+.75
        if not hold() then close('Another menu acquired controller focus.'); return end
    end
    if t>=nextContext then
        nextContext=t+.5
        local id,z=context(); if id~=S.owner or z~=S.zone then close('Returned to gameplay; character or field state changed.'); return end
    end
    S:tick(); loadStep()
    local key=table.concat({S.page,tostring(S.closeAsk),S.notice,#S.mates,#S.builds,tostring(S.loading),S.index,S.rule or 0,tostring(swap),armedAt},'|')
    if not renderRows or renderKey~=key or t>=(renderUntil or 0) then
        renderRows=rows(); renderKey=key; renderUntil=t+.25
    end
    ui.draw(imgui,bit,S,renderRows,swap)
end))
ashita.events.register('xinput_button','xigambits_xinput',guarded(function(e) button('x',e) end))
ashita.events.register('dinput_button','xigambits_dinput',guarded(function(e) button('d',e) end))
ashita.events.register('text_in','xigambits_reply',guarded(function(e)
    if not S.active then return end
    local raw=e.message
    if type(raw)~='string' or raw=='' then raw=e.message_modified end
    if S:text(raw) or (e.message_modified~=raw and S:text(e.message_modified)) then e.blocked=true end
end))
ashita.events.register('unload','xigambits_unload',function() pcall(close); release(); captured={} end)
readSwap()
report('Ready. Open Gambit Library from Aether or your existing T-Hotbar shortcut.')
