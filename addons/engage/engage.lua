addon.name = 'engage';
addon.author = 'Matt and Asher';
addon.version = '0.2.15';
addon.desc = 'One-press combat targeting and engagement for FFXI Forever.';
require('common');
local bit = require('bit');
local settings = require('settings');
local defaults = { enabled=true, party=true, nearest=true, range=24, autoattack=true, spells=true, abilities=true, weaponskills=true, ranged=true, subtarget=true, verbose=false, drawdelay=0.65, timeout=3.0, smart_v2=false, exact=true, fieldattack=true, attackhint=true, fieldmenu=true, checkbutton=7 };
local initial = {}; for k,v in pairs(defaults) do initial[k]=v; end
local cfg = settings.load(initial);
local pending, sending, echoes = nil, false, {};
local now=os.clock;
-- Windows monotonic wall time, not Lua process CPU time.
pcall(function()
    local ffi=require('ffi'); ffi.cdef[[unsigned long long __stdcall GetTickCount64(void);]];
    local k=ffi.load('kernel32'); now=function() return tonumber(k.GetTickCount64())/1000; end;
end);
local function say(s) print('[Engage] '..s); end
local function debuglog(s) if cfg.verbose then say(s); end end
local function mm() return AshitaCore:GetMemoryManager(); end
local function player() return GetPlayerEntity(); end
local function status() local p=player(); if not p then return -1; end; local s=tonumber(p.StatusServer); local l=tonumber(p.Status); if s==0 and l==1 then return 1; end; return s or l or -1; end
local function target()
    local tm=mm():GetTarget();
    -- Slot zero is the confirmed target, not the unconfirmed selection cursor.
    local i=tonumber(tm:GetTargetIndex(0));
    if i and i>0 and i<0x900 then
        local e=GetEntity(i);
        local ok,active=pcall(function() return tm:GetIsActive(0); end);
        if ok and (active==0 or active==false) then return nil; end
        return e;
    end
end
local function id(e) return e and tonumber(e.ServerId) or 0; end
local function distance(e) return math.sqrt(math.max(0,tonumber(e.Distance) or math.huge)); end
local function friendly_ids()
    local ids={}; local p=player(); if p then ids[id(p)]=true end
    local party=mm():GetParty();
    for i=0,17 do local sid=tonumber(party:GetMemberServerId(i)) or 0; if sid>0 then ids[sid]=true end end
    return ids;
end
local function mob(e, friends)
    if not e or id(e)<=0 then return false end
    local flags=tonumber(e.SpawnFlags) or 0;
    if bit.band(flags,0x10)==0 or bit.band(flags,0x0D)~=0 then return false end
    if (friends or friendly_ids())[id(e)] then return false end
    return (tonumber(e.HPPercent) or 0)>0 and tonumber(e.Status)~=2 and tonumber(e.Status)~=3;
end
local function party_claim(e)
    local claim=bit.band(tonumber(e.ClaimStatus) or 0,0xFFFF);
    if claim==0 then return true; end
    local p=mm():GetParty();
    for i=0,17 do
        local sid=tonumber(p:GetMemberServerId(i)) or 0;
        if sid~=0 and bit.band(sid,0xFFFF)==claim then return true; end
    end
    return false;
end
local function eligible(e, friends)
    if not mob(e, friends) or distance(e)>cfg.range or not party_claim(e) then return false; end
    local actor=tonumber(e.ActorPointer); if actor==0 then return false; end
    return true;
end
local function nearest_enemy()
    local best,bd=nil,math.huge; local friends=friendly_ids();
    for i=1,0x8FE do
        local e=GetEntity(i);
        if eligible(e,friends) then local d=distance(e); if d<bd then best,bd=e,d; end end
    end
    return best;
end
-- Local assist-response packet selects an exact entity; all combat still uses normal game commands.
local function select_exact(e)
    if not cfg.exact then return false; end
    local p=player(); if not p or id(p)==0 or not tonumber(p.TargetIndex) then return false; end
    local bytes={0x58,0x08,0,0};
    local function le(v,n) for j=1,n do bytes[#bytes+1]=v%256; v=math.floor(v/256); end end
    le(id(p),4); le(id(e),4); le(tonumber(p.TargetIndex),2); le(0,2);
    local ok,err=pcall(function() AshitaCore:GetPacketManager():AddIncomingPacket(0x058,bytes); end);
    if not ok then debuglog('Exact selection unavailable: '..tostring(err)); end
    return ok;
end
local function normal(s) return s:lower():gsub('^%s+',''):gsub('%s+$',''):gsub('%s+',' '); end
local function send(s)
    debuglog('Sending '..s);
    local k=normal(s);
    echoes[k]=now()+0.25;
    sending=true;
    local ok,err=pcall(function() AshitaCore:GetChatManager():QueueCommand(-1,s); end);
    sending=false;
    if not ok then echoes[k]=nil; say('Could not send command: '..tostring(err)); end
    return ok;
end
local function cancel(reason) if pending then debuglog('Cancelled: '..reason); pending=nil; end end
local aliases={['/a']='attack',['/attack']='attack',['/ra']='ranged',['/shoot']='ranged',['/throw']='ranged',['/range']='ranged',['/rangedattack']='ranged',['/ws']='weaponskills',['/weaponskill']='weaponskills',['/ma']='spells',['/magic']='spells',['/ja']='abilities',['/jobability']='abilities'};
local safeja={['provoke']=true,['shield bash']=true,['weapon bash']=true,['jump']=true,['high jump']=true,['chi blast']=true,['steal']=true,['mug']=true,['desperate flourish']=true,['animated flourish']=true,['quick draw']=true,['meditate']=false,['sneak attack']=false,['trick attack']=false,['boost']=false,['berserk']=false};
local selfws={['starlight']=true,['moonlight']=true,['dagan']=true,['myrkr']=true};
local function hostile(kind,name)
    local n=normal(name);
    if kind=='attack' or kind=='ranged' then return true; end
    if kind=='weaponskills' then return not selfws[n]; end
    local ok,res=pcall(function()
        local r=AshitaCore:GetResourceManager();
        local entry;
        if kind=='spells' then entry=r:GetSpellByName(name,0); else entry=r:GetAbilityByName(name,0); end
        if entry then return tonumber(entry.Targets); end
    end);
    if ok and res~=nil then
        -- Only exclusively hostile abilities are auto-targeted. Mixed-target spells retain native behavior.
        return bit.band(res,0x20)~=0 and bit.band(res,0x1F)==0;
    end
    return kind=='abilities' and safeja[n]==true;
end
local function trim(s) return (s:gsub('^%s+',''):gsub('%s+$','')); end
local function parse(cmd)
    local verb,tail=cmd:match('^%s*(/%S+)%s*(.-)%s*$');
    if not verb then return; end
    verb=verb:lower(); local kind=aliases[verb]; if not kind then return; end
    if kind=='attack' and (normal(tail)=='off' or normal(tail)=='disengage') then return {off=true}; end
    if kind=='attack' and normal(tail)=='on' then tail=''; end
    if not cfg[kind] and kind~='attack' then return; end
    local name,token;
    if kind=='attack' or kind=='ranged' then token=normal(tail); name='';
    else
        local q,rest=tail:match('^"([^"]+)"%s*(.*)$');
        if q then name=q; token=normal(rest);
        else
            local a,b=tail:match('^(.-)%s+(<[^>]+>)$');
            name=trim(a or tail); token=normal(b or '');
        end
        if name=='' then return; end
    end
    if token~='' and token~='<t>' and token~='<bt>' and token~='<stnpc>' and token~='<st>' then return; end
    if (token=='<stnpc>' or token=='<st>') and not cfg.subtarget then return; end
    if not hostile(kind,name) then return; end
    local rewritten=verb..((name~='') and (' "'..name..'"') or '')..' <t>';
    if kind=='attack' then rewritten='/attack <t>'; end
    return {kind=kind, token=token, command=rewritten, original=cmd};
end
local libok, targetlib=pcall(require,'ffxi.targets');
local function battle_target()
    if not cfg.party then return nil; end
    -- Native battle-target resolver; optional library, no hard dependency.
    local ok,e=pcall(function()
        if libok and type(targetlib)=='table' and targetlib.get_bt then return targetlib.get_bt(); end
        if ashita.ffxi and ashita.ffxi.targets and ashita.ffxi.targets.get_target then return ashita.ffxi.targets.get_target('bt'); end
    end);
    if ok and eligible(e) then return e; end
end
local function issue_action(p)
    local e=target();
    if not mob(e) or id(e)~=p.id then cancel('Target changed or died'); return; end
    pending=nil;
    send(p.command);
end
local function begin(p,e)
    p.id=id(e); p.started=now(); p.phase='action'; pending=p;
    if p.kind=='attack' then issue_action(p); return; end
    if status()==1 or not cfg.autoattack then issue_action(p); return; end
    p.phase='engage'; p.deadline=now()+cfg.timeout;
    if not send('/attack <t>') then cancel('Engagement command failed'); end
end
local function request_target(p,e,kind)
    p.phase='target'; p.expected=e and id(e) or nil; p.candidate=e and tonumber(e.TargetIndex) or nil;
    p.deadline=now()+0.65; p.method=kind; p.source=kind; pending=p;
    if e then
        debuglog(string.format('Selecting %s (%.1f yalms, id %d)',tostring(e.Name),distance(e),id(e)));
        if select_exact(e) then return; end
    end
    p.method='native'; p.deadline=now()+0.9;
    if kind=='party' then send('/target <bt>'); else send('/targetbnpc'); end
end
local function choose(p)
    local e=target();
    if p.token~='<bt>' and mob(e) then begin(p,e); return; end
    local bt=battle_target();
    if bt then
        if mob(e) and id(e)==id(bt) then begin(p,e); return; end
        request_target(p,bt,'party'); return;
    end
    if p.token=='<bt>' then pending=nil; send(p.original); return; end
    if not cfg.nearest then pending=nil; send(p.original); return; end
    local n=nearest_enemy();
    if n then request_target(p,n,'nearest'); else
        cancel('No eligible enemy'); say('No eligible enemy within '..cfg.range..' yalms.');
    end
end
local function update()
    local t=now(); for k,v in pairs(echoes) do if v<t then echoes[k]=nil; end end
    local p=pending; if not p then return; end
    local s=status(); if s~=0 and s~=1 then cancel('Player is not ready'); return; end
    local e=target();
    if p.phase=='target' then
        if eligible(e) and (not p.expected or id(e)==p.expected) then begin(p,e);
        elseif t>=p.deadline then
            if p.method~='native' then
                local candidate=p.candidate and GetEntity(p.candidate);
                if not eligible(candidate) or id(candidate)~=p.expected then cancel('Target disappeared'); return; end
                p.method='native'; p.deadline=t+0.9;
                -- Native targeting fallback. Still require the chosen ID before attacking.
                if p.source=='party' or p.token=='<bt>' then send('/target <bt>'); else send('/targetbnpc'); end
            else cancel('Selection could not be confirmed'); say('Target selection failed; try /engage scan.'); end
        end
        return;
    end
    if not mob(e) or id(e)~=p.id then cancel('Target changed or died'); return; end
    if p.phase=='engage' then
        if s==1 then p.phase='draw'; p.ready=t+cfg.drawdelay;
        elseif t>=p.deadline then
            if p.kind=='weaponskills' then cancel('Could not engage'); say('Could not engage; weapon skill not sent.');
            else issue_action(p); end
        end
    elseif p.phase=='draw' then
        if s~=1 then cancel('Disengaged'); elseif t>=p.ready then issue_action(p); end
    end
end
local openMenu, checkTarget;
local function help()
    say('/engage on|off | status | scan | cancel | reset | help');
    say('/engage menu | /engage check | /engage checkbutton 7 (6 or 7, -1 disables)');
    say('/engage attack | /engage ranged | /engage ws "Combo"');
    say('/engage fieldattack on|off | attackhint on|off');
    say('/engage range 24 | drawdelay .65 | timeout 3');
    say('/engage party|nearest|autoattack|spells|abilities|weaponskills|ranged|subtarget|exact|verbose on|off');
end
local function handle(e)
    if e.blocked then return; end
    local cmd=e.command or ''; local key=normal(cmd);
    if sending then echoes[key]=nil; return; end
    if echoes[key] and echoes[key]>=now() then echoes[key]=nil; return; end
    local arg=cmd:match('^%s*/[Ee][Nn][Gg][Aa][Gg][Ee]%s+(.+)$');
    if key=='/engage' then arg=''; end
    if arg then arg=trim(arg); end
    if arg~=nil then
        e.blocked=true; local a,b=arg:match('^(%S+)%s*(.-)$'); a=(a or 'help'):lower(); b=b or '';
        if a=='on' or a=='off' then cfg.enabled=a=='on'; cancel('Toggled'); settings.save(); say(cfg.enabled and 'Enabled' or 'Disabled'); return; end
        if a=='menu' then if openMenu then openMenu() end; return; end
        if a=='check' then if checkTarget then checkTarget() end; return; end
        if a=='checkbutton' then local v=tonumber(b); if v and v==math.floor(v) and (v==-1 or v==6 or v==7) then cfg.checkbutton=v; settings.save(); else say('Use 6 (left stick), 7 (right stick), or -1 (off).'); end; return; end
        if a=='scan' then local n=nearest_enemy(); local t=target(); say('Status '..status()..' | selected '..(t and tostring(t.Name) or 'none')..' | nearest '..(n and (tostring(n.Name)..' '..string.format('%.1f',distance(n))..' yalms') or 'none')); return; end
        if a=='cancel' then cancel('Manual cancellation'); return; end
        if a=='reset' then for k,v in pairs(defaults) do cfg[k]=v; end cancel('Reset'); settings.save(); say('Defaults restored.'); return; end
        if a=='status' then say(string.format('%s | range %.0f | draw delay %.2fs | pending %s',cfg.enabled and 'ON' or 'OFF',cfg.range,cfg.drawdelay,pending and pending.phase or 'none')); return; end
        if a=='range' or a=='drawdelay' or a=='timeout' then
            local v=tonumber(b); local bounds={range={5,35},drawdelay={0.3,2.5},timeout={1,5}};
            if v then cfg[a]=math.max(bounds[a][1],math.min(bounds[a][2],v)); settings.save(); say(a..' = '..cfg[a]); else say(a..' = '..cfg[a]); end; return;
        end
        if type(cfg[a])=='boolean' and (b=='on' or b=='off') then cfg[a]=b=='on'; settings.save(); say(a..' = '..b); return; end
        local direct={attack='/attack <t>',ranged='/ra <t>',ws='/ws '..b,ma='/ma '..b,ja='/ja '..b};
        if direct[a] then
            if not cfg.enabled then say('Addon disabled.'); return; end
            local p=parse(direct[a]); if p and (status()==0 or status()==1) then cancel('New action'); choose(p); else say('Use a valid offensive action.'); end; return;
        end
        help(); return;
    end
    if key=='/disengage' or key=='/attack off' or key=='/a off' or key=='/a disengage' or key=='/attack disengage' then cancel('Disengage command'); return; end
    if not cfg.enabled then return; end
    local p=parse(cmd); if not p or p.off then return; end
    local s=status(); if s~=0 and s~=1 then return; end
    local current=target();
    if s==1 and mob(current) and p.token~='<bt>' and (p.token=='<t>' or p.token=='') then
        -- Do not delay existing battle actions. Bare commands get a native target token.
        cancel('New action'); if p.kind=='attack' then e.blocked=true; return; end; if p.token=='' then e.blocked=true; send(p.command); end; return;
    end
    if p.kind=='attack' and mob(current) and p.token=='<t>' then cancel('Manual attack'); return; end
    if not cfg.autoattack and mob(current) and p.token=='<t>' then return; end
    e.blocked=true; cancel('New action'); choose(p);
end
-- Controller-only field action. Preserve NPC confirmation, native menus, subtargets, combat and modifier hotbars.
local focus; pcall(function() focus=assert(loadfile(AshitaCore:GetInstallPath()..'addons/aether/xi_focus.lua'))() end)
local xi,ff,menuSig; local captured=false
pcall(function()
 ff=require('ffi'); ff.cdef[[typedef struct { uint32_t packet; uint16_t buttons; uint8_t lt; uint8_t rt; int16_t lx,ly,rx,ry; } XIEngagePad; uint32_t __stdcall XInputGetState(uint32_t, XIEngagePad*);]]
 for _,name in ipairs({'xinput1_4','xinput1_3','xinput9_1_0'}) do local ok,v=pcall(ff.load,name); if ok then xi=v; break end end
end)
local function padReady(clear)
 if not xi then return false end
 local ok,v=pcall(function()
  local state=ff.new('XIEngagePad[1]'); local count=0
  for i=0,3 do if xi.XInputGetState(i,state)==0 then count=count+1; local s=state[0]; if clear and (s.lt>15 or s.rt>15 or bit.band(s.buttons,0xEFFF)~=0) then return false end end end
  return count==1
 end); return ok and v
end
local function nativeClear()
 if not menuSig or menuSig<0x10000 then menuSig=tonumber(ashita.memory.find('FFXiMain.dll',0,'8B480C85C974??8B510885D274??3B05',16,0)) or 0 end
 if menuSig<0x10000 then return false end
 local pp=ashita.memory.read_uint32(menuSig); if not pp or pp<0x10000 then return false end
 return ashita.memory.read_uint32(pp)==0
end
local function nearInteraction()
 local party=mm():GetParty(); local ids={}; for i=0,17 do local sid=tonumber(party:GetMemberServerId(i)) or 0; if sid>0 then ids[sid]=true end end
 for i=1,0x8FE do local n=GetEntity(i); if n and id(n)>0 and not ids[id(n)] and not mob(n,ids) and type(n.Name)=='string' and n.Name~='' and tonumber(n.ActorPointer)~=0 and distance(n)<=6 then return true end end
 return false
end
local function fieldContext(clear)
 if not cfg.enabled or cfg.fieldattack==false or not focus or focus.other('engage') or not nativeClear() or not padReady(clear) then return false end
 local state=status(); if state~=0 and state~=1 then return false end
 local m=mm(); if m:GetPlayer():GetLoginStatus()~=2 then return false end
 local chat=AshitaCore:GetChatManager():IsInputOpen(); if chat==nil or chat==true or (tonumber(chat) or 0)~=0 then return false end
 local sub=m:GetTarget():GetIsSubTargetActive(); if sub==nil or sub==true or (tonumber(sub) or 0)~=0 then return false end
 return true
end
local function canAttack(clear)
 if not fieldContext(clear) or pending or status()~=0 then return false end
 local cur=target(); if cur and eligible(cur) then return true,cur end
 if cur and id(cur)==id(player()) then return false end
 if cur and not friendly_ids()[id(cur)] and not mob(cur) then return false end
 if not cfg.nearest or (not cur and nearInteraction()) then return false end
 local n=nearest_enemy(); return n~=nil,n
end
ashita.events.register('xinput_button','engage_field_a',function(e)
 if e.injected or tonumber(e.button)~=12 then return end
 if tonumber(e.state)~=1 then if captured then e.blocked=true; captured=false end; return end
 if captured then e.blocked=true; return end
 if e.blocked then return end
 local ok,ready,n=pcall(canAttack,true); if not ok or not ready then return end
 captured=true; e.blocked=true
 local p=parse('/attack <t>'); if p and n and eligible(n) then local cur=target(); if cur and id(cur)==id(n) then begin(p,cur) else request_target(p,n,'nearest') end end
end)
-- Field interaction is independent of smart attack. Wait for confirmed self target.
local menuRequest, held = nil, {};
local user32, kernel32;
pcall(function()
 ff.cdef[[void __stdcall keybd_event(unsigned char, unsigned char, unsigned long, uintptr_t); void* __stdcall GetForegroundWindow(void); unsigned long __stdcall GetWindowThreadProcessId(void*, unsigned long*); unsigned long __stdcall GetCurrentProcessId(void);]];
 user32=ff.load('user32'); kernel32=ff.load('kernel32');
end);
local function foreground()
 if not user32 or not kernel32 then return false end
 local pid=ff.new('unsigned long[1]'); user32.GetWindowThreadProcessId(user32.GetForegroundWindow(),pid);
 return pid[0]==kernel32.GetCurrentProcessId();
end
local function interactionReady()
 return fieldContext(false) and foreground();
end
local function unmodified()
 if not xi then return false end
 local state=ff.new('XIEngagePad[1]'); local count=0;
 for i=0,3 do if xi.XInputGetState(i,state)==0 then count=count+1; local s=state[0]; if s.lt>15 or s.rt>15 or bit.band(s.buttons,0x0300)~=0 then return false end end end
 return count==1;
end
openMenu=function()
 if not interactionReady() or not unmodified() then return false end
 cancel('Opening action menu'); local p=player(); if not p then return false end
 local cur=target(); local wanted=cur and id(cur) or id(p);
 if not cur then if not send('/target <me>') then return false end end
 menuRequest={id=wanted,deadline=now()+1.0,ready=now()+0.12}; return true;
end
checkTarget=function()
 if not interactionReady() or not unmodified() then return false end
 local cur=target(); if not mob(cur) then say('Select an enemy to check.'); return false end
 cancel('Checking enemy'); menuRequest=nil; return send('/check <t>');
end
ashita.events.register('xinput_button','engage_interaction',function(e)
 if e.injected then return end
 local b=tonumber(e.button); if not b then return end
 if tonumber(e.state)~=1 then if held[b] then e.blocked=true; held[b]=nil end; return end
 if held[b] then e.blocked=true; return end
 if e.blocked then return end
 local action=b==1 and cfg.fieldmenu~=false and openMenu or (b==(tonumber(cfg.checkbutton) or 7) and checkTarget or nil);
 if action then local ok,done=pcall(action); if ok and done then held[b]=true; e.blocked=true end end
end);
ashita.events.register('d3d_present','engage_interaction_update',function()
 if not menuRequest then return end
 local ok,err=pcall(function()
  local r=menuRequest; if now()>r.deadline or not interactionReady() then menuRequest=nil; return end
  if now()<r.ready or id(target())~=r.id then return end
  menuRequest=nil; user32.keybd_event(13,0,0,0); user32.keybd_event(13,0,2,0);
 end); if not ok then menuRequest=nil; debuglog(tostring(err)) end
end);
local img,shortcuts; pcall(function() img=require('imgui'); shortcuts=assert(loadfile(AshitaCore:GetInstallPath()..'addons/aether/field_shortcuts.lua'))() end)
local hintReady,hintNext=false,0
local function drawAttackHint()
 if not img or not shortcuts or cfg.attackhint==false then return end
 -- Render eligibility is cached; button handlers retain fresh checks.
 local t=now(); if t>=hintNext then hintNext=t+.12; hintReady=fieldContext(false) end
 if not hintReady then return end
 -- Keep the key visible between targets. Native A remains untouched unless canAttack passes.
 local fighting=status()==1; local cur=target(); local interact=cur and not mob(cur) and not friendly_ids()[id(cur)]
 local label=interact and 'Interact' or (pending and 'Engaging...' or 'Attack')
 shortcuts.draw(img,bit,'attack',1,'A / Cross',label,fighting or pending~=nil or interact)
end
ashita.events.register('d3d_present','engage_attack_hint',function() pcall(drawAttackHint) end)
local function migrate()
    if cfg.fieldattack==nil then cfg.fieldattack=true; settings.save() end; if cfg.attackhint==nil then cfg.attackhint=true; settings.save() end
end
ashita.events.register('load','engage_load',function() migrate(); say('Loaded v0.2.15. /engage scan for diagnostics.'); end);
if settings.register then settings.register('settings','engage_settings',function(s) if s then cfg=s; cancel('Character settings changed'); migrate(); end end); end
ashita.events.register('command','engage_command',function(e)
    local ok,err=pcall(handle,e); if not ok then cancel('Error'); say(tostring(err)); end
end);
ashita.events.register('d3d_present','engage_present',function()
    if pending or next(echoes) then local ok,err=pcall(update); if not ok then cancel('Error'); say(tostring(err)); end end
end);
ashita.events.register('packet_in','engage_zone',function(e) if e.id==0x00A then cancel('Zone changed'); menuRequest=nil; held={}; echoes={}; end end);
ashita.events.register('unload','engage_unload',function() pending=nil; settings.save(); end);

-- XI_ANATOMY_014
do
    local ok,err=pcall(function()
        local init=assert(loadfile(AshitaCore:GetInstallPath()..'addons/engage/anatomy.lua'))()
        local friends,friendAt={},0
        local padState=ff and ff.new('XIEngagePad[1]') or nil
        local C={
          img=img,bit=bit,now=now,say=say,id=id,mob=mob,target=target,
          cancel=cancel,eligible=eligible,distance=distance,select=select_exact,
          root=AshitaCore:GetInstallPath()..'config/addons/',
          playerId=function() return id(player()) end,
          zone=function() return tonumber(mm():GetParty():GetMemberZone(0)) or 0 end,
          ready=function() return cfg.enabled and mm():GetPlayer():GetLoginStatus()==2 end,
          friendsCached=function()
              local t=now(); if t>=friendAt or not next(friends) then friends=friendly_ids(); friendAt=t+.25 end
              return friends
          end,
          mobIndex=function(i)
              local flags=tonumber(mm():GetEntity():GetSpawnFlags(i)) or 0
              return bit.band(flags,0x10)~=0 and bit.band(flags,0x0D)==0
          end,
          switchPacket=function(bytes)
              return pcall(function() AshitaCore:GetPacketManager():AddOutgoingPacket(0x01A,bytes) end)
          end,
          battle=function() return cfg.enabled and status()==1 end,
          visible=function()
              if not focus or not shortcuts or not shortcuts.visible(focus,'engage') or not foreground() then return false end
              local chat=AshitaCore:GetChatManager():IsInputOpen()
              return chat==false or tonumber(chat)==0
          end,
          displayVisible=function()
              if not foreground() then return false end
              local chat=AshitaCore:GetChatManager():IsInputOpen()
              return not (chat==true or (tonumber(chat) or 0)~=0) and not (focus and focus.other('engage'))
          end,
          focusHold=function() return not focus or focus.hold('engage') end,
          focusRelease=function() if focus then focus.release('engage') end end,
          controllerLive=function()
              if not xi or not padState then return true end
              local count,down=0,false
              for n=0,3 do if xi.XInputGetState(n,padState)==0 then
                  count=count+1;down=bit.band(padState[0].buttons,0x0200)~=0
              end end
              return count==1,down
          end,
          chord=function()
              if not xi or not padState then return false end
              -- Allow ordinary engaged target lock; never steal actions with hotbar triggers.
              local count,held=0,false
              for i=0,3 do
                  if xi.XInputGetState(i,padState)==0 then
                      count=count+1; local s=padState[0]
                      held=s.lt<=15 and s.rt<=15 and bit.band(s.buttons,0xF330)==0
                  end
              end
              return count==1 and held
          end
        }
        local base=AshitaCore:GetInstallPath()..'addons/engage/'
        local okp,project=pcall(function() return assert(loadfile(base..'anatomy_projection.lua'))()(C) end)
        if okp then C.project=project end
        C.loadPrefs=function() return cfg.anatomyVisual end
        C.savePrefs=function(v) cfg.anatomyVisual=v;settings.save() end
        local audioOk,audio=pcall(function() return assert(loadfile(base..'anatomy_audio.lua'))()(ff,base,say) end)
        if audioOk then C.play=audio end
        if xi and padState then
            C.precisionPoll=function()
                for n=0,3 do
                    if xi.XInputGetState(n,padState)==0 then
                        local q=padState[0]
                        return tonumber(q.buttons),tonumber(q.rx),tonumber(q.ry)
                    end
                end
            end
        end
        C.readInput=assert(loadfile(base..'anatomy_input.lua'))()(ff)
        C.gate=assert(loadfile(base..'precision_gate.lua'))()
        C.fxModule=assert(loadfile(base..'anatomy_fx.lua'))()
        C.hudFactory=assert(loadfile(base..'anatomy_hud.lua'))()
        init(C)
    end)
    if not ok then say('Anatomy extension unavailable: '..tostring(err)) end
end
