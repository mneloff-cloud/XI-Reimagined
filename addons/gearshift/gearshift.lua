addon.name='gearshift'; addon.author='Matt and Asher'; addon.version='0.2.3';
addon.desc='Controller-first action-bound equipment and automatic restoration (experimental)';
require('common')
local imgui=require('imgui'); local bit=require('bit'); local settings=require('settings')
local cfg=T{rules=T{},loadouts=T{},enabled=false}
ashita.events.register('load','gearshift_settings_load',function()
    cfg=settings.load(cfg); cfg.rules=cfg.rules or T{}; cfg.loadouts=cfg.loadouts or T{}
end)
local focus={hold=function()return true end,release=function()end}
pcall(function()
 local api=assert(loadfile(AshitaCore:GetInstallPath()..'addons/aether/xi_focus.lua'))()
 if api and api.hold and api.release then focus=api end
end)
local Engine=assert(loadfile(AshitaCore:GetInstallPath()..'addons/gearshift/engine.lua'))()
local gate={};pcall(function() gate=assert(loadfile(AshitaCore:GetInstallPath()..'addons/engage/precision_gate.lua'))() end)
local now=os.time
pcall(function() local f=require('ffi'); f.cdef[[unsigned long long __stdcall GetTickCount64(void);]]; local k=f.load('kernel32'); now=function() return tonumber(k.GetTickCount64())/1000 end end)
local slots={'main','sub','range','ammo','head','body','hands','legs','feet','neck','waist','ear1','ear2','ring1','ring2','back'}
local labels={'Main weapon','Sub weapon','Ranged weapon','Ammo','Head','Body','Hands','Legs','Feet','Neck','Waist','Left ear','Right ear','Left ring','Right ring','Back'}
local bags={0,8,10,11,12,13,14,15,16}
local bagName={[0]='Inventory',[8]='Wardrobe 1',[10]='Wardrobe 2',[11]='Wardrobe 3',[12]='Wardrobe 4',[13]='Wardrobe 5',[14]='Wardrobe 6',[15]='Wardrobe 7',[16]='Wardrobe 8'}
local open,page,cursor,kind,action,actionId,slot=false,'home',1,'ws','',0,5
local rows,held,captured={}, {}, {}
local loadoutIndex=1
local actionCatalog={};local letter=''
local dirty=true; local notice='Configure an action profile.'; local noticeUntil=0; local armedAt=0
local function notify(s) notice=s; noticeUntil=now()+6 end
local function inv() return AshitaCore:GetMemoryManager():GetInventory() end
local function item(b,i) local ok,v=pcall(function() return inv():GetContainerItem(b,i) end); return ok and v or nil end
local function res(id) local ok,r=pcall(function() return AshitaCore:GetResourceManager():GetItemById(id) end); return ok and r or nil end
local function itemName(id) local r=res(id); local ok,n=pcall(function() return r.Name[1] end); return ok and type(n)=='string' and n~='' and n or nil end
local function scan()
    local list={}
    for _,b in ipairs(bags) do
        local ok,n=pcall(function() return inv():GetContainerCountMax(b) end)
        if ok then
            for i=1,math.min(80,tonumber(n) or 0) do
                local v=item(b,i); local id=v and tonumber(v.Id) or 0
                if id>0 and id<65535 then
                    local r=res(id); local name=itemName(id)
                    if r and name then
                        local good,mask=pcall(function() return tonumber(r.Slots) end)
                        if good and mask and mask>0 then list[#list+1]={id=id,bag=b,index=i,name=name,mask=mask} end
                    end
                end
            end
        end
    end
    return list
end
local function usable(id)
    local r=res(id);if not r then return false end
    local ok,v=pcall(function()
        local p=AshitaCore:GetMemoryManager():GetPlayer();local job=tonumber(p:GetMainJob());local level=tonumber(p:GetMainJobLevel())
        local mask=tonumber(r.Jobs);local req=tonumber(r.Level)
        if job and job>0 and mask and mask~=0 and bit.band(mask,bit.lshift(1,job))==0 then return false end
        if level and level>0 and req and req>level then return false end
        return true
    end)
    return not ok or v
end
local function equipped(s)
    local ok,v=pcall(function() return inv():GetEquippedItem(s-1) end)
    if not ok or not v or v.Index==nil then return nil end
    local raw=tonumber(v.Index) or 0; local i=bit.band(raw,255)
    if i==0 then return 0 end
    local it=item(bit.band(bit.rshift(raw,8),255),i)
    return it and tonumber(it.Id) or nil
end
local function context()
    local ok,id,z=pcall(function() local p=AshitaCore:GetMemoryManager():GetParty(); return tonumber(p:GetMemberServerId(0)),tonumber(p:GetMemberZone(0)) end)
    if ok and id and id>0 and z and z>0 then return id..':'..z..':'..tostring(AshitaCore:GetMemoryManager():GetPlayer():GetMainJob()) end
end
local function target()
    local ok,id=pcall(function() local mm=AshitaCore:GetMemoryManager(); local idx=mm:GetTarget():GetTargetIndex(0); return mm:GetEntity():GetServerId(idx) end)
    return ok and tonumber(id) or 0
end
local function queue(cmd) AshitaCore:GetChatManager():QueueCommand(-1,cmd) end
local function equip(s,id)
    if id==0 then queue('/equip '..slots[s]); return end
    local n=itemName(id)
    if n and not n:find('["\r\n]') then queue('/equip '..slots[s]..' "'..n..'"') end
end
local inventoryCache; local function available(id)
    if id==0 then return true end
    if not inventoryCache then inventoryCache=scan() end
    local name=itemName(id); if not name or not usable(id) then return false end
    local count=0
    for _,v in ipairs(inventoryCache) do if v.name==name then count=count+1 end end
    return count==1 -- native /equip names cannot disambiguate two augmented copies
end
local bypass,bypassUntil
local E=Engine.new({now=now,context=context,target=target,equipped=equipped,available=available,equip=equip,notice=notify,
    action=function(c) bypass=c; bypassUntil=now()+2; queue(c) end})
local function key(k,a) return k..':'..a:lower() end
local function rule(create)
    local k=key(kind,action)
    if create and not cfg.rules[k] then cfg.rules[k]={kind=kind,action=action,id=actionId,gear={},enabled=true} end
    if cfg.rules[k] and actionId>0 then cfg.rules[k].id=actionId end
    return cfg.rules[k]
end
if type(settings.register)=='function' then
 settings.register('settings','gearshift_refresh',function(nextcfg)
  if nextcfg then cfg=nextcfg;cfg.rules=cfg.rules or T{};cfg.loadouts=cfg.loadouts or T{};dirty=true end
 end)
end
local function save() settings.save(); dirty=true end
local function go(p) page=p; cursor=1; dirty=true end
local function close() open=false; if gate.menuRelease then gate.menuRelease() end; focus.release('gearshift'); held={}; for k in pairs(captured) do captured[k]=now()+1.5 end end
local function add(label,desc,fn) rows[#rows+1]={label=label,desc=desc,run=fn} end
local function listGear()
    local r=rule(false)
    add('Keep current equipment','No change for this slot',function() if r then r.gear[slots[slot]]=nil; save() end; go('slots') end)
    local list=scan(); table.sort(list,function(a,b) if a.name==b.name then return a.bag<b.bag end; return a.name<b.name end)
    for _,g in ipairs(list) do
        if bit.band(g.mask,bit.lshift(1,slot-1))~=0 and usable(g.id) then
            local v=g
            add(v.name,bagName[v.bag]..' / Slot '..v.index,function()
                local rr=rule(true); rr.gear[slots[slot]]={id=v.id,name=v.name,bag=v.bag,index=v.index}; save(); go('slots')
            end)
        end
    end
end
local function resource(k,i)
    local rm=AshitaCore:GetResourceManager()
    if k=='ma' then return rm:GetSpellById(i) else return rm:GetAbilityById(i) end
end
local names={ws='Weapon skills',ma='Spells',ja='Job abilities'}
local function selectedRule(r)
    kind=r.kind;action=r.action;actionId=tonumber(r.id) or 0;go('slots')
end
local function mappings(r)
    local gear={}
    for i,s in ipairs(slots) do if i>=5 and r.gear[s] and tonumber(r.gear[s].id) then gear[i]=tonumber(r.gear[s].id) end end
    return gear
end
local function build()
    rows={}; dirty=false
    if page=='home' then
        add('Automatic action equipment',cfg.enabled and 'ON / matching commands use configured equipment' or 'OFF / editor only',function() cfg.enabled=not cfg.enabled;save() end)
        for _,k in ipairs({'ws','ma','ja'}) do local kk=k;add(names[k],'Choose an action to configure',function() kind=kk;go('letters') end) end
        add('Saved assignments','Review or edit existing action profiles',function() go('saved') end)
        add('Equipment loadouts','Capture and apply three full equipment sets',function() go('loadouts') end)
        add('Return to adventure menu','Close Gearshift',close)
    elseif page=='loadouts' then
        for i=1,3 do local j=i; local r=cfg.loadouts[tostring(i)];add('Loadout '..i,r and ('Saved '..(r.stamp or '')) or 'Empty / capture equipped gear',function() loadoutIndex=j;go('loadout') end) end
    elseif page=='loadout' then
        local r=cfg.loadouts[tostring(loadoutIndex)]
        if r then
            add('Apply loadout '..loadoutIndex,'Changes weapons too; may reset TP',function() go('loadconfirm') end)
            for i=1,16 do local v=tonumber(r.gear[tostring(i)] or r.gear[i]);add(labels[i],v and v>0 and (itemName(v) or 'Unavailable item') or 'Empty',nil) end
        end
        add(r and 'Replace with currently equipped gear' or 'Capture currently equipped gear','Save all sixteen slots',function()
            if E.state~='idle' then notify('Wait for the current transaction.');return end
            local g={};for i=1,16 do local v=equipped(i);if v==nil then notify('Equipment not ready.');return end;g[tostring(i)]=v end
            cfg.loadouts[tostring(loadoutIndex)]={gear=g,stamp=os.date('%Y-%m-%d')};save();notify('Loadout saved.')
        end)
    elseif page=='loadconfirm' then
        add('Confirm equipment change','Applies the saved set, including weapons',function()
            local r=cfg.loadouts[tostring(loadoutIndex)];if not r then go('loadouts');return end
            local g={};for i=1,16 do local v=tonumber(r.gear[tostring(i)] or r.gear[i]);if not v then notify('Incomplete loadout. Capture it again.');return end;g[i]=v end
            inventoryCache=nil;local ok,started,msg=pcall(E.loadout,E,g);inventoryCache=nil
            if not ok then notify('Loadout failed. Check gear.') elseif not started then notify(msg or 'Loadout unavailable.') else close() end
        end)
        add('Cancel','Keep current equipment',function() go('loadout') end)
    elseif page=='saved' then
        local list={};for _,r in pairs(cfg.rules) do list[#list+1]=r end
        table.sort(list,function(a,b) return a.action<b.action end)
        for _,r in ipairs(list) do local rr=r;add(r.action,names[r.kind]..(r.enabled==false and ' / OFF' or ' / ON'),function() selectedRule(rr) end) end
        if #list==0 then add('No saved assignments','Choose a weapon skill, spell or ability first',function() go('home') end) end
    elseif page=='letters' then
        local list,seen={},{}; local max=kind=='ws' and 0x1FF or kind=='ma' and 0x400 or 0x600
        for i=kind=='ja' and 0x200 or 1,max do
            local ok,r=pcall(resource,kind,i)
            if ok and r then
                local good,n=pcall(function() return r.Name[1] end)
                if good and type(n)=='string' and n~='' and n~='.' and not seen[n:lower()] then seen[n:lower()]=true;list[#list+1]={name=n,id=kind=='ma' and (tonumber(r.Index) or i) or (tonumber(r.Id) or i)} end
            end
        end
        table.sort(list,function(a,b)return a.name<b.name end)
        actionCatalog=list
        local letters={};for _,v in ipairs(list) do local k=v.name:sub(1,1):upper();letters[k]=(letters[k] or 0)+1 end
        local order={};for k in pairs(letters) do order[#order+1]=k end;table.sort(order)
        for _,k in ipairs(order) do local l=k; add(l,tostring(letters[l])..' actions',function() letter=l;go('choose') end) end
        if #order==0 then add('No actions found','Resource list unavailable',function() go('home') end) end
    elseif page=='choose' then
        for _,v in ipairs(actionCatalog) do if v.name:sub(1,1):upper()==letter then local vv=v;add(v.name,cfg.rules[key(kind,v.name)] and 'Configured' or 'Select to configure',function() action=vv.name;actionId=vv.id;go('slots') end) end end
    elseif page=='slots' then
        local r=rule(false)
        for i=5,#slots do
            local j=i;local v=r and r.gear[slots[i]]
            add(labels[i],v and v.name or 'Keep current',function() slot=j;go('gear') end)
        end
        add('Action profile',r and r.enabled==false and 'OFF' or 'ON',function() local rr=rule(true);rr.enabled=rr.enabled==false;save() end)
        add('Delete assignment','Remove this action profile',function() go('delete') end)
    elseif page=='delete' then
        add('Delete '..action,'This removes all assigned gear for this action',function() cfg.rules[key(kind,action)]=nil;save();go('home') end)
        add('Cancel','Keep assignment',function() go('slots') end)
    elseif page=='gear' then listGear() end
    cursor=math.max(1,math.min(cursor,#rows))
end
local function back()
    if page=='loadconfirm' then go('loadout') elseif page=='loadout' then go('loadouts') elseif page=='gear' or page=='delete' then go('slots') elseif page=='slots' then go('saved') elseif page=='choose' then go('letters') elseif page=='home' then close() else go('home') end
end
local requestPath=AshitaCore:GetInstallPath()..'config/addons/xi-gearshift-launch.txt'
local lastRequest, pendingOpen, pendingUntil
local fromAether=false
local function requestOpen(token)
    pendingOpen=token or true; pendingUntil=now()+6
end
local function pollOpen()
    local f=io.open(requestPath,'r'); local token
    if f then token=f:read('*a'); f:close() end
    if token and token~='' and token~=lastRequest then
        local stamp=tonumber(token:match('^(%d+):'))
        lastRequest=token
        if stamp and math.abs(os.time()-stamp)<=15 then requestOpen(token) end
    end
    if not pendingOpen then return end
    if now()>pendingUntil then pendingOpen=nil; print('[Gearshift] Controller focus unavailable.'); return end
    if not focus.hold('gearshift') then return end
    open=true; fromAether=type(pendingOpen)=='string'; if gate.menuHold then gate.menuHold() end
    go('home'); armedAt=now()+.6
    if fromAether then local ack=io.open(requestPath..'.ack','w'); if ack then ack:write(pendingOpen); ack:close(); os.remove(requestPath) end end
    pendingOpen=nil
end
local function selectRow() if dirty then build() end; if rows[cursor] and rows[cursor].run then rows[cursor].run() end end
local function display()
 local d=imgui.GetIO().DisplaySize
 local ok,x,y=pcall(function() return tonumber(d.x),tonumber(d.y) end)
 if ok and x and y then return {x=x,y=y} end
 return {x=tonumber(d[1]) or 1280,y=tonumber(d[2]) or 720}
end
local function parse(cmd)
    local head,tail=cmd:match('^%s*/(%S+)%s+(.+)$'); if not head then return end
    local k=({ws='ws',weaponskill='ws',ma='ma',magic='ma',ja='ja',jobability='ja'})[head:lower()]; if not k then return end
    local tag=tail:match('(<[^>]+>)%s*$'); if tag and tag:lower():match('^<st') then return end
    local a=tail:match('^"([^"]+)"%s+<[^>]+>%s*$') or tail:match('^(.-)%s+<[^>]+>%s*$')
    if not a or a=='' then return end
    return k,a
end
ashita.events.register('command','gearshift_command',function(e)
    local c=tostring(e.command or '')
    if bypass and c==bypass and now()<=bypassUntil then bypass=nil;return end
    local lower=c:lower()
    local tail=lower:match('^%s*/gearshift%s+(.-)%s*$') or (lower:match('^%s*/gearshift%s*$') and '')
    if tail then
        e.blocked=true
        if tail=='status' then print('[Gearshift 0.2.3] '..(cfg.enabled and 'ON' or 'OFF')..' / '..E.state..' / '..notice)
        elseif tail=='cancel' then E:cancel()
        elseif tail=='close' then pendingOpen=nil;close()
        elseif tail=='on' or tail=='off' then cfg.enabled=tail=='on';save();notify('Automatic swaps '..tail)
        elseif tail=='' or tail=='open' or tail=='frommenu' then
            if tail=='frommenu' then if not open then requestOpen() end elseif open then close() else requestOpen() end
        else print('[Gearshift] /gearshift | on | off | cancel | close') end
        return
    end
    if e.blocked then return end
    local k,a=parse(c);if not k then return end
    if E.state~='idle' then if E.state=='equipping' or E.state=='acting' then e.blocked=true;notify('Swap active. Use /gearshift cancel to abort.') end;return end
    if not cfg.enabled then return end
    local r=cfg.rules[key(k,a)]
    if not r or r.enabled==false or not tonumber(r.id) or tonumber(r.id)<=0 or type(r.gear)~='table' then return end
    inventoryCache=nil
    local good,started,reason=pcall(E.start,E,c,k,tonumber(r.id),mappings(r)); inventoryCache=nil
    if not good then e.blocked=true;notify('Gearshift error; action withheld.');pcall(E.cancel,E)
    elseif started then e.blocked=true
    elseif reason then notify('Using current gear. '..reason) end
end)
ashita.events.register('packet_in','gearshift_result',function(e)
    if E.state~='acting' or e.id~=0x28 then return end
    pcall(function()
        if not e.data_raw or (e.size and tonumber(e.size)<13) then return end
        local raw=e.data_raw;local pos=40
        local function unpack(n) local v=ashita.bits.unpack_be(raw,0,pos,n);pos=pos+n;return tonumber(v) end
        local actor=unpack(32);local p=AshitaCore:GetMemoryManager():GetParty()
        if actor~=tonumber(p:GetMemberServerId(0)) then return end
        unpack(6);pos=pos+4;local category=unpack(4);local id=unpack(17) -- action ID precedes a separate 15-bit field
        local k=({[3]='ws',[4]='ma',[6]='ja',[14]='ja',[15]='ja'})[category]
        if k then E:complete(k,id) end
    end)
end)
local nextPoll=0
ashita.events.register('d3d_present','gearshift_present',function()
    if now()>=nextPoll then nextPoll=now()+.15; pollOpen() end
    local ok=pcall(E.tick,E); if not ok then pcall(E.cancel,E);notify('Gearshift error. Check gear.') end
    if not open then
        if noticeUntil>now() then
            local sz=display()
            imgui.SetNextWindowPos({sz.x*.04,sz.y*.16},ImGuiCond_Always)
            local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_AlwaysAutoResize,ImGuiWindowFlags_NoFocusOnAppearing)
            if imgui.Begin('##GearshiftStatus',nil,flags) then imgui.TextColored({.38,.88,.78,1},'GEARSHIFT');imgui.Text(notice) end;imgui.End()
        end
        return
    end
    if not focus.hold('gearshift') then close();return end
    if gate.menuHold then gate.menuHold() end
    if dirty then build() end
    local sz=display();local w=math.min(sz.x*.76,960);local h=sz.y*.88
    imgui.SetNextWindowPos({sz.x*.5,sz.y*.5},ImGuiCond_Always,{.5,.5});imgui.SetNextWindowSize({w,h},ImGuiCond_Always)
    local flags=bit.bor(ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoCollapse,ImGuiWindowFlags_NoSavedSettings)
    imgui.PushStyleColor(ImGuiCol_WindowBg,{.035,.055,.075,.98})
    imgui.PushStyleColor(ImGuiCol_Header,{.12,.31,.32,1})
    imgui.PushStyleColor(ImGuiCol_HeaderHovered,{.16,.38,.39,1})
    imgui.PushStyleColor(ImGuiCol_HeaderActive,{.19,.45,.45,1})
    if imgui.Begin('XI: Gearshift##gearshift',nil,flags) then
        if type(imgui.SetWindowFontScale)=='function' and type(imgui.GetFontSize)=='function' then
            pcall(function() imgui.SetWindowFontScale(1);imgui.SetWindowFontScale(math.max(20,math.min(34,sz.y/30))/math.max(1,imgui.GetFontSize())) end)
        end
        imgui.TextColored({.91,.76,.44,1},page=='slots' and action or page=='gear' and action..' / '..labels[slot] or page=='letters' and names[kind] or page=='choose' and (names[kind]..' / '..letter) or page=='saved' and 'Saved assignments' or page=='loadouts' and 'Equipment loadouts' or page=='loadout' and 'Loadout '..loadoutIndex or page=='loadconfirm' and 'Confirm loadout' or 'ACTION EQUIPMENT')
        imgui.TextColored(cfg.enabled and {.38,.88,.78,1} or {.8,.65,.4,1},cfg.enabled and 'AUTOMATIC SWAPS ON' or 'EDITOR MODE / SWAPS OFF')
        imgui.Separator()
        local visible=math.max(3,math.floor((h-170)/math.max(54,sz.y*.078)))
        local first=math.max(1,math.min(cursor-math.floor(visible/2),#rows-visible+1))
        for i=first,math.min(#rows,first+visible-1) do
            local v=rows[i]
            if imgui.Selectable(v.label..'##gear'..i,cursor==i) then cursor=i;selectRow();break end
            imgui.TextColored(cursor==i and {.45,.88,.82,1} or {.65,.71,.78,1},v.desc)
        end
        imgui.Separator();imgui.TextWrapped(notice)
        imgui.Text('D-pad: browse    A / Cross: select    B / Circle: back')
        if imgui.Button('Back') then back() end
    end
    imgui.End();imgui.PopStyleColor(4)
end)
local function input(kind,e)
    if e.injected then return end
    local id,st=tonumber(e.button),tonumber(e.state); if not id or not st then return end
    local key=kind..id
    local action,pressed
    if kind=='x' then if id>=16 then return end;action=({[0]='up',[1]='down',[2]='prev',[3]='next',[12]='ok',[13]='back'})[id];pressed=st==1
    elseif id==32 then action=({[0]='up',[18000]='down',[27000]='prev',[9000]='next'})[st];pressed=action~=nil
    else if id<32 or id==54 or id==55 then return end;action=({[49]='ok',[50]='back'})[id];pressed=st==128 end
    if not open then if captured[key] and now()<=captured[key] and not pressed then e.blocked=true;captured[key]=nil end;return end
    e.blocked=true
    if not pressed then held[key]=nil;captured[key]=nil;return end
    captured[key]=math.huge
    if not action or held[key]==action or now()<armedAt then return end
    held[key]=action
    if dirty then build() end
    if action=='up' then cursor=math.max(1,cursor-1) elseif action=='down' then cursor=math.min(#rows,cursor+1)
    elseif action=='prev' then cursor=math.max(1,cursor-8) elseif action=='next' then cursor=math.min(#rows,cursor+8)
    elseif action=='ok' then selectRow() elseif action=='back' then back() end
end
ashita.events.register('xinput_button','gearshift_xinput',function(e) input('x',e) end)
ashita.events.register('dinput_button','gearshift_dinput',function(e) input('d',e) end)
ashita.events.register('unload','gearshift_unload',function() pcall(E.cancel,E);close();settings.save() end)
