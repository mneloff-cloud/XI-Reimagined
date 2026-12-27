-- XI: Aether 0.7.49 - Adventure Record | Minzara & Asher
-- XIRML party companion; optional controller management module. No packet injection or memory writes.
addon.name='aether'; addon.author='Minzara and Asher'; addon.version='0.7.49';
addon.desc='Single-player party menu presentation for XI Forever.';
require('common');
local imgui=require('imgui'); local bit=require('bit'); local settings=require('settings');
local cfg=T{enabled=true,auto=true,width=.725,trace=false,battle=true,target=true,layoutVersion=7,dock=100,dim=0,echoCompat=true,tacticalField=true,tacticalFieldRevision=1,tacticalHint=true,tacticalScale=100,faces=T{},rememberedFaces=T{}};
local sig=0; local menu=nil; local lastmenu=nil; local preview=false; local live=false;
local err_once=false; local suppressed=false; local previewUntil=0; local roster={}; local nextPoll=0; local inbattle=false; local battleUntil=0;
local zoneName=nil; local targetInfo=nil; local secondaryTarget=nil; local hasTarget=false; local subtarget=false; local selectedSid=nil; local actionUntil=0; local echoCompatAt=nil; local echoCompatDone=false; local faceCache={}; local portraitStatus={}; local now=os.clock;
pcall(function() local ffi=require('ffi'); ffi.cdef[[unsigned long long __stdcall GetTickCount64(void);]]; local k=ffi.load('kernel32'); now=function() return tonumber(k.GetTickCount64())/1000 end end);
local playtime=assert(loadfile(addon.path..'\\playtime.lua'))(); local playRecord=playtime.new();
local jobs={'WAR','MNK','WHM','BLM','RDM','THF','PLD','DRK','BST','BRD','RNG','SAM','NIN','DRG','SMN','BLU','COR','PUP','DNC','SCH','GEO','RUN'};
local jobnames={'Warrior','Monk','White Mage','Black Mage','Red Mage','Thief','Paladin','Dark Knight','Beastmaster','Bard','Ranger','Samurai','Ninja','Dragoon','Summoner','Blue Mage','Corsair','Puppetmaster','Dancer','Scholar','Geomancer','Rune Fencer'};
local roles={ [1]='steel',[2]='ember',[3]='ivory',[4]='violet',[5]='ember',[6]='leaf',[7]='steel',[8]='violet',[9]='leaf',[10]='gold',[11]='leaf',[12]='ember',[13]='violet',[14]='steel',[15]='aqua',[16]='steel',[17]='gold',[18]='gold',[19]='ember',[20]='ivory',[21]='leaf',[22]='aqua' };
local palette={steel={.39,.59,.81,1},ember={.76,.35,.28,1},ivory={.81,.79,.65,1},violet={.54,.40,.73,1},leaf={.32,.63,.47,1},gold={.78,.60,.29,1},aqua={.30,.70,.69,1}};
local C={bg={.025,.035,.050,1},panel={.045,.065,.088,1},card={.078,.115,.145,1},line={.25,.40,.45,1},gold={.89,.78,.55,1},teal={.37,.92,.80,1},text={.94,.95,.91,1},dim={.65,.75,.80,1},hp={.42,.79,.57,1},mp={.41,.65,.91,1},tp={.88,.69,.34,1},track={.16,.23,.29,1},red={.91,.38,.33,1}};
local function say(s) print('[Aether] '..tostring(s)) end
local function menuLog(message,reset)
    if not cfg.trace then return end
    pcall(function()
        local path=addon.path..'\\Aether-Menus.log'; local f=io.open(path,reset and 'w' or 'a');
        if f then f:write(os.date('%H:%M:%S')..' '..tostring(message)..'\n'); f:close(); end
    end)
end
local function clamp(n,a,b) return math.max(a,math.min(b,n)) end
local function get(o,k,i) local ok,v=pcall(function() if i==nil then return o[k](o) else return o[k](o,i) end end); if ok then return v end return nil end
local function nget(o,k,i) local v=tonumber(get(o,k,i)); if v and v>=0 and v<1e9 then return v end end
local function init()
    local ok,v=pcall(ashita.memory.find,'FFXiMain.dll',0,'8B480C85C974??8B510885D274??3B05',16,0);
    sig=ok and tonumber(v) or 0; sig=sig or 0;
end
local function readmenu()
    if sig<0x10000 then return nil end
    local ok,v=pcall(function()
        local pp=ashita.memory.read_uint32(sig); if not pp or pp<0x10000 then return nil end
        local obj=ashita.memory.read_uint32(pp); if obj==0 then return '' end; if not obj or obj<0x10000 then return nil end
        local h=ashita.memory.read_uint32(obj+4); if not h or h<0x10000 then return nil end
        local s=ashita.memory.read_string(h+0x46,16); if type(s)~='string' then return nil end
        return s:gsub('%z',''):match('^%s*(.-)%s*$'):lower();
    end); if ok then return v end
end
local function mainpage(s)
    if type(s)~='string' then return nil end
    local id=s:lower():match('(%S+)%s*$');
    if id=='menuwind' then return 1 elseif id=='socialme' then return 2 end
end
local function ismain(s) return mainpage(s)~=nil end
-- Only action-related windows; a short grace bridges transitions to a subtarget.
local actionMenus={playermo=true,magic=true,ability=true,abimenu=true,abiselec=true,mgcmenu=true,magselec=true,commenu=true,comgenre=true,iuse=true,muse=true,ause=true,ut_menu=true,subwindo=true};
local function isaction(s)
    if type(s)~='string' then return false end
    return actionMenus[s:lower():match('(%S+)%s*$')] == true
end
local coveredMenus={inventor=true,bank=true,equip=true,inspect=true,persona=true,profile=true,joblevel=true,masterle=true,level=true,btlskill=true,mgcskill=true,trdskill=true,statcom2=true,shop=true,money=true,evitem=true,merit1=true,configwi=true,searchma=true,region=true,mogcont=true,cmbmenu=true,trade=true,handover=true};
-- Native storage and sorting dialogs need their own unobstructed space.
local storageMenus={mogcont=true,storage=true,mogpost=true,bank=true,bankmenu=true,mnstorag=true,inventor=true,itmsortw=true,itmsort2=true,sortyn=true,itemctrl=true,trade=true,handover=true,moneyctr=true,iteminfo=true,auclist=true,auc3=true,aucyn=true,delivery=true,stringdl=true,post1=true,post2=true,shop=true,shopmain=true,shopbuy=true,shopsell=true,guildsho=true};
local function isStorageMenu(s)
    local id=type(s)=='string' and s:lower():match('(%S+)%s*$') or ''
    return storageMenus[id]==true or id:sub(1,3)=='auc'
end
local function covered(s)
    return ismain(s) or (type(s)=='string' and coveredMenus[s:lower():match('(%S+)%s*$')]==true);
end
local function echoCompat()
    if cfg.echoCompat==false then return end
    local ok,err=pcall(function() AshitaCore:GetChatManager():QueueCommand(-1,'/xirml chat off'); end);
    if not ok then menuLog('Echo chat compatibility command failed: '..tostring(err)) end
end
local function save() pcall(settings.save) end
local function sample()
    local a={}; local names={'Roven','Veku','Dark Knight','Lalria','Nihra','White Mage'}; local j={7,15,8,10,15,3}; local sub={1,5,6,3,3,4};
    for i=1,6 do a[i]={name=names[i],job=j[i],sub=sub[i],level=30,sublevel=15,hp=320+i*31,mp=88+i*25,tp=i*420,hpp=100-i*5,mpp=100-i*8,slot=i-1} end
    return a;
end
local function pollTarget(mm)
    targetInfo=nil; secondaryTarget=nil; hasTarget=false; subtarget=false; selectedSid=nil;
    pcall(function()
        local tm=mm:GetTarget(); local em=mm:GetEntity();
        local st=get(tm,'GetIsSubTargetActive'); subtarget=st==true or (tonumber(st) or 0)>0;
        -- Index 0 is the live cursor, index 1 the original target while subtargeting.
        local selected=nget(tm,'GetTargetIndex',0);
        local idx=subtarget and nget(tm,'GetTargetIndex',1) or selected;
        if not idx or idx==0 then idx=selected end
        if selected and selected>0 and selected<2304 then selectedSid=nget(em,'GetServerId',selected) end
        local function describe(i)
            if not i or i<=0 or i>=2304 then return nil end
            local mob=GetEntity(i); if not mob then return nil end
            local flags=nget(em,'GetSpawnFlags',i) or tonumber(mob.SpawnFlags) or 0;
            local hp=nget(em,'GetHPPercent',i) or tonumber(mob.HPPercent);
            local name=get(em,'GetName',i) or mob.Name;
            if type(name)~='string' or name=='' then return nil end
            if not hp or hp<0 or hp>100 then hp=nil end
            local distance=nil;
            local dist=nget(em,'GetDistance',i); local okd=dist~=nil;
            if not okd then okd,dist=pcall(function() return tonumber(mob.Distance) end) end;
            if okd and dist and dist>=0 and dist<1000000 then distance=math.sqrt(dist) end
            -- Enemy levels are not reliably exposed by the client.
            return {name=name,hp=hp,enemy=bit.band(flags,0x10)~=0,index=i,sid=nget(em,'GetServerId',i),distance=distance};
        end
        targetInfo=describe(idx); hasTarget=targetInfo~=nil;
        if subtarget and selected~=idx then secondaryTarget=describe(selected) end
        if not targetInfo then targetInfo=secondaryTarget; secondaryTarget=nil end
    end);
end
local function appearance(entity,idx,e)
    local race,face,rawRace,rawFace;
    if idx and idx>0 and idx<2304 and entity then
        rawRace=nget(entity,'GetRace',idx); rawFace=nget(entity,'GetLookHair',idx);
    end
    if e then
        local ok,r=pcall(function() return tonumber(e.Race) end); if ok and (not rawRace or rawRace<1 or rawRace>8) then rawRace=r end
        local ok2,f=pcall(function() return tonumber(e.Look.Hair) end); if ok2 and (not rawFace or rawFace>15) then rawFace=f end
    end
    if rawRace and rawRace>=1 and rawRace<=8 then race=rawRace end
    if rawFace and rawFace>=0 and rawFace<=15 then face=rawFace end
    -- Some clients pack a model category into the high nibble of the face word.
    -- Only accept a face with the known hair category, never an arbitrary model.
    if rawFace and rawFace>=0x1000 and rawFace<=0x100F then face=bit.band(rawFace,0x000F) end
    return race,face,rawRace,rawFace;
end
-- Read the real client status snapshots. Never guess missing squad effects or EXP.
local profile={}; local statusNames={};
-- Forever's public squad panel / compact EXP response protocol, also used by squadexp.
-- Passive listening first; request only while the full menu is visible, never alter squad rules.
local sq={owner=nil,slots={},incoming=nil,exp={},tried={},lastPanel=-1000,lastSend=-1000,lastChat=-1000,delta=false,sheet=nil,lastCommand=nil};
local function resetSquad(id)
    sq={owner=id,slots={},incoming=nil,exp={},tried={},lastPanel=-1000,lastSend=-1000,lastChat=-1000,delta=false,sheet=nil,lastCommand=nil};
end
local function panelLine(v)
    if v:match('^dlt|') then sq.delta=true; return end
    if v:match('^dend|') then sq.delta=false; return end
    if sq.delta or v:match('^d|') then return end
    if v:match('^full|') then sq.incoming={}; return end
    if v=='end' then
        if sq.incoming then
            for slot,old in pairs(sq.slots) do
                local new=sq.incoming[slot]; if not new or old.name~=new.name or old.job~=new.job then sq.exp[slot]=nil; sq.tried[slot]=nil end
            end
            sq.slots=sq.incoming; sq.incoming=nil; sq.lastPanel=now();
        end
        return
    end
    local slot,name,job,lv,sub,slv,role,mode,out=v:match('^(%d+)|([^|]+)|([^|]+)|(%d+)|([^|]+)|(%d+)|([^|]+)|([^|]+)|([01])');
    if slot then
        sq.incoming=sq.incoming or {}; sq.incoming[tonumber(slot)]={name=name,job=job:upper(),out=out=='1'};
    end
end
local function storeExp(slot,job,own,cur,needed,name)
    slot=tonumber(slot); own=tonumber(own); cur=tonumber(cur); needed=tonumber(needed);
    local mate=slot and sq.slots[slot];
    if not mate or not own or not cur or not needed or needed<0 or cur<0 or (needed>0 and cur>needed) or (name and name:lower()~=mate.name:lower()) then return end
    if job:upper()~=mate.job then return end
    sq.exp[slot]={name=mate.name,job=job:upper(),level=own,cur=cur,needed=needed,at=now()};
end
local function expLine(v)
    local slot,job,lv,sub,slv,own,cur,needed=v:match('^(%d+)|([^|]*)|(%d+)|([^|]*)|(%d+)|(%d+)|(%d+)|(%d+)%s*$');
    if slot then storeExp(slot,job,own,cur,needed) end
end
local function sheetLine(v)
    if v=='end' then
        local d=sq.sheet; sq.sheet=nil;
        if d and d.name and d.job and d.cur then
            if not d.slot then for k,m in pairs(sq.slots) do if m.name:lower()==d.name:lower() then d.slot=k; break end end end
            storeExp(d.slot,d.job,d.level,d.cur,d.needed,d.name);
        end
        return
    end
    local slot=v:match('^slot|(%d+)$'); if slot then sq.sheet={slot=tonumber(slot)}; return end
    local name=v:match('^hdr|([^|]+)|'); if name then sq.sheet=sq.sheet or {}; sq.sheet.name=name; return end
    local job,lv,cur,need=v:match('^exp|([^|]+)|(%d+)|(%d+)|(%d+)$');
    if sq.sheet and job then sq.sheet.job=job; sq.sheet.level=lv; sq.sheet.cur=cur; sq.sheet.needed=need end
end
local function squadText(e)
    if not sq.owner then return end
    local v=e.message; if type(v)~='string' or v=='' then v=e.message_modified or '' end; if type(v)~='string' then return end
    -- Ashita's chat colour markers are two bytes. Do not strip the pipe separators.
    v=v:gsub('[\30\31].',''):gsub('%z',''):gsub('%s+$','');
    if sq.lastCommand and now()-sq.lastSend<6 and v:find(sq.lastCommand:sub(6),1,true) then e.blocked=true; return end
    local at=v:find('squadpanel:',1,true); if at then panelLine(v:sub(at+11)); e.blocked=true; return end
    at=v:find('squadexp:',1,true); if at then expLine(v:sub(at+9)); e.blocked=true; return end
    at=v:find('squadsheet:',1,true); if at then sheetLine(v:sub(at+11)); e.blocked=true; return end
end
local function getSquadExp(m)
    for _,v in pairs(sq.exp) do if v.name:lower()==m.name:lower() and v.job==jobs[m.job] and now()-v.at<180 then return v end end
end
local function squadTick(t)
    if not sq.owner or #roster<2 or t-sq.lastSend<6 or t-sq.lastChat<3 then return end
    local ok,chat=pcall(function() return AshitaCore:GetChatManager() end); if not ok or not chat then return end
    local typing=get(chat,'IsInputOpen'); if typing==true or (tonumber(typing) or 0)~=0 then return end
    local cmd;
    if t-sq.lastPanel>60 then cmd='/say !squad panel'; sq.lastPanel=t; sq.incoming=nil; sq.delta=false;
    else
        for _,m in ipairs(roster) do if m.slot~=0 then
            for slot,mate in pairs(sq.slots) do
                if mate.name:lower()==m.name:lower() and mate.job==jobs[m.job] and mate.out and t-(sq.tried[slot] or -1000)>45 and (not sq.exp[slot] or t-sq.exp[slot].at>45) then
                    cmd='/say !squad sheet '..slot..' exp'; sq.tried[slot]=t; break
                end
            end
            if cmd then break end
        end end
    end
    if cmd then sq.lastSend=t; sq.lastCommand=cmd; pcall(function() chat:QueueCommand(1,cmd) end) end
end

local function readEffects(player,party,sid,slot)
    local ok,out=pcall(function()
        local ids={}; local seen={};
        local function add(id) if id and id>0 and id<1023 and id~=255 and not seen[id] then seen[id]=true; ids[#ids+1]=id end end
        if slot==0 then
            local buffs=get(player,'GetBuffs'); if not buffs then return nil end
            for i=0,31 do add(tonumber(buffs[i])) end
            return ids
        end
        for j=0,4 do
            if nget(party,'GetStatusIconsServerId',j)==sid then
                local raw=get(party,'GetStatusIcons',j); local mask=get(party,'GetStatusIconsBitMask',j);
                if raw==nil or mask==nil then return nil end
                local ffi=require('ffi'); local bits=ffi.new('uint64_t[1]'); bits[0]=mask;
                local bytes=ffi.cast('uint8_t*',bits);
                for k=0,31 do
                    local low=tonumber(raw[k]);
                    if low and low>=0 and low<=255 then
                        local high=math.floor(tonumber(bytes[math.floor(k/4)])/2^(2*(k%4)))%4;
                        add(low+256*high)
                    end
                end
                return ids
            end
        end
        return nil
    end); if ok then return out end
end
local function effectName(id)
    if statusNames[id] then return statusNames[id] end
    local ok,v=pcall(function() return AshitaCore:GetResourceManager():GetString('buffs.names',id) end);
    local known={[2]='Sleep',[3]='Poison',[4]='Paralyze',[5]='Blind',[6]='Silence',[7]='Petrify',[8]='Disease',[9]='Curse',[10]='Stun',[11]='Bind',[12]='Weight',[13]='Slow',[33]='Haste',[36]='Blink',[37]='Stoneskin',[40]='Protect',[41]='Shell',[42]='Regen',[43]='Refresh'};
    local name=ok and type(v)=='string' and v~='' and v or known[id] or ('#'..id);
    statusNames[id]=name; return name
end
local function poll()
    playtime.sync(playRecord,now());
    local mm=AshitaCore:GetMemoryManager(); pollTarget(mm); local p=mm and mm:GetParty(); local a={}; local fight=false;
    if not p then roster={}; targetInfo=nil; secondaryTarget=nil; inbattle=false; return end
    local entity=mm:GetEntity(); local player=mm:GetPlayer();
    profile={xp=nget(player,'GetExpCurrent'),needed=nget(player,'GetExpNeeded'),nation=nget(player,'GetNation'),rank=nget(player,'GetRank'),rankpoints=nget(player,'GetRankPoints'),attack=nget(player,'GetAttack'),defense=nget(player,'GetDefense')};
    pcall(function() local zid=nget(p,'GetMemberZone',0); if zid and zid>0 then zoneName=AshitaCore:GetResourceManager():GetString('zones.names',zid) end end); local login=nget(player,'GetLoginStatus'); if login and login~=2 then if sq.owner then resetSquad(nil) end; roster={}; targetInfo=nil; secondaryTarget=nil; inbattle=false; return end
    local id=nget(p,'GetMemberServerId',0); if not id or id==0 then if sq.owner then resetSquad(nil) end; roster={}; targetInfo=nil; secondaryTarget=nil; inbattle=false; battleUntil=0; faceCache={}; return end
    if sq.owner~=id then resetSquad(id); faceCache={} end
    -- Local player engagement remains authoritative even when the menu pointer is nil or an action menu is up.
    local ok,pe=pcall(GetPlayerEntity); if ok and pe then local good,st=pcall(function() return tonumber(pe.Status) end); if good and st==1 then fight=true end end
    for i=0,5 do
        local sid=nget(p,'GetMemberServerId',i); local name=get(p,'GetMemberName',i); local active=get(p,'GetMemberIsActive',i);
        if sid and sid>0 and type(name)=='string' and name~='' and (i==0 or (active~=0 and active~=false)) then
            local m={slot=i,name=name,job=nget(p,'GetMemberMainJob',i),sub=nget(p,'GetMemberSubJob',i),level=nget(p,'GetMemberMainJobLevel',i),sublevel=nget(p,'GetMemberSubJobLevel',i),hp=nget(p,'GetMemberHP',i),mp=nget(p,'GetMemberMP',i),tp=nget(p,'GetMemberTP',i),hpp=nget(p,'GetMemberHPPercent',i),mpp=nget(p,'GetMemberMPPercent',i)};
            local idx=nget(p,'GetMemberTargetIndex',i); if (not idx or idx==0) and entity then idx=nget(entity,'GetEntityIndexById',sid) end;
            local e=nil;
            if i==0 and ok then e=pe elseif idx and idx>0 then local valid,v=pcall(GetEntity,idx); if valid then e=v end end
            local verified=idx and idx>0 and idx<2304 and entity and nget(entity,'GetServerId',idx)==sid;
            if e then
                local yes,status,server=pcall(function() return tonumber(e.Status),tonumber(e.ServerId) end);
                if yes and server==sid then verified=true; if status==1 then fight=true end end
            end
            if i==0 and not verified and e then -- the player entity is authoritative for the local member
                local yes,ei=pcall(function() return tonumber(e.TargetIndex) end);
                if yes and ei and ei>0 then idx=ei; verified=nget(entity,'GetServerId',idx)==sid end
            end
            if verified then
                local race,face,rr,ff=appearance(entity,idx,e);
                m.rawrace=rr; m.rawface=ff;
                if race and face then
                    faceCache[sid]={race=race,face=face};
                    cfg.rememberedFaces=cfg.rememberedFaces or T{};
                    local key=tostring(id)..':'..name:lower(); local old=cfg.rememberedFaces[key];
                    if type(old)~='table' or old.race~=race or old.face~=face then
                        cfg.rememberedFaces[key]={race=race,face=face}; save();
                    end
                end
            end
            local remembered=cfg.rememberedFaces and cfg.rememberedFaces[tostring(id)..':'..name:lower()];
            local known=faceCache[sid] or remembered;
            if type(known)=='table' then
                local r,f=tonumber(known.race),tonumber(known.face);
                if r and f and r>=1 and r<=8 and f>=0 and f<=15 then m.race=r; m.face=f end
            end
            local override=cfg.faces and cfg.faces[name:lower()];
            if type(override)=='table' then m.race=tonumber(override.race); m.face=tonumber(override.face) end
            m.sid=sid; m.index=idx; m.verified=verified==true; m.effects=readEffects(player,p,sid,i);
            if i==0 then if profile.xp and profile.needed then m.exp={cur=profile.xp,needed=profile.needed,level=m.level} end else m.exp=getSquadExp(m) end;
            a[#a+1]=m;
        end
    end
    roster=a; if fight then battleUntil=now()+3 end; inbattle=fight or now()<battleUntil;
end
-- Actual face pixels, not a D3D texture. The optional cache is produced locally from Forever's own images.
-- 40x48, RGB24. Worst case for six portraits: 11,520 rectangles, 46,080 vertices, below a 16-bit draw-list index limit.
local pixels, pixelErrors={},{}; local PW,PH=40,48;
local facePrefixes={'Hm','Hf','Em','Ef','Tm','Tf','M','G'};
local function reportPortrait(m,reason)
    if portraitStatus[m.name]~=reason then portraitStatus[m.name]=reason; menuLog('Portrait '..m.name..': '..reason) end
end
local gdip,gdipToken;
local function openGdip(ffi)
    if gdip and gdipToken then return gdip end
    if not pcall(ffi.typeof,'AetherGdiStartupInput') then
        ffi.cdef[[
            typedef struct { uint32_t version; void* debug; int suppressBackground; int suppressCodecs; } AetherGdiStartupInput;
            int __stdcall GdiplusStartup(uintptr_t*, const AetherGdiStartupInput*, void*);
            void __stdcall GdiplusShutdown(uintptr_t);
            int __stdcall GdipCreateBitmapFromFile(const wchar_t*, void**);
            int __stdcall GdipDisposeImage(void*);
            int __stdcall GdipGetImageWidth(void*, unsigned int*);
            int __stdcall GdipGetImageHeight(void*, unsigned int*);
            int __stdcall GdipBitmapGetPixel(void*, int, int, uint32_t*);
        ]];
    end
    local lib=ffi.load('gdiplus'); local input=ffi.new('AetherGdiStartupInput[1]'); input[0].version=1;
    local token=ffi.new('uintptr_t[1]'); local status=lib.GdiplusStartup(token,input,nil);
    if status~=0 then error('GDI+ startup='..tostring(status)) end
    gdip=lib; gdipToken=token; return lib;
end

local function encodeRuns(raw)
    local PW,PH=PW,PH; if #raw==44*52*3 then PW,PH=44,52 end
    if #raw~=PW*PH*3 then return nil,'RGB cache length='..#raw end
    local rows={}; local at=1;
    for y=0,PH-1 do
        local row={}; local last=nil; local first=0;
        for x=0,PW-1 do
            local r,g,b=raw:byte(at,at+2); at=at+3;
            -- quantize to 6 bits only for merging adjacent pixels, with no loss of geometry.
            r=math.floor(r/4)*4; g=math.floor(g/4)*4; b=math.floor(b/4)*4;
            local color=4278190080+r+g*256+b*65536;
            if last and last~=color then row[#row+1]={first,x,last}; first=x end
            last=color;
        end
        row[#row+1]={first,PW,last}; rows[y+1]=row;
    end
    rows.w=PW; rows.h=PH; return rows;
end
local function decodePixels(path)
    local ffi=require('ffi'); local g=openGdip(ffi);
    local wide=ffi.new('wchar_t[?]',#path+1); local converted=false;
    pcall(function()
        pcall(ffi.cdef,[[int __stdcall MultiByteToWideChar(unsigned int, unsigned long, const char*, int, wchar_t*, int);]]);
        converted=ffi.load('kernel32').MultiByteToWideChar(0,0,path,-1,wide,#path+1)>0;
    end);
    if not converted then for i=1,#path do wide[i-1]=path:byte(i) end end
    local image=ffi.new('void*[1]'); local st=g.GdipCreateBitmapFromFile(wide,image);
    if st~=0 or image[0]==nil then return nil,'GDI+ image open='..tostring(st) end
    local bitmap=image[0];
    local ok,result=pcall(function()
        local w,h=ffi.new('unsigned int[1]'),ffi.new('unsigned int[1]');
        if g.GdipGetImageWidth(bitmap,w)~=0 or g.GdipGetImageHeight(bitmap,h)~=0 or w[0]==0 or h[0]==0 then error('invalid image dimensions') end
        local sw,sh=tonumber(w[0]),tonumber(h[0]);
        local cropw=math.min(sw,sh*PW/PH); local croph=math.min(sh,sw*PH/PW);
        local left=(sw-cropw)/2; local top=(sh-croph)/2;
        local pix=ffi.new('uint32_t[1]'); local chunks={};
        for y=0,PH-1 do for x=0,PW-1 do
            local sx=math.min(sw-1,math.floor(left+(x+.5)*cropw/PW)); local sy=math.min(sh-1,math.floor(top+(y+.5)*croph/PH));
            local code=g.GdipBitmapGetPixel(bitmap,sx,sy,pix); if code~=0 then error('GDI+ pixel='..tostring(code)) end
            local v=tonumber(pix[0]); chunks[#chunks+1]=string.char(math.floor(v/65536)%256,math.floor(v/256)%256,v%256);
        end end
        return table.concat(chunks);
    end);
    g.GdipDisposeImage(bitmap);
    if not ok then return nil,tostring(result) end
    return result;
end
local function readfile(path)
    local f=io.open(path,'rb'); if not f then return nil end; local data=f:read('*a'); f:close(); return data;
end
local function portraitPixels(m)
    local name=m.name; if type(name)~='string' or not name:match('^[%w_ %-]+$') then return nil end
    local root=addon.path; if type(root)~='string' then reportPortrait(m,'addon path unavailable'); return nil end
    root=root:gsub('[\\/]+$','');
    local prefix=facePrefixes[m.race or 0]; local face=m.face; local file=nil;
    if prefix and face and face>=0 and face<=15 then file=prefix..tostring(math.floor(face/2)+1)..(face%2==0 and 'a' or 'b') end
    local key=name..'|'..tostring(file);
    if pixels[key]~=nil then return pixels[key] or nil end
    local candidates={root..[[\portraits\]]..name..'.png',root..[[\portraits\]]..name..'.jpg'};
    if file then
        for _,dir in ipairs({root..[[\portraits]],root..[[\..\..\..\assets\faces]]}) do
            for _,ext in ipairs({'.png','.jpg','.jpeg'}) do candidates[#candidates+1]=dir..'\\'..file..ext end
        end
    end
    -- Custom named portraits take precedence; otherwise the preconverted cache avoids Windows codec and D3D issues.
    local custom=readfile(candidates[1]) and candidates[1] or (readfile(candidates[2]) and candidates[2] or nil);
    local raw,reason=nil,nil;
    if not custom and file then
        local high=root..[[\portrait-cache\]]..file..'.rgb44'; raw=readfile(high);
        if not raw or #raw~=44*52*3 then local cache=root..[[\portrait-cache\]]..file..'.rgb'; raw=readfile(cache) end;
        if raw and #raw~=PW*PH*3 and #raw~=44*52*3 then reason='invalid cache size'; raw=nil end
        if raw then reason='local RGB cache '..file end
    end
    if not raw then
        local path=custom;
        if not path then for _,candidate in ipairs(candidates) do local f=io.open(candidate,'rb'); if f then f:close(); path=candidate; break end end end
        if path then
            local ok,data,why=pcall(decodePixels,path);
            if ok and data then raw=data; reason='GDI+ pixels '..path;
            else
                local content=readfile(path) or ''; local magic={}; for i=1,math.min(12,#content) do magic[#magic+1]=string.format('%02X',content:byte(i)) end
                reason='decode failed: '..tostring(ok and why or data)..' bytes='..#content..' magic='..table.concat(magic,' ')..' | run AETHER-PREPARE-PORTRAITS.cmd';
            end
        else reason='missing source for '..tostring(file)..' race='..tostring(m.race)..' face='..tostring(m.face) end
    end
    if raw then
        local rows,why=encodeRuns(raw);
        if rows then pixels[key]=rows; reportPortrait(m,'ready: '..reason); return rows end
        reason=why;
    end
    pixels[key]=false; pixelErrors[key]=reason; reportPortrait(m,reason or 'unknown failure'); return nil;
end
local function releaseTextures() pixels={}; pixelErrors={} end
local function u(c) return imgui.GetColorU32(c) end
local bridge;
local focus=assert(loadfile(AshitaCore:GetInstallPath()..'addons/aether/xi_focus.lua'))()
local shortcuts; pcall(function() shortcuts=assert(loadfile(addon.path..'\\field_shortcuts.lua'))() end)
local externalUntil=0
local function foreignMenu() return now()<externalUntil or focus.other('aether') end
local tacticalPending=nil;
local tacticalXlib=nil; local hintAt=0; local hintPad=false
pcall(function()
    local ffi=require('ffi'); ffi.cdef[[typedef struct { uint32_t packet; uint16_t buttons; uint8_t lt; uint8_t rt; int16_t lx,ly,rx,ry; } XIAetherTacticalPad; uint32_t __stdcall XInputGetState(uint32_t, XIAetherTacticalPad*);]];
    for _,name in ipairs({'xinput1_4','xinput1_3','xinput9_1_0'}) do local ok,v=pcall(ffi.load,name); if ok then tacticalXlib=v; break end end
end)
local function tacticalZone()
    return nget(AshitaCore:GetMemoryManager():GetParty(),'GetMemberZone',0)
end
-- Tactical orders are a field overlay, not the full out-of-combat management deck.
-- The native battle root can stay open for the entire engagement.
local function fieldReady()
    if foreignMenu() then return false,'another overlay' end
    if not cfg.enabled or not sq.owner or #roster==0 or preview or live then return false,'overlay/roster unavailable' end
    local ok,yes,why=pcall(function()
        local mm=AshitaCore:GetMemoryManager(); local me=GetPlayerEntity(); local state=me and tonumber(me.Status)
        local zone=tacticalZone()
        if (state~=0 and state~=1 and state~=5 and state~=85) or nget(mm:GetPlayer(),'GetLoginStatus')~=2 or nget(mm:GetParty(),'GetMemberServerId',0)~=sq.owner or not zone or zone==0 then return false,'player unavailable' end
        local native=readmenu()
        local root=type(native)=='string' and native:match('(%S+)%s*$') or nil
        -- Allow only empty field or the ordinary engaged battle command root.
        -- Never take over magic/ability/item lists, storage, or unknown windows.
        if native~='' and not (state==1 and root=='playermo') then return false,'native menu '..tostring(native) end
        -- An engaged target lock can retain the subtarget flag even on the battle root.
        -- Idle target selection remains protected; selected action lists are excluded above.
        if subtarget and state~=1 then return false,'idle subtarget' end
        local v=get(AshitaCore:GetChatManager(),'IsInputOpen'); if v==nil or v==true or (tonumber(v) or 0)~=0 then return false,'chat input' end
        return true,'ready'
    end); if not ok then return false,'read failure: '..tostring(yes) end; return yes,why
end
local systemTrigger=false
local guildTrigger=false
local function pollGuildTrigger()
    if not tacticalXlib then return false end
    local ok,pressed=pcall(function() local pad=require('ffi').new('XIAetherTacticalPad[1]'); local count,down=0,false; for i=0,3 do if tacticalXlib.XInputGetState(i,pad)==0 then count=count+1; down=pad[0].rt>100 and pad[0].lt<30 end end; return count==1 and down end)
    local edge=ok and pressed and not guildTrigger; guildTrigger=ok and pressed or false; return edge
end
local function pollSystemTrigger()
    if not tacticalXlib then return end
    local ok,pressed=pcall(function() local pad=require("ffi").new("XIAetherTacticalPad[1]"); local count,down=0,false; for i=0,3 do if tacticalXlib.XInputGetState(i,pad)==0 then count=count+1; down=pad[0].lt>100 and pad[0].rt<30 end end; return count==1 and down end)
    local edge=ok and pressed and not systemTrigger; systemTrigger=ok and pressed or false
    return edge
end
local function fieldPad(clear)
    if not tacticalXlib then return false end
    local ok,yes=pcall(function()
        local ffi=require('ffi'); local pad=ffi.new('XIAetherTacticalPad[1]'); local count=0
        for i=0,3 do if tacticalXlib.XInputGetState(i,pad)==0 then count=count+1; local p=pad[0]; if clear and (p.lt>15 or p.rt>15) then return false end end end
        return count==1
    end); return ok and yes
end
local function fieldShortcut(kind)
    return cfg.tacticalField==true and kind=='x' and fieldReady() and fieldPad(true)
end
-- The hint advertises a physical key only when that shortcut is enabled and a pad is detected.
local function fieldHint()
    if cfg.tacticalHint==false or not cfg.enabled or not bridge or not bridge.enabled or bridge.active or not shortcuts or (not shortcuts.visible(focus,'aether') and not fieldReady()) then return nil end
    local t=now(); if t>=hintAt then hintAt=t+.25; hintPad=fieldPad(false) end
    if cfg.tacticalField==true and hintPad then return 'LB / L1', 'Squad commands', not fieldReady() end
    return 'LB / L1', 'Squad commands', true
end
local function bridgeReady()
    if foreignMenu() or not cfg.enabled or suppressed or not sq.owner or #roster==0 then return false end
    return ismain(readmenu())
end
local guideModule;
local function fieldGuide()
    local mm=AshitaCore:GetMemoryManager(); local zid=nget(mm:GetParty(),'GetMemberZone',0)
    if not guideModule then local ok,m=pcall(function() return assert(loadfile(addon.path..'\\field_guide.lua'))() end); if ok then guideModule=m end end
    if not guideModule then return nil,'Field guide module missing' end
    local ok,rows,err=pcall(guideModule.load,AshitaCore:GetInstallPath(),zid)
    if not ok then return nil,'Unable to read local MobDB data' end
    return rows,err,zoneName,targetInfo and targetInfo.enemy and targetInfo or nil
end
local function guideDetails(data)
    return guideModule.details(data,function(id)
        local ok,name=pcall(function() local r=AshitaCore:GetResourceManager():GetItemById(id); return r and r.Name[1] end)
        return ok and type(name)=='string' and name~='' and name or nil
    end)
end
local function bridgeInit()
    local ok,result=pcall(function()
        local module=assert(loadfile(addon.path..'\\controller_bridge.lua'))();
        return module.new({now=now,owner=function() return sq.owner end,ready=bridgeReady,log=menuLog,
            party=function() return roster end,fieldReady=fieldReady,fieldShortcut=fieldShortcut,zone=tacticalZone,enemyTarget=function() return targetInfo and targetInfo.enemy and (not targetInfo.hp or targetInfo.hp>0) and targetInfo.sid end,
            fieldGuide=fieldGuide,guideDetails=guideDetails,
            itemInfo=function(id)
                if not id or id<=0 then return nil end
                local ok,r=pcall(function() return AshitaCore:GetResourceManager():GetItemById(id) end)
                if not ok or not r then return nil end
                local function field(k,i) local good,v=pcall(function() local v=r[k]; if i then return v[i] end; return tonumber(v) end); return good and v or nil end
                return {description=field('Description',1),level=field('Level'),damage=field('Damage'),delay=field('Delay')}
            end,
            itemJobs=function(id) local ok,v=pcall(function() local r=AshitaCore:GetResourceManager():GetItemById(id); return r and tonumber(r.Jobs) end); return ok and v or nil end,
            echoControl=function(key,value)
                local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-echo-controls.txt','r'); if not f then return nil end
                local current; for line in f:lines() do local k,v=line:match('^(%w+)=(.+)$'); if k==key then current=tonumber(v); if k=='placement' and (v=='side' or v=='legacy') then current=v end; if v=='true' then current=true elseif v=='false' then current=false end; break end end; f:close()
                if current~=nil and value~=nil then AshitaCore:GetChatManager():QueueCommand(-1,'/xecho '..key..' '..(type(value)=='boolean' and (value and 'on' or 'off') or tostring(value))) end
                return current
            end,
            preferences=function(key,value)
                local atlasKeys={atlasMini=100,atlasInfo=100,atlasZoom=46,atlasTheme=1,atlasFull=100,atlasMarker=100,atlasParty=100,atlasOpacity=97,atlasSpeed=118,atlasX=100,atlasY=10}
                if atlasKeys[key] then
                    local file=AshitaCore:GetInstallPath()..'config/addons/xi-atlas-visual.txt'
                    local vals={100,100,46,1,100,100,100,97,118,100,10}; local keys={'atlasMini','atlasInfo','atlasZoom','atlasTheme','atlasFull','atlasMarker','atlasParty','atlasOpacity','atlasSpeed','atlasX','atlasY'}
                    pcall(function() local f=io.open(file,'r'); if f then for i=1,#keys do vals[i]=f:read('*n') or vals[i] end; f:close() end end)
                    for i,k in ipairs(keys) do if k==key then if type(value)=='number' then vals[i]=value; local f=io.open(file,'w'); if f then f:write(table.concat(vals,' ')); f:close() end end; return vals[i] end end
                end
                local extra={partyX=100,partyY=100,partyOpacity=96,partyMask=63}; if extra[key] then if type(value)=='number' then cfg[key]=value; save() end; return tonumber(cfg[key]) or extra[key] end
                if key=='partyScale' then if type(value)=='number' then cfg.partyScale=clamp(value,75,110); save() end; return tonumber(cfg.partyScale) or 100 end
                if key=='battle' or key=='target' or key=='tacticalHint' or key=='tacticalField' then if type(value)=='boolean' then cfg[key]=value; save() end; return cfg[key]~=false end
                if key=='tacticalScale' then if type(value)=='number' then cfg.tacticalScale=clamp(value,80,130); save() end; return tonumber(cfg.tacticalScale) or 100 end
                if key=='dim' then if type(value)=='number' then cfg.dim=clamp(value,0,.35); save() end; return tonumber(cfg.dim) or 0 end
                if key=='dock' then if type(value)=='number' then cfg.dock=clamp(value,50,100); save() end; return tonumber(cfg.dock) or 100 end
                if key=='width' then if type(value)=='number' then cfg.width=clamp(value,.52,.84); save() end; return cfg.width end
            end,
            typing=function()
                local chat=AshitaCore:GetChatManager(); local v=get(chat,'IsInputOpen');
                return v==true or (tonumber(v) or 0)~=0 or now()-sq.lastChat<3 or now()-sq.lastSend<3
            end,
            send=function(cmd) sq.lastSend=now(); sq.lastCommand=cmd; AshitaCore:GetChatManager():QueueCommand(1,cmd) end,
            external=function(cmd)
                live=false; focus.release('aether')
                if cmd=='/xigambits frommenu' or cmd=='/gearshift frommenu' then
                    -- Same external-command handoff as Journal/Lore. Keep the native menu
                    -- available underneath and suspend Aether until the library takes focus.
                    suppressed=false; externalUntil=now()+1.25
                elseif cmd:match('^/journal%s') or cmd=='/journal' or cmd:match('^/atlas%s') or cmd=='/xecho summary' or cmd=='/chronicle lore compendium' then
                    suppressed=false; externalUntil=now()+.55
                else suppressed=true end
                AshitaCore:GetChatManager():QueueCommand(-1,cmd)
            end});
    end);
    if ok then bridge=result else menuLog('Command Deck unavailable: '..tostring(result)); say('Command Deck unavailable; normal menu unchanged.') end
end
local function bridgeSafe(method,...)
    if not bridge then return end
    local ok,err=pcall(bridge[method],bridge,...);
    if not ok then pcall(bridge.close,bridge); bridge.enabled=false; menuLog('Command Deck error: '..tostring(err)); say('Command Deck disabled safely; normal menu unchanged.') end
end

-- Independent of the ImGui canvas. Never take input or cover a trade picker.
local jobDisplay={trade=false}
function jobDisplay.hide()
    if jobDisplay.font and jobDisplay.shown then
        jobDisplay.font.visible=false
        jobDisplay.shown=false
    end
end
function jobDisplay.update(id,allow)
    local j=jobDisplay
    if id=='trade' or id=='handover' then j.trade=true
    elseif id=='equip' then j.trade=false
    elseif id~='inventor' and id~='mnstorag' and id~='iteminfo' and id~='itemctrl' then
        j.trade=false
    end
    if not allow or j.trade or (id~='equip' and id~='inventor' and id~='inspect' and id~='bank') then
        return j.hide()
    end
    local inv=AshitaCore:GetMemoryManager():GetInventory()
    local key=tonumber(inv:GetSelectedItemId())
    if not key or key<=0 or key>=65535 then return j.hide() end
    local size=imgui.GetIO().DisplaySize
    local w,h=tonumber(size.x),tonumber(size.y)
    if j.shown and key==j.key and w==j.w and h==j.h then return end
    local item=AshitaCore:GetResourceManager():GetItemById(key)
    local mask=item and tonumber(item.Jobs)
    if not mask or mask==0 or (tonumber(item.Slots) or 0)==0 then return j.hide() end
    local allowed={}
    for index,abbr in ipairs(jobs) do
        if bit.band(mask,bit.lshift(1,index))~=0 then allowed[#allowed+1]=abbr end
    end
    if #allowed==0 then return j.hide() end
    local ok,label=pcall(function() return item.Name[1] end)
    if not ok or type(label)~='string' or not label:find('%S') then label='Item #'..key end
    local lines={label:sub(1,36)..'   |   Eligible jobs'}
    if #allowed==#jobs then lines[2]='All jobs'
    else
        for first=1,#allowed,7 do
            lines[#lines+1]=table.concat(allowed,'  ',first,math.min(first+6,#allowed))
        end
    end
    if not j.font then
        j.font=require('fonts').new(T{
            visible=false,can_focus=false,locked=true,auto_resize=true,
            font_family='Segoe UI',bold=true,color=0xFFFFE8AB,
            color_outline=0xFF08101C,padding=0.35,
            background=T{visible=true,color=0xF2111D2D,can_focus=false,locked=true}
        })
    end
    local f=j.font
    f.font_height=math.max(11,math.floor(math.min(w/96,h/54)))
    f.position_x=math.floor(w*.46)
    f.position_y=math.floor(h*.17)
    f.text=table.concat(lines,'\n')
    f.visible=true
    j.key,j.w,j.h,j.shown=key,w,h,true
end
local function renderer(sw,sh,mode,people)
    local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoFocusOnAppearing,ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_NoCollapse,ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoBackground);
    imgui.SetNextWindowPos({0,0},ImGuiCond_Always); imgui.SetNextWindowSize({sw,sh},ImGuiCond_Always);
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding,{0,0}); imgui.PushStyleVar(ImGuiStyleVar_WindowBorderSize,0);
    local began=imgui.Begin(mode=='tactical' and '##aether_tactical_canvas' or mode=='tactical_hint' and '##aether_tactical_hint' or '##aether_canvas',nil,flags);
    local ok,err=pcall(function()
        if not began then return end
        local d=imgui.GetWindowDrawList()
        if mode=='eligibility' and imgui.GetForegroundDrawList then
            local ok,front=pcall(imgui.GetForegroundDrawList)
            if ok and front then d=front end
        end
        local font=imgui.GetFont(); local base=math.max(1,tonumber(imgui.GetFontSize()) or 16);
        local s=math.min(sw/1280,sh/720); if mode=='battle' or mode=='field' then s=s*clamp((tonumber(cfg.partyScale) or 100)/100,.75,1.1) end; if mode=='tactical' then s=s*clamp((tonumber(cfg.tacticalScale) or 100)/100,.8,1.3) end; local ox=(sw-1280*s)/2; local oy=(sh-720*s)/2;
        -- At wider aspect ratios use the actual left edge; leave native right-side commands free.
        ox=0; local ww=sw/s; local hh=sh/s; oy=0;
        local function p(x,y) return {ox+x*s,oy+y*s} end
        local function rect(x,y,w,h,c,r) if w>0 and h>0 then d:AddRectFilled(p(x,y),p(x+w,y+h),u(c),(r or 0)*s) end end
        local function line(x,y,w,c) rect(x,y,w,1,c) end
        local explicit=pcall(function() d:AddText(font,16*s,p(0,0),0,' ') end);
        local function text(x,y,t,z,c)
            t=tostring(t or '—'); if explicit and mode~='eligibility' then d:AddText(font,z*s,p(x,y),u(c or C.text),t) else d:AddText(p(x,y),u(c or C.text),t) end
        end
        if mode=='eligibility' then
            local inv=AshitaCore:GetMemoryManager():GetInventory()
            local id=tonumber(inv:GetSelectedItemId())
            if not id or id<=0 or id>=65535 then return end
            local item=AshitaCore:GetResourceManager():GetItemById(id)
            local mask=item and tonumber(item.Jobs)
            if not mask or mask==0 or (tonumber(item.Slots) or 0)==0 then return end
            local JOB={'WAR','MNK','WHM','BLM','RDM','THF','PLD','DRK','BST','BRD','RNG','SAM','NIN','DRG','SMN','BLU','COR','PUP','DNC','SCH','GEO','RUN'}
            local names={}
            for i,j in ipairs(JOB) do if bit.band(mask,bit.lshift(1,i))~=0 then names[#names+1]=j end end
            if #names==0 then return end
            local label=inv:GetSelectedItemName()
            if type(label)~='string' or not label:find('%S') then
                if jobDisplay.trade then return end
                local ok,name=pcall(function() return item.Name[1] end)
                label=ok and type(name)=='string' and name:find('%S') and name or ('Item #'..id)
            end
            local all=#names==#JOB
            local second=not all and #names>11
            local x=math.floor((ww-480)/2)
            local y=math.floor(hh*.16)
            rect(x,y,480,second and 76 or 56,C.panel,6)
            line(x+5,y,470,C.teal)
            text(x+12,y+6,'Eligible jobs  /  '..label:sub(1,38),16,C.gold)
            text(x+12,y+28,all and 'All jobs' or table.concat(names,'  ',1,math.min(11,#names)),16,C.text)
            if second then text(x+12,y+48,table.concat(names,'  ',12),16,C.text) end
            return
        end
        local function poly(a,b,c,col) if d.AddTriangleFilled then d:AddTriangleFilled(p(a[1],a[2]),p(b[1],b[2]),p(c[1],c[2]),u(col)) end end
        local function diamond(x,y,r,c1,c2)
            poly({x,y-r},{x-r*.63,y},{x,y+r},c1); poly({x,y-r},{x+r*.63,y},{x,y+r},c2 or c1)
        end
        -- Fine geometric gold inlays: deliberately drawn outside the portrait pixels and text.
        local function corner(x,y,dx,dy,len,col)
            local a=dx>0 and x or x-len; local b=dy>0 and y or y-len;
            rect(a,y,len,1,col); rect(x,b,1,len,col);
            poly({x,y},{x+dx*6,y},{x,y+dy*6},col);
        end
        local function fit(t,maxw,maxsize,minsize)
            return math.max(minsize or 10,math.min(maxsize,maxw/(math.max(1,#t)*.62)))
        end
        if mode=='tactical' then bridge:drawTactical({rect=rect,text=text,fit=fit,C=C,hh=hh,ww=ww,battle=inbattle or (GetPlayerEntity() and tonumber(GetPlayerEntity().Status)==1)}); return end
        if mode=='tactical_hint' then
            local key,label=fieldHint(); if key then bridge:drawTacticalHint({rect=rect,text=text,fit=fit,C=C,hh=hh},key,label) end; return
        end
        local function circle(x,y,r,c) if d.AddCircleFilled then d:AddCircleFilled(p(x,y),r*s,u(c),24) else rect(x-r,y-r,r*2,r*2,c,r) end end
        local function portrait(x,y,w,h,m)
            -- Original job archetype illustration; not a claim to reproduce a character's face.
            local c=palette[roles[m.job] or 'steel']; local shadow={c[1]*.45,c[2]*.45,c[3]*.45,1}; local skin={.80,.70,.60,1};
            rect(x,y,w,h,{.045,.075,.115,1},6); rect(x+2,y+2,w-4,h-4,shadow,5);
            local rows=portraitPixels(m);
            if rows then
                local px=x+2; local py=y+2; local iw=w-4; local ih=h-21;
                local good,why=pcall(function()
                    local PW,PH=rows.w or PW,rows.h or PH;
                    for yy,row in ipairs(rows) do
                        local y1=math.floor((py+(yy-1)*ih/PH)*s+.5); local y2=math.floor((py+yy*ih/PH)*s+.5);
                        for _,run in ipairs(row) do
                            local x1=math.floor((px+run[1]*iw/PW)*s+.5); local x2=math.floor((px+run[2]*iw/PW)*s+.5);
                            if x2>x1 and y2>y1 then d:AddRectFilled({x1,y1},{x2,y2},run[3],0) end
                        end
                    end
                end);
                if good then
                    rect(x+3,y+h-19,w-6,16,{.035,.06,.10,1},2); text(x+8,y+h-18,({'HUME','HUME','ELVAAN','ELVAAN','TARUTARU','TARUTARU','MITHRA','GALKA'})[m.race] or (m.slot==0 and 'YOU' or ''),12,C.gold); return
                end
                reportPortrait(m,'pixel draw failed: '..tostring(why));
            end
            local cx=x+w*.5; local cy=y+h*.37; local r=w*.18;
            circle(cx,cy,r*1.55,{c[1]*.72,c[2]*.72,c[3]*.72,1});
            poly({x+5,y+h-5},{cx,y+h*.48},{x+w-5,y+h-5},c);
            rect(cx-r*.42,cy+r*.55,r*.84,r*.75,skin,2); circle(cx,cy,r,skin);
            if m.job==3 or m.job==4 or m.job==15 or m.job==20 then
                poly({cx-r*1.8,cy+r*.65},{cx,cy-r*2.0},{cx+r*1.8,cy+r*.65},c);
                circle(cx,cy+r*.12,r*.78,skin);
                rect(cx-r,cy-r*.63,r*2,r*.25,shadow,1);
            else
                rect(cx-r,cy-r*.91,r*2,r*.55,shadow,3);
                poly({cx-r*1.15,cy-r*.5},{cx-r*.75,cy+r*.5},{cx-r*.25,cy-r*.8},shadow);
            end
            rect(cx-r*.43,cy,r*.19,r*.10,shadow,1); rect(cx+r*.24,cy,r*.19,r*.10,shadow,1);
            rect(x+3,y+h-19,w-6,16,{.035,.06,.10,.92},2); text(x+8,y+h-18,({'HUME','HUME','ELVAAN','ELVAAN','TARUTARU','TARUTARU','MITHRA','GALKA'})[m.race] or (m.slot==0 and 'YOU' or ''),12,C.gold);
        end
        local function gauge(x,y,w,label,val,pct,col,large)
            local fs=large and 20 or 16; local vs=large and 23 or 18;
            text(x,y,label,fs,C.dim); text(x+(large and 42 or 33),y,tostring(val or '—'),vs,C.text);
            local bx=x+math.min(large and 128 or 132,w*.60); local bw=w-(bx-x); local bh=large and 8 or 6;
            rect(bx,y+(large and 10 or 8),bw,bh,C.track,2);
            if pct~=nil then
                local fill=bw*clamp(pct/100,0,1); local by=y+(large and 10 or 8);
                rect(bx,by,fill,bh,col,2);
                if fill>3 then rect(bx+1,by+1,fill-2,1,{1,1,1,.32}) end
            end
        end
        if (mode=='battle' or mode=='field' or mode=='target') and cfg.target~=false and targetInfo and not covered(menu) then
            local w=380; local x=(ww-w)/2; local y=72;
            local function targetBar(t,yy,secondary)
                local col=t.enemy and C.red or C.teal;
                rect(x,yy,w,64,{.025,.039,.057,(tonumber(cfg.partyOpacity) or 96)/100},6); rect(x,yy,3,64,col,1);
                line(x+9,yy+1,w-18,C.gold); corner(x+5,yy+5,1,1,10,C.gold); corner(x+w-5,yy+59,-1,-1,10,C.gold);
                local name=(secondary and '> ' or '')..t.name;
                text(x+13,yy+4,name,math.min(22,258/(math.max(5,#name)*.56)),C.text);
                if t.hp then
                    text(x+w-73,yy+4,tostring(math.floor(t.hp))..'%',21,C.gold);
                    rect(x+13,yy+32,w-26,9,C.track,3); rect(x+13,yy+32,(w-26)*clamp(t.hp/100,0,1),9,col,3); rect(x+14,yy+33,math.max(0,(w-26)*clamp(t.hp/100,0,1)-2),1,{.85,.95,.90,.28},1);
                else text(x+13,yy+27,'HP UNAVAILABLE',13,C.dim) end
                local info=t.enemy and 'ENEMY' or 'TARGET';
                local member=nil; for _,m in ipairs(people) do if t.sid and m.sid==t.sid then member=m; break end end
                if member and member.level then info=(jobs[member.job] or 'PARTY')..'  Lv.'..member.level end
                if member and member.slot==0 then info=info..'  |  SELF' elseif t.distance then info=info..string.format('  |  %.1f y',t.distance) end
                text(x+13,yy+44,info,14,C.dim);
                if member and member.effects and #member.effects>0 then
                    local label=effectName(member.effects[1]); if #member.effects>1 then label=label..' +'..(#member.effects-1) end
                    text(x+w-125,yy+44,label,fit(label,112,14,9),C.teal);
                end
            end
            targetBar(targetInfo,y,false);
            if secondaryTarget then targetBar(secondaryTarget,y+69,true) end
        end
        if mode=='target' then return end
        if mode=='battle' or mode=='field' then
            -- Compact footprint, larger type, one dedicated name/job line and one vitals line.
            local filtered={}; for i,m in ipairs(people) do if math.floor((tonumber(cfg.partyMask) or 63)/2^(i-1))%2==1 then filtered[#filtered+1]=m end end; people=filtered; if #people==0 then return end
            local w=322; local rowh=50; local h=30+#people*rowh+6; local x=math.max(0,ww-w-14)*(tonumber(cfg.partyX) or 100)/100; local y=math.max(0,hh-h-8)*(tonumber(cfg.partyY) or 100)/100;
            rect(x,y,w,h,{.025,.039,.057,(tonumber(cfg.partyOpacity) or 96)/100},6); rect(x,y,3,h,C.teal,1);
            line(x+9,y+28,w-18,C.line); line(x+8,y+1,w-16,C.gold); corner(x+5,y+5,1,1,10,C.gold); corner(x+w-5,y+h-5,-1,-1,10,C.gold); text(x+12,y+5,mode=='field' and 'FIELD  /  PARTY' or 'BATTLE  /  PARTY',18,C.gold);
            for i,m in ipairs(people) do
                local yy=y+30+(i-1)*rowh; local xx=x+10;
                local chosen=selectedSid and m.sid==selectedSid;
                rect(xx,yy,w-20,rowh-3,chosen and {.13,.26,.28,1} or (i%2==0 and {.070,.10,.13,1} or {.045,.070,.095,1}),4); line(xx+4,yy+1,w-28,chosen and C.gold or C.line); line(xx+4,yy+rowh-4,w-28,{.13,.22,.27,1});
                local namesize=math.min(23,(m.effects and #m.effects>0 and 151 or 200)/(math.max(5,#m.name)*.58));
                text(xx+7,yy+1,m.name,namesize,C.text);
                local jobline=(jobs[m.job] or '---')..(m.level and m.level>0 and (' '..m.level) or '');
                text(xx+211,yy+3,jobline,18,C.gold);
                if m.effects and #m.effects>0 then
                    local max=math.min(3,#m.effects);
                    for k=1,max do local id=m.effects[k]; local bc=id>=1 and id<=31 and C.red or C.teal; diamond(xx+168+(k-1)*11,yy+11,4,bc,C.gold) end
                    if #m.effects>max then text(xx+195,yy+4,'+',13,C.gold) end
                end
                local function vital(bx,bw,label,val,pct,col)
                    text(bx,yy+22,label,14,C.dim); text(bx+27,yy+20,tostring(val or '—'),18,C.text);
                    rect(bx,yy+38,bw,5,C.track,2); if pct~=nil then rect(bx,yy+38,bw*clamp(pct/100,0,1),5,col,2) end
                end
                vital(xx+7,86,'HP',m.hp,m.hpp,(m.hpp and m.hpp<25) and C.red or C.hp);
                vital(xx+105,86,'MP',m.mp,m.mpp,C.mp); vital(xx+203,86,'TP',m.tp,m.tp and m.tp/30,C.tp);
            end
            return;
        end
        -- Full-screen presentation frame, with a live pass-through area for XIRML's real commands.
        -- Never invent a selected row or intercept controller input. The optional dock mask is user-adjustable.
        local width=ww*clamp(tonumber(cfg.width) or .725,.52,.84);
        local pad=14; local top=14; local right=ww-pad; local bottom=hh-pad;
        local rail=width+7; local railw=right-rail;
        local dock=clamp(tonumber(cfg.dock) or 100,50,100)*hh/100;
        local sumHP,sumMP,sumTP,healthSum,healthN=0,0,0,0,0;
        local hpN,mpN,tpN=0,0,0;
        for _,m in ipairs(people) do
            if m.hp~=nil then sumHP=sumHP+m.hp; hpN=hpN+1 end
            if m.mp~=nil then sumMP=sumMP+m.mp; mpN=mpN+1 end
            if m.tp~=nil then sumTP=sumTP+m.tp; tpN=tpN+1 end
            if m.hpp~=nil then healthSum=healthSum+m.hpp; healthN=healthN+1 end
        end
        local partyHP=healthN>0 and math.floor(healthSum/healthN+.5) or nil;
        local bg={.025,.035,.050,1}; local frame={.049,.070,.095,1};
        local frame2={.075,.105,.135,1};
        rect(0,0,width,hh,bg); rect(pad,top,width-pad*2,bottom-top,frame,7);
        -- Layered header and thin metallic edge; kept on the party side, clear of live commands.
        for band=0,15 do local t=band/15; rect(pad+2,top+2+band*5,width-pad*2-4,5,{.085-.035*t,.145-.06*t,.175-.065*t,1}) end
        rect(pad+7,top+6,width-pad*2-14,1,{.48,.62,.62,.65});
        rect(width-9,top+8,1,bottom-top-16,{.24,.37,.40,1});
        rect(0,0,ww,3,C.teal); rect(0,hh-3,ww,3,C.teal); rect(ww-3,3,3,hh-6,C.line);
        rect(width+4,hh-9,ww-width-7,6,{.13,.25,.29,1});
        -- Close the decorative outer edge without drawing across the live command labels.
        rect(ww-6,3,3,hh-6,{.09,.17,.21,1});
        if mode=='preview' then
            rect(width,0,ww-width,hh,bg); rect(rail,top,railw,bottom-top,frame,7);
            text(rail+15,top+14,'COMMANDS',24,C.gold);
            line(rail+14,top+50,railw-28,C.line);
            local rows={'Status','Equipment','Magic','Items','Synthesis','Abilities','Party','Trade','Search','Linkshell','Region Info','Map'};
            local step=math.min(43,(hh-116)/#rows);
            for i,n in ipairs(rows) do
                local y=top+60+(i-1)*step;
                rect(rail+10,y,railw-20,step-4,i==2 and {.11,.28,.28,1} or frame2,3);
                if i==2 then rect(rail+10,y,3,step-4,C.teal,1) end
                text(rail+23,y+5,n,math.min(25,step*.69),i==2 and C.teal or C.text);
            end
            text(rail+14,bottom-32,'PREVIEW / NOT INTERACTIVE',13,C.dim);
        else
            -- A dim wash is optional; default leaves the real controls readable even if XIRML draws first.
            local alpha=clamp(tonumber(cfg.dim) or 0,0,.35);
            if alpha>0 then rect(width,3,ww-width,math.min(dock,hh-3)-3,{.025,.035,.05,alpha}) end
            rect(width,3,4,hh-6,C.line,1);
            -- Integrated command-rail cap and footer. Keep the actual command/control area untouched.
            rect(width+4,3,ww-width-7,21,{.055,.085,.106,1});
            line(width+9,22,ww-width-19,C.gold);
            text(rail+8,4,'HOME NATION',15,C.gold);
            -- The left half of the status strip is empty on the current Forever layout.
            -- The right half is reserved for XIRML's network readout.
            local topw=(ww-width-13)*.46;
            -- Infill only the exposed gutters on the tested 720p layout. Do not paint the live list.
            if math.abs(ww-1280)<24 and math.abs(hh-720)<24 and math.abs(width/ww-.725)<.008 then
                rect(width+4,24,topw+2,36,{.039,.067,.091,1});
                rect(width+4,60,ww-width-7,9,{.039,.067,.091,1});
                rect(width+4,69,ww-width-7,2,{.29,.43,.44,1});
                rect(ww-26,24,23,hh-30,{.035,.060,.082,1});
                rect(ww-23,70,1,hh-86,{.44,.52,.48,1});
                rect(ww-7,70,1,hh-86,C.line);
                rect(width+4,hh-65,ww-width-7,5,{.035,.060,.082,1});
            end
            local nation=({[0]="San d'Oria",[1]='Bastok',[2]='Windurst'})[profile.nation];
            local nationText=nation or 'Unknown nation';
            local rankText=profile.rank and ('Rank '..profile.rank) or 'Rank unavailable';
            diamond(rail+9,34,5,C.teal,C.gold);
            text(rail+17,24,nationText,fit(nationText,topw-19,20,11),C.text);
            text(rail+17,45,rankText,fit(rankText,topw-19,15,10),C.gold);
            local ry=hh-63; local rw=ww-width-13;
            rect(width+5,ry,rw,hh-ry-6,{.035,.055,.075,1},3);
            for band=0,7 do local t=band/7; rect(width+7,ry+4+band*6,rw-4,6,{.071-.031*t,.112-.047*t,.143-.055*t,1}) end
            rect(width+8,ry+2,rw-6,1,C.gold); rect(width+9,ry+7,2,hh-ry-16,C.teal,1);
            diamond(rail+14,ry+15,5,C.teal,C.gold);
            text(rail+25,ry+7,'CURRENT LOCATION',14,C.dim);
            local zone=(type(zoneName)=='string' and zoneName~='' and zoneName) or 'Vana\'diel';
            local zs=fit(zone,rw-32,24,10);
            if #zone*zs*.62>rw-32 then zone=zone:sub(1,math.max(1,math.floor((rw-32)/(zs*.62))-3))..'...' end
            text(rail+13,ry+27,zone,zs,C.gold);
            line(rail+12,hh-12,rw-22,C.line);
            rect(ww-9,24,5,hh-90,{.06,.10,.13,1});
            corner(width+9,ry+5,1,1,12,C.gold);
            corner(ww-8,hh-8,-1,-1,12,C.gold);
            -- Default 100 means no opaque cover over native menu rows. Optional mask is for calibrated layouts only.
            if dock<hh-3 then
                rect(width+4,dock,ww-width-4,hh-dock-3,bg);
                rect(rail,dock+8,railw,math.max(0,bottom-dock-8),frame,5);
                if bottom-dock>64 then text(rail+14,dock+20,'VANA’DIEL',22,C.gold); text(rail+14,dock+48,'PARTY MANAGEMENT',15,C.dim); end
            end
        end
        if mode=='party' and bridge and bridge.active then
            local good,why=pcall(bridge.draw,bridge,{rect=rect,text=text,fit=fit,diamond=diamond,corner=corner,portrait=portrait,C=C,width=ww*clamp(tonumber(cfg.width) or .725,.52,.84),hh=hh,people=people});
            if good then return end
            bridgeSafe('close'); bridge.enabled=false; menuLog('Command Deck drawing failed: '..tostring(why));
        end
        rect(pad,top,width-pad*2,2,C.gold,1); rect(pad,top,3,bottom-top,C.teal,1);
        local cx=47; local cy=48; poly({cx,cy-25},{cx-13,cy},{cx,cy+24},{.17,.55,.57,1}); poly({cx,cy-25},{cx+13,cy},{cx,cy+24},{.58,.89,.84,1});
        text(70,18,'ADVENTURE',36,C.gold); text(72,64,"VANA'DIEL  /  PARTY",18,C.teal);
        -- Inlaid gold keyline, faceted corners and understated ornament across the header.
        if width>720 then
            local mx=width*.43; local mw=width*.35;
            rect(mx,25,mw,52,{.040,.079,.104,1},5); rect(mx+1,25,mw-2,1,C.gold); rect(mx+1,75,mw-2,1,C.line); rect(mx+2,28,2,45,C.teal); corner(mx+mw-4,29,-1,1,8,C.gold);
            local readyCount=0; for _,m in ipairs(people) do if m.tp and m.tp>=1000 then readyCount=readyCount+1 end end
            diamond(mx+16,40,6,C.teal,C.gold);
            local hpText=partyHP and ('PARTY HEALTH  '..partyHP..'%') or 'PARTY HEALTH  —';
            text(mx+30,31,hpText,fit(hpText,mw-36,20,12),C.gold);
            text(mx+30,54,'WEAPON SKILL READY  '..readyCount,fit('WEAPON SKILL READY  '..readyCount,mw-36,17,11),C.teal);
        end
        -- Inset frame corners and fine secondary keylines.
        for _,xx in ipairs({pad+6,width-pad-24}) do
            rect(xx,top+5,18,2,C.gold); rect(xx,bottom-8,18,2,C.gold);
        end
        rect(pad+6,top+5,2,15,C.gold); rect(pad+6,bottom-20,2,14,C.gold);
        rect(width-pad-8,top+5,2,15,C.gold); rect(width-pad-8,bottom-20,2,14,C.gold);
        local page=mainpage(menu) or 1; local px=width-160;
        text(px,30,'MENU PAGE',16,C.dim);
        for n=1,2 do rect(px+(n-1)*58,54,51,22,n==page and {.17,.32,.34,1} or {.07,.11,.15,1},3); text(px+15+(n-1)*58,55,'0'..n,16,n==page and C.teal or C.dim) end
        line(30,87,width-60,C.line);
        local heading=mode=='preview' and 'PREVIEW / SAMPLE DATA' or string.format('Adventuring party   |   %d / 6',#people);
        text(30,93,heading,fit(heading,width*.38-36,27,13),C.text);
        local pt='PLAY TIME  '..(mode=='preview' and '12:34:56' or playtime.format(playRecord.seconds));
        text(width*.40,100,pt,fit(pt,width*.34-12,19,11),C.gold);
        local avg,count=0,0; for _,m in ipairs(people) do if m.level and m.level>0 then avg=avg+m.level; count=count+1 end end
        local gil; pcall(function() local item=AshitaCore:GetMemoryManager():GetInventory():GetContainerItem(0,0); if item and tonumber(item.Id)==65535 then gil=tonumber(item.Count) end end)
        local gs=gil and tostring(gil) or '--'; local rev=gs:reverse():gsub('(%d%d%d)','%1,'):reverse():gsub('^,',''); local gl='GIL  '..rev
        text(width*.76,100,gl,fit(gl,width*.24-30,18,11),C.gold)
        local x0=28; local y0=129; local gap=10; local cw=(width-56-gap)/2; local ch=math.min(150,(hh-230-gap*2)/3);
        for k=1,6 do
            local col=(k-1)%2; local row=math.floor((k-1)/2); local x=x0+col*(cw+gap); local y=y0+row*(ch+gap); local m=people[k];
            rect(x,y,cw,ch,{.038,.065,.093,1},6); for k=0,11 do local t=k/11; rect(x+4,y+4+k*(ch-8)/12,cw-8,(ch-8)/12,{.105-.06*t,.16-.085*t,.19-.085*t,1}); end; rect(x+3,y+3,cw-6,39,{.095,.145,.176,1},4); rect(x+4,y+41,cw-8,1,{.19,.31,.36,.8}); rect(x+4,y+1,cw-8,1,C.line); rect(x+4,y+ch-2,cw-8,1,{.12,.20,.25,1}); rect(x,y,3,ch,m and (m.slot==0 and C.gold or C.teal) or C.line,1);
            if m then
                -- Card-wide accent inlays keep the visual hierarchy around the real portraits.
                local accent=palette[roles[m.job] or 'steel'];
                corner(x+5,y+3,1,1,12,{.52,.59,.53,1});
                corner(x+cw-5,y+ch-4,-1,-1,12,{.52,.59,.53,1});
                line(x+cw*.58,y+ch-4,cw*.30,{accent[1],accent[2],accent[3],.68});
                local pw=math.min(112,cw*.26); local ph=ch-14;
                -- Recessed portrait bezel; the proven RGB renderer remains unchanged.
                local role=palette[roles[m.job] or 'steel'];
                rect(x+6,y+5,pw+4,ph+4,{.025,.04,.055,1},5);
                portrait(x+8,y+7,pw,ph,m);
                line(x+9,y+7,pw-2,{.58,.68,.67,.8});
                rect(x+8,y+8,1,ph-3,role); rect(x+pw+7,y+8,1,ph-3,role);
                rect(x+9,y+ph+6,pw-2,1,C.gold);
                -- Gold inset corner facets plus a job-colour badge: no changes to actual face image data.
                for _,dx in ipairs({-1,1}) do for _,dy in ipairs({-1,1}) do
                    local xx=dx==1 and x+8 or x+pw+7;
                    local yy=dy==1 and y+7 or y+ph+6;
                    corner(xx,yy,dx,dy,10,C.gold);
                end end
                -- Portrait medallion: job colour only, not a repeated job-name badge.
                diamond(x+pw+6,y+13,6,role,C.gold);
                for _,yy in ipairs({y+15,y+ph-2}) do
                    line(x+11,yy,12,C.gold); line(x+pw-7,yy,12,C.gold);
                    diamond(x+15,yy+2,3,C.gold,role); diamond(x+pw+1,yy+2,3,role,C.gold);
                end
                for _,dx in ipairs({-1,1}) do
                    local xx=dx==1 and x+12 or x+pw+3;
                    diamond(xx,y+ph+3,3,role,C.gold);
                    rect(xx-2,y+10,4,1,C.gold);
                end
                local tx=x+pw+17; local avail=cw-pw-25;
                local name=m.name;
                text(tx,y+4,name,fit(name,avail-4,32,15),C.text);
                local jobline=(jobnames[m.job] or 'Unknown job')..(m.level and m.level>0 and (' Lv.'..m.level) or '');
                local sj=jobs[m.sub]; if sj then jobline=jobline..' / '..sj..(m.sublevel and m.sublevel>0 and (' '..m.sublevel) or '') end
                text(tx,y+34,jobline,fit(jobline,avail-3,21,13),C.gold);
                line(tx,y+54,avail-3,{.20,.30,.35,.65});
                local gy=y+56; local step=19;
                gauge(tx,gy,avail,'HP',m.hp,m.hpp,(m.hpp and m.hpp<25) and C.red or C.hp,false);
                gauge(tx,gy+step,avail,'MP',m.mp,m.mpp,C.mp,false);
                gauge(tx,gy+step*2,avail,'TP',m.tp,m.tp and m.tp/30,C.tp,false);
                local ex=m.exp; local ey=gy+step*3;
                if ex and ex.needed>0 then
                    local label=tostring(ex.cur)..'/'..tostring(ex.needed);
                    if ex.level and m.level and ex.level~=m.level then label=label..' L'..ex.level end
                    local offset=math.min(132,avail*.60);
                    text(tx,ey,'EXP',15,C.gold); text(tx+35,ey,label,fit(label,math.max(12,offset-38),17,9),C.text);
                    local bx=tx+offset; local bw=math.max(0,avail-offset);
                    rect(bx,ey+8,bw,6,C.track,2); rect(bx,ey+8,bw*clamp(ex.cur/ex.needed,0,1),6,C.gold,2);
                elseif ex and ex.needed==0 then text(tx,ey,m.slot==0 and 'EXP / NO NEXT LEVEL DATA' or 'EXP / MAX LEVEL',14,C.gold)
                else text(tx,ey,'EXP / NO DATA YET',14,C.dim) end
                local sy=y+ch-23;
                if sy>=ey+16 then
                    if m.effects and #m.effects>0 then
                        local bx=tx; local shown=0; local edge=tx+avail-2;
                        for bi,id in ipairs(m.effects) do
                            local label=effectName(id);
                            local reserve=(bi<#m.effects) and 29 or 0;
                            local room=edge-bx-reserve;
                            if room<42 then break end
                            local cap=math.max(2,math.floor((room-20)/(14*.62)));
                            if #label>cap then label=label:sub(1,math.max(1,cap-2))..'..' end
                            local pill=math.max(42,math.ceil(#label*14*.62)+21);
                            if pill>room then break end
                            local bad=id>=1 and id<=31; local bc=bad and C.red or C.teal;
                            rect(bx,sy,pill,18,{.055,.09,.12,1},3); rect(bx,sy,2,18,bc,1);
                            if bad then poly({bx+8,sy+3},{bx+3,sy+14},{bx+13,sy+14},bc); rect(bx+7,sy+7,2,4,C.bg);
                            else diamond(bx+8,sy+9,5,bc,C.gold); rect(bx+7,sy+5,2,8,C.gold); rect(bx+4,sy+8,8,2,C.gold); end
                            text(bx+16,sy+1,label,14,C.text); bx=bx+pill+3; shown=bi;
                        end
                        if #m.effects>shown and edge-bx>=18 then text(bx,sy+1,'+'..(#m.effects-shown),14,C.gold) end
                    elseif m.effects then text(tx,sy+1,'NO ACTIVE EFFECTS',13,C.dim)
                    else text(tx,sy+1,'EFFECTS / NO DATA',13,C.dim) end
                end
            else local cx=x+cw*.5; local cy=y+ch*.5; poly({cx,cy-19},{cx-12,cy},{cx,cy+19},{.12,.22,.27,1}); poly({cx,cy-19},{cx+12,cy},{cx,cy+19},{.18,.30,.33,1}); text(x+18,y+ch-31,'OPEN PARTY SLOT  /  0'..k,14,C.dim) end
        end
        local endcards=y0+3*ch+2*gap; local fy=bottom-58;
        if fy-endcards>27 then
            local sx=28; local bandw=width-56; local bandh=math.min(37,fy-endcards-7); local by=endcards+3;
            rect(sx,by,bandw,bandh,{.065,.10,.125,1},4); line(sx+2,by,bandw-4,C.line);
            local seg=bandw/3;
            local vals={
                (profile.attack and profile.defense) and ('ATK '..profile.attack..'   DEF '..profile.defense) or 'Unavailable',
                profile.rankpoints and tostring(profile.rankpoints) or 'Unavailable',
                (profile.xp and profile.needed and profile.needed>0) and (tostring(math.max(0,profile.needed-profile.xp))..' EXP') or 'Unavailable'
            };
            local labels={'COMBAT STATS','RANK POINTS','TO NEXT LEVEL'};
            for i=1,3 do local xx=sx+(i-1)*seg+10;
                if i>1 then rect(xx-10,by+5,1,bandh-10,C.line) end
                text(xx,by+2,labels[i],fit(labels[i],seg-20,15,11),C.dim);
                text(xx,by+15,vals[i],fit(vals[i],seg-20,22,12),C.gold);
            end
        end
        -- Inset the shortcut beyond both outer corner ornaments. It is a footer action,
        -- not another frame; keep the bottom gold keyline and native rail unobstructed.
        local bx=pad+30; local bw=width-2*bx; local bh=46;
        if bw>100 then
            rect(bx,fy,bw,bh,{.075,.14,.18,1},3);
            rect(bx+1,fy,bw-2,1,{.42,.56,.54,1});
            rect(bx+1,fy+bh-1,bw-2,1,C.line);
            if bridge and bridge.enabled then
                local gap=4; local half=(bw-5*gap)/6;
                local function shortcut(xx,ww,key,label)
                    rect(xx+3,fy+3,ww-6,bh-6,{.095,.19,.23,1},3);
                    local ks=fit(key,ww-18,20,15); local ls=fit(label,ww-18,25,18);
                    text(xx+10,fy+3,key,ks,C.teal);
                    text(xx+10,fy+21,label,ls,C.gold);
                end
                shortcut(bx,half,'Y / Triangle','Squads');
                rect(bx+half+gap/2,fy+4,1,bh-8,C.line);
                shortcut(bx+half+gap,half,'X / Square','Journal');
                rect(bx+2*half+gap*1.5,fy+4,1,bh-8,C.line);
                shortcut(bx+2*(half+gap),half,'LB / L1','Ledger');
                rect(bx+3*half+gap*2.5,fy+4,1,bh-8,C.line);
                shortcut(bx+3*(half+gap),half,'RB / R1','Lore');
                shortcut(bx+4*(half+gap),half,'LT / L2','System');
                shortcut(bx+5*(half+gap),half,'RT / R2','Guild');
            else text(bx+10,fy+2,'Gambits: /gambits',22,C.text) end
        end

    end);
    imgui.End(); imgui.PopStyleVar(2);
    if not ok then error(err) end
end
ashita.events.register('load','aether_load',function()
    cfg=settings.load(cfg); init(); bridgeInit(); echoCompatAt=now()+2; echoCompatDone=false; menuLog('Command Deck 0.7.49 signature='..tostring(sig),true); say('Command Deck 0.7.49 loaded. Y/Triangle opens Squads; X/Square opens Journal. LB/L1 opens Ledger; RB/R1 opens Lore. Field LB/L1 opens Tactical Commands (XInput).');
    local xic=io.open(AshitaCore:GetInstallPath()..'addons/xicoliseum/xicoliseum.lua','rb'); if xic then xic:close(); pcall(function() AshitaCore:GetChatManager():QueueCommand(1,'/addon load xicoliseum') end) end
    if sig==0 then say('Main-menu signature unavailable. Use /aether open or /aether preview.'); end
end);
ashita.events.register('unload','aether_unload',function() if jobDisplay.font then pcall(function() jobDisplay.font:destroy() end) end; focus.release('aether'); releaseTextures(); if gdip and gdipToken then pcall(function() gdip.GdiplusShutdown(gdipToken[0]) end); gdipToken=nil; gdip=nil end; save() end);
ashita.events.register('d3d_present','aether_render',function()
    if not cfg.enabled then pcall(jobDisplay.hide); bridgeSafe('close'); return end
    local ok,err=pcall(function()
        local t=now();
        if not echoCompatDone and echoCompatAt and t>=echoCompatAt then
            local ok,login=pcall(function() return AshitaCore:GetMemoryManager():GetPlayer():GetLoginStatus() end);
            if ok and tonumber(login)==2 then echoCompat(); echoCompatDone=true end
        end
        if t>=nextPoll then nextPoll=t+.12; menu=readmenu();
            if menu~=lastmenu then menuLog('menu: '..tostring(menu)); if cfg.trace then say('menu: '..tostring(menu)); end end; lastmenu=menu; if not ismain(menu) then suppressed=false end; poll();
            if isaction(menu) then actionUntil=t+1.2 elseif ismain(menu) then actionUntil=0 end;
        end
        if ismain(menu) and playRecord.owner and (not playRecord.requested or t-playRecord.requested>=300) and not suppressed and not (bridge and bridge.active) then
            playRecord.requested=t; pcall(function() AshitaCore:GetChatManager():QueueCommand(-1,'/playtime') end)
        end
        if preview and t>=previewUntil then preview=false end
        local external=foreignMenu(); local full=not external and (live or (cfg.auto and not suppressed and ismain(menu)));
        local mode=preview and 'preview' or (full and #roster>0 and 'party') or ((not full) and cfg.battle and inbattle and #roster>0 and 'battle') or ((not full) and #roster>0 and (isaction(menu) or t<actionUntil or subtarget) and 'field') or ((not full) and cfg.target~=false and targetInfo and 'target');
        local currentId=(readmenu() or menu or ''):match('(%S+)%s*$') or ''
        local fontOK,fontError=pcall(jobDisplay.update,currentId,not external and not preview)
        if not fontOK then
            pcall(jobDisplay.hide)
        end
        local gear=currentId=='inventor' or currentId=='equip' or currentId=='inspect' or currentId=='bank'
        if (isStorageMenu(currentId) or gear) and not preview then
            actionUntil=0; live=false
            if bridge and bridge.active then bridgeSafe('close'); focus.release('aether') end
            if gear and not external and not fontOK and not jobDisplay.trade then
                local size=imgui.GetIO().DisplaySize
                if size.x>=640 and size.y>=420 then
                    local success,reason=pcall(renderer,size.x,size.y,'eligibility',roster)
                    if not success and not storageMenus.jobError then storageMenus.jobError=true; menuLog('Eligibility: '..tostring(reason)) end
                end
            end
            return
        end
        if tacticalPending then
            if t>tacticalPending then tacticalPending=nil; say('Tactical request expired: close chat/log or other menus, then use the field shortcut.')
            elseif bridge and not bridge.active and fieldReady() then tacticalPending=nil; bridgeSafe('openTactical') end
        end
        if pollSystemTrigger() and bridge and not bridge.active and bridgeReady() then bridgeSafe('openSystem') end
        if pollGuildTrigger() and bridge and not bridge.active and bridgeReady() then bridgeSafe('openGuild') end
        if bridge and bridge.mapReturnPending then local r=bridge.mapReturnPending; if t>r.expires or bridge.active then bridge.mapReturnPending=nil elseif bridgeReady() then bridge.mapReturnPending=nil; bridgeSafe('returnMap',r.token) end end
        if bridge and bridge.active then
            if not focus.hold('aether') then bridgeSafe('close') else bridgeSafe('tick') end
        else focus.release('aether') end
        if mode=='party' and not (bridge and bridge.active) then squadTick(t) end
        local ds=imgui.GetIO().DisplaySize; if ds.x<640 or ds.y<420 then return end
        if mode and not external then renderer(ds.x,ds.y,mode,mode=='preview' and sample() or roster) end
        if bridge and bridge.active and bridge.tactical then renderer(ds.x,ds.y,'tactical',roster)
        elseif not full and not preview then local key,label,muted=fieldHint(); if key and shortcuts then pcall(shortcuts.draw,imgui,bit,'tactical',2,key,label,muted) end end
    end);
    if not ok and not err_once then err_once=true; cfg.enabled=false; say('Overlay disabled safely: '..tostring(err)..' | /aether on to retry.'); end
end);
ashita.events.register('text_in','aether_squad_xp',function(e) bridgeSafe('text',e); squadText(e); local m=tonumber(e.mode); if m and not ((m>=1 and m<=15) or m==142 or m==144 or m==150 or m==151 or m==152 or (m>=210 and m<=214)) then pcall(playtime.captureEvent,playRecord,e,now()) end end);
ashita.events.register('xinput_button','aether_deck_xinput',function(e)
    if not e.injected and tonumber(e.button)==8 and tonumber(e.state)==1 then
        pcall(function() local ready,why=fieldReady(); local p=GetPlayerEntity()
        menuLog('LB: ready='..tostring(ready)..' reason='..tostring(why)..' menu='..tostring(readmenu())..' status='..tostring(p and p.Status)..' subtarget='..tostring(subtarget)..' blocked='..tostring(e.blocked)..' padClear='..tostring(fieldPad(true))..' active='..tostring(bridge and bridge.active)) end)
    end
    if not foreignMenu() then bridgeSafe('button','x',e); if bridge and bridge.active then focus.hold('aether') else focus.release('aether') end elseif bridge and tonumber(e.state)==0 then local k='x:'..tostring(e.button); if bridge.captured[k] then e.blocked=true end; bridge.down[k]=nil; bridge.captured[k]=nil end end);
ashita.events.register('dinput_button','aether_deck_dinput',function(e) if not foreignMenu() then bridgeSafe('button','d',e); if bridge and bridge.active then focus.hold('aether') else focus.release('aether') end elseif bridge then local id,st=tonumber(e.button),tonumber(e.state); if (id==32 and st~=0 and st~=9000 and st~=18000 and st~=27000) or (id~=32 and st~=128) then local k='d:'..tostring(e.button); if bridge.captured[k] then e.blocked=true end; bridge.down[k]=nil; bridge.captured[k]=nil end end end);
ashita.events.register('command','aether_command',function(e)
    bridgeSafe('chat',e.command);
    if bridge and bridge.active and bridge.tactical and type(e.command)=='string' then local cmd=e.command:lower():match('^%s*(/%S+)'); if cmd=='/atlas' or cmd=='/map' or cmd=='/journal' or cmd=='/chronicle' or cmd=='/gambits' or cmd=='/xecho' then bridgeSafe('close') end end
    if type(e.command)=='string' and e.command:lower():match('^/say%s') then sq.lastChat=now() end
    local a=e.command:args(); if not a[1] or a[1]:lower()~='/aether' then return end; e.blocked=true;
    local c=(a[2] or 'help'):lower(); local v=(a[3] or ''):lower();
    if c=='tactical' or c=='quick' then
        if v=='field' then local mode=(a[4] or ''):lower(); if mode=='on' or mode=='off' then cfg.tacticalField=mode=='on'; save() end; say('Experimental field LB/L1 shortcut: '..tostring(cfg.tacticalField==true)..' (saved; XInput only; /aether tactical available in idle and engaged field states).')
        elseif v=='status' then local ready,why=fieldReady(); say('Tactical ready='..tostring(ready)..' reason='..tostring(why)..' menu='..tostring(readmenu())..' padClear='..tostring(fieldPad(true))..' field='..tostring(cfg.tacticalField)..' roster='..#roster..' focus='..tostring(focus.other('aether')))
        elseif v=='hint' then local mode=(a[4] or ''):lower(); if mode=='on' or mode=='off' then cfg.tacticalHint=mode=='on'; save() end; say('Tactical HUD hint: '..tostring(cfg.tacticalHint~=false))
        elseif bridge and bridge.active and bridge.tactical then bridgeSafe('close')
        elseif bridge and not bridge.active then if fieldReady() then bridgeSafe('openTactical') else tacticalPending=now()+12; say('Tactical queued. Close chat/log to open.') end
        else say('Close the active menu first.') end
    elseif c=='coliseum' then if bridgeReady() and bridge and not bridge.active then bridgeSafe('openColiseum') else say('Open the adventure menu first, then Journal > Coliseum.') end
    elseif c=='guild' then if bridgeReady() and bridge and not bridge.active then bridgeSafe('openGuild') else say('Open the adventure menu first.') end
    elseif c=='mapreturn' then if bridge and not bridge.active then bridge.mapReturnPending={token=v,expires=now()+2} end
    elseif c=='system' then if bridgeReady() and bridge and not bridge.active then bridgeSafe('openSystem') else say('Open the adventure menu first.') end
    elseif c=='manage' then
        if bridge then if bridge.active then bridgeSafe('close') elseif bridgeReady() then bridgeSafe('open') else say('Open your native main menu first.') end else say('Command Deck module unavailable.') end
    elseif c=='playtime' then
        if playtime.sync(playRecord,now()) then playRecord.requested=now(); AshitaCore:GetChatManager():QueueCommand(-1,'/playtime') end
    elseif c=='ledger' then
        if bridgeReady() and bridge and not bridge.active then bridgeSafe('input','ledger') else AshitaCore:GetChatManager():QueueCommand(-1,'/xecho summary') end
    elseif c=='lore' then
        if bridgeReady() and bridge and not bridge.active then bridgeSafe('input','lore') else say('Use /chronicle lore compendium directly.') end
    elseif c=='journal' then
        if bridgeReady() and bridge and not bridge.active then bridgeSafe('input','journal') else say('Open the adventure menu first, or use /journal directly.') end
    elseif c=='deck' then
        if bridge then if v=='off' then bridgeSafe('close'); bridge.enabled=false elseif v=='on' then bridge.enabled=true elseif v=='swap' then bridge.swap=not bridge.swap; say('DirectInput confirm/cancel swapped: '..tostring(bridge.swap)) end end
    elseif c=='nav' then if bridge and bridge.active and ({up=true,down=true,left=true,right=true,ok=true,back=true})[v] then bridgeSafe('input',v) end
    elseif c=='preview' then preview=not preview; previewUntil=now()+20; live=false; cfg.enabled=true; err_once=false;
    elseif c=='open' then live=true; suppressed=false; preview=false; cfg.enabled=true; err_once=false;
    elseif c=='close' then bridgeSafe('close'); preview=false; live=false; suppressed=true;
    elseif c=='on' or c=='off' then cfg.enabled=c=='on'; preview=false; live=false; err_once=false; save();
    elseif c=='auto' or c=='trace' or c=='battle' or c=='target' then if v=='on' or v=='off' then cfg[c]=v=='on'; save(); say(c..': '..v); else say(c..': '..tostring(cfg[c])); end
    elseif c=='width' then local w=tonumber(v); if w then cfg.width=clamp(w/100,.52,.84); save() end; say('Width: '..math.floor(cfg.width*100)..'%');
    elseif c=='dock' then local n=tonumber(v); if n then cfg.dock=clamp(n,50,100); save() end; say('Command passthrough height: '..tostring(cfg.dock)..'% (100 = safe, no opaque cover)');
    elseif c=='dim' then local n=tonumber(v); if n then cfg.dim=clamp(n/100,0,.35); save() end; say('Command-side dim: '..math.floor((cfg.dim or 0)*100)..'%');
    elseif c=='echo' then
        if v=='off' then cfg.echoCompat=false; save(); say('Automatic Echo compatibility disabled.') else cfg.echoCompat=true; save(); echoCompat(); say('Requested XIRML chat off for Echo.') end
    elseif c=='face' then
        local name=a[3]; local race=tonumber(a[4]); local face=tonumber(a[5]);
        if name and race and face and race%1==0 and face%1==0 and race>=1 and race<=8 and face>=0 and face<=15 then
            cfg.faces=cfg.faces or T{}; cfg.faces[name:lower()]={race=race,face=face}; save(); releaseTextures(); portraitStatus={}; say('Saved face override for '..name);
        elseif name and (a[4] or ''):lower()=='auto' then if cfg.faces then cfg.faces[name:lower()]=nil; save() end; releaseTextures(); portraitStatus={}; say('Automatic face lookup restored for '..name);
        else say('/aether face Name race(1-8) face(0-15) | /aether face Name auto') end
    elseif c=='portraits' then releaseTextures(); portraitStatus={}; say('Portrait cache cleared. Open the main menu, then /aether status.');
    elseif c=='status' then for _,m in ipairs(roster) do say(m.name..' race='..tostring(m.race)..' face='..tostring(m.face)..' raw='..tostring(m.rawrace)..'/'..tostring(m.rawface)..' index='..tostring(m.index)..' | '..tostring(portraitStatus[m.name] or 'not drawn yet')) end; say('signature='..string.format('0x%X',sig)..' menu='..tostring(menu)..' party='..#roster..' auto='..tostring(cfg.auto)..' combat='..tostring(inbattle));
    elseif c=='exp' then sq.lastPanel=-1000; sq.tried={}; sq.exp={}; say('Squad EXP refresh requested. Open the main menu to receive data.');
    elseif c=='gambits' then
        preview=false; live=false; suppressed=true;
        local ok=pcall(function() AshitaCore:GetChatManager():QueueCommand(-1,'/gambits') end);
        if not ok then say('Open the existing editor with /gambits.') end
    elseif c=='squad' then say('Use the existing Squads menu for management. !squad calls your mates; Aether does not issue that command automatically.');
    else say('/aether tactical | tactical field on/off | tactical hint on/off | manage | ledger | playtime | lore | journal | deck on/off/swap | nav up/down/left/right/ok/back | preview | open | close | on | off | auto on/off | width 52-84 | dock 50-100 | dim 0-35 | trace on/off | portraits | face | echo on/off | status | battle on/off | target on/off | exp | gambits | squad'); end
end);
