-- XI: Voices standalone; no XISpeaks dependency or native chat suppression.
addon.name = 'xivoices';
addon.author = 'Minzara and Asher';
addon.version = '0.5.4';
addon.desc = 'Independent offline NPC voice bridge.';
require('common');
local bit = require('bit');
local enabled, sock, socket = true, nil, nil;
local last, last_time, last_ping, last_ready = nil, 0, 0, 0;
local serial = 0;
local pending_lore=nil;
local function currentZone() local ok,z=pcall(function() return AshitaCore:GetMemoryManager():GetParty():GetMemberZone(0) end); return ok and tonumber(z) or 0 end
local backend = 'nano'; -- Local Q4 / Precache backend.
local session = tostring(os.time()) .. '-' .. tostring(math.floor(os.clock()*1000000));
local debug_mode=false; local debug_last=nil; local debug_count=0;
local function report(s) print('[XI Voices] '..s); end
local function connect()
    if sock then return true; end
    local ok, lib = pcall(require, 'socket');
    if not ok then return false; end
    socket=lib;
    local s=socket.udp(); if not s then return false; end
    s:settimeout(0);
    if not s:setpeername('127.0.0.1',backend=='pocket' and 49152 or 49154) then s:close(); return false; end
    sock=s; return true;
end
local function send(cmd, raw)
    local ok, sent=pcall(function()
        if not connect() then return false; end
        serial=serial+1;
        local frame;
        if backend=='pocket' then
            local zone=0;
            pcall(function() zone=tonumber(AshitaCore:GetMemoryManager():GetParty():GetMemberZone(0)) or 0; end);
            if zone<0 or zone>65535 then zone=0; end
            -- Local dialogue filter already accepted this line. Normalize its transport
            -- channel to 150 because the Pocket companion rejects other NPC modes.
            local body=raw or '';
            if cmd=='speak' then
                body=body:gsub('^([^:%c]+):%s*',function(n) return n:gsub('%s+$','')..' : ' end,1);
            end
            frame=('XIS1\t%s\t%s-%d\t%d\t%d\n%s'):format(cmd,session,serial,cmd=='speak' and 150 or 0,math.floor(zone),body);
        else
            frame=('XIV2\t%s\t%d\n%s'):format(cmd,serial,raw or '');
        end
        if #frame>8192 then return false; end
        return sock:send(frame)~=nil;
    end);
    return ok and sent;
end
local function status()
    local ok,ent=pcall(GetPlayerEntity);
    if ok and ent then return tonumber(ent.StatusServer); end
end
-- Read-only entity identity fallback. Use target and interaction target, not a global name list.
local function target_matches(name)
    if type(name)~='string' or name=='' then return false end
    local ok, match=pcall(function()
        local mm=AshitaCore:GetMemoryManager(); local tm=mm:GetTarget(); local em=mm:GetEntity();
        local function matches(idx)
            idx=tonumber(idx); if not idx or idx<=0 or idx>=2304 then return false end
            local n=em:GetName(idx); local flags=tonumber(em:GetSpawnFlags(idx)) or 0;
            return type(n)=='string' and n:lower()==name:lower() and bit.band(flags,2)~=0 and bit.band(flags,1)==0;
        end
        if matches(tm:GetTargetIndex(0)) then return true end
        local subok,sub=pcall(function() return tm:GetTargetIndex(tm:GetIsSubTargetActive()) end);
        if subok and matches(sub) then return true end
        local p=GetPlayerEntity(); if p and matches(p.InteractionTargetIndex) then return true end
        return false;
    end);
    return ok and match==true;
end
local function npc_mode(mode,name,st,matched,injected)
    -- An exact live NPC identity can admit alternate modes, including injected offline dialogue.
    -- Never infer an NPC from a colon alone. Unmatched injected lines remain excluded.
    if matched then return true end
    if injected then return false end
    if mode==150 then return true end
    -- Mode 142 confirmed by live diagnostic: named NPC speech.
    if mode==142 or mode==144 or mode==152 then return name~=nil end
    if mode==151 then return st==4 end
    return false;
end
local function stop()
    pending_lore=nil;
    if sock then send('stop'); end
    last=nil; last_time=0;
end
ashita.events.register('load','xivoices_load',function()
    -- Deliberately do not open sockets, start executables, load models or touch game memory at login.
    report('Loaded. Q4 Latency / Precache mode. Start your existing voice companion, then /xiv test.');
end);
ashita.events.register('text_in','xivoices_text',function(e)
    if not enabled then return; end
    pcall(function()
        local mode=bit.band(tonumber(e.mode) or 0,255);
        
        local raw=e.message;
        if type(raw)~='string' or #raw<3 or #raw>7000 then return; end
        -- Ignore empty/control-only frames and repeated copies of the same line.
        local plain=raw:gsub('\127[456][\001-\006]',''):gsub('\127[1234567]',''):gsub('[\030\031].',''):gsub('[%z\001-\031\127]','');
        if not plain:find('%S') then return; end
        local name=plain:match('^([^\r\n:]+):%s*%S');
        if name then name=name:gsub('^%s+',''):gsub('%s+$',''); if #name>48 then name=nil end end
        -- Forever squad transport is not dialogue; avoid consuming diagnostic budget.
        if mode==200 and plain:find('squadpanel:',1,true) then return; end
        local body=(plain:match('^[^:]+:%s*(.+)$') or plain):lower():gsub('^%s+',''):gsub('%s+$','');
        if body=='!hcicons' or body:match('^!hcicons%s') then return end
        local st=status(); local matched=target_matches(name);
        local accepted=npc_mode(mode,name,st,matched,e.injected);
        if debug_mode and debug_count<200 then
            -- Diagnostics are opt-in, bounded, and skip ordinary player chat unless a live NPC matches.
            local chat=(mode>=1 and mode<=15) or mode==210 or mode==211 or mode==212 or mode==213 or mode==214;
            if matched or (not chat and (name or mode==142 or mode==144 or mode==150 or mode==151 or mode==152)) then
                local entry=('%d modified=%s injected=%s blocked=%s status=%s target_match=%s %s | %s'):format(mode,tostring(e.mode_modified),tostring(e.injected),tostring(e.blocked),tostring(st),tostring(matched),accepted and 'accepted' or 'ignored',plain:sub(1,240));
                if entry~=debug_last then
                    debug_last=entry; debug_count=debug_count+1;
                    local f=io.open(addon.path..'dialogue-debug.txt','a');
                    if f then f:write(os.date('%H:%M:%S')..' '..entry..'\n'); f:close(); end
                end
            end
        end
        if not accepted then return; end
        if not connect() then return; end
        local now=socket.gettime();
        if raw==last and now-last_time<2 then return; end
        if send('speak',raw) then last=raw; last_time=now; end
    end);
    -- Never set e.blocked or modify e.message.
end);
ashita.events.register('d3d_present','xivoices_poll',function()
    if not sock and not connect() then return; end
    pcall(function()
        for i=1,4 do
            local msg=sock:receive(512); if not msg then break; end
            if (backend=='pocket' and msg:match('^XIS1\tOK\t')) or (backend=='nano' and msg:match('^XIV2\tREADY')) then last_ready=socket.gettime(); end
        end
        local now=socket.gettime();
        if now-last_ping>3 then last_ping=now; send('ping'); end
        if pending_lore then
            local p=pending_lore;
            if not enabled or currentZone()~=p.zone then pending_lore=nil;
            elseif os.time()>p.expires then pending_lore=nil; report('Lore narration timed out. Check /xiv status.');
            elseif last_ready>0 and now-last_ready<8 and status()==0 and now-last_time>=2 then
                if send('speak',p.body) then pending_lore=nil; end
            end
        end
    end);
end);
ashita.events.register('packet_in','xivoices_zone',function(e)
    if e.id==0x00A or e.id==0x00B then stop(); end
end);
ashita.events.register('unload','xivoices_unload',function()
    stop(); if sock then pcall(function() sock:close(); end); sock=nil; end
end);
ashita.events.register('command','xivoices_command',function(e)
    local args=e.command:args();
    if not args[1] or (args[1]:lower()~='/xiv' and args[1]:lower()~='/xivoices') then return; end
    e.blocked=true;
    local cmd=(args[2] or 'help'):lower();
    if cmd=='on' then enabled=true; report('On.');
    elseif cmd=='off' then enabled=false; stop(); report('Off.');
    elseif cmd=='stop' then stop();
    elseif cmd=='debug' then debug_mode=not debug_mode; debug_count=0; debug_last=nil; report('Dialogue file logging '..(debug_mode and 'ON' or 'OFF')..' (dialogue-debug.txt).');
    elseif cmd=='lorezone' then
        if not enabled then return end
        local z=currentZone(); if z<=0 then return end
        local ok,n=pcall(function() return AshitaCore:GetResourceManager():GetString('zones.names',z) end)
        if ok and type(n)=='string' and n~='' then pending_lore={zone=z,expires=os.time()+25,body='Narrator : You have entered '..n..'. New location recorded in your compendium.'}; end
    elseif cmd=='lore' then
        if not enabled then report('Lore narration disabled. /xiv on'); return end
        local id=(args[3] or ''):lower(); if not id:match('^[%w_]+$') or #id>80 then return end
        local ok,data=pcall(function() return assert(loadfile(AshitaCore:GetInstallPath()..'addons/chronicle/lore_data.lua'))() end)
        if ok and type(data)=='table' then for _,v in ipairs(data) do
            if v.id==id and type(v.text)=='string' then pending_lore={zone=currentZone(),expires=os.time()+25,body='Narrator : '..v.text}; return end
        end end; report('Lore entry not found: '..id)
    elseif cmd=='test' then
        if send('speak','Narrator : Welcome to Vana\'diel. Our adventure begins here.') then report('Test sent. Check the separate voice window if silent.'); else report('Local connection unavailable.'); end
    elseif cmd=='backend' then
        local wanted=(args[3] or ''):lower();
        if wanted=='pocket' or wanted=='nano' then
            if wanted~=backend then
                stop(); if sock then pcall(function() sock:close(); end); sock=nil; end
                backend=wanted; last_ready=0; last_ping=0;
            end
            report('Backend: '..backend..'. Start only its companion.');
        else report('Backend: '..backend..'. /xiv backend pocket | nano'); end
    elseif cmd=='status' then
        send('ping'); local ready=socket and last_ready>0 and socket.gettime()-last_ready<8;
        report((enabled and 'On' or 'Off')..'; '..backend..' engine '..(ready and 'ready' or 'not confirmed; start its companion and try again.'));
    else report('/xiv test | status | stop | on | off | debug | backend pocket/nano'); end
end);
