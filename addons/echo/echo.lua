-- XI: Echo - transient chat and notifications; no command or packet injection.
addon.name='echo'; addon.author='Matt and Asher'; addon.version='0.3.70';
addon.desc='TV-friendly speech bubbles, notices and hidden chat history.';
require('common'); local imgui=require('imgui'); local settings=require('settings'); local bit=require('bit');
local focus=assert(loadfile(AshitaCore:GetInstallPath()..'addons/aether/xi_focus.lua'))()
local defaults=T{enabled=true,hide=true,world=true,font=36,seconds=5,opacity=.96,combat=true,strict=false,height=1.8,system=false,status=false,emotes=false,compact=true,battlex=35,battley=48,placement="side"};
local cfg=defaults; local fault, pending_error; local lastFault=nil; local diag={events=0,blocked=0,render=0,drawn=0,preblocked=0}; local testUntil=0; local summaryMode=false; local confirmClear=false; local demoRecording=false; local history,active={},{}; local history_open,options_open={false},{false}; local serial=0; local now=os.time;
pcall(function() local ffi=require('ffi'); ffi.cdef[[unsigned long long __stdcall GetTickCount64(void);]]; local k=ffi.load('kernel32'); now=function() return tonumber(k.GetTickCount64())/1000 end end);
-- Fail open on callback errors; a renderer failure must never keep hiding chat.
local function fail(where,err)
    if not fault then pending_error='[Echo] '..where..': '..tostring(err)..' (native chat restored; /xecho on to retry)' end
    lastFault=where..': '..tostring(err); fault=true;
end
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
local function norm() if cfg.placement~="legacy" then cfg.placement="side" end; if cfg.compact==nil then cfg.compact=true end; cfg.font=clamp(tonumber(cfg.font) or 36,24,64); cfg.seconds=clamp(tonumber(cfg.seconds) or 5,3,20); cfg.opacity=clamp(tonumber(cfg.opacity) or .96,.6,1); cfg.height=clamp(tonumber(cfg.height) or 1.8,.3,4); cfg.battlex=clamp(tonumber(cfg.battlex) or 97,35,99); cfg.battley=clamp(tonumber(cfg.battley) or 36,6,65) end
local function exportControls()
 pcall(function() local f=assert(io.open(AshitaCore:GetInstallPath()..'config/addons/xi-echo-controls.txt','w')); for _,k in ipairs({'font','seconds','opacity','height','battlex','battley','placement','hide','world','combat','compact','system','status','emotes'}) do f:write(k,'=',tostring(cfg[k]),'\n') end; f:close() end)
end
local function save() norm(); settings.save(); exportControls() end
local decode = function(s) return (s:gsub('[\128-\255]', '')); end;
local okffi, ffi = pcall(require, 'ffi');
if okffi then
    local ok = pcall(function()
        ffi.cdef[[unsigned long __stdcall GetTickCount(void);
        int __stdcall MultiByteToWideChar(unsigned int, unsigned long, const char*, int, wchar_t*, int);
        int __stdcall WideCharToMultiByte(unsigned int, unsigned long, const wchar_t*, int, char*, int, const char*, int*);]];
        local kernel = ffi.load('kernel32');

        decode = function(s)
            if #s == 0 then return s; end
            local n = kernel.MultiByteToWideChar(932, 0, s, #s, nil, 0);
            if n <= 0 then return (s:gsub('[\128-\255]', '')); end
            local wide = ffi.new('wchar_t[?]', n);
            kernel.MultiByteToWideChar(932, 0, s, #s, wide, n);
            local m = kernel.WideCharToMultiByte(65001, 0, wide, n, nil, 0, nil, nil);
            if m <= 0 then return (s:gsub('[\128-\255]', '')); end
            local out = ffi.new('char[?]', m);
            kernel.WideCharToMultiByte(65001, 0, wide, n, out, m, nil, nil);
            return ffi.string(out, m);
        end;
    end);
end

local function clean(s)
    if type(s)~='string' then return '' end
    local ok,v=pcall(function() return AshitaCore:GetChatManager():ParseAutoTranslate(s,true) end); if ok and type(v)=='string' then s=v end
    -- FFXI color/format codes are two-byte tokens; strip before decoding.
    s=s:gsub('[\030\031\127].',''):gsub('\239[\039\040]',''):gsub('[%z\001-\031\127]',' '):gsub('%s+',' '):gsub('^%s+',''):gsub('%s+$','');
    if not s:find('[\128-\255]') then return s end
    local success,u=pcall(function() return ashita.encoding.shiftjis_to_utf8(s) end);
    if not success or type(u)~='string' then u=decode(s) end
    -- Remove replacement glyphs (not real question marks) and private-use glyphs.
    return (u:gsub('\239\191\189',''):gsub('\238[\128-\191][\128-\191]',''):gsub('\239[\128-\163][\128-\191]',''));

end
local channels={[1]='say',[9]='say',[2]='shout',[3]='shout',[10]='shout',[11]='shout',[4]='tell',[12]='tell',[5]='party',[13]='party',[6]='linkshell',[14]='linkshell',[213]='linkshell',[214]='linkshell',[7]='emote',[15]='emote',[210]='party',[211]='unity',[212]='unity'};
local colors={xp={1,.83,.38},learn={.70,.92,1},say={.83,.87,.90},party={.37,.95,.82},shout={1,.78,.31},tell={.88,.67,.95},linkshell={.65,.86,.68},unity={.75,.86,.65},emote={.80,.75,.89},reward={.78,.90,.63},level={.98,.82,.46},quest={.83,.78,.98},error={.98,.57,.52},status={.70,.85,.94},system={.86,.85,.78},combat={.76,.80,.83},story={.85,.76,.59},defeat={.98,.78,.40},ranged={.56,.93,1}};
-- Forever sends machine-readable squad records through the chat event. They are
-- not player-facing quest notices, even if their payload mentions a mission.
-- Do not change e.blocked for these records: the owning addons still consume them.
local forever_prefixes={squadsheet=true,squadpanel=true,squadexp=true,squadpup=true,squadfood=true,squadskills=true,squadreward=true};
local function forever_wire(s)
    if type(s)~='string' then return false end
    local l=s:lower():gsub('^%s+','');
    l=l:gsub('^[%-= ]*systemmessage[%-= ]*','',1);
    local tag,payload=l:match('^([%a]+)%s*:%s*(.+)$');
    if tag and forever_prefixes[tag] then
        -- The sheet ends with a bare end; most other records are pipe-delimited.
        if payload:find('|',1,true) or payload=='end' then return true end
    end
    if l:match('^gsq|%d+|[%w_]+') then return true end
    -- Only the machine-command form, not casual mentions of Gambits in chat.
    if l:match('^!gsq%s+[%w_]+%s+%d+%f[%D]') or l:match('^!gsq%s+[%w_]+%s+%d+$') then return true end
    return false;
end
local function internal(s)
    if forever_wire(s) then return true end
    local l=s:lower();
    return l:match('^%s*!hcicons%s*$') or l:match('^%s*!hcicons%s+')
        or l:match(':%s*!hcicons%s*$') or l:match(':%s*!hcicons%s+')
        or l:match('^%s*squadexp%s*:') or l:match('^%s*squadpanel%s*:')
        or l:match('^%s*[-= ]*systemmessage%s*[-= ]*squadexp%s*:')
        or l:match('^%s*[-= ]*systemmessage%s*[-= ]*squadpanel%s*:')
        or l:match('^%s*[-= ]*systemmessage%s*[-= ]*$')
        or l:match('^%s*!squad[%s:]') or l:match(':%s*!squad[%s:]');
end
local function noisy_status(s)
    local l=s:lower(); return l:find('gains the effect of',1,true) or l:find('receives the effect of',1,true) or l:find('effect of ',1,true) or l:find('wears off',1,true) or l:find('readies ',1,true);
end
local function transaction(s)
    local l=s:lower();
    return l:find('auction house',1,true) or l:match('%f[%a]bid%f[%A]') or l:match('%f[%a]bidding%f[%A]')
        or l:match('%f[%a]purchase[ds]?%f[%A]') or l:match('^you buy ') or l:match('^you bought ')
        or l:match('^you sold ') or l:match('^you sell ') or l:match('^you pay ') or l:match('^you paid ')
        or l:match('^you (.*) for [%d,]+ gil') or l:find('successful sale',1,true);
end
local function zone_notice(s)
    local l=s:lower();
    return l:match('^%s*[=%- ]*area%s*:%s*%S') or l:match('^%s*[=%- ]*zone%s*:%s*%S');
end
-- Quiet other characters' crafting spam, but preserve our own results.
-- An isolated item loss is ambiguous; only suppress it after recent synthesis by that actor.
local crafting_actors={};
local function other_crafting(mode,s,k)
    if (channels[mode] and k~='system') or mode==144 or mode==150 or mode==152 then return false end
    local ok,p=pcall(GetPlayerEntity);
    if not ok or not p then return false end
    local own_ok,own=pcall(function() return p.Name end);
    if not own_ok or type(own)~='string' or own=='' then return false end
    local l=s:lower(); local actor=l:match('^([%w_%-]+) synthesized .+[%.!]$')
        or l:match('^([%w_%-]+) fails to synthesize .+[%.!]$')
        or l:match('^([%w_%-]+) failed to synthesize .+[%.!]$')
        or l:match('^([%w_%-]+) starts synthesizing[%.!]$')
        or l:match('^([%w_%-]+) starts synthesizing .+[%.!]$');
    local t=now();
    if actor then
        if actor==own:lower() or actor=='you' then return false end
        for a,stamp in pairs(crafting_actors) do if t-stamp>90 then crafting_actors[a]=nil end end
        crafting_actors[actor]=t; return true;
    end
    actor=l:match('^([%w_%-]+) lost an? .+[%.!]$') or l:match('^([%w_%-]+) loses an? .+[%.!]$');
    return actor~=nil and actor~=own:lower() and actor~='you' and crafting_actors[actor]~=nil and t-crafting_actors[actor]<=90;
end
local function known_combat(s)
    local l=s:lower();
    -- Routine combat narration; never apply to player chat or NPC prompts.
    local actor="^[%w%s%-%']+ ";
    if l:match(actor..'starts casting %S') or l:match(actor..'begins casting %S')
        or l:match(actor..'casts %S') or l:match(actor..'readies %S')
        or l:match(actor..'uses .+ on .+[%.!]?$')
        or l:match(actor..'is interrupted[%.!]?$')
        or l:match(actor..'resists the spell[%.!]?$') then return true end
    return l:match("^[%w%s%-']+'s ranged attack hits .+ for [%d,]+ points? of damage")
        or l:match("^[%w%s%-']+'s ranged attack scores a critical hit")
        or l:match("^[%w%s%-%']+ hits? .+ for [%d,]+ points? of damage")
        or l:match("^[%w%s%-%']+ takes? [%d,]+ points? of damage")
        or l:match("^[%w%s%-%']+ misses? [%w%s%-%']+[%.!]?$")
        or l:match("^[%w%s%-%']+ scores? a critical hit")
        or l:match("^[%w%s%-%']+ recovers? [%d,]+ hp");
end
-- Exact combat result forms, independent of generic message-mode classification.
local chain_names={light=true,darkness=true,gravitation=true,fragmentation=true,distortion=true,fusion=true,compression=true,liquefaction=true,induration=true,reverberation=true,transfixion=true,scission=true,detonation=true,impaction=true,['cosmic elucidation']=true,['radiance']=true,['umbra']=true};
local function chain_name(s)
    local name=s:lower():match('^skillchain:%s*([%a ]+)[%.!]?$');
    if name and chain_names[name] then return name end
end
local function damage_line(s)
    return s:lower():match("^[%w%s%-']+ takes? [%d,]+ points? of damage[%.!]?$")~=nil;
end
local recovered_status={bound=true,poisoned=true,paralyzed=true,silenced=true,blinded=true,asleep=true,petrified=true,stunned=true,slowed=true,weighted=true,charmed=true,amnesic=true,doomed=true,plagued=true,diseased=true,terrified=true};
-- Route these specific combat results even with ordinary combat notices disabled.
local function compact_kind(mode,s)
    if channels[mode] or mode==142 or mode==144 or mode==150 or mode==152 then return nil end
    local l=s:lower(); local actor="^[%w%s%-']+ ";
    if l:match("^[%w%s%-']+'s spikes deal [%d,]+ points? of damage to [%w%s%-']+[%.!]?$") then return 'battle' end
    if l:match(actor..'starts casting .+[%.!]$') or l:match(actor..'begins casting .+[%.!]$') or l:match(actor..'parries .+ attack with h[ie][sr] weapon[%.!]$') or l:match(actor.."parries .+'s attack with .+ weapon[%.!]$") then return 'battle' end
    if l:match("^[%w_%-]+'s [%w%s%-']+ effect wears off[%.!]?$") then return 'battle' end
    if chain_name(s) or l:match(actor.."attack is countered by .+%. .+ takes? [%d,]+ points? of damage[%.!]?$" )
        or l:match(actor..'is no longer afflicted with .+[%.!]$') then return 'battle' end
    local recovery=l:match(actor..'is no longer ([%a]+)[%.!]?$');
    if recovery and recovered_status[recovery] then return 'battle' end
    if l:match('^additional effect:%s*%S') or l:match(actor..'is afflicted with .+[%.!]$')
        or l:match(actor..'are afflicted with .+[%.!]$') or l:match(actor..'suffers from .+[%.!]$')
        or l:match('^no effect[%.!]?$') or l:match('^no effect on .+[%.!]$') or l:match(actor..'has no effect on .+[%.!]$')
        or l:match(actor..'has no effect[%.!]$') or l:match("^[%w%s%-']+'s ranged attack misses[%.!]$") then return 'battle' end
    if l:match(actor..'uses? .+[%.!]$') or l:match(actor..'readies .+[%.!]$') or l:match(actor..'ready .+[%.!]$') then return 'action' end
    -- Named damage results outside the older generic hit patterns: readable fallback,
    -- never synthesize an Impact packet or assume the packet overlay accepted it.
    if l:match(actor..'deals [%d,]+ points? of damage') or l:match(actor..'dealt [%d,]+ points? of damage')
        or l:match(actor..'deals .+ [%d,]+ points? of damage')
        or l:match(actor..'takes? [%d,]+ points? of damage') then
        if not known_combat(s) then return 'battle' end
    end
end
local function squad_notice(mode,s,k)
    if mode==142 or mode==144 or mode==150 or mode==152 or (channels[mode] and k~='system') then return false end
    local l=s:lower();
    return l:match('^camp set here%. your squad holds this spot')
        or l:match('^camp lifted%. your squad follows you again[%.!]?$')
        or l:match('^[%w_%-]+ pulls%. monsters level %d')
        or l:match('^pulls resume[%.!]?$')
        or l:match('^pulls paused %(the squad still holds camp%)[%.!]?$')
        or l:match('^your puller goes for .+ now %(up to level %d+, counted from the lowest level in your party%)[%.!]?$')
        or l:match('^%[followme%] holding camp: not following')
        or l:match('^%[followme%] following again[%.!]?$');
end
local function own_loot(mode,s)
    if channels[mode] or mode==142 or mode==144 or mode==150 or mode==152 then return false end
    local ok,p=pcall(GetPlayerEntity); if not ok or not p or type(p.Name)~='string' then return false end
    local actor=s:lower():match('^([%w_%-]+) obtains .+[%.!]$');
    return actor~=nil and actor==p.Name:lower();
end
local function casket_notice(mode,s)
    if channels[mode] or mode==142 or mode==144 or mode==150 or mode==152 then return false end
    return s:lower():match('^%.%.%.and it is a golden super casket!$')~=nil;
end
local function important_result(mode,s)
    local l=s:lower();
    if l:match('^%[engage%] no eligible enemy within [%d%.]+ yalms[%.!]?$') then return 'error' end
    if channels[mode] or mode==150 or mode==152 or mode==144 then return nil end
    if l:match("^[%w%s%-']+ defeats .+[%.!]$") or l:match('^you defeat .+[%.!]$') then return 'defeat' end
    if l:match('^the monster was concealing a treasure chest[%.!]?$') then return 'reward' end
    if l:match("^[%w%s%-']+'s ranged attack strikes true, pummeling .+ for [%d,]+ points? of damage[%.!]?$") then return 'ranged' end
end
local function classify(mode,s)
    if mode==150 or mode==151 or mode==152 then return 'story' end
    local k=channels[mode]; if k=='say' and s:match('^%[[%w_%-]+%]') then return 'system' end; if k then return k end
    local l=s:lower();
    if l:find('levels up',1,true) or l:find('level up',1,true) or l:find('attains level',1,true) or l:find('reaches level',1,true) then return 'level' end
    if mode==122 or mode==123 or mode==157 or l:find('not enough',1,true) or l:find('not have enough',1,true) or l:find('out of range',1,true) or l:find('unable to',1,true) or l:find('too far away',1,true) or l:find('cannot',1,true) or l:find('not ready',1,true) or l:find('wait longer',1,true) then return 'error' end
    if l:find('skill rises',1,true) or l:find('skill increases',1,true) or l:find('skill reaches',1,true) then return 'skill' end
    if l:find('experience point',1,true) or l:find('limit point',1,true) or l:find('obtains ',1,true) or l:find('you obtain ',1,true) or l:find('treasure pool',1,true) or l:find('you find ',1,true) or l:find('skill rises',1,true) or l:find('skill increases',1,true) then return 'reward' end
    if l:find('quest',1,true) or l:find('mission',1,true) or l:find('key item',1,true) then return 'quest' end
    if l:find('effect of ',1,true) or l:find('wears off',1,true) or l:find('readies ',1,true) or l:find('is paralyzed',1,true) or l:find('is poisoned',1,true) or l:find('is silenced',1,true) or l:find('you are ',1,true) or l:find('you fall',1,true) then return 'status' end
    if known_combat(s) then return 'combat' end
    if (mode>=20 and mode<=44) or (mode>=50 and mode<=69) or (mode>=100 and mode<=114) or (mode>=162 and mode<=189) or mode==191 then return 'combat' end
    return 'system'
end
local function speaker(s)
    local n,t=s:match('^%(([^)]+)%)%s*(.+)$'); if not n then n,t=s:match('^<([^>]+)>%s*(.+)$') end
    if not n then n,t=s:match('^([%w_%-]+)%s*:%s*(.+)$') end
    if not n then n,t=s:match('^([%w_%-]+)%s*>>%s*(.+)$') end
    if not n then n,t=s:match('^([%w_%-]+)%s+%[?[%w]+%]?%s*:%s*(.+)$') end
    return n,t or s;
end
local function lane(k) if k=='xp' then return 'xp' elseif k=='squad' then return 'squad' elseif k=='action' or k=='battle' then return 'battle' elseif k=='shout' or k=='level' or k=='defeat' then return 'top' elseif k=='party' then return 'party' elseif k=='say' or k=='emote' then return 'speech' else return 'notice' end end
-- Same read-only menu signature used by Aether; no dependence on shared Lua globals.
local menuSig=0; local menuNext=0; local menuCovered=false; local deferred={}; local xpDisplay={};
local quietMenus={playermo=true,magic=true,ability=true,abimenu=true,abiselec=true,mgcmenu=true,magselec=true,commenu=true,comgenre=true,iuse=true,muse=true,ause=true,ut_menu=true,subwindo=true,menuwind=true,socialme=true,inventor=true,bank=true,equip=true,inspect=true,persona=true,profile=true,joblevel=true,masterle=true,level=true,btlskill=true,mgcskill=true,trdskill=true,statcom2=true,shop=true,money=true,evitem=true,merit1=true,configwi=true,searchma=true,region=true,mogcont=true,cmbmenu=true,trade=true,handover=true,moneyctr=true,iteminfo=true,bankmenu=true,mnstorag=true,storage=true,mogpost=true,itmsortw=true,itmsort2=true,sortyn=true,itemctrl=true,auclist=true,auc3=true,aucyn=true};
local function initMenu()
    local ok,v=pcall(function() return ashita.memory.find('FFXiMain.dll',0,'8B480C85C974??8B510885D274??3B05',16,0) end);
    menuSig=ok and tonumber(v) or 0; menuSig=menuSig or 0;
end
local function inBattle() local ok,p=pcall(GetPlayerEntity); return ok and p and tonumber(p.StatusServer)==1 end
local function menuQuiet(t)
    if inBattle() then return false end
    if t<menuNext then return menuCovered end; menuNext=t+.10;
    local ok,id=pcall(function()
        if menuSig<0x10000 then return nil end
        local pp=ashita.memory.read_uint32(menuSig); if not pp or pp<0x10000 then return nil end
        local obj=ashita.memory.read_uint32(pp); if not obj or obj<0x10000 then return nil end
        local h=ashita.memory.read_uint32(obj+4); if not h or h<0x10000 then return nil end
        local name=ashita.memory.read_string(h+0x46,16); if type(name)~='string' then return nil end
        return name:gsub('%z',''):lower():match('(%S+)%s*$');
    end);
    menuCovered=ok and quietMenus[id]==true or false; return menuCovered;
end
local function transient(a) return lane(a.kind)=='battle' or a.kind=='combat' or a.kind=='status' end
local function freshPopup(a) return transient(a) or a.kind=='defeat' or a.kind=='reward' or a.kind=='skill' end
local function popupAge(a,t) return t-(a.receivedAt or a.time) end
local function popupLimit(a) return a.kind=='xp' and math.huge or (freshPopup(a) and 3 or 4) end
local function queueNotice(a)
    if a.firstDraw then return end
    for _,v in ipairs(deferred) do if v==a then return end end
    a.firstQueuedAt=a.firstQueuedAt or a.time;
    if popupAge(a,now())>popupLimit(a) then  return end
    if transient(a) then
        if now()-a.firstQueuedAt>1.5 then return end
        for i=#deferred,1,-1 do if transient(deferred[i]) then table.remove(deferred,i) end end
    end
    -- Keep original lines in session history; cap pending popups to avoid an endless backlog.
    if #deferred>=24 then local ix=nil; for i,v in ipairs(deferred) do if v.kind~='xp' then ix=ix or i; if transient(v) then ix=i; break end end end; if ix then table.remove(deferred,ix) elseif a.kind~='xp' then return end end
    if a.kind=='xp' then local i=1; while deferred[i] and deferred[i].kind=='xp' do i=i+1 end; table.insert(deferred,i,a) else deferred[#deferred+1]=a end;
end
-- Batch only reward and skill popups; history keeps the original events.
local function batchable(a) return a.kind=='reward' or a.kind=='skill' end
local function combineBatch(a,list)
    if not batchable(a) then return false end
    local last=list[#list];
    if not last or last.kind~=a.kind or not last.batchCount or last.batchCount>=3 or a.time-(last.batchLast or last.time)>.30 then return false end
    local content=last.display or last.text;
    if #content+#a.text+1>205 then return false end
    last.display=content..'\n'..a.text; last.batchCount=last.batchCount+1; last.batchLast=a.time;
    return true;
end
local playtime=assert(loadfile(addon.path..'\\playtime.lua'))(); local playRecord=playtime.new()
local record=assert(loadfile(addon.path..'\\adventure_record.lua'))(); local life=record.new(AshitaCore:GetInstallPath()); local tab=1; local tabs={'Overview','Combat','Progress','Exploration','Rewards','History'}; local ledger={}; local ledgerPage=1; local pageSize=4
local function resetLedger()
    ledger={xp=0,lp=0,gil=0,rewards=0,learned=0,levels=0,notices=0,zones={},zoneCount=0,kinds={}}; ledgerPage=1
end
resetLedger()
local progressAt=-100; local progressOwner=nil; local progressSnapshot=nil
local function journalProgress()
    local t=now(); if progressOwner~=life.owner or t-progressAt>=2 then progressOwner=life.owner; progressAt=t; progressSnapshot=record.progress(life,tostring((GetPlayerEntity() or {}).Name or '')) end; return progressSnapshot
end
local function characterOverview()
    local ok,v=pcall(function() local p=AshitaCore:GetMemoryManager():GetParty(); local jobs={'WAR','MNK','WHM','BLM','RDM','THF','PLD','DRK','BST','BRD','RNG','SAM','NIN','DRG','SMN','BLU','COR','PUP','DNC','SCH','GEO','RUN'}; local function job(id) return jobs[tonumber(id)] or '—' end; return job(p:GetMemberMainJob(0))..' Lv.'..p:GetMemberMainJobLevel(0)..' / '..job(p:GetMemberSubJob(0))..' Lv.'..p:GetMemberSubJobLevel(0)..'   HP '..p:GetMemberHP(0)..'   MP '..p:GetMemberMP(0) end); return ok and v or 'Character stats not available'
end
local ledgerCheckedAt=-100; local ledgerCachedId=nil
local function ledgerSync()
    local t=now(); if t-ledgerCheckedAt<.15 then return ledgerCachedId end; ledgerCheckedAt=t
    local old=playRecord.owner; local id=playtime.sync(playRecord,now())
    if old~=id then resetLedger(); history={}; confirmClear=false end
    local z; if id then local ok,v=pcall(function() return AshitaCore:GetMemoryManager():GetParty():GetMemberZone(0) end); z=ok and tonumber(v) or nil; if z and z>0 and not ledger.zones[z] then ledger.zones[z]=true; ledger.zoneCount=ledger.zoneCount+1 end end; record.sync(life,id,now(),z)
    ledgerCachedId=id; return id
end
local function ledgerRecord(a)
    if a.demo or not ledgerSync() then return end
    record.add(life,'notices'); ledger.notices=ledger.notices+1; ledger.kinds[a.kind]=(ledger.kinds[a.kind] or 0)+1
    local raw=tostring(a.raw or '')
    if a.kind=='xp' then local amount,kind=raw:match('^%+([%d,]+) (%u+)'); local n=amount and tonumber((amount:gsub(',',''))); if n and (kind=='XP' or kind=='LP') then local k=kind:lower(); ledger[k]=ledger[k]+n; record.add(life,k,n) end
    elseif a.kind=='reward' or a.kind=='learn' or a.kind=='level' then
        local k=({reward='rewards',learn='learned',level='levels'})[a.kind]; ledger[k]=ledger[k]+1; record.add(life,k)
        if a.kind=='reward' then local low=raw:lower(); local n=low:match('^you obtain ([%d,]+) gil[%.!]$') or low:match('^you receive ([%d,]+) gil[%.!]$'); if n then local value=tonumber((n:gsub(',',''))) or 0; ledger.gil=ledger.gil+value; record.add(life,'gil',value) end end
    end
end
local function push(k,s,mode,hold)
    local n,t=speaker(s); if k=='emote' and not n then n,t=s:match('^([%w_%-]+)%s+(.+)$'); t=t or s end; if internal(s) or (t and internal(t)) then return end; if lane(k)~='speech' and k~='party' and k~='shout' then n=nil; t=s end
    serial=serial+1; local a={id=serial,kind=k,text=t,name=n,raw=s,mode=mode,time=now(),stamp=os.date('%H:%M:%S'),demo=demoRecording};
    a.receivedAt=a.time;
    pcall(ledgerRecord,a); history[#history+1]=a; if #history>600 then table.remove(history,1) end
    local compact_battle=k=='action' or k=='battle';
    local personal_status=k=='status' and (s:lower():match('^you are ') or s:lower():match('^you fall ') or s:lower():match('^you cannot '));
    if fault or not cfg.enabled or (compact_battle and cfg.compact==false) or k=='story' or (k=='combat' and not cfg.combat) or (k=='system' and not cfg.system and mode~=0) or (k=='status' and not cfg.status and not personal_status) or (k=='emote' and not cfg.emotes) then return end
    if not compact_battle and not cfg.status and not personal_status and noisy_status(s) and k~='say' and k~='party' and k~='shout' and k~='tell' then return end
    a.duration=math.min(20,math.max(cfg.seconds,#s/22+1.5)+(k=='shout' and 2 or 0));
    if transient(a) then a.duration=math.min(3,math.max(1.8,#s/65+0.8)) end
    if batchable(a) then
        -- Separate presentation from the immutable history entry.
        local popup={}; for key,value in pairs(a) do popup[key]=value end; a=popup;
        a.batchCount=1; a.batchLast=a.time; a.duration=2.2;
        if not combineBatch(a,deferred) then queueNotice(a) end;
        return true;
    end
    if k=='defeat' then
        a.duration=1.8;
        for i=#deferred,1,-1 do if deferred[i].kind=='defeat' or transient(deferred[i]) then table.remove(deferred,i) end end
        for i=#active,1,-1 do if active[i].kind=='defeat' or transient(active[i]) then table.remove(active,i) end end
    end
    if k=='xp' then
        a.duration=math.max(4,a.duration); a.time=now();
        xpDisplay[#xpDisplay+1]=a;  return true
    end
    if hold or menuQuiet(now()) then queueNotice(a); return true end
    local l=lane(k); local count=0; for i=#active,1,-1 do local v=active[i]; if lane(v.kind)==l then
        if v.kind==k and v.raw==s and k~='xp' then return true end
        if l=='speech' and n and v.name==n then table.remove(active,i) else count=count+1; if count>=1 then table.remove(active,i) end end
    end end
    active[#active+1]=a; return true;
end
local function player_status()
    local ok,p=pcall(GetPlayerEntity); if ok and p then return tonumber(p.StatusServer) end
end
local function event_status() return player_status()==4 end
-- One reward packet and its corresponding chat line are two views of one award.
-- Match one-to-one across sources only; consecutive identical awards still count.
local xp_recent={};
local function xp_notice(amount,kind,source,chain)
    if not amount or amount<=0 or amount>100000000 then return false end
    local t=now(); local found;
    for i=#xp_recent,1,-1 do if t-xp_recent[i].time>2 then table.remove(xp_recent,i) end end
    for i,v in ipairs(xp_recent) do if v.source~=source and v.amount==amount and v.kind==kind then found=i; break end end
    if found then
        local prior=table.remove(xp_recent,found);
        if chain and chain>0 and prior.notice then
            local a=prior.notice; local display='+'..tostring(amount)..' '..kind..'  |  Chain '..chain;
            a.text=display; a.raw=display;
        end
        return true
    end
    local label=kind=='LP' and 'LP' or 'XP';
    local display=('+'..tostring(amount)..' '..label)..(chain and chain>0 and ('  |  Chain '..chain) or '');
    if not push('xp',display,131) then return false end
    xp_recent[#xp_recent+1]={source=source,amount=amount,kind=kind,time=t,notice=xpDisplay[#xpDisplay]};
    if #xp_recent>32 then table.remove(xp_recent,1) end
    return true;
end
local function xp_text_receipt(s,actor)
    local l=s:lower(); local chain,body=l:match('^exp chain #(%d+)!%s*(.+)$');
    if not chain then chain,body=l:match('^limit chain #(%d+)!%s*(.+)$') end
    l=body or l;
    local who,amount,kind=l:match('^([%w_%-]+) gains? ([%d,]+) (%a+) points?[%.!]$');
    if who and (who=='you' or who==actor) and (kind=='experience' or kind=='limit') then
        return tonumber((amount:gsub(',',''))),kind=='limit' and 'LP' or 'XP',tonumber(chain)
    end
end
local function u16(s,o) local a,b=s:byte(o+1,o+2); return a+b*256 end
local function u32(s,o) return u16(s,o)+u16(s,o+2)*65536 end
local function xp_packet(e)
    if not cfg.enabled or fault or e.injected or e.id~=0x02D then return end
    local d=e.data_modified or e.data; if type(d)~='string' or #d<28 then return end
    local msg=bit.band(u16(d,24),0x7fff);
    local kind=(msg==8 or msg==105) and 'XP' or (msg==371 or msg==372) and 'LP' or nil;
    if not kind then return end
    local p=GetPlayerEntity(); if not p or tonumber(p.ServerId)~=u32(d,4) or u32(d,4)==0 then return end
    xp_notice(u32(d,16),kind,'packet',(msg==105 or msg==372) and u32(d,20) or nil);
end
local conquest_pending={};
local function conquest_notice(mode,s,raw)
    if channels[mode] then return false end
    local l=s:lower();
    if l~="you've received your nation's signet." and l~="you have received your nation's signet."
        and l~="you are now taking part in your nation's conquest campaign!" then return false end
    local plain=raw:gsub('[\030\031].',''):gsub('%z+$',''):gsub('\1271$',''):gsub('[\007\010\013]','');
    return not plain:find('[%z\001-\031\127]');
end
local function flush_conquest()
    if #conquest_pending==0 then return end
    local lines=conquest_pending; conquest_pending={};
    -- One combined notice prevents the second line replacing the first in Echo's notice lane.
    push('reward',table.concat(lines,'\n'),0);
end
local render_ready=false;
local pending_chain, pending_region;
local trace_known=false;
-- Forever uses system-style text that can arrive in protected story categories.
-- Recognize only complete, distinctive non-interactive messages, before the
-- broad story-mode return. Never generalize this to other story or player chat.
local function plain_notice(raw)
    local plain=raw:gsub('[\030\031].',''):gsub('%z+$',''):gsub('[\007\010\013]','');
    return not plain:find('[%z\001-\031\127]');
end
local function exact_notice(mode,s)
    local l=s:lower();
    local header=l:match('^[-= ]+systemmessage%s*[-= ]+$');
    local body=s:match('^[-= ]+[Ss][Yy][Ss][Tt][Ee][Mm][Mm][Ee][Ss][Ss][Aa][Gg][Ee]%s*[-= ]+%s*(.+)$');
    -- A named player message cannot match these anchored forms. Still protect
    -- player channels entirely except explicit server header / followme output.
    local follow=l:match('^%[followme%] ');
    if (channels[mode] or mode==142) and not body and not header and not follow then return end
    if header then return 'header',s end
    if body then s=body; l=s:lower() end
    if body and mode==200 then
        -- Complete server warning; retain the corrective instruction in Echo and history.
        if l:match([[^squad: [%w_%-]+'s rule set has no weapon skill rule, so it uses no weapon skills%. in gambits, open the set and press "add weapon skill rules"%.$]]) then return 'error',s end
        if l:match('^saved: %[%d+%] [%w_%-]+ %a+%d+/%a+%d+ .+ %(dismiss and call them again to apply%)$')
            or l:match('^[%w_%-]+ %(%a+%) now follows rule set %d+, .+%. call it again to apply %(apply now%)%.$')
            or l:match('^the squad gets its own .+ and you keep yours%.$')
            or l=='your squad waits outside town. they rejoin you when you leave (no call timer).'
            or l=='camp lifted: you left the area. your squad follows you again.'
            or l=='use the squad tab in the launcher, or !squad equip, to dress your squad.' then return 'squad',s end
    end
    -- Exact informational acknowledgements; retain existing prompt safeguards.
    if body and mode==200 then
        if l:match('^[%w_%-]+ stands behind the monster in a fight%.$')
            or l:match('^[%w_%-]+ stands right behind the monster, on your side of it, in a fight %(your trick attack partner: stand behind the monster%)%.$')
            or l:match('^[%w_%-]+ stays next to you in a fight, not by the monster %(a melee mate only swings when the monster is in its reach from there%)%.$')
            or l:match('^you pull%. bring them back within %d+ yalms of camp and the squad joins in%.$') then return 'squad',s end
    end
    if not channels[mode] and mode~=142 and mode~=144 and mode~=150 and mode~=151 and mode~=152 then
        if l:match('^%[recruit%] [%w_%-]+ plays at your level %(%d+%) while it is with you%.$') then return 'squad',s end
        if l:match('^page exp for your squad: [%w_, %d%-]+%.$') then return 'reward',s end
        if l=='you have registered a new home point!' or l=='you are now able to teleport here from any other home point.' then return 'reward',s end
        if l:match('^%d+ hp drained from [%w_%-]+%.$') then return 'battle',s end
        if l:match('^executing shutdown in %d+ seconds%.$') or l:match('^executing shutdown in %d+ seconds%. cancel healing to remain logged in%.$') or l=='cancel healing to remain logged in.' then return 'error',s end
    end
    if follow and l:match('^%[followme%] profile auto applied to %a+ %(%d+ rows?%)$') then return 'squad',s end
    if l:match('^camp set here%. your squad holds this spot')
        or l:match('^camp lifted%. your squad follows you again[%.!]?$')
        or l:match('^[%w_%-]+ pulls%. monsters level %d')
        or l:match('^pulls resume[%.!]?$')
        or l:match('^pulls paused %(the squad still holds camp%)[%.!]?$')
        or l:match('^your puller goes for .+ now %(up to level %d+, counted from the lowest level in your party%)[%.!]?$')
        or l:match('^%[followme%] holding camp: not following')
        or l:match('^%[followme%] following again[%.!]?$')
        or l:match('^[%w_%-]+ is already with you[%.!]$')
        or l:match('^[%w_%-]+ comes back at level %d+[%.!]$') then return 'squad',s end
    if l:match('^tetra master: you found a card in the casket: .+!$') then return 'reward',s end
    if l:match("^the [%w%s%-']+ falls to the ground[%.!]$") then return 'battle',s end
end
-- Only distinctive, complete combat strings bypass story-mode routing.
-- The same menu/control checks apply to these as to squad notices.
local function early_combat(mode,s,prior)
    if channels[mode] then return end
    local l=s:lower(); local actor="^[%w%s%-']+ ";
    if l:match("^[%w%s%-']+'s spikes deal [%d,]+ points? of damage to [%w%s%-']+[%.!]?$") then return 'battle' end
    if chain_name(s) then return 'chain' end
    if prior and now()-prior.time<=2 and damage_line(s) then return 'chain_damage' end
    if l:match("^[%w_%-]+'s [%w%s%-']+ effect wears off[%.!]$")
        or l:match(actor..'starts casting .+[%.!]$')
        or l:match(actor..'begins casting .+[%.!]$') then return 'battle' end
end
local function region_part(mode,s,prior)
    if channels[mode] then return end
    local l=s:lower();
    if l=='regional influence:' then return 'region_start' end
    if not prior or now()-prior.time>2 then return end
    local nation,rank=l:match("^([%a%s']+)%s+%-%s+(%a+)$");
    if nation and (nation=="san d'oria" or nation=='bastok' or nation=='windurst')
        and (rank=='minor' or rank=='major' or rank=='dominant' or rank=='none' or rank=='moderate')
        and not prior.seen[nation] then return 'region_line',nation end
end
local function on_text(e)
    if not cfg.enabled or fault or type(e.message)~='string' then return end
    local mode=bit.band(tonumber(e.mode) or 0,255); local s=clean(e.message); if s=='' then return end
    -- Check before classification/queuing, including when another addon already
    -- marked the event blocked. Do not consume or rewrite the server response.
    local _,body=speaker(s);
    if forever_wire(s) or forever_wire(body) then return end
    if type(e.message_modified)=='string' and e.message_modified~=e.message then
        local modified=clean(e.message_modified); local _,m_body=speaker(modified);
        if forever_wire(modified) or forever_wire(m_body) then return end
    end
    local st=player_status();
    -- Exact personal XP receipt before any combat/menu routing.
    if not e.injected and not channels[mode] then
        local ok,p=pcall(GetPlayerEntity); local actor=ok and p and p.Name and p.Name:lower() or '';
        local amount,kind,chain=xp_text_receipt(s,actor);
        if amount then
            local shown=xp_notice(amount,kind,'text',chain);
            if shown and render_ready and cfg.hide then e.blocked=true end; return
        end
    end
    -- Complete, distinctive receipts only. Field manual interactive pages remain native.
    if not e.blocked and render_ready and st~=nil and st~=4 and not history_open[1] and not options_open[1] and not channels[mode] then
        local msg=s:gsub('^[-= ]+[Ss]ystem[Mm]essage%s*[-= ]+%s*',''); local l=msg:lower(); local k
        if l=='your trusts and squad mates have been dismissed.' or l=='your squad breaks off.' or l=='pulling starts.' or l:match('^your party has room for %d+ more, so .+ stay home%.') then k='squad'
        elseif l:match('^[%w_%-]+ was defeated by [%w %-]+%.$') then k='defeat'
        elseif l:match('^you do not meet the requirements to obtain the .+%.$') then k='error'
        elseif l:match('^the lock.s combination is %d+%.$') then k='quest'
        elseif l:match('^total time played is: %d+ days?, %d+ hours?, %d+ minutes? and %d+ seconds?%.$') then k='squad'
        elseif l=='training regime canceled.' or l=='training regime cancelled.' then k='quest' end
        if k then local shown=push(k,msg,mode); if shown and cfg.hide then e.blocked=true end; return end
    end
    -- Exact recruitment receipts may carry terminal control tokens or arrive in story modes.
    -- Never match named speech, wire records, or arbitrary system messages.
    local recruitName,recruitAction=s:match('^%[Recruit%]%s+([%w_%-]+)%s+(.+)$');
    if recruitName and (recruitAction=='is with you already.' or recruitAction=='goes home.' or recruitAction=='is on the way.' or recruitAction=='joined your party.')
        and not e.blocked and not history_open[1] and not options_open[1]
        and (not channels[mode] or e.injected) then
        if render_ready and st~=nil and st~=4 then
            local shown=push('squad',s,mode,true);
            if shown and cfg.hide then e.blocked=true end
        end
        return
    end
    -- Dec18: narrowly route complete informational lines, not command/help output.
    -- Strip only the known terminal display marker; preserve interactive controls.
    if not e.blocked and render_ready and not history_open[1] and not options_open[1]
        and st~=nil and st~=4 then
        local raw=e.message:gsub('%z+$',''):gsub('\1271$','');
        local l=clean(raw):lower(); local kind;
        if plain_notice(raw) and not raw:find('[\007\010\013]') then
            if (not channels[mode] or (mode==1 and e.injected)) and mode~=142 and mode~=144 and mode~=150 and mode~=152 then
                local recruit=l:match('^%[recruit%] [%w_%-]+ (.+)$');
                if recruit=='is with you already.' or recruit=='goes home.' or recruit=='is on the way.' or recruit=='joined your party.' then kind='squad' end
                if not e.injected then
                    local ok,p=pcall(GetPlayerEntity); local actor=ok and p and type(p.Name)=='string' and p.Name:lower();
                    local who=l:match("^([%w_%-]+)'s lot for .+: %d+ points%.$");
                    if actor and who==actor then kind='battle' end
                    if (mode==38 or mode==44) and l:match("^[%w_%-]+ was defeated by [%w %-'_]+%.$") then kind='defeat' end
                    if l:match('^total time played is: %d+ days?, %d+ hours?, %d+ minutes? and %d+ seconds?%.$') then kind='squad' end
                end
            end
            if kind then
                local shown=push(kind,clean(raw),mode);
                if shown and cfg.hide then e.blocked=true end
                return
            end
        end
    end
    -- Local diagnostics: only the exact known benign fallback format / sound path.
    -- Do not suppress genuine errors, player dialogue, or the server wire protocol.
    local low=s:lower();
    local diagnostic=low:match("^%[xirml%]%s+'[%w_%-]+' stays native: .+")
        or low=='assets/sounds/nearby_quest.wav';
    if diagnostic and (not channels[mode] or (mode==1 and e.injected)) then
        if cfg.hide then e.blocked=true end
        return
    end
    -- Confirmed personal receipts and squad toolbag unlocks. These are completed
    -- results, not a trade question. Accept the known coloured item format in
    -- mode 142 too (full mode can be 654); leave named NPC speech alone.
    local plain=s:gsub('^[-= ]+[Ss][Yy][Ss][Tt][Ee][Mm][Mm][Ee][Ss][Ss][Aa][Gg][Ee]%s*[-= ]+%s*','');
    local l=plain:lower();
    local bag=l:match('^toolbag .- is unlocked for your squad %(the one you gave is used up%)%.');
    local receipt=l:match('^you obtain [%d,]+ .+!$');
    local colored=e.message:find('\030\002',1,true) and e.message:find('\030\001',1,true);
    local protected=mode==142 or mode==144 or mode==150 or mode==152;
    if not e.injected and not channels[mode] and not e.message:find('\127[234567]')
        and (bag or (receipt and (not protected or colored))) then
        if not e.blocked and st~=nil and render_ready and not history_open[1] and not options_open[1] then
            local shown=push(bag and 'squad' or 'reward',plain,mode,true);
            if shown and cfg.hide then e.blocked=true end
        end
        return
    end
    -- A chain result is two consecutive chat lines. Merge only an immediately
    -- following damage line (within two seconds), never an unrelated later hit.
    local prior_chain=pending_chain; pending_chain=nil;
    local prior_region=pending_region; pending_region=nil;
    -- Trace 2026-12-13: mode 25 contains BOTH skillchain and damage in
    -- one event, with a literal 0x07 separator and terminal 0x7F 0x31.
    -- Match only the captured shape, not arbitrary combined combat or story.
    if (tonumber(e.mode)==25 or tonumber(e.mode)==20) and not e.injected then
        local head,body=e.message:match('^(Skillchain: [%a ]+%.)\007([^\007]+)\1271$');
        if head and chain_name(head) and body:lower():match("^[%w %-']+ takes [%d,]+ points? of damage%.$") then
            if not e.blocked and (st==0 or st==1) and render_ready and cfg.compact~=false
                and not history_open[1] and not options_open[1] then
                local shown=push('battle',head..'\n'..body,mode);
                if shown and cfg.hide then e.blocked=true end
            end
            return;
        end
    end
    -- Trace 0.1.1: party sleep (107) and pet evasion (114) are exact
    -- standalone combat events, with the normal terminal 0x7F/0x31 token.
    -- Keep this separate from the previously verified combat and squad paths.
    if not e.injected and (tonumber(e.mode)==107 or tonumber(e.mode)==114) then
        local body=e.message:match('^([%w %-]+ is asleep%.)\1271$');
        if tonumber(e.mode)==114 then body=e.message:match('^([%w %-]+ evades%.)\1271$') end
        if body then
            if not e.blocked and (st==0 or st==1) and render_ready and cfg.compact~=false
                and not history_open[1] and not options_open[1] then
                local shown=push('battle',body,mode);
                if shown and cfg.hide then e.blocked=true end
            end
            return;
        end
    end
    -- Trace 0.1.1: exact self/party shadow absorption (29/33) and enemy defeat (44).
    -- Do not loosen plain_notice or any shared combat / prompt rules.
    if not e.injected and (tonumber(e.mode)==29 or tonumber(e.mode)==33 or tonumber(e.mode)==44) then
        local body;
        if tonumber(e.mode)==29 or tonumber(e.mode)==33 then
            body=e.message:match("^(1 of [%w_%-]+'s shadows absorbs the damage and disappears%.)\1271$");
        else
            body=e.message:match("^(The [%w %-'_]+ falls to the ground%.)\1271$");
        end
        if body then
            if not e.blocked and (st==0 or st==1) and render_ready and cfg.compact~=false
                and not history_open[1] and not options_open[1] then
                local shown=push('battle',body,mode);
                if shown and cfg.hide then e.blocked=true end
            end
            return;
        end
    end
    -- Trace: combined pet counter / shadow absorption, exact mode 41.
    if tonumber(e.mode)==41 and not e.injected then
        local attacker,enemy,count,possessive=e.message:match("^([%w_%-]+)'s attack is countered by ([%w %-'_]+)%. (%d+) of ([%w %-'_]+)'s shadows absorbs the damage and disappears%.\1271$");
        if attacker and count=='1' and (possessive==attacker or possessive=='the '..attacker) then
            if not e.blocked and (st==0 or st==1) and render_ready and cfg.compact~=false
                and not history_open[1] and not options_open[1] then
                local shown=push('battle',e.message:sub(1,-3),mode);
                if shown and cfg.hide then e.blocked=true end
            end
            return;
        end
    end
    -- Trace 0.1.1: exact completed acid bolt quiver reward, full mode 654.
    -- Retain the general mode-142 dialogue and transaction protections.
    if tonumber(e.mode)==654 and not e.injected
        and e.message=='You obtain 99 \030\002acid bolts\030\001!\1271' then
        if not e.blocked and (st==0 or st==1) and render_ready
            and not history_open[1] and not options_open[1] then
            local shown=push('reward','You obtain 99 acid bolts!',mode);
            if shown and cfg.hide then e.blocked=true end
        end
        return;
    end
    -- Completed squad job changes: only server system notices, never wire records.
    if mode==200 and not e.injected and plain_notice(e.message) then
        local name,job,restored=s:match('^[-= ]+SystemMessage%s*[-= ]+%s*Squad: ([%w_%-]+) changed to (%u%u%u)%. Its (%u%u%u) settings restored%.$');
        if name and job==restored then
            if not e.blocked and st~=nil and st~=4 and render_ready and not history_open[1] and not options_open[1] then
                local shown=push('squad',name..' changed to '..job..'. Settings restored.',mode);
                if shown and cfg.hide then e.blocked=true end
            end
            return;
        end
    end
    -- Exact completed squad dismissal acknowledgement; keep it visible in Echo.
    if tonumber(e.mode)==16584 and not e.injected
        and e.message=='----== SystemMessage ==----\010Your trusts and squad mates have been dismissed.\010' then
        if not e.blocked and (st==0 or st==1) and render_ready
            and not history_open[1] and not options_open[1] then
            local shown=push('squad','Your trusts and squad mates have been dismissed.',mode);
            if shown and cfg.hide then e.blocked=true end
        end
        return;
    end
    -- Trace 0.1.1: completed Tetra Master monster-drop reward, full mode 16584.
    -- Require the server header and a complete single-line card receipt.
    if tonumber(e.mode)==16584 and not e.injected then
        local body=e.message:match("^%-%-%-%-== SystemMessage ==%-%-%-%-\010(Tetra Master: you found a card on [%w %-'_]+: [%w %-'_]+ %([%w]+, [%a ]+%)!)\010$");
        if body then
            if not e.blocked and (st==0 or st==1) and render_ready
                and not history_open[1] and not options_open[1] then
                local shown=push('reward',body,mode);
                if shown and cfg.hide then e.blocked=true end
            end
            return;
        end
    end
    -- Trace 0.1.1: mode 209 countdown is a complete non-interactive notice.
    -- Route only the captured format; keep other timer and menu text native.
    if tonumber(e.mode)==209 and not e.injected then
        local body=e.message:match('^(Time left: %(%d+:%d%d:%d%d%))\1271$');
        if body then
            if not e.blocked and (st==0 or st==1) and render_ready
                and not history_open[1] and not options_open[1] then
                local shown=push('squad',body,mode);
                if shown and cfg.hide then e.blocked=true end
            end
            return;
        end
    end
    -- Screenshot-confirmed native zone banner and own defeat wording.
    -- Full mode may vary across zoning/death; keep exact text checks, exclude
    -- player and protected NPC channels, and never match prompts/receipts.
    local non_dialogue=not channels[mode] and mode~=142 and mode~=144 and mode~=150 and mode~=151 and mode~=152;
    if non_dialogue then
        local raw=e.message:gsub('[\030\031].',''):gsub('\1271$',''):gsub('%z+$','');
        if mode==0 and not e.injected and raw:match("^=== Area: [%w %-'%.]+ ===$") then
            -- Area banners can arrive while dead, zoning, or in an event.
            -- This exact informational banner does not control menus.
            if cfg.hide and not e.blocked and not history_open[1] and not options_open[1] then e.blocked=true end
            return;
        end
        if not e.injected then
            local victim,enemy=raw:match("^([%w_%-]+) was defeated by ([%w %-'_]+)%.$");
            if victim then
                local ok,p=pcall(GetPlayerEntity);
                local name=ok and p and p.Name;
                if type(name)=='string' and name:lower()==victim:lower() then
                    if not e.blocked and render_ready and not history_open[1] and not options_open[1] then
                        local shown=push('defeat',raw,mode);
                        if shown and cfg.hide then e.blocked=true end
                    end
                    return;
                end
            end
        end
    end
    -- Screenshot-observed inventory notifications. Only complete informational
    -- lines, no player/NPC messages, interactive controls or unknown event state.
    -- A bare "X lost." is ambiguous: require the game's colored item token.
    if non_dialogue and not e.injected and not e.blocked and (st==0 or st==1)
        and render_ready and not history_open[1] and not options_open[1] then
        local raw=e.message:gsub('%z+$',''):gsub('\1271$','');
        if not raw:find('[\007\010\013]') and plain_notice(raw) then
            local l=s:lower(); local k;
            if l:match('^you throw away .+%.$') then k='reward'
            elseif l:match('^you do not meet the requirements to obtain .+%.$') then k='error'
            elseif raw:gsub('^\031y',''):match('^\030\002[^\030\031\127]+\030\001 lost%.$') then k='error' end
            if k then
                local shown=push(k,s,mode); if shown and cfg.hide then e.blocked=true end; return
            end
        end
    end
    -- Completed shop transactions only, never offers, AH bids, or choices.
    -- Raw mode 121 and colored item text are confirmed in the supplied logs.
    if mode==121 and not e.injected and st~=nil and st~=4 and not history_open[1] and not options_open[1] and not e.blocked then
        local l=s:lower();
        if (l:match('^you sell .+ to the shop%.$') or l:match('^you buy .+ for [%d,]+ gil%.$'))
            and not e.message:find('\127[234567]') then
            local shown=push('reward',s,mode); if shown and render_ready and cfg.hide then e.blocked=true end; return
        end
    end
    -- Match only personal progression, not player/NPC dialogue or menu prompts.
    if non_dialogue and not e.injected and st~=nil and st~=4 and not history_open[1] and not options_open[1]
        and (s:lower():find('experience point',1,true) or s:lower():find('limit point',1,true) or s:lower():find(' learn',1,true) or s:lower():find(' level',1,true)) then
        local l=s:lower(); local ok,p=pcall(GetPlayerEntity); local actor=ok and p and p.Name and p.Name:lower() or '';
        local who,amount,kind=l:match('^([%w_%-]+) gains? ([%d,]+) (%a+) points?[%.!]$');
        if who and (who=='you' or who==actor) and (kind=='experience' or kind=='limit') then
            local shown=xp_notice(tonumber((amount:gsub(',',''))),kind=='limit' and 'LP' or 'XP','text');
            if shown and render_ready and cfg.hide then e.blocked=true end; return
        end
        local who2,learn=l:match('^([%w_%-]+) learns? (.+)[%.!]$');
        local who3,level=l:match('^([%w_%-]+) attains? level (%d+)[%.!]$');
        if not who3 then who3,level=l:match('^([%w_%-]+) reaches? level (%d+)[%.!]$') end
        if not who3 then who3,level=l:match('^([%w_%-]+) levels? up[!.] level (%d+)[%.!]$') end
        local own=function(w) return w and (w=='you' or w==actor) end;
        local k=own(who2) and 'learn' or own(who3) and 'level' or nil;
        if k and not e.blocked then
            local shown=push(k,s,mode); if shown and render_ready and cfg.hide then e.blocked=true end; return
        end
    end
    local chain=chain_name(s);
    local exact,notice=exact_notice(mode,s);
    local combat=early_combat(mode,s,prior_chain);
    local region,nation=region_part(mode,s,prior_region);
    local candidate=exact or combat or region;
    local ready_context=not e.blocked and st~=nil and st~=4 and not history_open[1] and not options_open[1];
    local safe=ready_context and plain_notice(e.message);
    -- Ordinary combat must go through the pre-0.3.14 handler below, even
    -- when the raw line contains formatting. Mode 151 is also supported by
    -- that handler outside events. Only otherwise-protected modes need the
    -- strict plain-text exception. A failed exception must never intercept
    -- the ordinary path.
    local protected_mode=mode==142 or mode==144 or mode==150 or mode==152;
    local prompt=e.message:find('\127[1234567]')~=nil;
    local combat_safe=protected_mode and safe and not prompt;
    if trace_known then
        local guessed=candidate or exact_notice(0,s) or early_combat(0,s,prior_chain) or region_part(0,s,prior_region) or compact_kind(0,s);
        if guessed then
            local controls={}; for c in e.message:gmatch('[%z\001-\031\127].?') do
                controls[#controls+1]=(c:gsub('.',function(b) return ('%02X'):format(b:byte()) end));
                if #controls>=12 then break end
            end
            print(('[Echo trace] mode=%d status=%s kind=%s plain=%s prompt=%s ready=%s blocked=%s hide=%s compact=%s codes=%s'):format(mode,tostring(st),guessed,tostring(plain_notice(e.message)),tostring(prompt),tostring(render_ready),tostring(e.blocked),tostring(cfg.hide),tostring(cfg.compact),table.concat(controls,',')))
        end
    end
    if exact then
        if not safe then return end
        if exact=='header' then
            if cfg.hide and render_ready then e.blocked=true end
            return
        end
        local shown=push(exact,notice,mode);
        if shown and render_ready and cfg.hide then e.blocked=true end
        return
    end
    if combat and cfg.compact~=false and combat_safe then
        local display=combat=='chain_damage' and (prior_chain.text..'\n'..s) or s;
        local shown=push('battle',display,mode);
        if shown and render_ready then
            if combat=='chain' then pending_chain={text=s,time=now()} end
            if cfg.hide then e.blocked=true end
        end
        return
    end
    if combat and protected_mode then return end
    if region then
        if not safe then return end
        -- Keep the four-line report together, without filtering unrelated
        -- nation text. If the next line is not a matching report row, fail open.
        local report=region=='region_start' and {text=s,time=now(),seen={}} or prior_region;
        if region=='region_line' then report.text=report.text..'\n'..s; report.seen[nation]=true end
        local shown=push('squad',report.text,mode);
        if shown and render_ready then
            if not (report.seen["san d'oria"] and report.seen.bastok and report.seen.windurst) then pending_region=report end
            if cfg.hide then e.blocked=true end
        end
        return
    end
    -- Named mode 142 NPC dialogue belongs to Chronicle; never classify its words as errors.
    -- Keep the native message intact (including interactive prompts).
    if mode==142 then
        local raw=e.message:gsub('\127[456][\001-\006]',''):gsub('\127[1234567]',''):gsub('[\030\031].',''):gsub('[%z\001-\031\127]','');
        local name=raw:match('^([^\r\n:]+):%s*%S');
        if name then name=name:gsub('^%s+',''):gsub('%s+$',''); end
        if name and #name>0 and #name<=48 then push('story',s,mode); return; end
    end
    local k=classify(mode,s);
    if conquest_notice(mode,s,e.message) and st~=nil and (st==0 or st==4)
        and not history_open[1] and not options_open[1] and cfg.hide and not e.blocked then
        if #conquest_pending>=4 then return end -- fail open instead of dropping a queued result
        conquest_pending[#conquest_pending+1]=s;
        e.blocked=true;
        return;
    end
    -- Story/choice messages belong to Chronicle and the game, never to Echo's filter.
    if mode==150 or mode==152 or mode==144 or (mode==151 and st==4) then push('story',s,mode); return end
    if mode==151 then k='system' end
    -- Known non-interactive squad messages have their own lane. Unknown system
    -- text remains subject to the existing rules; do not swallow all mode 151.
    local lower=s:lower();
    if lower=='obtain this item?' then return end
    local special;
    if squad_notice(mode,s,k) then special='squad'
    elseif not transaction(s) and (own_loot(mode,s) or casket_notice(mode,s)) then special='reward' end
    if special then
        if e.blocked then return end
        -- For actual events/menus retain native text; no assumptions about control codes.
        if st==nil or st==4 or history_open[1] or options_open[1] then return end
        local shown=push(special,s,mode);
        if shown and render_ready and cfg.hide then e.blocked=true end
        return
    end
    local important=important_result(mode,s); if important then k=important end
    local is_zone=(not channels[mode] or k=='system') and zone_notice(s);
    local is_internal=internal(s) or (function() local _,t=speaker(s); return t and internal(t) end)();
    if is_zone or is_internal then
        if cfg.hide and not e.blocked and st~=nil and st~=4 then e.blocked=true end
        return
    end
    local purchase=(not channels[mode] or k=='system') and transaction(s);
    local receipt=(not channels[mode] or k=='system') and (s:lower():match('^you obtain ') or s:lower():match('^you receive '));
    if not purchase and not receipt and other_crafting(mode,s,k) then
        if cfg.hide and not e.blocked and st~=nil and st~=4 and not history_open[1] and not options_open[1] then e.blocked=true end
        return;
    end
    if purchase then k=(k=='error') and 'error' or 'reward' end
    local battle=(not purchase and not receipt and not important) and compact_kind(mode,s);
    local safe_compact=not channels[mode] and mode~=142 and mode~=144 and mode~=150 and mode~=152 and not purchase and not receipt and not important;
    local paired=safe_compact and prior_chain and now()-prior_chain.time<=2 and damage_line(s);
    -- Standalone damage in categories that would otherwise leak to native chat
    -- gets a fallback; keep existing quiet handling of ordinary known combat.
    if safe_compact and damage_line(s) and (paired or mode==151 or k~='combat') then battle='battle' end
    if battle and cfg.compact~=false then
        if e.blocked then return end
        local display=paired and (prior_chain.text..'\n'..s) or s;
        local shown=push(battle,display,mode);
        if shown and render_ready and st~=nil and st~=4 and not history_open[1] and not options_open[1] then
            if chain then pending_chain={text=s,time=now()} end
            if cfg.hide then e.blocked=true end
        end
        return
    end
    local shown=push(k,s,mode);
    if not cfg.hide or e.blocked or st==nil or st==4 or history_open[1] or options_open[1] then return end
    -- Transaction confirmations always stay native until live AH behavior is verified.
    -- Unknown or filtered-out messages stay native; only explicit quiet categories are exceptions.
    if purchase or receipt or (mode==151 and not important) then return end
    if shown or (k=='combat' and not cfg.combat and known_combat(s))
        or (k=='emote' and not cfg.emotes)
        or (k=='status' and not cfg.status and (s:lower():find('gains the effect of',1,true) or s:lower():find('receives the effect of',1,true) or s:lower():find('wears off',1,true) or (not cfg.combat and not channels[mode] and known_combat(s)))) then e.blocked=true end
end
local function guarded_text(e)
    diag.events=diag.events+1; local was=e.blocked; if was then diag.preblocked=diag.preblocked+1 end; local ok,err=pcall(on_text,e); if e.blocked and not was then diag.blocked=diag.blocked+1 end; if not ok then fail('text',err) end
end
-- Approximate overhead position using documented entity coordinates and D3D8 view/projection.
-- No actor pointer reads. Fail to named screen-space bubbles if the renderer cannot supply matrices.
local device,ffi; pcall(function() ffi=require('ffi'); device=require('d3d8').get_device() end);
local function resolve(name)
    if not name then return nil end
    local mm=AshitaCore:GetMemoryManager(); local em=mm:GetEntity(); local p=mm:GetParty(); local lower=name:lower();
    if lower=='you' then return p:GetMemberTargetIndex(0) end
    for i=0,5 do local idx=p:GetMemberTargetIndex(i); local n=p:GetMemberName(i); if idx and idx>0 and n and n:lower()==lower then return idx end end
    local max=math.min(2304,tonumber(em:GetEntityMapSize()) or 2304);
    for i=1,max-1 do local n=em:GetName(i); if n and n:lower()==lower and em:GetServerId(i)~=0 and bit.band(em:GetRenderFlags0(i),0x200)~=0 then return i end end
end
local function transform(x,y,z,w,m)
    return x*m._11+y*m._21+z*m._31+w*m._41,x*m._12+y*m._22+z*m._32+w*m._42,x*m._13+y*m._23+z*m._33+w*m._43,x*m._14+y*m._24+z*m._34+w*m._44
end
local function project(a,sw,sh)
    if not cfg.world or not device or not ffi or not a.name then return end
    local ok,x,y=pcall(function()
        local mm=AshitaCore:GetMemoryManager(); local em=mm:GetEntity();
        if not a.idx then if a.lookup and now()-a.lookup<1 then return end; a.lookup=now(); a.idx=resolve(a.name) end
        local i=a.idx; if not i or i<=0 then return end
        local name=em:GetName(i); if not name or (a.name:lower()~='you' and name:lower()~=a.name:lower()) or bit.band(em:GetRenderFlags0(i),0x200)==0 then a.idx=nil; return end
        local d=em:GetDistance(i); if not d or d>2500 then return end
        local hr,v=device:GetTransform(ffi.C.D3DTS_VIEW); local hr2,p=device:GetTransform(ffi.C.D3DTS_PROJECTION); if hr~=0 or hr2~=0 or not v or not p then return end
        local wx,wy,wz=em:GetLocalPositionX(i),em:GetLocalPositionZ(i)-cfg.height,em:GetLocalPositionY(i);
        local vx,vy,vz,vw=transform(wx,wy,wz,1,v); local cx,cy,cz,cw=transform(vx,vy,vz,vw,p);
        if cw<=.001 then return end; local nx,ny,nz=cx/cw,cy/cw,cz/cw; if nx~=nx or ny~=ny or math.abs(nx)>.93 or math.abs(ny)>.92 or nz<0 or nz>1 then return end
        return (nx+1)*sw/2,(1-ny)*sh/2;
    end); if ok then return x,y end
end
-- Track ImGui scopes so a Lua error cannot strand a window or style stack.
local real_imgui=imgui; local scopes={}; local tracked={};
local function track(push_name,pop_name)
    tracked[push_name]=function(...)
        local a,b,c=real_imgui[push_name](...);
        scopes[#scopes+1]=pop_name; return a,b,c;
    end;
end
local function pop(pop_name,n)
    n=n or 1; for j=1,n do
        for i=#scopes,1,-1 do if scopes[i]==pop_name then table.remove(scopes,i); break end end
    end
end
for _,pair in ipairs({{'Begin','End'},{'PushStyleVar','PopStyleVar'},{'PushStyleColor','PopStyleColor'},
    {'PushTextWrapPos','PopTextWrapPos'},{'PushFont','PopFont'}}) do
    local a,b=pair[1],pair[2];
    if real_imgui[a] and real_imgui[b] then
        track(a,b); tracked[b]=function(...)
            local result=real_imgui[b](...); pop(b,select(1,...)); return result;
        end;
    end
end
imgui=setmetatable(tracked,{__index=real_imgui});
local function unwind()
    -- Reset font scale before closing any current window.
    if real_imgui.SetWindowFontScale then for _,v in ipairs(scopes) do if v=='End' then pcall(real_imgui.SetWindowFontScale,1); break end end end
    for i=#scopes,1,-1 do pcall(real_imgui[scopes[i]]) end; scopes={};
end
-- Prefer Windows Segoe UI at the actual display size on dynamic-font builds.
-- Older ImGui builds retain the previously working renderer.
local body_font, heading_font;
local dynamic_fonts=tostring(IMGUI_VERSION or ''):match('^1%.9[2-9]')~=nil;
local function load_fonts()
    if not dynamic_fonts or not real_imgui.AddFontFromFileTTF then return end
    local root=(os.getenv('WINDIR') or 'C:\\Windows')..'\\Fonts\\';
    local function load(name)
        local f=io.open(root..name,'rb'); if not f then return end; f:close();
        local ok, result=pcall(real_imgui.AddFontFromFileTTF,root..name,48);
        if ok and result then return result end
    end
    body_font=load('segoeui.ttf'); heading_font=load('segoeuib.ttf') or body_font;
end
local function font(px,heading)
    local face=heading and heading_font or body_font;
    if dynamic_fonts and imgui.PushFont and (face or imgui.GetFont) then
        local ok=pcall(function() imgui.PushFont(face or imgui.GetFont(),px) end);
        if ok then return true end
    end
    if imgui.SetWindowFontScale then imgui.SetWindowFontScale(1); imgui.SetWindowFontScale(px/math.max(1,imgui.GetFontSize())); return false end
    if imgui.PushFont and imgui.GetFont then return pcall(imgui.PushFont,imgui.GetFont(),px) end
    return false
end
local function unfont(p) if p then imgui.PopFont() elseif imgui.SetWindowFontScale then imgui.SetWindowFontScale(1) end end
local function wrap(s,w) imgui.PushTextWrapPos(w or 0); imgui.TextUnformatted(s); imgui.PopTextWrapPos() end
local function rgba(c,a) return {c[1],c[2],c[3],a} end
local size_by_kind={party=.94,shout=.93,xp=.93,learn=.88,tell=1.03,linkshell=.98,unity=.98,say=.96,level=1.05,quest=.94,error=.88,defeat=.88,ranged=.87,status=.92,combat=.92,action=.94,battle=.90,skill=.87,reward=.83,system=.94,squad=.92,emote=.92};
-- The party bubble ends at 34.5% of the viewport. Keep result banners in a
-- separate corridor (36%-72%) and clear of the right-hand minimap and party HUD.
-- The combat lane is bounded even when an old saved battlex value was 97.
local function resultPosition(sw,sh)
    return sw*.54,sh*.32,sw*.36;
end
local function battlePosition(sw,sh,w,topActive)
    local right=math.max(w+8,sw*.72);
    local x=clamp(sw*cfg.battlex/100,w+8,right);
    local y=sh*cfg.battley/100;
    if topActive then y=math.max(y,sh*.48) end
    return x,y;
end
local function sideLane(a)
    local l=lane(a.kind); return (l=='top' or l=='battle' or l=='notice') and 'right' or 'left'
end
local function draw(a,sw,sh,slot,placement)
    local sc=clamp(sh/1080,.65,2); local l=lane(a.kind);
    local xp=a.kind=='xp'; local tier=0; local age=0; local pulse=0;
    if xp then
        tier=math.min(10,tonumber((a.text or ''):match('Chain (%d+)')) or 0);
        age=a.firstDraw and math.max(0,now()-a.firstDraw) or 0;
        pulse=math.max(0,1-age/.38);
    end
    local small=(l=='xp' or l=='squad' or a.kind=='reward' or a.kind=='skill' or l=='battle' or a.kind=='status' or a.kind=='combat');
    local px=math.max(24,24*sc,cfg.font*sc*(size_by_kind[a.kind] or 1));
    local w=sw*(a.kind=='shout' and .36 or l=='party' and .32 or l=='xp' and .24 or l=='top' and .36 or l=='speech' and .40 or l=='battle' and .32 or l=='squad' and .34 or small and .30 or .38);
    local x,y,pivot; local ax,ay;
    if not placement and l=='speech' then ax,ay=project(a,sw,sh) end
    if ax and ay and ax<sw*.65 and ay>sh*.32 and ay<sh*.70 then x=clamp(ax,w*.5+8,sw*.68-w*.5); y=clamp(ay,sh*.37,sh*.66); pivot={.5,1};
    elseif a.kind=='shout' then x,y,w=resultPosition(sw,sh); pivot={.5,0};
    elseif l=='party' then x=sw*.025; y=sh*.23; pivot={0,0};
    elseif l=='top' then x,y,w=resultPosition(sw,sh); pivot={.5,0};
    elseif l=='speech' then x=sw*.035; y=sh*.29; pivot={0,0};
    elseif l=='xp' then x=sw*.025; y=sh*.78; pivot={0,1};
    elseif l=='squad' then x=sw*.025; y=sh*.09; pivot={0,0};
    elseif l=='battle' then
        local topActive=false;
        for _,v in ipairs(active) do if lane(v.kind)=='top' and now()-v.time<v.duration then topActive=true; break end end
        x,y=battlePosition(sw,sh,w,topActive); pivot={1,0};
    else x=sw*.5; y=sh*.82; pivot={.5,1}; end
    if placement then x,y,w,pivot=placement.x,placement.y,placement.w,placement.pivot; px=math.max(24,math.min(px,placement.maxFont or px)) else w=math.min(w,sw*.40); if pivot[1]==1 then x=math.min(x,sw*.72) elseif pivot[1]==.5 then x=math.min(x,sw*.72-w*.5) else x=math.min(x,sw*.72-w) end end
    if xp then px=math.min(76,math.max(30,math.floor((px*(1.22+tier*.055+pulse*.25))/2)*2)) end
    local measured=0;
    local fade=(a.kind=='xp' and not a.firstDraw) and 1 or clamp((a.duration-(now()-a.time))/.7,0,1); local c=colors[a.kind] or (a.kind=='skill' and colors.reward) or (l=='battle' and colors.status) or colors.system;
    if xp then c=tier>=8 and {1,.57,.24} or tier>=5 and {1,.76,.32} or tier>=2 and {1,.87,.49} or {.98,.93,.65} end
    local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoFocusOnAppearing,ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_AlwaysAutoResize,ImGuiWindowFlags_NoCollapse,ImGuiWindowFlags_NoScrollbar);
    imgui.SetNextWindowPos({x,y},ImGuiCond_Always,pivot); imgui.SetNextWindowSize({w,0},ImGuiCond_Always);
    if placement and placement.maxHeight and real_imgui.SetNextWindowSizeConstraints then
        pcall(real_imgui.SetNextWindowSizeConstraints,{w,0},{w,placement.maxHeight})
    end
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding,{(small and 12 or (l=='party' or a.kind=='shout') and 16 or 20)*sc,(small and 6 or (l=='party' or a.kind=='shout') and 10 or 13)*sc}); imgui.PushStyleVar(ImGuiStyleVar_WindowRounding,(a.kind=='shout' and 3 or l=='party' and 5 or 6)*sc); imgui.PushStyleVar(ImGuiStyleVar_WindowBorderSize,(l=='party' or a.kind=='shout') and 2.5*sc or 1.5*sc);
    local bg=l=='party' and {.035,.093,.115,cfg.opacity*fade} or a.kind=='shout' and {.135,.085,.042,cfg.opacity*fade} or {.033,.059,.085,cfg.opacity*fade};
    if xp then bg={.025,.035,.055,.38*fade} end
    imgui.PushStyleColor(ImGuiCol_WindowBg,bg); imgui.PushStyleColor(ImGuiCol_Border,rgba(c,fade*(xp and .35 or .75)));
    if imgui.Begin('##echo_'..a.id,nil,flags) then
        if not a.firstDraw then a.firstDraw=now(); if a.kind=='xp' then a.time=a.firstDraw end;  end
        local p=font(math.max(24,px*.85),true); imgui.PushStyleColor(ImGuiCol_Text,rgba(c,fade));
        local heading=l=='party' and ('PARTY  /  '..(a.name or 'Member')) or a.kind=='shout' and ('SHOUT  /  '..(a.name or 'Announcement')) or a.name and (a.name..'  |  '..a.kind:upper()) or a.kind:upper();
        local labeled=not small or a.kind=='reward' or a.kind=='error' or a.kind=='defeat'; if a.kind=='reward' then local rewardText=tostring(a.text or ''):lower(); heading=(rewardText:find('treasure pool',1,true) or rewardText:find('monster was concealing',1,true)) and 'SPOILS OF BATTLE' or 'ADVENTURE REWARDS' elseif a.kind=='defeat' then heading='VICTORY' elseif a.kind=='error' then heading='NOTICE' elseif l=='speech' and a.name then heading=a.name end; if labeled then wrap(heading) end; imgui.PopStyleColor(); unfont(p); if labeled then if ImGuiCol_Separator then imgui.PushStyleColor(ImGuiCol_Separator,{c[1],c[2],c[3],fade*.45}); imgui.Separator(); imgui.PopStyleColor() else imgui.Separator() end end;
        p=font(px); imgui.PushStyleColor(ImGuiCol_Text,l=='xp' and rgba(c,fade) or {.98,.98,.96,fade}); local display=a.display or a.text; if #display>220 then local n=220; while n>1 and display:byte(n+1) and display:byte(n+1)>=128 and display:byte(n+1)<192 do n=n-1 end; display=display:sub(1,n)..' ...' end; if xp then
            local amount=display:match('^(%+[%d,]+ %u+)') or display;
            wrap(amount); imgui.PopStyleColor(); unfont(p);
            if tier>0 then
                p=font(math.max(24,math.floor(px*.65)),true); imgui.PushStyleColor(ImGuiCol_Text,rgba(c,fade));
                wrap('CHAIN '..(display:match('Chain (%d+)') or tostring(tier))); imgui.PopStyleColor(); unfont(p);
            end
        else wrap(display); imgui.PopStyleColor(); unfont(p); end
        if ax and ay and pivot[2]==1 and l=='speech' then local q=font(20*sc); imgui.PushStyleColor(ImGuiCol_Text,rgba(c,fade)); imgui.TextUnformatted('▼'); imgui.PopStyleColor(); unfont(q) end
        -- Optional decoration only. No changes to routing, filtering, timing or text layout.
        -- All drawing is guarded: unsupported draw-list bindings cannot disable Echo.
        pcall(function()
            local dl=real_imgui.GetWindowDrawList();
            local function xy(a,b) if type(a)=='number' then return a,b end; return a.x or a[1],a.y or a[2] end
            local lx,ly=xy(real_imgui.GetWindowPos()); local lw,lh=xy(real_imgui.GetWindowSize());
            if not lx or not ly or not lw or not lh or lw<32 or lh<12 then return end
            local function stroke(x1,y1,x2,y2,col) dl:AddRectFilled({x1,y1},{x2,y2},real_imgui.GetColorU32(col),0) end
            local k=math.max(1,sc); local accent=rgba(c,fade*.85);
            if xp then
                local burst=math.max(0,1-age/.75)*fade;
                local count=math.min(12,4+tier);
                for j=1,count do
                    local f=j/(count+1); local xx=lx+lw*f; local yy=ly+3*k+((j%2)*3*k);
                    local r=(1+tier*.12)*k;
                    stroke(xx-r,yy-r,xx+r,yy+r,rgba(c,burst));
                end
                stroke(lx+4*k,ly+lh-3*k,lx+4*k+(lw-8*k)*math.min(1,.22+tier*.085),ly+lh-k,rgba(c,fade*.8));
                return
            end
            stroke(lx+2*k,ly+5*k,lx+5*k,ly+lh-5*k,accent); stroke(lx+6*k,ly+5*k,lx+7*k,ly+lh-5*k,rgba(c,fade*.24)); stroke(lx+8*k,ly+lh-2*k,lx+lw-8*k,ly+lh-1*k,{.89,.78,.55,fade*.27});
            stroke(lx+8*k,ly+2*k,lx+math.min(lw*.25,60*k),ly+3*k,rgba(c,fade*.60));
            stroke(lx+lw-19*k,ly+lh-3*k,lx+lw-6*k,ly+lh-2*k,rgba(c,fade*.52));
            -- Quiet JRPG-style double keyline and corner inlays, contained inside the existing bubble padding.
            local gold=real_imgui.GetColorU32({.89,.78,.55,fade*.72});
            local edge=rgba(c,fade*.38);
            stroke(lx+5*k,ly+lh-2*k,lx+lw-5*k,ly+lh-1*k,edge);
            stroke(lx+lw-3*k,ly+5*k,lx+lw-2*k,ly+lh-5*k,edge);
            if not small then
                stroke(lx+5*k,ly+4*k,lx+16*k,ly+5*k,{.89,.78,.55,fade*.7});
                stroke(lx+5*k,ly+4*k,lx+6*k,ly+12*k,{.89,.78,.55,fade*.7});
                stroke(lx+lw-13*k,ly+lh-5*k,lx+lw-5*k,ly+lh-4*k,{.89,.78,.55,fade*.6});
                if dl.AddTriangleFilled then
                    local dx,dy=lx+lw-6*k,ly+lh-6*k;
                    dl:AddTriangleFilled({dx,dy},{dx-4*k,dy},{dx,dy-4*k},gold);
                end
            end
            if not small and dl.AddTriangleFilled then
                local dx,dy=lx+lw-9*k,ly+9*k;
                stroke(lx+lw-30*k,ly+3*k,lx+lw-12*k,ly+4*k,{.89,.78,.55,fade*.62});
                stroke(lx+lw-5*k,ly+12*k,lx+lw-4*k,ly+21*k,{.89,.78,.55,fade*.46});
                dl:AddTriangleFilled({dx,dy-3*k},{dx-2*k,dy},{dx,dy+3*k},real_imgui.GetColorU32(accent));
                dl:AddTriangleFilled({dx,dy-3*k},{dx+2*k,dy},{dx,dy+3*k},real_imgui.GetColorU32({.89,.78,.55,fade*.8}));
            end
        end);
        pcall(function() local a,b=real_imgui.GetWindowSize(); local h=type(a)=='number' and b or (a.y or a[2]); measured=tonumber(h) or 0 end)
    end; imgui.End(); imgui.PopStyleColor(2); imgui.PopStyleVar(3); return measured
end
local function test() demoRecording=true; testUntil=now()+12; push('party','Party member: I will take this one!',5); push('shout','Adventurer: Anyone heading to Valkurm Dunes?',2); push('xp','+240 XP',131); push('learn','Adventurer learns Blade: Rin!',131); push('action','The Seeker Bats use Sonic Boom.',20); demoRecording=false end
local help='Commands: test, settings, history, summary, clear, on/off, hide on/off, world on/off, combat on/off, compact on/off, system/status/emotes on/off, font 24-64, seconds 3-20, opacity .6-1, height .3-4, battlex 35-99, battley 6-65, placement side/legacy, reset, trace on/off, diagnose, help.';
ashita.events.register('load','echo_load',function() initMenu(); cfg=settings.load(defaults); norm(); exportControls(); load_fonts(); settings.register('settings','echo_settings',function(s) if s then cfg=s; norm(); exportControls() end end); push('system','Echo ready. /xecho help or /xecho history.',0) end);
ashita.events.register('unload','echo_unload',function() focus.release('ledger'); pcall(record.save,life); local lines=conquest_pending; conquest_pending={}; for _,line in ipairs(lines) do print(line) end; settings.save() end);
ashita.events.register('text_in','echo_text',function(e)
    local raw=e.message or ''
    if type(raw)=='string' then
        local h=clean(raw); local low=h:lower(); local mode=bit.band(tonumber(e.mode) or 0,255)
        -- Keep original event payload intact for the Hunts consumer.
        if h:match('^XIH2|%d+|%d+|%d+|%d+|%x+|%x+|%x+|%x+|[^|]+|END$') then e.blocked=true; return end
        if h:match('^%[Journal%] Alert sound not found: assets/sounds/[%w_%-]+%.wav$') then return end
        if cfg.enabled and not fault and render_ready and not e.blocked and not history_open[1] and not options_open[1] and (player_status()==0 or player_status()==1) then
            local kind,msg
            if h:match('^%[Coliseum%] ') then
                kind=(low:find('victory',1,true) or low:find('awarded',1,true) or low:find('marks',1,true)) and 'reward' or 'quest'
                msg=h:gsub('^%[Coliseum%] ','Coliseum: ')
            elseif h:match('^%[Hunt%] ') then
                kind=(low:find('loot +',1,true) or low:find('defeated',1,true) or low:find('scylds recovered',1,true) or low:find('milestone',1,true)) and 'reward' or 'quest'
                msg=h:gsub('Report in Journal > Hunts > My hunt%.','Open Hunts > Active to collect your reward.')
            elseif low:match('^%[recruit%] [%w_%-]+ hands you .+%.$') then kind='reward'; msg=h:gsub('^%[Recruit%] ','')
            elseif low:match('^%[recruit%] [%w_%-]+ has %d+ things? for you: make room in your bag and it hands them over%.$') then kind='error'; msg='Squad loot waiting - free inventory space.'
            elseif low:match('^%[checker%] .+') then kind='quest'; msg=h:gsub('^%[[Cc]hecker%]%s*','')
            elseif low=='[engage] select an enemy to check.' then kind='error'; msg='Select an enemy to check.'
            elseif not e.injected and not channels[mode] and low:match("^[%w%s%-%']+ dodges the attack%.$") then kind='battle'; msg=h end
            if kind then
                local ok,shown=pcall(push,kind,msg,mode)
                if ok and shown and cfg.hide then e.blocked=true end
                return
            end
        end
    end
     pcall(function() ledgerSync(); local mode=tonumber(e.mode) and bit.band(tonumber(e.mode),0xff) or 0; if not channels[mode] and mode~=142 and mode~=144 and mode~=150 and mode~=151 and mode~=152 then playtime.captureEvent(playRecord,e,now()); if not e.injected then local ok,p=pcall(GetPlayerEntity); if ok and p then pcall(record.combat,life,clean(e.message),p.Name) end end end end); guarded_text(e) end);
ashita.events.register('packet_in','echo_zone',function(e) if e.id==0x00A or e.id==0x00B then active={}; deferred={}; menuNext=0; menuCovered=false; crafting_actors={}; pending_chain=nil; pending_region=nil; xp_recent={}; xpDisplay={} else local ok,err=pcall(xp_packet,e); if not ok and trace_known then print('[Echo] XP packet skipped: '..tostring(err)) end end end);
-- Summarize recorded messages only; never infer a kill or a net gil balance.
local function summarize(list)
    local r={xp=0,lp=0,gil=0,rewards=0,learned=0,levels=0,notices=0,entries={}}
    for _,a in ipairs(list) do if not a.demo then
        r.notices=r.notices+1
        local raw=tostring(a.raw or '')
        if a.kind=='xp' then
            local amount,kind=raw:match('^%+([%d,]+) (%u+)'); local n=amount and tonumber((amount:gsub(',','')))
            if n and (kind=='XP' or kind=='LP') then local k=kind:lower(); r[k]=r[k]+n end
        elseif a.kind=='reward' or a.kind=='learn' or a.kind=='level' then
            local k=({reward='rewards',learn='learned',level='levels'})[a.kind]; r[k]=r[k]+1
            if a.kind=='reward' then local low=raw:lower(); local n=low:match('^you obtain ([%d,]+) gil[%.!]$') or low:match('^you receive ([%d,]+) gil[%.!]$'); if n then r.gil=r.gil+(tonumber((n:gsub(',',''))) or 0) end end
            r.entries[#r.entries+1]=a
        end
    end end
    return r
end
local nextLedgerRender=0;
local function render()
    local t=now();
    if t>=(nextLedgerRender or 0) then nextLedgerRender=t+.5; pcall(ledgerSync) end
    local s=imgui.GetIO().DisplaySize; local quiet=menuQuiet(t);
    -- XP is independent of native menu detection, combat state and side layout.
    if cfg.enabled and s.x>100 and s.y>100 then
        for i=#xpDisplay,1,-1 do local a=xpDisplay[i]; if a.firstDraw and t-a.time>=a.duration then table.remove(xpDisplay,i) end end
        for i=1,math.min(3,#xpDisplay) do
            local a=xpDisplay[i]; local ax,ay=project({name='you'},s.x,s.y);
            local age=a.firstDraw and math.max(0,t-a.firstDraw) or 0;
            local w=math.min(s.x*.34,math.max(s.x*.25,220));
            local x=clamp(ax or s.x*.5,w*.5+8,s.x-w*.5-8);
            local y=clamp((ay or s.y*.69)-s.y*(.035+math.min(age,4)*.012+(i-1)*.14),s.y*.16,s.y*.85);
            draw(a,s.x,s.y,i,{x=x,y=y,w=w,pivot={.5,1}}); diag.drawn=diag.drawn+1
        end
    end
    if quiet then
        for _,a in ipairs(active) do if not a.firstDraw and (a.kind=='xp' or t-a.time<a.duration) then queueNotice(a) end end; active={};
    elseif cfg.enabled and not event_status() and not history_open[1] and not options_open[1] then
        -- Release at most one per frame, and never overwrite a live notification in the same lane.
        local busy={}; for _,a in ipairs(active) do if t-a.time<a.duration then busy[lane(a.kind)]=true end end
        for i=#deferred,1,-1 do
            local a=deferred[i]; if (transient(a) and t-(a.firstQueuedAt or a.time)>1.5) or popupAge(a,t)>popupLimit(a) then  table.remove(deferred,i) end
        end
        -- Fresh reward/skill batches may replace older batches, never unrelated notices.
        for i,a in ipairs(deferred) do
            local l=lane(a.kind); local ready=not batchable(a) or t-(a.batchLast or a.time)>=.25 or a.batchCount>=3;
            local replace=nil;
            if ready and batchable(a) and busy[l] then
                for j,v in ipairs(active) do if batchable(v) and lane(v.kind)==l and t-v.time>=.65 then replace=j; break end end
            end
            if ready and (not busy[l] or replace) then
                if replace then table.remove(active,replace) end
                table.remove(deferred,i); a.time=t; active[#active+1]=a;  break
            end
        end
    end
    if cfg.enabled and s.x>100 and s.y>100 and player_status()==0 and not history_open[1] and not options_open[1] then flush_conquest() end; for i=#active,1,-1 do if (active[i].kind~='xp' or active[i].firstDraw) and (t-active[i].time>=active[i].duration or (not active[i].firstDraw and popupAge(active[i],t)>popupLimit(active[i]))) then table.remove(active,i) end end
    if cfg.enabled and not quiet and (inBattle() or not focus.other('ledger')) and s.x>100 and s.y>100 and (not event_status() or now()<testUntil) and not history_open[1] and not options_open[1] then
        if cfg.placement=='legacy' then for _,a in ipairs(active) do draw(a,s.x,s.y,1); diag.drawn=diag.drawn+1 end
        else
            -- Aether battle HUD uses a 1280x720 reference, scaled to the smaller axis.
            -- Reserve its entire six-person footprint even when the party is hidden.
            -- Also reserve upper target/minimap/EXP space and the center character area.
            local scale=math.min(s.x/1280,s.y/720); local gap=math.max(8,10*scale)
            local partyX=s.x-336*scale-gap; local partyY=s.y-344*scale-gap
            local sc=clamp(s.y/1080,.65,2); local overflow={}
            local zones={
                left={x=s.x*.025,y=s.y*.29,w=s.x*.32,bottom=s.y*.72},
                bottom={x=s.x*.30,y=s.y*.77,w=math.max(0,math.min(s.x*.40,partyX-s.x*.30-gap)),bottom=s.y*.97},
                right={x=0,y=0,w=0,bottom=0},
                upper={x=s.x*.025,y=s.y*.16,w=s.x*.27,bottom=s.y*.28},
            }
            local ordered={}; for _,a in ipairs(active) do if a.kind=='xp' then ordered[#ordered+1]=a end end; for _,a in ipairs(active) do if a.kind~='xp' then ordered[#ordered+1]=a end end
            for _,a in ipairs(ordered) do
                local preferred=sideLane(a)=='left' and {'left','bottom','right','upper'} or {'bottom','right','left','upper'}
                local placed=false; local txt=tostring(a.display or a.text or ''):sub(1,220)
                for _,key in ipairs(preferred) do
                    local z=zones[key]
                    local px=math.max(24,24*sc,cfg.font*sc*(size_by_kind[a.kind] or 1))
                    local capacity=math.max(8,math.floor((z.w-42*sc)/(math.max(12,px)*.72))); local lines=0
                    for ln in (txt..'\n'):gmatch('(.-)\n') do lines=lines+math.max(1,math.ceil(#ln/capacity)) end
                    -- Include heading, separator, padding, and a conservative wrap margin.
                    local l=lane(a.kind); local small=(l=='xp' or l=='squad' or a.kind=='reward' or a.kind=='skill' or l=='battle' or a.kind=='status' or a.kind=='combat'); local labeled=not small or a.kind=='reward' or a.kind=='error' or a.kind=='defeat';
                    local estimate=(lines+(labeled and 1 or 0))*px*1.35+(labeled and 28 or 16)*sc
                    if z.w>=s.x*.17 and z.y+estimate<=z.bottom then
                        local h=draw(a,s.x,s.y,1,{x=z.x,y=z.y,w=z.w,pivot={0,0},maxFont=px,maxHeight=z.bottom-z.y});
                        z.y=z.y+math.max(estimate,h or 0)+gap; placed=true; a.sideQueuedAt=nil; diag.drawn=diag.drawn+1; break
                    end
                end
                if not placed and a.kind=='xp' then draw(a,s.x,s.y,1); placed=true; diag.drawn=diag.drawn+1 end
                if not placed and inBattle() and not a.firstDraw then draw(a,s.x,s.y,1,{x=s.x*.025,y=s.y*.35,w=s.x*.36,pivot={0,0},maxHeight=s.y*.35}); placed=true; diag.drawn=diag.drawn+1 end
                if not placed then overflow[#overflow+1]=a end
            end
            for _,a in ipairs(overflow) do for i=#active,1,-1 do if active[i]==a then table.remove(active,i); break end end; a.sideQueuedAt=a.sideQueuedAt or t;  end
        end
    end
    if history_open[1] and not focus.hold('ledger') then history_open[1]=false end; if not history_open[1] then focus.release('ledger') end
    if history_open[1] then
        local sc=math.min(s.x/1280,s.y/720); local x,y,w,h=s.x*.025,s.y*.045,s.x*.95,s.y*.91
        imgui.SetNextWindowPos({x,y},ImGuiCond_Always); imgui.SetNextWindowSize({w,h},ImGuiCond_Always)
        local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoBackground,ImGuiWindowFlags_NoSavedSettings)
        if imgui.Begin('##XIAdventureRecord',history_open,flags) then
            local dl=imgui.GetWindowDrawList(); local function col(r,g,b,a) return imgui.GetColorU32({r,g,b,a or 1}) end
            local bg=col(.025,.055,.08); local panel=col(.052,.12,.16); local card=col(.075,.165,.21); local line=col(.23,.43,.45); local gold=col(.90,.78,.52); local teal=col(.46,.86,.80); local ink=col(.94,.95,.92); local dim=col(.66,.76,.78)
            local function box(xx,yy,ww,hh,c,r) if ww>0 and hh>0 then dl:AddRectFilled({xx,yy},{xx+ww,yy+hh},c,r or 4*sc) end end
            local function txt(xx,yy,v,n,c) v=tostring(v or ''); if not pcall(function() dl:AddText(imgui.GetFont(),n*sc,{xx,yy},c,v) end) then dl:AddText({xx,yy},c,v) end end
            local function fit(v,ww,n) v=tostring(v or ''); local max=math.max(4,math.floor(ww/(n*sc*.57))); return #v>max and v:sub(1,max-3)..'...' or v end
            local clicked,mx,my=false,0,0; pcall(function() clicked=imgui.IsMouseClicked(0); mx,my=imgui.GetMousePos(); if type(mx)=='table' then mx,my=mx.x or mx[1],mx.y or mx[2] end end)
            local function hit(xx,yy,ww,hh) return clicked and type(mx)=='number' and type(my)=='number' and mx>=xx and mx<xx+ww and my>=yy and my<yy+hh end
            box(x,y,w,h,bg,6*sc); dl:AddRect({x,y},{x+w,y+h},gold,6*sc,0,1.5*sc); box(x+4*sc,y+4*sc,w-8*sc,2*sc,teal)
            txt(x+22*sc,y+15*sc,'VANA\'DIEL  /  ADVENTURE RECORD',19,teal); txt(x+22*sc,y+40*sc,'Adventure Ledger',34,gold)
            txt(x+w-190*sc,y+46*sc,summaryMode and (tab..' / '..#tabs) or 'MESSAGE LOG',19,dim)
            if hit(x+w-86*sc,y+10*sc,70*sc,30*sc) then history_open[1]=false end; txt(x+w-79*sc,y+12*sc,'Close',17,dim)
            local tx=x+20*sc; local ty=y+94*sc; local tw=(w-40*sc)/#tabs
            for i,label in ipairs(tabs) do local on=(summaryMode and tab==i) or (not summaryMode and i==6); local xx=tx+(i-1)*tw
                box(xx,ty,tw-5*sc,43*sc,on and col(.16,.34,.36) or card); if on then box(xx,ty+39*sc,tw-5*sc,3*sc,gold,0) end
                txt(xx+12*sc,ty+10*sc,fit(label,tw-20*sc,23),23,on and gold or ink)
                if hit(xx,ty,tw-5*sc,43*sc) then summaryMode=true; tab=i; ledgerPage=1; confirmClear=false end
            end
            local d=life.data; local rows={}; local note='Recorded since installation. Game and Journal totals are separate.'; local pages=1
            local function stat(k,v) rows[#rows+1]={k,tostring(v or 'Unavailable')} end
            local selected=summaryMode and tab or 6
            if selected==1 then
                stat('Character',(GetPlayerEntity() or {}).Name or 'Not logged in'); stat('Jobs & vitals',characterOverview()); stat('Game play time',playtime.format(playRecord.seconds)); stat('Current session',playtime.format(playRecord.started and now()-playRecord.started or nil)); stat('Recorded time',playtime.format(d.seconds)); stat('Record started',os.date('%Y-%m-%d',d.started)); stat('Experience / limit points',d.xp..' / '..d.lp); stat('Zones / deaths',record.zonecount(life)..' / '..d.deaths)
            elseif selected==2 then
                stat('Critical hit messages',d.crits); stat('Hits recorded',d.hits); stat('Misses',d.misses); stat('Damage recorded',d.damage); stat('Largest logged hit',d.besthit); stat('Personal defeats',d.deaths); stat('Personal kills',d.kills); note='Recognized personal combat messages only; not a complete battle parser.'
            elseif selected==3 then
                local q=journalProgress(); stat('Completed quests',q and q.quests or 'Awaiting Journal'); stat('Active quests',q and q.active or 'Awaiting Journal'); stat('Completed missions',q and q.missions or 'Awaiting Journal'); stat('Active missions',q and q.activeM or 'Awaiting Journal'); stat('Experience / limit points',d.xp..' / '..d.lp); stat('Learned / level notices',d.learned..' / '..d.levels); note='Journal counts unique tracked entries, not repeat turn-ins.'
            elseif selected==4 then
                local zones={}; for z in pairs(d.zones) do zones[#zones+1]=z end; table.sort(zones); stat('Distinct zones recorded',#zones); pages=math.max(1,math.ceil(#zones/6)); ledgerPage=math.max(1,math.min(pages,ledgerPage)); for i=(ledgerPage-1)*6+1,math.min(#zones,ledgerPage*6) do local z=zones[i]; local ok,n=pcall(function() return AshitaCore:GetResourceManager():GetString('zones.names',z) end); stat('Discovered area',ok and n and tostring(n) or ('Zone '..z)) end
            elseif selected==5 then
                stat('Gil received',d.gil); stat('Gil spent',d.spent); stat('Reward notices',d.rewards); stat('Synthesis successes',d.crafts); stat('Synthesis failures',d.failedcrafts); stat('Session XP / LP',tostring(ledger.xp or 0)..' / '..tostring(ledger.lp or 0)); note='Totals reflect recognized reward and synthesis messages.'
            else
                local all={}; local capacity=math.max(20,math.floor((w-100*sc)/(21*sc*.65)))
                for i=#history,1,-1 do local v=history[i]; local body=tostring(v.raw or ''); local label=v.stamp..' / '..v.kind:upper(); if body=='' then all[#all+1]={label,''} else local offset=1; while offset<=#body do local last=math.min(#body,offset+capacity-1); while last>offset and body:byte(last+1) and body:byte(last+1)>=128 and body:byte(last+1)<192 do last=last-1 end; all[#all+1]={offset==1 and label or '(continued)',body:sub(offset,last)}; offset=last+1 end end end
                pages=math.max(1,math.ceil(#all/6)); ledgerPage=math.max(1,math.min(pages,ledgerPage)); for i=(ledgerPage-1)*6+1,math.min(#all,ledgerPage*6) do stat(all[i][1],all[i][2]) end; note=tostring(#history)..' recorded messages. Clearing history does not erase statistics.'
            end
            ledgerPage=math.max(1,math.min(pages,ledgerPage)); local bx=x+20*sc; local by=y+150*sc; local bw=w-40*sc; local bh=h-222*sc
            box(bx,by,bw,bh,panel); txt(bx+14*sc,by+10*sc,tabs[selected]:upper(),21,teal); txt(bx+bw-200*sc,by+12*sc,'<    '..ledgerPage..' / '..pages..'    >',17,dim)
            local two=selected~=6 and selected~=4; local cw=two and (bw-32*sc)/2 or bw-24*sc; local rh=two and math.min(80*sc,(bh-50*sc)/4) or math.min(59*sc,(bh-50*sc)/math.max(1,#rows));
            for i,v in ipairs(rows) do local c=two and ((i-1)%2) or 0; local row=two and math.floor((i-1)/2) or i-1; local xx=bx+12*sc+c*(cw+8*sc); local yy=by+43*sc+row*rh
                box(xx,yy,cw,rh-5*sc,card); if two then txt(xx+12*sc,yy+6*sc,fit(v[1],cw-24*sc,19),19,dim); local valSize=math.max(17,math.min(26,math.floor((cw-24*sc)/(math.max(1,#v[2])*sc*.59)))); txt(xx+12*sc,yy+30*sc,fit(v[2],cw-24*sc,valSize),valSize,gold)
                else txt(xx+12*sc,yy+3*sc,fit(v[1],cw-24*sc,17),17,dim); txt(xx+12*sc,yy+23*sc,v[2],21,ink) end
            end
            if #rows==0 then txt(bx+15*sc,by+60*sc,'No recorded messages yet.',23,dim) end
            if selected==6 then
                local label=confirmClear and 'A: Confirm clear / B: Cancel' or 'X: Clear history'; txt(x+w-330*sc,y+h-66*sc,label,17,confirmClear and gold or teal); if hit(x+w-330*sc,y+h-68*sc,305*sc,23*sc) then if confirmClear then history={}; confirmClear=false; ledgerPage=1 else confirmClear=true end end
            end
            txt(x+22*sc,y+h-65*sc,fit(note,w-(selected==6 and 365 or 44)*sc,17),17,dim)
            box(x+20*sc,y+h-39*sc,w-40*sc,1*sc,line); txt(x+22*sc,y+h-30*sc,'LB/RB or Left/Right: Section   |   Up/Down: Page   |   A: Next   |   B: Back',20,ink)
            if pages>1 then local ww=85*sc; if hit(bx+bw-190*sc,by+5*sc,ww,30*sc) then ledgerPage=math.max(1,ledgerPage-1) elseif hit(bx+bw-100*sc,by+5*sc,ww,30*sc) then ledgerPage=math.min(pages,ledgerPage+1) end end
        end; imgui.End()
    end
    if options_open[1] then imgui.SetNextWindowSize({s.x*.46,s.y*.62},ImGuiCond_FirstUseEver); if imgui.Begin('XI: Echo - settings',options_open) then
        local p=font(cfg.font*clamp(s.y/1080,.65,2)*.75); imgui.PushStyleColor(ImGuiCol_Text,{.89,.78,.55,1}); wrap('ECHO  /  NOTIFICATION PREFERENCES'); imgui.PopStyleColor(); imgui.Separator(); local labels={enabled='Echo enabled',hide='Hide routed native chat',world='World messages',combat='Combat notices',compact='Compact layout',system='System messages',status='Status effects',emotes='Emotes'}; for _,k in ipairs({'enabled','hide','world','combat','compact','system','status','emotes'}) do imgui.PushStyleColor(ImGuiCol_Text,cfg[k] and {.37,.92,.80,1} or {.68,.74,.78,1}); if imgui.Button(labels[k]..'  /  '..(cfg[k] and 'ON' or 'OFF')..'##'..k) then cfg[k]=not cfg[k]; save() end; imgui.PopStyleColor() end; imgui.Separator(); imgui.PushStyleColor(ImGuiCol_Text,{.89,.78,.55,1}); wrap('DISPLAY  /  SIZE AND POSITION'); imgui.PopStyleColor();
        wrap('NPC dialogue is managed by Chronicle; unknown chat stays native.'); if imgui.Button('Placement / '..cfg.placement) then cfg.placement=cfg.placement=='side' and 'legacy' or 'side'; save() end; wrap('Battle X/Y controls apply to legacy placement.'); for _,v in ipairs({{'font',4},{'seconds',1},{'height',.2},{'battlex',3},{'battley',3}}) do local k=v[1]; imgui.TextUnformatted(k..': '..string.format('%.1f',cfg[k])); imgui.SameLine(); if imgui.Button('-##'..k) then cfg[k]=cfg[k]-v[2]; save() end; imgui.SameLine(); if imgui.Button('+##'..k) then cfg[k]=cfg[k]+v[2]; save() end end
        if imgui.Button('Close') then options_open[1]=false end; unfont(p) end; imgui.End() end
end
ashita.events.register('d3d_present','echo_render',function()
    if pending_error then local msg=pending_error; pending_error=nil; print(msg) end
    if fault then if #conquest_pending>0 then local lines=conquest_pending; conquest_pending={}; for _,line in ipairs(lines) do print(line) end end; return end
    diag.render=diag.render+1; local saved_pending=conquest_pending; local ok,err=pcall(render); render_ready=ok; if not ok then if #conquest_pending==0 and #saved_pending>0 then conquest_pending=saved_pending end; unwind(); active={}; deferred={}; fail('render',err) end
end);
ashita.events.register('command','echo_command',function(e)
    local a=e.command:args(); if #a==0 or a[1]:lower()~='/xecho' then return end
    -- Native /echo <text> is untouched. Our controls use /xecho.
    local k=(a[2] or 'settings'):lower(); local v=(a[3] or ''):lower();
    if not ({settings=true,history=true,summary=true,test=true,clear=true,on=true,off=true,hide=true,world=true,combat=true,compact=true,strict=true,system=true,status=true,emotes=true,font=true,seconds=true,opacity=true,height=true,battlex=true,battley=true,placement=true,reset=true,trace=true,diagnose=true,help=true})[k] then return end
    e.blocked=true;
    if k=='diagnose' then
        local ok,st=pcall(player_status); local msg=('[Echo] v0.3.70 enabled=%s hide=%s ready=%s status=%s events=%d blocked=%d preblocked=%d frames=%d draws=%d fault=%s'):format(tostring(cfg.enabled),tostring(cfg.hide),tostring(render_ready),tostring(ok and st or 'unknown'),diag.events,diag.blocked,diag.preblocked,diag.render,diag.drawn,tostring(lastFault or 'none'));
        print(msg); pcall(function() local f=io.open(addon.path..'\\Echo-Diagnostics.log','w'); if f then f:write(msg..'\n'); f:close() end end); return
    end
    if k=='trace' then trace_known=v=='on'; print('[Echo] Known-notice trace '..(trace_known and 'ON' or 'OFF')); return end
    if k=='summary' or k=='history' then if focus.other('ledger') then print('[Echo] Close the other custom menu first.'); return end; focus.hold('ledger'); ledgerPage=1; tab=1 end
    if k=='settings' then options_open[1]=not options_open[1]; return elseif k=='summary' then if playRecord.owner and (not playRecord.requested or now()-playRecord.requested>300) then playRecord.requested=now(); pcall(function() AshitaCore:GetChatManager():QueueCommand(-1,'/playtime') end) end; confirmClear=false; if history_open[1] and summaryMode then history_open[1]=false else history_open[1]=true; options_open[1]=false; summaryMode=true end; return elseif k=='history' then confirmClear=false; summaryMode=false; history_open[1]=not history_open[1]; return elseif k=='test' then test(); return elseif k=='clear' then history={}; active={}; deferred={}; xpDisplay={}; return
    elseif k=='help' then print('[Echo] '..help); return elseif k=='on' or k=='off' then cfg.enabled=k=='on'; active={}; deferred={}; if k=='on' then fault=nil; pending_error=nil else local lines=conquest_pending; conquest_pending={}; for _,line in ipairs(lines) do print(line) end end
    elseif k=='strict' then print('[Echo] NPC filtering moved to Chronicle; /chronicle npcquiet on or off.'); return
    elseif ({hide=true,world=true,combat=true,compact=true,system=true,status=true,emotes=true})[k] and (v=='on' or v=='off') then cfg[k]=v=='on'
    elseif ({font=true,seconds=true,opacity=true,height=true,battlex=true,battley=true})[k] and tonumber(v) then cfg[k]=tonumber(v)
    elseif k=='placement' and (v=='side' or v=='legacy') then cfg.placement=v
    elseif k=='reset' then settings.reset(); cfg=settings.load(defaults); active={}; deferred={}; fault=nil; pending_error=nil else print('[Echo] '..help); return end
    save(); if cfg.enabled then push('system','Echo: '..k..' '..v,0) else print('[Echo] Disabled; native chat restored for new messages.') end
end);

local summaryRelease={}
local function ledgerInput(kind,e)
    if e.injected then return end
    local id=tonumber(e.button); local state=tonumber(e.state); if not id or state==nil then return end
    local key=kind..':'..id; local action,pressed
    if kind=='x' then action=({[0]='prev',[1]='next',[2]='tabprev',[3]='tabnext',[12]='toggle',[13]='back',[14]='clear',[8]='tabprev',[9]='tabnext'})[id]; pressed=state==1
    elseif id==32 then action=({[0]='prev',[9000]='tabnext',[18000]='next',[27000]='tabprev'})[state]; pressed=action~=nil
    else action=({[49]='toggle',[50]='back',[48]='clear',[52]='tabprev',[53]='tabnext'})[id]; pressed=state==128 end
    if not pressed then if summaryRelease[key] then summaryRelease[key]=nil; e.blocked=true end; return end
    if summaryRelease[key] then e.blocked=true; return end
    if not history_open[1] or focus.other('ledger') then return end
    summaryRelease[key]=true; e.blocked=true; if not action then return end
    if action=='back' then if confirmClear then confirmClear=false else history_open[1]=false; focus.release('ledger') end
    elseif action=='clear' then if not summaryMode or tab==#tabs then confirmClear=not confirmClear end
    elseif action=='toggle' then if confirmClear then history={}; confirmClear=false; ledgerPage=1 else if summaryMode then tab=tab%#tabs+1 else summaryMode=true; tab=1 end; ledgerPage=1 end
    elseif action=='tabprev' or action=='tabnext' then if summaryMode then tab=(tab-1+(action=='tabnext' and 1 or -1))%#tabs+1; ledgerPage=1 else ledgerPage=math.max(1,ledgerPage+(action=='tabnext' and 1 or -1)) end
    elseif action=='prev' then ledgerPage=math.max(1,ledgerPage-1)
    elseif action=='next' then ledgerPage=ledgerPage+1 end
end
ashita.events.register('xinput_button','echo_summary_back_x',function(e) ledgerInput('x',e) end)
ashita.events.register('dinput_button','echo_summary_back_d',function(e) ledgerInput('d',e) end)
