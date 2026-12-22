-- XI: Impact. Read-only action packet overlay for Ashita v4.
addon.name='impact'; addon.author='Matt and Asher'; addon.version='0.4.33';
addon.desc='JRPG-style floating personal damage, criticals and weapon skills.';
require('common');
local imgui=require('imgui'); local settings=require('settings'); local bit=require('bit');
local defaults=T{enabled=true,party=false,misses=true,pet=true,size=11,seconds=3.4,x=.48,y=.38,delay=.30,opacity=1,party_size=6,incoming=true,healing=true,style="impact",motion=true,flair=true,dazzle=true,pizzazz=true,label_size=20,context=true,show_names=true,compact_v6_applied=true,readable_v7_applied=true,miss_size=21,spark=true,scroll=true,polish=true,finale=true,spacing=true,afterglow=true,status_effects=true,radiance=true,kinetic=true,resonance=true,drift=true,surge=true,shock=true,party_chains=true,contrast=true,boom=true,typeface=true,tv_v3_applied=true,performance_v1_applied=true,static_v2_applied=true,compact_v3_applied=true,refined_v4_applied=true,pizzazz_v5_applied=true};
local recent_chains={}; local status_revision=0; local last_damage_text; local cfg=defaults; local own,others,pending={},{},{}; local settings_open={false}; local debug_mode=false; local last_error=0;
local now=os.clock;
pcall(function()
    local ffi=require('ffi'); ffi.cdef[[unsigned long long __stdcall GetTickCount64(void);]];
    local k=ffi.load('kernel32'); now=function() return tonumber(k.GetTickCount64())/1000 end;
end);
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
local function say(s) print('[Impact] '..s) end
local function normalize()
    if cfg.style~="classic" then cfg.style="impact" end
    if cfg.motion==nil then cfg.motion=true end
    if cfg.flair==nil then cfg.flair=true end
    if cfg.dazzle==nil then cfg.dazzle=true end
    if cfg.pizzazz==nil then cfg.pizzazz=true end
    if cfg.context==nil then cfg.context=true end
    if cfg.show_names==nil then cfg.show_names=true end
    if cfg.spark==nil then cfg.spark=true end
    if cfg.scroll==nil then cfg.scroll=true end
    if cfg.polish==nil then cfg.polish=true end
    if cfg.finale==nil then cfg.finale=true end
    if cfg.spacing==nil then cfg.spacing=true end
    if cfg.afterglow==nil then cfg.afterglow=true end
    if cfg.status_effects==nil then cfg.status_effects=true end
    if cfg.radiance==nil then cfg.radiance=true end
    if cfg.kinetic==nil then cfg.kinetic=true end
    if cfg.resonance==nil then cfg.resonance=true end
    if cfg.drift==nil then cfg.drift=true end
    if cfg.surge==nil then cfg.surge=true end
    if cfg.shock==nil then cfg.shock=true end
    if cfg.party_chains==nil then cfg.party_chains=true end
    if cfg.contrast==nil then cfg.contrast=true end
    if cfg.boom==nil then cfg.boom=true end
    if cfg.typeface==nil then cfg.typeface=true end
    cfg.miss_size=clamp(tonumber(cfg.miss_size) or 21,8,60);
    cfg.label_size=clamp(tonumber(cfg.label_size) or 18,8,60);
    cfg.size=clamp(tonumber(cfg.size) or 9,6,220); cfg.seconds=clamp(tonumber(cfg.seconds) or 3.4,1.5,7);
    cfg.x=clamp(tonumber(cfg.x) or .48,.30,.65); cfg.y=clamp(tonumber(cfg.y) or .38,.18,.55);
    cfg.delay=clamp(tonumber(cfg.delay) or .30,0,2); cfg.opacity=clamp(tonumber(cfg.opacity) or 1,.55,1);
    cfg.party_size=clamp(tonumber(cfg.party_size) or 6,6,100);
end
-- Apply to the loaded character's actual saved size once. Older size migrations
-- are superseded, not compounded. Explicit false is retained in defaults so
-- settings implementations which discard unknown keys preserve the marker.
local function migrate_direction_size()
    if cfg.compact_v6_applied then return false end
    cfg.size=math.max(6,math.floor((tonumber(cfg.size) or 18)*.5+.5));
    cfg.party_size=math.max(6,math.floor((tonumber(cfg.party_size) or 9)*.5+.5));
    cfg.compact_v6_applied=true;
    cfg.tv_v3_applied=true; cfg.performance_v1_applied=true;
    cfg.static_v2_applied=true; cfg.compact_v3_applied=true;
    cfg.refined_v4_applied=true; cfg.pizzazz_v5_applied=true;
    return true;
end
local function migrate_readability()
    local changed=migrate_direction_size();
    if cfg.readable_v7_applied then return changed end
    cfg.size=math.floor((tonumber(cfg.size) or 9)*1.20+.5);
    cfg.label_size=math.floor((tonumber(cfg.label_size) or 18)*1.10+.5);
    cfg.miss_size=21;
    cfg.readable_v7_applied=true;
    return true;
end
local function save() normalize(); settings.save() end
local function clear() own,others,pending={},{},{}; last_damage_text=nil; recent_chains={} end
local colors={truestrike={.55,.86,.96},hit={.91,.87,.77},critical={.98,.71,.31},ws={.92,.57,.31},magic={.63,.82,.95},burst={.83,.73,.96},chain={.74,.88,.73},ability={.90,.73,.51},miss={.69,.72,.76},extra={.68,.85,.79},party={.63,.71,.75},incoming={.97,.46,.42},heal={.56,.90,.58},evade={.67,.81,.90}};
local impact_colors={truestrike={.40,.92,1},hit={1,.98,.90},critical={1,.80,.24},ws={1,.57,.24},magic={.46,.83,1},burst={.87,.61,1},chain={.62,1,.81},ability={1,.79,.48},miss={.81,.85,.89},extra={.68,.94,.92},party={.76,.83,.89},incoming={1,.37,.34},heal={.48,1,.58},evade={.66,.88,1}};
local chain_names={'Light','Darkness','Gravitation','Fragmentation','Distortion','Fusion','Compression','Liquefaction','Induration','Reverberation','Transfixion','Scission','Detonation','Impaction','Cosmic Elucidation'};
-- Whitelist known HP damage/miss IDs; selected healing results are handled separately.
local kind_by_msg={[1]='hit',[67]='critical',[352]='hit',[353]='critical',[576]='hit',[577]='truestrike',[185]='ws',[197]='ws',[187]='ws',[2]='magic',[227]='magic',[252]='burst',[265]='burst',[274]='burst',[379]='burst',[650]='burst',[110]='ability',[317]='ability',[522]='ability',[802]='ability',[157]='hit',[77]='hit',[264]='damage',[15]='miss',[63]='miss',[188]='miss',[354]='miss',[158]='miss',[324]='miss',[282]='miss',[281]='extra',[161]='extra',[163]='extra',[229]='extra',[196]='chain',[223]='chain'};
for i=288,302 do kind_by_msg[i]='chain' end
local function member_info(actor)
    local mm=AshitaCore:GetMemoryManager(); local party=mm:GetParty(); local me=tonumber(party:GetMemberServerId(0)) or 0;
    if me==0 or actor==0 then return nil end
    if actor==me then return true,party:GetMemberName(0) or 'You' end
    if cfg.pet then
        local p=GetPlayerEntity(); local idx=p and tonumber(p.PetTargetIndex) or 0;
        if idx and idx>0 then local pet=GetEntity(idx); if pet and tonumber(pet.ServerId)==actor then return true,pet.Name or 'Pet',true end end
    end
    if cfg.party then
        for i=1,5 do
            if tonumber(party:GetMemberServerId(i))==actor then return false,party:GetMemberName(i) or 'Party' end
            if cfg.pet then
                local pi=tonumber(party:GetMemberTargetIndex(i)) or 0;
                local p=pi>0 and GetEntity(pi) or nil;
                if p and tonumber(p.ServerId)==tonumber(party:GetMemberServerId(i)) then
                    local idx=tonumber(p.PetTargetIndex) or 0; local pet=idx>0 and GetEntity(idx) or nil;
                    if pet and tonumber(pet.ServerId)==actor then return false,(party:GetMemberName(i) or 'Party')..' / '..(pet.Name or 'Pet'),true end
                end
            end
        end
    end
    return nil
end
local function combat_name(id)
    if not id or id==0 then return '' end
    local ok,n=pcall(function()
        local e=GetEntity(bit.band(id,0x7ff));
        if e and tonumber(e.ServerId)==id and type(e.Name)=='string' then return e.Name end
        local idx=AshitaCore:GetMemoryManager():GetTarget():GetTargetIndex(0);
        local target=GetEntity(idx);
        if target and tonumber(target.ServerId)==id and type(target.Name)=='string' then return target.Name end
        return '';
    end);
    return ok and n or '';
end
local function resource_name(cat,id)
    local ok,r=pcall(function()
        local rm=AshitaCore:GetResourceManager();
        if cat==3 then return rm:GetAbilityById(id) elseif cat==4 then return rm:GetSpellById(id) elseif cat==6 or cat==14 then return rm:GetAbilityById(id+512) end
    end);
    if ok and r then local good,n=pcall(function() return r.Name[1] end); if good and type(n)=='string' then return n end end
    return nil
end
-- Action additional-effect message 160 carries a status resource ID, not HP damage.
-- Use the client's localized buff name; unknown IDs are ignored, never guessed.
local function effect_name(id)
    if type(id)~='number' or id<=0 or id>1023 or id~=math.floor(id) then return nil end
    local ok,n=pcall(function() return AshitaCore:GetResourceManager():GetString('buffs.names',id) end);
    if not ok or type(n)~='string' then return nil end
    n=n:gsub('^%s+',''):gsub('%s+$','');
    if #n==0 or #n>64 or n:find('%c') or n:match('^%d+$') or n:lower()=='unknown' or n=='?' or n=='???' then return nil end
    return n;
end
local function make_hit(cat,aid,msg,val,who,name,target,pet,proc)
    local kind=kind_by_msg[msg]; if not kind then return nil end
    if proc and kind~='chain' and kind~='extra' then return nil end
    if kind=='damage' then kind=cat==3 and 'ws' or cat==4 and 'magic' or 'ability' end
    if kind=='miss' and (not cfg.misses or not who) then return nil end
    if kind~='miss' and (val<0 or val>131071) then return nil end
    local label=({truestrike='TRUE STRIKE',hit='HIT',critical='CRITICAL HIT',ws='WEAPON SKILL',magic='MAGIC',burst='MAGIC BURST',chain='SKILLCHAIN',ability='ABILITY',miss='MISS',extra='ADDITIONAL HIT'})[kind];
    if cat==2 and kind=='hit' then label=msg==576 and 'SQUARE HIT' or 'RANGED HIT' end
    local ability; if kind=='ws' or kind=='magic' or kind=='burst' or kind=='ability' then ability=resource_name(cat,aid) end;
    if kind=='chain' then label=chain_names[msg-287] and ('SKILLCHAIN: '..chain_names[msg-287]) or 'SKILLCHAIN';
    elseif kind=='ws' or kind=='magic' or kind=='burst' or kind=='ability' then if ability then label=(kind=='burst' and 'BURST: ' or '')..ability end end
    if pet and who then label=name..' / '..label end
    return {kind=kind,value=val,label=label,who=who,name=name,target=target};
end
-- Action packet layout: atom0s/XiPackets 0x0028; Ashita v4 tTimers-style bit reader.
-- Bounds checks use packet length; nothing in the incoming packet is changed.
local function parse(e)
    local pos=40; local len=tonumber(e.size) or (type(e.data)=='string' and #e.data or 0);
    if len<20 or len>4096 or not e.data_raw then return nil end
    local function r(n)
        if pos+n>len*8 then error('truncated action packet') end
        local v=ashita.bits.unpack_be(e.data_raw,0,pos,n); pos=pos+n; return tonumber(v);
    end
    local actor=r(32); local who,name,pet=member_info(actor);
    local me=tonumber(AshitaCore:GetMemoryManager():GetParty():GetMemberServerId(0)) or 0; if me==0 then return nil end
    if who==nil and not cfg.incoming and not cfg.healing then return nil end
    local count=r(6); r(4); local cat=r(4); local aid=r(17); r(15); r(32);
    if not ({[1]=true,[2]=true,[3]=true,[4]=true,[6]=true,[11]=true,[13]=true,[14]=true})[cat] then return nil end
    local results={}; local names={};
    local function lookup(id)
        if not cfg.show_names or not cfg.context then return '' end
        if names[id]==nil then names[id]=combat_name(id) end
        return names[id];
    end
    local function add(msg,val,target,proc,tid)
        if debug_mode then say(('actor %d cat %d action %d msg %d value %d'):format(actor,cat,aid,msg,val)) end
        local h; local kind=kind_by_msg[msg];
        if not proc and (msg==7 or msg==24 or msg==102) then
            if cfg.healing and (tid==me or who==true) then h={kind='heal',value=val,label=tid==me and 'HP RECOVERED' or 'HEAL',who=true,name=name or '',target=target}; end
        elseif tid==me and actor~=me and kind and kind~='chain' and kind~='extra' then
            if cfg.incoming then
                if kind=='miss' and cfg.misses then h={kind='evade',value=0,label='EVADE',who=true,name='',target=''}
                elseif kind~='miss' then h={kind='incoming',value=val,label=kind=='critical' and 'CRITICAL TAKEN' or 'DAMAGE TAKEN',who=true,name='',target=''} end
            end
        elseif who~=nil then h=make_hit(cat,aid,msg,val,who,name,target,pet,proc) end
        if h then
            h.target=tid==me and 'YOU' or lookup(tid);
            h.source=actor==me and 'YOU' or (name and name~='' and name or lookup(actor));
            if h.kind=='incoming' or h.kind=='evade' then h.direction='incoming'
            elseif h.kind=='heal' then h.direction=tid==me and 'incoming' or 'outgoing'
            else h.direction='outgoing' end
            if h.kind=='chain' then h.chain_origin='packet'; h.chain_party=not h.who end
            results[#results+1]=h;
        end
        return h;
    end
    for i=1,count do
        local tid=r(32); local n=r(4); local target=''; -- Resolve names only for accepted results.
        for j=1,n do
            r(5); r(12); r(7); r(3); local val=r(17); local msg=r(10); r(31);
            local primary;
            if who~=nil or tid==me then primary=add(msg,val,target,false,tid); if primary and primary.kind=='ws' then primary.ws_actions=n; primary.ws_ordinal=j; primary.ws_aid=aid end end;
            if r(1)==1 then
                r(10); local v=r(17); local m=r(10);
                if m==160 then
                    -- Attach to this action/target only. Never infer from the selected enemy or chat timing.
                    if cfg.status_effects and who~=nil and tid~=me and primary and primary.direction=='outgoing' and primary.kind~='miss' and primary.kind~='heal' then
                        local effect=effect_name(v);
                        if effect then primary.effect_label='+ '..string.upper(effect) end
                    end
                elseif who~=nil or tid==me then add(m,v,target,true,tid) end
            end
            if r(1)==1 then r(10); r(14); r(10) end -- reactive damage belongs to defender, not attacker
        end
    end
    return results
end
-- Pair the packet result with its native text result, one-to-one. Never
-- deduplicate two separate results from the same source. Cache is bounded.
local function chain_subject(s)
    return (s or ''):lower():gsub('^the ', '')
end
local function queue(h,at)
    h.queued_at=now();
    if h.kind=='chain' and h.chain_origin then
        local t=h.queued_at;
        for i=#recent_chains,1,-1 do
            if t-recent_chains[i].queued_at>1.5 then table.remove(recent_chains,i) end
        end
        for _,old in ipairs(recent_chains) do
            local a,b=chain_subject(old.target),chain_subject(h.target);
            local same_label=old.label:lower()==h.label:lower() or old.label=='SKILLCHAIN' or h.label=='SKILLCHAIN';
            if not old.chain_paired and old.chain_origin~=h.chain_origin and old.chain_party==h.chain_party
                and old.value==h.value and same_label and (a==b or a=='' or b=='') then
                old.chain_paired=true;
                if h.chain_origin=='text' then
                    old.label=h.label; if old.target=='' then old.target=h.target end
                    status_revision=status_revision+1;
                end
                return;
            end
        end
        recent_chains[#recent_chains+1]=h;
        if #recent_chains>16 then table.remove(recent_chains,1) end
    end h.start=at; h.duration=(h.who and cfg.seconds or math.min(2.3,cfg.seconds));
    if h.who and (h.kind=='truestrike' or h.kind=='critical' or h.kind=='ws' or h.kind=='chain' or h.kind=='burst') then h.duration=h.duration+(h.kind=='ws' and 1.4 or h.kind=='critical' and .9 or 1.2) end
    pending[#pending+1]=h;
    if #pending>12 then local ix=1; for i,v in ipairs(pending) do if not v.who or v.kind=='hit' or v.kind=='miss' then ix=i; break end end; table.remove(pending,ix) end
end
local function insert(h,t)
    local list=h.who and own or others; local cap=h.who and 2 or 1;
    if #list>=cap then
        -- Prefer replacing a normal hit rather than a critical/WS still on screen.
        local ix=1; for i,v in ipairs(list) do if v.kind=='hit' or v.kind=='miss' or v.kind=='extra' then ix=i; break end end
        if h.who and not h.effect_label and (h.kind=='hit' or h.kind=='miss' or h.kind=='extra') and list[ix].kind~='hit' and list[ix].kind~='miss' and list[ix].kind~='extra' then return end
        table.remove(list,ix);
    end
    local used={}; for _,v in ipairs(list) do used[v.slot]=true end
    for i=1,cap do if not used[i] then h.slot=i; break end end
    h.appeared=t; list[#list+1]=h;
end
local function advance(t)
    for _,list in ipairs({own,others}) do for i=#list,1,-1 do if t-list[i].start>=list[i].duration then table.remove(list,i) end end end
    local i=1; while i<=#pending do local h=pending[i]; if t>=h.start then table.remove(pending,i); if t-h.start<h.duration and (h.who or cfg.party or h.demo) then insert(h,t) end else i=i+1 end end
end
local impact_font;
local heavy_family='Arial';
local modern_family,modern_heavy='Arial',nil;
do
    local f=io.open((os.getenv('WINDIR') or 'C:\\Windows')..'\\Fonts\\ariblk.ttf','rb');
    if f then f:close(); heavy_family='Arial Black' end
    local root=(os.getenv('WINDIR') or 'C:\\Windows')..'\\Fonts\\';
    local label=io.open(root..'segoeuib.ttf','rb'); if label then label:close(); modern_family='Segoe UI' end
    local heavy=io.open(root..'seguibl.ttf','rb'); if heavy then heavy:close(); modern_heavy='Segoe UI Black' end
end
local function load_font()
    if not imgui.AddFontFromFileTTF or not tostring(IMGUI_VERSION or ''):match('^1%.9[2-9]') then return end
    local path=(os.getenv('WINDIR') or 'C:\\Windows')..'\\Fonts\\segoeuib.ttf';
    local f=io.open(path,'rb'); if not f then return end; f:close();
    local ok, font=pcall(imgui.AddFontFromFileTTF,path,64); if ok and font then impact_font=font end
end
local function font_begin(px)
    if imgui.PushFont and imgui.GetFont and tostring(IMGUI_VERSION or ''):match('^1%.9[2-9]') then
        if pcall(imgui.PushFont,impact_font or imgui.GetFont(),px) then return true end
    end
    if imgui.SetWindowFontScale and imgui.GetFontSize then imgui.SetWindowFontScale(1); imgui.SetWindowFontScale(px/math.max(1,imgui.GetFontSize())); return false end
    if imgui.PushFont and imgui.GetFont then return pcall(imgui.PushFont,impact_font or imgui.GetFont(),px) end
    return false
end
local function font_end(pushed) if pushed then imgui.PopFont() elseif imgui.SetWindowFontScale then imgui.SetWindowFontScale(1) end end
local function draw_text(text,px,col,alpha,w,top,shadow)
    local pushed=font_begin(px); local tw=imgui.CalcTextSize(text); if type(tw)~='number' then tw=0 end
    if cfg.style=='impact' and tw>w-8 and w>8 then
        font_end(pushed); px=math.max(6,px*(w-8)/tw); pushed=font_begin(px); tw=imgui.CalcTextSize(text); if type(tw)~='number' then tw=0 end
    end
    local x=math.max(0,(w-tw)/2); local o=math.max(1,px*(cfg.style=='impact' and .045 or .035));
    if cfg.contrast then
        local edge=math.max(1,math.floor(px*.075+.5));
        imgui.PushStyleColor(ImGuiCol_Text,{.018,.024,.034,alpha});
        for _,d in ipairs({{-1,-1},{0,-1},{1,-1},{-1,0},{1,0},{-1,1},{0,1},{1,1}}) do
            imgui.SetCursorPosX(x+d[1]*edge); imgui.SetCursorPosY(top+d[2]*edge); imgui.TextUnformatted(text);
        end
        imgui.PopStyleColor();
    elseif shadow then
        imgui.PushStyleColor(ImGuiCol_Text,{.025,.03,.04,alpha*.94});
        imgui.SetCursorPosX(x+o); imgui.SetCursorPosY(top+o); imgui.TextUnformatted(text);
        imgui.PopStyleColor();
    end
    imgui.PushStyleColor(ImGuiCol_Text,{col[1],col[2],col[3],alpha}); imgui.SetCursorPosX(x); imgui.SetCursorPosY(top); imgui.TextUnformatted(text); imgui.PopStyleColor(); font_end(pushed);
end
-- Cache native font state and measurements. A stable font height per hit avoids
-- rebuilding glyph resources during animation. Only hide lines no longer used.
local native_fonts, native_failed={},false;
local measure_cache,measure_count={},0;
local measure_ring,measure_cursor={},1;
local measure_limit=2048;
local cache_hits,cache_misses,font_resizes=0,0,0;
local native_epoch=0; local had_active=false; local last_layout=nil;
local function set_native(entry,key,value)
    if entry[key]~=value then
        if key=='font_height' then font_resizes=font_resizes+1 end
        entry.f[key]=value; entry[key]=value
    end
end
local function hide_native(stale_only)
    for _,entry in pairs(native_fonts) do
        if entry.visible and (not stale_only or entry.epoch~=native_epoch) then
            pcall(set_native,entry,'visible',false);
            if entry.back_visible then pcall(function() entry.f.background.visible=false end); entry.back_visible=false end;
        end
    end
end
local function destroy_native()
    for _,entry in pairs(native_fonts) do pcall(function() entry.f:destroy() end) end; native_fonts={};
end
local function argb(c,a)
    return math.floor(clamp(a,0,1)*255+.5)*16777216+math.floor(c[1]*255+.5)*65536+math.floor(c[2]*255+.5)*256+math.floor(c[3]*255+.5);
end
local function ensure_native(key,size,heavy)
    local entry=native_fonts[key];
    local family=cfg.typeface and (heavy and (modern_heavy or heavy_family) or modern_family) or (heavy and heavy_family or 'Arial');
    if not entry then
        local f=require('fonts').new({visible=false,can_focus=false,locked=true,lockedz=true,font_family=family,bold=true,font_height=size,padding=0,auto_resize=true,color=0xFFFFFFFF,color_outline=0xFF10131B,background={visible=false,can_focus=false,locked=true,lockedz=true,color=0x00000000}});
        entry={f=f,visible=false,font_height=size,font_family=family}; native_fonts[key]=entry;
    end
    return entry,family;
end
local warm_index,warm_next=1,0;
local fallback_font_pending=true;
local warm_keys={'own1value','own1label','own2value','own2label','own1word','own2word','own1effect','own2effect','party1value','party1label','party2value','party2label','party1word','party2word','party1effect','party2effect','own1valuews','own2valuews','own1valuecrit','own2valuecrit','own1valuespecial','own2valuespecial','own1labeldef','own2labeldef','own1effectdef','own2effectdef'};
local function warm_native(t)
    if native_failed or not cfg.enabled or t<warm_next or warm_index>#warm_keys then return end
    local screen=imgui.GetIO().DisplaySize;
    if screen.x<=100 or screen.y<=100 then return end
    local key=warm_keys[warm_index]; warm_index=warm_index+1; warm_next=t+.25;
    if native_fonts[key] then return end
    local party=key:sub(1,5)=='party';
    local value=key:find('value',1,true)~=nil; local word=key:sub(-4)=='word';
    local scale=clamp(screen.y/1080,.55,2);
    local px=(value and (party and cfg.party_size or cfg.size) or word and cfg.miss_size or cfg.label_size*(party and .83 or key:sub(-3)=='def' and 1.12 or 1))*scale;
    if not value then px=math.max(8,px) end
    if cfg.contrast then
        local tv=clamp(screen.y/720,.8,1.8);
        px=math.max(px*((value or word) and 1.15 or 1.10),(party and 10 or ((value or word) and 14 or 12))*tv);
    end
    if value and not party and cfg.boom and cfg.style=='impact' then px=px*(key:sub(-2)=='ws' and 1.27 or key:sub(-4)=='crit' and 1.24 or key:sub(-7)=='special' and 1.20 or 1.08) end
    local ok,err=pcall(function()
        local entry=ensure_native(key,math.max(6,math.floor(px+.5)),value);
        set_native(entry,'text',value and '0123456789+-' or word and 'MISS EVADE' or 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz');
        entry.f:get_text_size();
    end);
    if not ok and debug_mode then say('Warmup skipped: '..tostring(err)) end
end
local function native_line(key,text,px,col,alpha,x,y,maxw,heavy,lo,hi,outline)
    local size=math.max(6,math.floor(px+.5));
    local entry,family=ensure_native(key,size,heavy);
    if entry.font_family~=family then set_native(entry,'font_family',family); entry.measured_text=nil end
    if entry.measured_text~=text or entry.requested_size~=size or entry.maxw~=maxw then
        local cachekey=family..'|'..size..'|'..maxw..'|'..text;
        local m=measure_cache[cachekey];
        set_native(entry,'text',text);
        if m then
            cache_hits=cache_hits+1;
            set_native(entry,'font_height',m.size);
        else
            cache_misses=cache_misses+1;
            set_native(entry,'font_height',size);
            local w,h=entry.f:get_text_size(); w=tonumber(w) or 0; h=tonumber(h) or size;
            local fitted=size;
            if w>maxw then
                fitted=math.max(6,math.floor(size*maxw/w));
                set_native(entry,'font_height',fitted);
                w,h=entry.f:get_text_size(); w=tonumber(w) or 0; h=tonumber(h) or fitted;
            end
            m={size=fitted,w=w,h=h};
            local old=measure_ring[measure_cursor];
            if old then measure_cache[old]=nil else measure_count=measure_count+1 end
            measure_ring[measure_cursor]=cachekey;
            measure_cursor=measure_cursor%measure_limit+1;
            measure_cache[cachekey]=m;
        end
        entry.measured_text=text; entry.requested_size=size; entry.maxw=maxw; entry.w=m.w; entry.h=m.h;
    end
    set_native(entry,'color',argb(col,alpha));
    -- Keep the outline dark even during the existing colored glints.
    local edge=outline or {.025,.035,.05};
    if cfg.contrast then edge={edge[1]*.20,edge[2]*.20,edge[3]*.20} end
    set_native(entry,'color_outline',argb(edge,alpha));
    local left=x-entry.w/2;
    if lo and hi then left=clamp(left,lo,math.max(lo,hi-entry.w)) end
    set_native(entry,'position_x',math.floor(left)); set_native(entry,'position_y',math.floor(y));
    -- Never draw a backing plate. Contrast belongs to the glyph outline.
    -- The background is initialized transparent and remains hidden.
    if entry.back_visible then
        pcall(function() entry.f.background.visible=false end); entry.back_visible=false;
    end
    set_native(entry,'visible',true); entry.epoch=native_epoch;
    return entry.h;
end
local function display_text(h)
    if h.kind=='status' then return '',h.label end
    local label=h.who and h.label or h.name..' / '..h.label;
    local value=(h.kind=='miss' and 'MISS' or h.kind=='evade' and 'EVADE' or h.kind=='heal' and '+'..h.value or h.kind=='incoming' and '-'..h.value or tostring(h.value));
    if h.kind=='miss' or h.kind=='evade' then
        if cfg.context and cfg.show_names then
            local subject=h.kind=='evade' and h.source or h.target;
            if subject and subject~='' and subject~='YOU' then value=value..' / '..subject end
        end
        return '',value;
    end
    if cfg.context then
        local incoming=h.kind=='incoming' or h.kind=='evade' or (h.kind=='heal' and h.direction=='incoming');
        if h.kind=='critical' then label=(label=='CRITICAL' or label=='CRITICAL HIT') and 'CRITICAL HIT' or label end
        local subject=incoming and h.source or h.target;
        if cfg.show_names and subject and subject~='' and subject~='YOU' then
            label=label..(incoming and ' / FROM ' or ' / ')..subject;
        end
    else
        if h.who and (h.kind=='hit' or h.kind=='miss' or h.kind=='evade') then label='' end
        if h.kind=='critical' and (label=='CRITICAL' or label=='CRITICAL HIT') then label='CRITICAL HIT' end
    end
    if cfg.style=='impact' and (h.kind=='ws' or h.kind=='chain' or h.kind=='burst') then label=string.upper(label) end
    return label,value;
end
local function static_text(h)
    if h.text_rev~=status_revision or h.text_context~=cfg.context or h.text_names~=cfg.show_names or h.text_style~=cfg.style then
        h.cached_label,h.cached_value=display_text(h);
        h.text_rev=status_revision; h.text_context=cfg.context; h.text_names=cfg.show_names; h.text_style=cfg.style;
    end
    return h.cached_label,h.cached_value;
end
-- Four positions total: a quick, subtle rise followed by a completely static hold.
-- No font height, alpha or text changes during movement.
local rise_offsets={0,12,21,27};
-- Special results get one extra position-only step; no size or alpha animation.
local special_rise={0,29,45,34,30};
local special_recoil={0,13,-7,3,0};
local special_kind={critical=true,ws=true,chain=true,burst=true,truestrike=true};
-- Dazzle is position-only: seven timed steps at most, then a static hold.
-- Each special hit gets a distinct trajectory. No new layers, glyphs or size changes.
local dazzle_paths={
    critical={y={-4,-37,-55,-42,-29,-34,-30,-30},x={0,20,-14,8,-5,3,0,0}},
    ws={y={32,-12,-47,-57,-37,-25,-32,-30},x={-34,-18,9,18,-8,4,0,0}},
    chain={y={28,4,-26,-54,-47,-33,-26,-30},x={-28,-12,16,24,9,-5,3,0}},
    burst={y={24,-8,-44,-60,-43,-24,-34,-30},x={12,-12,-20,12,6,-4,2,0}},
    truestrike={y={10,-14,-44,-46,-28,-34,-30,-30},x={-30,-14,18,9,-5,2,0,0}},
};
-- Pizzazz: a slightly longer, position-only entrance for special hits.
-- Same two text objects; no scale, alpha, or texture effects.
local pizzazz_paths={
    critical={y={5,-23,-60,-68,-40,-22,-42,-33,-28,-30,-30},x={0,15,27,-20,12,-8,6,-4,2,0,0}},
    ws={y={42,12,-17,-54,-68,-51,-24,-36,-27,-30,-30},x={-44,-31,-9,18,27,-13,7,-5,2,0,0}},
    chain={y={35,18,-10,-38,-65,-60,-39,-21,-33,-30,-30},x={-39,-25,4,24,32,17,-9,-4,3,0,0}},
    burst={y={35,12,-24,-63,-74,-46,-19,-39,-27,-30,-30},x={16,-9,-28,-18,19,11,-9,5,-2,0,0}},
    truestrike={y={18,1,-28,-57,-50,-24,-37,-27,-32,-30,-30},x={-38,-20,7,28,14,-10,6,-4,2,0,0}},
};
-- Added trajectories for ordinary attacks and defensive results. All paths
-- use existing objects; no animated size or opacity. At most ten timed steps.
local contextual_paths={
    status={y={15,-8,-29,-42,-35,-30},x={0,-9,11,-4,2,0}},
    hit={y={6,-12,-28,-37,-34,-30},x={-5,3,7,3,1,0}},
    miss={y={-18,-22,-28,-32,-30},x={-12,-7,9,-3,0}},
    evade={y={8,-4,-27,-42,-37,-30},x={14,-11,-19,8,3,0}},
    incoming={y={-40,-66,-42,-15,-25,-36,-30},x={0,-16,12,-8,3,1,0}},
    heal={y={29,12,-15,-38,-46,-40,-30},x={0,-8,-13,7,4,2,0}},
    magic={y={22,3,-21,-48,-61,-44,-30},x={-11,-20,10,16,-4,2,0}},
    ability={y={25,4,-26,-53,-42,-34,-30},x={-22,-10,16,8,-4,2,0}},
    extra={y={9,-9,-26,-34,-30},x={0,10,5,-2,0}},
    critical={y={10,-26,-72,-82,-50,-18,-50,-39,-26,-30,-30},x={0,22,34,-28,17,-12,8,-5,2,0,0}},
    ws={y={48,18,-22,-65,-84,-60,-20,-41,-24,-30,-30},x={-54,-38,-12,23,34,-16,9,-6,2,0,0}},
    chain={y={42,18,-16,-48,-79,-72,-42,-16,-36,-30,-30},x={-47,-30,5,30,40,21,-12,-5,3,0,0}},
    burst={y={40,12,-30,-77,-90,-55,-16,-43,-25,-30,-30},x={20,-11,-34,-23,23,14,-11,6,-2,0,0}},
    truestrike={y={22,0,-35,-68,-60,-22,-42,-26,-34,-30,-30},x={-46,-24,9,34,17,-12,8,-5,2,0,0}},
};
local function active_path(h)
    if not (cfg.flair and cfg.dazzle) then return nil end
    return (cfg.pizzazz and ((cfg.context and contextual_paths[h.kind]) or pizzazz_paths[h.kind])) or dazzle_paths[h.kind];
end
local function motion_step(h,t)
    if not h or not h.who or not cfg.motion then return 3 end
    local elapsed=t-(h.appeared or t);
    local path=active_path(h);
    if path then
        return clamp(math.floor(elapsed/(cfg.pizzazz and .065 or .075)+0.00001),0,#path.y-1);
    end
    return clamp(math.floor(elapsed/.10+0.00001),0,(cfg.flair and special_kind[h.kind]) and 4 or 3);
end
-- Scroll uses the same two cached font objects. Quantize position updates to
-- 24 Hz, interpolate entrance keyframes, then drift gently and hold. No
-- changes to size, opacity, duration, packet handling or text selection.
local scroll_hz=12;
local function entrance_duration(h)
    local path=active_path(h);
    if path then return (#path.y-1)*(cfg.pizzazz and .065 or .075) end
    return (cfg.flair and special_kind[h.kind]) and .4 or .3;
end
local function scroll_tick(h,t)
    if not h or not h.who or not cfg.motion or not cfg.scroll then return -1 end
    local finish=math.ceil((entrance_duration(h)+1.15)*scroll_hz);
    local tick=math.floor(math.max(0,t-(h.appeared or t))*scroll_hz+.00001);
    -- Keep the established 24 Hz entrance, then use 12 Hz follow-through.
    -- The cached renderer only writes changed integer positions/colors.
    if cfg.drift and tick>finish then
        local limit=math.ceil(math.max(0,h.start+h.duration-(h.appeared or t))*scroll_hz);
        return math.min(finish+2*math.floor((tick-finish)/2),math.max(finish,limit));
    end
    return clamp(tick,0,finish);
end
local function lerp_path(values,phase)
    local i=math.floor(clamp(phase,0,#values-1));
    local a=values[i+1]; local b=values[math.min(i+2,#values)];
    return a+(b-a)*(phase-i);
end
local function scroll_offset(h,t)
    local tick=scroll_tick(h,t); local elapsed=tick/scroll_hz;
    local path=active_path(h); local x,y=0,0;
    if path then
        local phase=math.min(#path.y-1,elapsed/(cfg.pizzazz and .065 or .075));
        x=lerp_path(path.x,phase); y=lerp_path(path.y,phase)+30;
    elseif cfg.flair and special_kind[h.kind] then
        local phase=math.min(4,elapsed/.1);
        x=lerp_path(special_recoil,phase); y=special_rise[5]-lerp_path(special_rise,phase);
    else y=rise_offsets[4]-lerp_path(rise_offsets,math.min(3,elapsed/.1)) end
    local progress=clamp((elapsed-entrance_duration(h))/1.15,0,1);
    -- Ease out instead of drifting throughout the entire display lifetime.
    local eased=progress*(2-progress);
    y=y-(special_kind[h.kind] and 46 or 36)*eased;
    return x,y;
end
-- Finale is a bounded, native-only enhancement. Reuses the 24 Hz entrance
-- ticks and at most five exit ticks, without allocating extra text objects.
local finale_styles={
    hit={side=4,rise=8,accent={1,.96,.78}},
    extra={side=9,rise=12,accent={.73,1,.94}},
    status={side=9,rise=15,accent={.94,.78,1}},
    critical={side=10,rise=20,accent={1,.96,.68}},
    ws={side=22,rise=16,accent={1,.82,.50}},
    chain={side=28,rise=22,accent={.62,1,1}},
    burst={side=12,rise=30,accent={1,.76,1}},
    truestrike={side=20,rise=10,accent={.75,1,1}},
    magic={side=12,rise=14,accent={.70,.94,1}},
    ability={side=14,rise=12,accent={1,.90,.65}},
    incoming={side=-8,rise=-12,accent={1,.65,.58}},
    heal={side=5,rise=15,accent={.77,1,.72}},
    evade={side=17,rise=8,accent={.73,1,.94}},
    miss={side=-14,rise=4,accent={1,.70,.60}},
};
local function finale_enabled(h)
    return h and h.who and not native_failed and cfg.style=='impact' and cfg.finale and cfg.motion and cfg.scroll and cfg.polish;
end
local function exit_step(h,t)
    if not finale_enabled(h) then return 0 end
    local remain=h.start+h.duration-t;
    if remain>.40 then return 0 end
    return clamp(math.floor((.40-remain)/.08+0.00001)+1,1,5);
end
local function tint(c,accent,mix)
    return {c[1]+(accent[1]-c[1])*mix,c[2]+(accent[2]-c[2])*mix,c[3]+(accent[3]-c[3])*mix};
end
-- Kinetic accents: per-result motion and color profiles. Same 24 Hz ticks,
-- no font resize, textures, allocations of native objects or extended lifetime.
local kinetic_styles={
    hit={5,4,2,.20,{1,.97,.85}}, ranged={8,5,2,.26,{.78,.94,1}}, square={11,7,3,.43,{.65,.98,1}},
    critical={20,12,4,.65,{1,.88,.43}}, ws={15,10,3,.54,{1,.72,.42}},
    chain={13,15,2,.54,{.73,1,.91}}, burst={12,19,3,.60,{.94,.68,1}},
    truestrike={17,7,3,.55,{.65,1,1}}, magic={6,11,2,.35,{.70,.90,1}},
    ability={10,8,2,.40,{1,.83,.57}}, extra={7,5,3,.30,{.72,1,.89}},
    incoming={14,-9,4,.44,{1,.54,.47}}, heal={3,12,1,.30,{.65,1,.72}},
    miss={8,2,2,.17,{1,.72,.61}}, evade={12,5,2,.25,{.63,1,.89}},
    status={6,9,2,.45,{.93,.75,1}},
};
-- Resonance: pre-shaped kick, counter-kick and follow-through for each result.
-- Piecewise easing uses existing ticks; no additional lifetime or objects.
local resonance_styles={
    hit={7,8,.30,3,5,.30,{1,.99,.84}},
    ranged={16,3,.32,9,3,.38,{.76,.95,1}},
    square={19,7,.48,8,8,.50,{.65,.98,1}},
    critical={17,17,.55,7,12,.56,{1,.88,.48}},
    ws={23,12,.42,13,9,.52,{1,.80,.48}},
    chain={15,18,.27,16,14,.48,{.68,1,.91}},
    burst={10,24,.36,6,19,.55,{.96,.78,1}},
    truestrike={24,5,.40,12,5,.49,{.70,1,1}},
    magic={5,14,.18,5,12,.36,{.72,.94,1}},
    ability={11,10,.30,8,7,.36,{1,.88,.60}},
    extra={8,11,.42,4,7,.32,{.73,1,.91}},
    incoming={-12,-13,.46,-7,-5,.42,{1,.56,.50}},
    heal={2,12,.12,3,13,.32,{.76,1,.80}},
    miss={-13,2,.20,-8,2,.18,{1,.73,.62}},
    evade={18,6,.18,10,5,.25,{.64,1,.89}},
    status={4,10,.22,5,11,.45,{.94,.77,1}},
};
local function soft_peak(p)
    p=clamp(p,0,1); return 4*p*(1-p);
end
-- Drift: follow-through continues until expiry, with per-result direction.
-- Values are reference-resolution pixels over the remaining lifetime.
local drift_styles={
    hit={3,43,4}, ranged={24,34,5}, square={30,42,7}, critical={13,63,10},
    ws={32,54,12}, chain={35,57,14}, burst={8,69,11}, truestrike={38,38,7},
    magic={8,55,8}, ability={19,44,8}, extra={12,42,5}, incoming={-14,-25,4},
    heal={4,58,6}, miss={-29,20,5}, evade={28,30,5}, status={8,48,7},
};
local function drift_offset(h,t)
    if not cfg.drift or not cfg.scroll or not cfg.motion or not h.who then return 0,0,0 end
    local elapsed=scroll_tick(h,t)/scroll_hz;
    local begin=math.ceil((entrance_duration(h)+1.15)*scroll_hz)/scroll_hz;
    local available=math.max(.08,h.start+h.duration-(h.appeared or t)-begin);
    local p=clamp((elapsed-begin)/available,0,1);
    if p<=0 then return 0,0,0 end
    local key=h.kind;
    if key=='hit' and h.label then
        if h.label:find('SQUARE HIT',1,true) then key='square'
        elseif h.label:find('RANGED HIT',1,true) then key='ranged' end
    end
    local d=drift_styles[key] or drift_styles.hit;
    local dir=h.slot==1 and -1 or 1;
    -- Mostly linear motion, easing gently at the join; no stop before exit.
    local travel=p*(.65+.35*p);
    local arc=math.sin(math.pi*p);
    return dir*(d[1]*travel+d[3]*arc),-d[2]*travel,soft_peak(p);
end
-- Surge: compact attack-specific impact snap, echo pulse and drift accent.
-- Existing font objects, existing 24/12 Hz ticks, no new layers or measurements.
local surge_styles={
    hit={4,5,.18,2}, ranged={10,4,.25,3}, square={13,7,.36,3},
    critical={13,16,.48,4}, ws={18,12,.46,3}, chain={14,13,.38,2},
    burst={9,18,.44,3}, truestrike={16,6,.40,3}, magic={4,10,.25,2},
    ability={9,7,.30,2}, extra={5,6,.22,3}, incoming={-10,-9,.32,4},
    heal={2,8,.20,1}, miss={-8,3,.16,2}, evade={11,4,.22,2}, status={3,8,.25,2},
};
local function surge_offset(h,t)
    if not cfg.surge or not finale_enabled(h) or not cfg.spark then return 0,0,0,0 end
    local key=h.kind;
    if key=='hit' and h.label then
        if h.label:find('SQUARE HIT',1,true) then key='square'
        elseif h.label:find('RANGED HIT',1,true) then key='ranged' end
    end
    local v=surge_styles[key]; if not v then return 0,0,0,0 end
    local e=scroll_tick(h,t)/scroll_hz; local dir=h.slot==1 and -1 or 1;
    local p=clamp(e/.34,0,1);
    local recoil=soft_peak(p)*math.cos(p*math.pi*v[4]);
    local echo=soft_peak((e-.34)/.38);
    local flash=v[3]*(soft_peak(e/.17)+.52*echo);
    return dir*v[1]*(recoil+.40*echo),-v[2]*(soft_peak(p)+.45*echo),flash,echo;
end
-- Shock: additive, deterministic impact-text impulses. Samples are the same
-- 24 Hz entrance ticks used by Surge. Each sequence settles to zero, with no
-- new objects, font-size changes, camera movement, or lifetime changes.
-- x, y (reference pixels), flash, all relative to the existing trajectory.
local shock_paths={
    hit={{0,5,.16},{6,-8,.28},{-4,4,.13},{3,-2,.07},{-1,1,0},{0,0,0}},
    ranged={{-8,3,.18},{12,-5,.30},{-5,3,.12},{3,-1,.06},{0,0,0}},
    square={{-10,4,.25},{17,-9,.43},{-8,4,.20},{5,-3,.10},{-2,1,0},{0,0,0}},
    critical={{-14,8,.35},{23,-13,.62},{-22,9,.38},{17,-7,.29},{-13,6,.23},{9,-4,.14},{-6,3,.08},{4,-2,.04},{-2,1,0},{0,0,0}},
    ws={{-13,12,.28},{-19,18,.40},{24,-19,.67},{-19,10,.37},{14,-7,.28},{-9,6,.18},{7,-4,.12},{-4,3,.07},{2,-1,0},{0,0,0}},
    chain={{-10,7,.24},{18,-12,.43},{-10,8,.18},{7,-4,.10},{0,0,0},{13,-8,.30},{-7,4,.16},{4,-2,.07},{0,0,0}},
    burst={{0,10,.26},{12,-21,.56},{-13,8,.35},{8,-11,.24},{-7,5,.17},{4,-5,.10},{-2,2,0},{0,0,0}},
    truestrike={{-12,5,.24},{20,-10,.50},{-12,5,.24},{7,-3,.13},{-3,1,.05},{0,0,0}},
    magic={{0,6,.12},{5,-11,.30},{-4,-6,.22},{3,3,.10},{0,-2,.06},{0,0,0}},
    ability={{-6,5,.18},{12,-9,.35},{-7,5,.19},{4,-3,.10},{0,0,0}},
    extra={{0,4,.15},{7,-6,.26},{-3,3,.11},{4,-4,.17},{0,0,0}},
    incoming={{0,-8,.26},{-17,13,.48},{15,-9,.27},{-10,6,.18},{7,-4,.10},{-3,2,.05},{0,0,0}},
    heal={{0,5,.10},{2,-6,.19},{3,-9,.25},{2,-6,.14},{1,-3,.06},{0,0,0}},
    miss={{-3,1,.10},{-11,-2,.18},{-18,-3,.14},{-13,2,.08},{-7,1,.04},{-3,0,0},{0,0,0}},
    evade={{3,4,.10},{16,1,.23},{25,-6,.32},{21,-9,.22},{13,-7,.12},{7,-4,.06},{3,-2,0},{0,0,0}},
    status={{0,4,.15},{5,-8,.27},{-4,3,.17},{2,-3,.10},{0,0,0}},
};
local function shock_offset(h,t)
    if not cfg.shock or not finale_enabled(h) then return 0,0,0 end
    local key=h.kind;
    if key=='hit' and h.label then
        if h.label:find('SQUARE HIT',1,true) then key='square'
        elseif h.label:find('RANGED HIT',1,true) then key='ranged' end
    end
    local path=shock_paths[key]; if not path then return 0,0,0 end
    local v=path[scroll_tick(h,t)+1]; if not v then return 0,0,0 end
    local dir=h.slot==1 and -1 or 1;
    -- Dodge slips outward in one direction; other effects recoil around their
    -- original path. Even zero/low damage gets the normal hit impulse.
    return dir*v[1],v[2],cfg.spark and v[3] or 0;
end
-- Thunder adds weight to the existing motion without replacing any profiles.
-- Values are reference pixels; both pulses settle back onto the original path.
local thunder_profiles={hit={10,12,.24},critical={30,28,.48},ws={34,34,.52},chain={26,30,.48},burst={20,35,.48},truestrike={28,22,.42},magic={9,17,.25},ability={15,18,.30},extra={7,10,.18},incoming={-18,-14,.28},heal={3,7,.12},miss={-9,4,.12},evade={16,8,.16},status={5,8,.12}};
local function thunder_offset(h,t)
    if not cfg.boom or not finale_enabled(h) then return 0,0,0 end
    local v=thunder_profiles[h.kind] or thunder_profiles.hit;
    local elapsed=scroll_tick(h,t)/scroll_hz;
    local special=special_kind[h.kind];
    local a=soft_peak(elapsed/.17);
    local b=soft_peak((elapsed-.17)/.19);
    local c=special and soft_peak((elapsed-.39)/.24) or 0;
    local sign=h.slot==1 and -1 or 1;
    return sign*v[1]*(a-.60*b+.32*c),v[2]*(a-.85*b-.40*c),cfg.spark and v[3]*(.70*a+.30*b+.45*c) or 0;
end
local flurryNames={['combo']=true,['fast blade']=true,['penta thrust']=true,['raging fists']=true,['asuran fists']=true,['rampage']=true,['vorpal blade']=true,['sidewinder']=false,['dancing edge']=true,['evisceration']=true,['blade: jin']=true,['blade: ku']=true,['hexastrike']=true,['hex a strike']=true,['hexa strike']=true,['resolution']=true,['shijin spiral']=true,['victory smite']=true,['stringing pummel']=true,['vorpal scythe']=true}
local function ws_motion(h,t)
    if h.kind~='ws' or not h.who or not cfg.motion or not cfg.spark then return 0,0,0 end
    local age=math.max(0,t-h.start); if age>1.15 then return 0,0,0 end
    local multi=(h.ws_actions or 1)>1 or flurryNames[(h.label or ''):lower()]==true
    local p=age/1.15; local env=math.sin(p*math.pi); local dir=h.slot==1 and -1 or 1; local weight=clamp(.85+math.log(1+math.max(0,tonumber(h.value) or 0))/16,.85,1.55)
    if multi then return dir*32*weight*env*math.sin(p*math.pi*8),-21*weight*env*math.sin(p*math.pi*4),.55*env*(.5+.5*math.cos(p*math.pi*8)) end
    local slam=math.sin(math.min(1,p*2)*math.pi); return dir*24*weight*env,weight*(-42*slam+12*env),.72*slam
end
local function draw_hit(h,t,sw,sh)
    local scale=clamp(sh/1080,.55,2); local big=h.who;
    local heavy=h.kind=='critical' or h.kind=='ws';
    local crowded=(#own+#others>=2 or #pending>=2);
    if h.kind=='status' and not cfg.status_effects then return end
    local is_word=h.kind=='miss' or h.kind=='evade' or h.kind=='status';
    local px=(big and cfg.size or cfg.party_size)*scale;
    if is_word then px=math.max(8,cfg.miss_size*scale) end; -- Words sized independently of numbers.
    if cfg.contrast then
        local tv=clamp(sh/720,.8,1.8);
        px=math.max(px*1.15,(big and 14 or 10)*tv);
    end
    if cfg.boom and big and cfg.style=='impact' and not is_word then
        px=px*(h.kind=='ws' and 1.27 or h.kind=='critical' and 1.24 or (h.kind=='chain' or h.kind=='burst' or h.kind=='truestrike') and 1.20 or 1.08);
    end
    local palette=cfg.style=='impact' and impact_colors or colors;
    local col=(big and palette[h.kind] or palette.party) or palette.hit;
    if cfg.context and big then
        if h.kind=='miss' then col={1,.59,.48} -- outgoing miss: warm coral
        elseif h.kind=='evade' then col={.39,1,.83}
        elseif h.kind=='status' then col={.79,.67,1} end -- incoming miss: mint
    end
    local label,value=static_text(h); local alpha=cfg.opacity;
    local w=sw*(big and .32 or .24); local height=sh*.19;
    local x,y; local lo,hi;
    if big then
        x=sw*(cfg.x+(h.slot==1 and -.18 or .18)); y=sh*cfg.y;
        -- Keep the right-side Echo lane clear. Two independent bounded
        -- lanes constrain actual measured text, including animated offsets.
        if cfg.spacing then
            lo=math.ceil(sw*(h.slot==1 and .28 or .49));
            hi=math.floor(sw*(h.slot==1 and .49 or .72));
            w=math.min(w,hi-lo-4);
            x=sw*(h.slot==1 and .385 or .605);
        end
        if cfg.motion and cfg.scroll then
            local dx,dy=scroll_offset(h,t);
            x=x+dx*scale*(h.slot==1 and -1 or 1); y=y+dy*scale;
        elseif cfg.motion then
            local i=motion_step(h,t)+1;
            local path=active_path(h);
            if path then
                y=y+(path.y[i]+30)*scale;
                x=x+path.x[i]*scale*(h.slot==1 and -1 or 1);
            elseif cfg.flair and special_kind[h.kind] then
                y=y+(special_rise[5]-special_rise[i])*scale;
                x=x+special_recoil[i]*scale*(h.slot==1 and -1 or 1);
            else y=y+(rise_offsets[4]-rise_offsets[i])*scale end
        end;
    else x=sw*.39; y=sh*(.60+(h.slot-1)*.09); lo=sw*.28; hi=sw*.70; w=math.min(w,hi-lo-4) end
    local finale=finale_enabled(h);
    local fstyle=finale and finale_styles[h.kind] or nil;
    if not cfg.kinetic and (h.kind=='hit' or h.kind=='extra') then fstyle=nil end
    local arc=0; local exit=exit_step(h,t);
    if finale then
        local elapsed=scroll_tick(h,t)/scroll_hz;
        local p=clamp((elapsed-entrance_duration(h))/1.15,0,1);
        if fstyle and p>0 and p<1 then
            arc=math.sin(p*math.pi);
            local dir=h.slot==1 and -1 or 1;
            x=x+dir*fstyle.side*scale*arc;
            y=y-fstyle.rise*scale*arc;
        end
        if exit>0 then
            y=y-18*scale*(exit/5);
            alpha=alpha*(1-.15*exit);
        end
    end
    local dx,dy,trail=0,0,0; if not heavy and not crowded then dx,dy,trail=drift_offset(h,t) end;
    x=x+dx*scale; y=y+dy*scale;
    x=clamp(x,w/2+4,sw-w/2-4); y=clamp(y,sh*.30,sh*.72);
    local lx,ly=x,0;
    if not crowded and big and cfg.spark and cfg.motion and cfg.flair and cfg.dazzle and cfg.pizzazz and special_kind[h.kind] then
        local phase=motion_step(h,t);
        if phase==1 or phase==2 then
            col={col[1]+(1-col[1])*.62,col[2]+(1-col[2])*.62,col[3]+(1-col[3])*.62};
            lx=x+(h.slot==1 and 1 or -1)*10*scale; ly=-5*scale;
        elseif phase==3 or phase==4 then
            lx=x+(h.slot==1 and -1 or 1)*5*scale; ly=3*scale;
        end
    end
    -- A second, brief colored glint and split glide on the existing scroll
    -- ticks. No additional objects, font sizes, lifetime, or update cadence.
    local value_col=col;
    if big and cfg.motion and cfg.scroll and cfg.polish and cfg.flair and cfg.dazzle and cfg.pizzazz and special_kind[h.kind] then
        local elapsed=scroll_tick(h,t)/scroll_hz;
        local p=(elapsed-entrance_duration(h))/.50;
        if p>0 and p<1 then
            local wave=math.sin(p*math.pi);
            local accent=h.kind=='chain' and {.85,1,1} or h.kind=='burst' and {1,.85,1} or h.kind=='truestrike' and {.8,1,1} or {1,.95,.72};
            local mix=.48*wave;
            value_col={col[1]+(accent[1]-col[1])*mix,col[2]+(accent[2]-col[2])*mix,col[3]+(accent[3]-col[3])*mix};
            lx=lx+(h.slot==1 and 1 or -1)*12*scale*wave;
            ly=ly-7*scale*wave;
        end
    end
    if fstyle and arc>0 then
        -- A soft traveling color pulse on the existing value, with a short
        -- label counter-glide. All colors return to their original palette.
        local strength=cfg.spark and (special_kind[h.kind] and .58 or .27) or 0;
        value_col=tint(value_col,fstyle.accent,strength*arc);
        if label~='' then
            lx=lx-(h.slot==1 and -1 or 1)*7*scale*arc;
            ly=ly-4*scale*arc;
        end
    end
    -- Afterglow: one restrained outline pulse and extra curved glide on
    -- already scheduled ticks. No extra fonts, measurement or animation ticks.
    local outline;
    if not crowded and fstyle and cfg.afterglow and cfg.spark then
        local elapsed=scroll_tick(h,t)/scroll_hz;
        local p=clamp((elapsed-entrance_duration(h))/1.15,0,1);
        if p>0 and p<1 then
            local wave=math.sin(p*math.pi);
            local glint=wave*(.55+.45*math.cos(p*math.pi*4));
            local strength=special_kind[h.kind] and .36 or .17;
            outline=tint({.025,.035,.05},fstyle.accent,strength*glint);
            value_col=tint(value_col,fstyle.accent,.24*glint);
            x=x+(h.slot==1 and -1 or 1)*8*scale*wave;
            y=y-5*scale*wave;
        end
    end
    -- Radiance: a brief secondary accent sweep on the existing scroll ticks.
    -- No extra ticks, texture passes or font allocations for normal hits.
    local effect_col={.79,.67,1};
    local effect=cfg.status_effects and h.effect_label or nil;
    if not heavy and not crowded and fstyle and cfg.radiance and cfg.spark and cfg.afterglow then
        local elapsed=scroll_tick(h,t)/scroll_hz;
        local p=clamp((elapsed-entrance_duration(h))/1.15,0,1);
        if p>0 and p<1 then
            local wave=math.sin(p*math.pi);
            local glint=wave*(.5+.5*math.sin(p*math.pi*3));
            local strength=special_kind[h.kind] and .32 or .12;
            col=tint(col,fstyle.accent,strength*glint);
            value_col=tint(value_col,{1,1,1},strength*.65*glint);
            if effect then effect_col=tint(effect_col,{1,.91,1},.55*glint) end
            local side=h.slot==1 and -1 or 1;
            x=x+side*6*scale*wave*math.sin(p*math.pi*2);
            if label~='' then lx=lx-side*5*scale*wave end
        end
    end
    if not crowded and finale and cfg.kinetic and cfg.spark then
        local key=h.kind;
        if key=='hit' then
            if h.label and h.label:find('SQUARE HIT',1,true) then key='square'
            elseif h.label and h.label:find('RANGED HIT',1,true) then key='ranged' end
        end
        local k=kinetic_styles[key];
        if k then
            local elapsed=scroll_tick(h,t)/scroll_hz;
            local p=clamp(elapsed/.48,0,1);
            if p<1 then
                local decay=(1-p)*(1-p); local dir=h.slot==1 and -1 or 1;
                local wave=math.sin(p*math.pi*2*k[3]);
                x=x+dir*k[1]*scale*decay*wave;
                y=y-k[2]*scale*decay*math.sin(p*math.pi*2);
                if label~='' then lx=lx-dir*k[1]*.45*scale*decay*wave; ly=ly+2*scale*decay*wave end
                local pulse=k[4]*decay*(.55+.45*math.cos(p*math.pi*2*k[3]));
                value_col=tint(value_col,k[5],pulse);
                outline=tint(outline or {.025,.035,.05},k[5],pulse*.55);
            end
        end
        if cfg.resonance and not crowded then
            local r=resonance_styles[key];
            if r then
                local elapsed=scroll_tick(h,t)/scroll_hz;
                local entrance=entrance_duration(h);
                local dir=h.slot==1 and -1 or 1;
                -- A quick hit-stop-style kick (text only), then a soft counterkick.
                local kick=soft_peak(elapsed/.18)-r[3]*soft_peak((elapsed-.18)/.20);
                if elapsed<.38 then
                    x=x+dir*r[1]*scale*kick;
                    y=y-r[2]*scale*kick;
                    local flash=soft_peak(elapsed/.22)*r[6];
                    value_col=tint(value_col,r[7],flash);
                    outline=tint(outline or {.025,.035,.05},r[7],flash*.50);
                    if label~='' then lx=lx-dir*r[1]*.26*scale*kick end
                end
                -- Two offset pulses during the existing glide; settle to zero.
                local p=(elapsed-entrance)/1.15;
                if p>0 and p<1 then
                    local glide=soft_peak(p);
                    local sweep=soft_peak((p-.18)/.38);
                    x=x+dir*r[4]*scale*glide;
                    y=y-r[5]*scale*glide;
                    if label~='' then lx=lx-dir*r[4]*.40*scale*glide end
                    value_col=tint(value_col,r[7],r[6]*.45*sweep);
                    if label~='' then col=tint(col,r[7],r[6]*.28*soft_peak((p-.34)/.38)) end
                    if effect then effect_col=tint(effect_col,{1,.92,1},.38*sweep) end
                end
                -- Existing five exit steps, with a small type-specific drift.
                if exit>0 then
                    local e=exit/5;
                    x=x+dir*r[4]*scale*e;
                    lx=lx+dir*r[4]*scale*e;
                end
            end
        end
    end
    if trail>0 and fstyle and cfg.spark then
        local strength=special_kind[h.kind] and .24 or .12;
        value_col=tint(value_col,fstyle.accent,trail*strength);
        if effect then effect_col=tint(effect_col,{1,.91,1},trail*.16) end
    end
    local sx,sy,flash,echo=surge_offset(h,t);
    if flash>0 or sx~=0 or sy~=0 then
        local accent=(fstyle and fstyle.accent) or col;
        x=x+sx*scale; y=y+sy*scale;
        if label~='' then lx=lx-sx*.30*scale; ly=ly-sy*.12*scale end
        value_col=tint(value_col,{1,1,1},flash);
        outline=tint(outline or {.025,.035,.05},accent,flash*.75);
        if effect then effect_col=tint(effect_col,{1,.92,1},flash*.60) end
    end
    local qx,qy,qflash=0,0,0; if not heavy and not crowded then qx,qy,qflash=shock_offset(h,t) end;
    if qx~=0 or qy~=0 or qflash>0 then
        -- Translate the whole hit, with a small extra kick on the number.
        -- Native lane clamping and the original renderer remain in charge.
        x=x+qx*scale; y=y+qy*scale;
        if label~='' then lx=lx+qx*.72*scale; ly=ly-qy*.18*scale end
        if qflash>0 then
            local accent=(fstyle and fstyle.accent) or col;
            value_col=tint(value_col,{1,1,1},qflash*.82);
            outline=tint(outline or {.025,.035,.05},accent,qflash*.72);
            if effect then effect_col=tint(effect_col,{1,.92,1},qflash*.36) end
        end
    end
    local tx,ty,tf=0,0,0; if not heavy and not crowded then tx,ty,tf=thunder_offset(h,t) end;
    x=x+tx*scale; y=y+ty*scale;
    if label~='' then lx=lx+tx*.38*scale; ly=ly-ty*.10*scale end
    if tf>0 then
        value_col=tint(value_col,{1,1,1},tf);
        outline=tint(outline or {.025,.035,.05},(fstyle and fstyle.accent) or col,tf*.55);
    end
    local wx,wy,wflash=ws_motion(h,t); x=x+wx*scale; y=y+wy*scale; lx=lx+wx*.42*scale; ly=ly-wy*.18*scale
    if wflash>0 then value_col=tint(value_col,{1,.97,.82},wflash); outline=tint(outline or {.025,.035,.05},{1,.67,.26},wflash*.65) end
    if cfg.boom then y=clamp(y,sh*.30,sh*.72) end
    local defense=(h.kind=='incoming' or h.kind=='heal' or h.kind=='evade');
    local lp=math.max(8,cfg.label_size*(big and (defense and 1.12 or 1) or .83)*scale);
    if cfg.contrast then lp=math.max(lp*1.10,(big and 12 or 10)*clamp(sh/720,.8,1.8)) end
    if not native_failed then
        local ok=pcall(function()
            local key=(big and 'own' or 'party')..h.slot;
            local top=y-height*.40; local lh=0;
            if label~='' then lh=native_line(key..'label'..(big and defense and 'def' or ''),label,lp,col,alpha,lx,top+ly,w,false,lo,hi,outline) end
            local variant=(not is_word and big and cfg.boom and cfg.style=='impact') and (h.kind=='ws' and 'ws' or h.kind=='critical' and 'crit' or (h.kind=='chain' or h.kind=='burst' or h.kind=='truestrike') and 'special' or '') or '';
            local vh=native_line(key..(is_word and 'word' or 'value')..variant,value,px,value_col,alpha,x,top+lh+2*scale,w,not is_word,lo,hi,outline);
            -- One optional reusable line per active lane, with fixed label size.
            if effect then native_line(key..'effect'..(big and defense and 'def' or ''),effect,lp,effect_col,alpha,x,top+lh+vh+6*scale,w,false,lo,hi,outline) end
        end);
        if ok then return end
        native_failed=true; hide_native(false);
    end
    -- Static fallback; ImGui must draw on each presented frame. Contrast
    -- mode uses an outlined glyph pass; the native renderer remains preferred.
    local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoFocusOnAppearing,ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoBackground,ImGuiWindowFlags_NoCollapse);
    if lo and hi then x=clamp(x,lo+w/2,hi-w/2) end
    imgui.SetNextWindowPos({x,y},ImGuiCond_Always,{.5,.5}); imgui.SetNextWindowSize({w,height},ImGuiCond_Always);
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding,{0,0}); imgui.PushStyleVar(ImGuiStyleVar_WindowBorderSize,0);
    if imgui.Begin('##impact_'..(big and 'own' or 'party')..h.slot,nil,flags) then
        if label~='' then draw_text(label,lp,col,alpha,w,2*scale,false) else lp=0 end;
        draw_text(value,px,value_col,alpha,w,lp+4*scale,false);
        if effect then draw_text(effect,math.max(8,cfg.label_size*scale),effect_col,alpha,w,lp+px+10*scale,false) end
    end
    imgui.End(); imgui.PopStyleVar(2);
end
local function demo()
    clear(); local t=now();
    for i,h in ipairs({{kind='hit',value=64,label='HIT',who=true,name='You',target='Training target'},{kind='critical',value=128,label='CRITICAL',who=true,name='You',target='Training target'},{kind='ws',value=438,label='Iron Tempest',who=true,name='You',target='Training target'},{kind='chain',value=219,label='SKILLCHAIN: Scission',who=true,name='You',target='Training target'},{kind='magic',value=91,label='Fire',who=false,name='Party mage',target='',demo=true},{kind='hit',value=37,label='HIT',who=false,name='Party member',target='',demo=true}}) do if h.who or cfg.party then queue(h,t+(i-1)*.85) end end
end
local function draw_options()
    if not settings_open[1] then return end
    imgui.SetNextWindowSize({425,375},ImGuiCond_FirstUseEver);
    if imgui.Begin('XI: Impact - settings',settings_open) then
        if imgui.Button(cfg.enabled and 'Enabled' or 'Disabled') then cfg.enabled=not cfg.enabled; clear(); save() end
        imgui.SameLine(); if imgui.Button('Preview') then cfg.enabled=true; demo() end
        if imgui.Button('Style: '..cfg.style) then cfg.style=cfg.style=='impact' and 'classic' or 'impact'; clear(); save() end
        for _,pair in ipairs({{'motion','Short rise'},{'scroll','Smooth scrolling'},{'polish','Special hit glint'},{'finale','Finale curves and exit'},{'spacing','Keep Echo lane clear'},{'afterglow','Afterglow accents'},{'status_effects','Additional status effects'},{'radiance','Radiance accents'},{'kinetic','Kinetic hit accents'},{'resonance','Resonance motion and glints'},{'drift','Continuous follow-through'},{'surge','Surge impact accents'},{'shock','Shock hit reactions'},{'contrast','Bright area contrast'},{'typeface','Modern typography'},{'boom','Thunder hit accents'},{'party_chains','Party skillchain notices'},{'flair','Special hit recoil'},{'dazzle','Enhanced special motion'},{'pizzazz','Extra special motion'},{'spark','Special hit flash'},{'context','Combat context'},{'show_names','Combat names'},{'party','Party damage'},{'pet','Pet damage'},{'misses','Show misses'},{'incoming','Damage taken'},{'healing','Healing'}}) do
            if imgui.Button(pair[2]..': '..(cfg[pair[1]] and 'ON' or 'OFF')) then cfg[pair[1]]=not cfg[pair[1]]; if pair[1]=='party' then others={} end; save() end
        end
        for _,p in ipairs({{'size','Damage numbers',1},{'label_size','Description font',2},{'miss_size','Miss / evade font',1},{'party_size','Party font',2},{'seconds','Hold seconds',.5},{'x','Horizontal',.03},{'y','Vertical',.03},{'delay','Hit delay',.10}}) do
            imgui.TextUnformatted(p[2]..': '..string.format('%.2f',cfg[p[1]])); imgui.SameLine();
            if imgui.Button('-##'..p[1]) then cfg[p[1]]=cfg[p[1]]-p[3]; save() end; imgui.SameLine();
            if imgui.Button('+##'..p[1]) then cfg[p[1]]=cfg[p[1]]+p[3]; save() end
        end
    end; imgui.End()
end
ashita.events.register('load','impact_load',function()
    cfg=settings.load(defaults); normalize(); settings.save(); warm_next=now()+2;
    settings.register('settings','impact_settings',function(s)
        if s then cfg=s; normalize(); last_layout=nil; end
    end);
    say('Loaded 0.4.33 Persistent Font Cache. /impact test ws')
end);
ashita.events.register('unload','impact_unload',function() clear(); destroy_native(); settings.save() end);
ashita.events.register('packet_in','impact_packet',function(e)
    if e.id==0x00A or e.id==0x00B then clear(); return end
    if e.id~=0x28 or not cfg.enabled or e.injected then return end
    local ok,results=pcall(parse,e);
    if not ok then if debug_mode or now()-last_error>10 then last_error=now(); say('Action read skipped: '..tostring(results)) end; return end
    if results then local t=now()+cfg.delay; for i,h in ipairs(results) do queue(h,t+math.min(.8,(i-1)*.13)+(h.kind=='chain' and .45 or 0)) end end
end);
-- The offline server emits a separate native mode-20 status message even
-- when its additional-effect packet cannot be decoded. Read original text
-- even if Echo has already blocked it. Do not suppress or modify any chat.
local function status_text(e)
    if not cfg.enabled or not cfg.status_effects or e.injected or tonumber(e.mode)~=20 then return end
    if type(e.message)~='string' then return end
    local effect=e.message:match('^Additional effect: ([%a][%a %%-]*)%.\1271$');
    local t=now();
    if not effect then
        -- Capture only a preceding personal damage line, including the actual
        -- ranged/square/true-strike format. A new mode-20 result supersedes it.
        last_damage_text=nil;
        local raw=e.message:gsub('\1271$','');
        local actor,target,value=raw:match("^([%w%-]+)'s ranged attack hits (.-) squarely for ([%d,]+) points? of damage[!.]$");
        if not actor then actor,target,value=raw:match("^([%w%-]+)'s ranged attack hits (.-) for ([%d,]+) points? of damage[!.]$") end
        if not actor then actor,target,value=raw:match('^([%w%-]+) hits (.-) for ([%d,]+) points? of damage[!.]$') end
        if not actor then actor,target,value=raw:match('^([%w%-]+) scores a critical hit!\007(.-) takes ([%d,]+) points? of damage[!.]$') end
        if not actor then actor,target,value=raw:match('^([%w%-]+) uses [^\007]+%.\007(.-) takes ([%d,]+) points? of damage[!.]$') end
        if actor then last_damage_text={actor=actor,target=target:gsub('^[Tt]he ',''),value=tonumber((value:gsub(',',''))),time=t} end
        return;
    end
    if #effect>48 then return end
    local label='+ '..effect:upper(); local match; local count=0; local confirmed=0;
    local anchor=last_damage_text; last_damage_text=nil;
    for _,list in ipairs({pending,own}) do
        for _,h in ipairs(list) do
            local age=t-(h.queued_at or -1000);
            if age>=0 and age<=.65 and h.source=='YOU' and h.direction=='outgoing' and h.kind~='miss' and h.kind~='heal' and h.kind~='extra' and h.kind~='chain' then
                if h.effect_label==label then confirmed=confirmed+1 end
                if anchor and t-anchor.time<=.65 and h.name==anchor.actor and h.value==anchor.value and h.target and h.target~='' and h.target:gsub('^[Tt]he ','')==anchor.target then count=count+1; match=h end
            end
        end
    end
    if count==1 then
        if match.effect_label==label then return end -- packet already showed it
        if not match.effect_label then match.effect_label=label; status_revision=status_revision+1; return end
    elseif count==0 and confirmed==1 then return end -- already decoded in packet
    -- No unambiguous hit: show the confirmed effect alone, never invent a target.
    queue({kind='status',label=label,value=0,who=true,name='You',target='',direction='outgoing'},t+math.min(cfg.delay,.15));
end
-- The offline server emits combined mode-20 (personal) and mode-25
-- (party) skillchain text. This is a read-only fallback, independent of Echo.
local function chain_text(e)
    if not cfg.enabled or e.injected or type(e.message)~='string' then return end
    local mode=tonumber(e.mode);
    if mode~=20 and mode~=25 then return end
    if mode==25 and not (cfg.party_chains or cfg.party) then return end
    local name,target,amount=e.message:match("^Skillchain: ([%a ]+)%.\007([%w %-'_]+) takes ([%d,]+) points? of damage%.\1271$");
    if not name then return end
    local valid=false;
    for _,v in ipairs(chain_names) do if v==name then valid=true; break end end
    if not valid and name~='Radiance' and name~='Umbra' then return end
    local value=tonumber((amount:gsub(',','')));
    if not value or value<0 or value>131071 then return end
    queue({kind='chain',value=value,label='SKILLCHAIN: '..name,who=true,name='',
        target=target:gsub('^[Tt]he ',''),direction='outgoing',chain_origin='text',chain_party=(mode==25)},now()+math.min(cfg.delay,.3));
end
ashita.events.register('text_in','impact_status_text',function(e)
    local chain_ok,chain_err=pcall(chain_text,e); if not chain_ok and debug_mode then say('Chain text skipped: '..tostring(chain_err)) end
    local ok,err=pcall(status_text,e); if not ok and debug_mode then say('Status text skipped: '..tostring(err)) end
end);
ashita.events.register('d3d_present','impact_render',function()
    local t=now();
    if #own>0 or #others>0 or #pending>0 then advance(t) end
    local active=cfg.enabled and (#own>0 or #others>0);
    if active then
        local screen=imgui.GetIO().DisplaySize;
        if screen.x>100 and screen.y>100 then
            local a,b,c,d=own[1],own[2],others[1],others[2];
            local l=last_layout; local ma,mb=motion_step(a,t),motion_step(b,t);
            local sa,sb=scroll_tick(a,t),scroll_tick(b,t);
            local ea,eb=exit_step(a,t),exit_step(b,t);
            if native_failed or not had_active or not l or l.a~=a or l.b~=b or l.c~=c or l.d~=d or l.w~=screen.x or l.h~=screen.y or l.size~=cfg.size or l.ps~=cfg.party_size or l.x~=cfg.x or l.y~=cfg.y or l.opacity~=cfg.opacity or l.style~=cfg.style or l.party~=cfg.party or l.motion~=cfg.motion or l.flair~=cfg.flair or l.dazzle~=cfg.dazzle or l.pizzazz~=cfg.pizzazz or l.label_size~=cfg.label_size or l.miss_size~=cfg.miss_size or l.spark~=cfg.spark or l.context~=cfg.context or l.show_names~=cfg.show_names or l.ma~=ma or l.mb~=mb or l.sa~=sa or l.sb~=sb or l.scroll~=cfg.scroll or l.polish~=cfg.polish or l.finale~=cfg.finale or l.ea~=ea or l.eb~=eb or l.spacing~=cfg.spacing or l.afterglow~=cfg.afterglow or l.status_effects~=cfg.status_effects or l.radiance~=cfg.radiance or l.kinetic~=cfg.kinetic or l.resonance~=cfg.resonance or l.drift~=cfg.drift or l.surge~=cfg.surge or l.shock~=cfg.shock or l.contrast~=cfg.contrast or l.boom~=cfg.boom or l.typeface~=cfg.typeface or l.rev~=status_revision then
                last_layout={a=a,b=b,c=c,d=d,w=screen.x,h=screen.y,size=cfg.size,ps=cfg.party_size,x=cfg.x,y=cfg.y,opacity=cfg.opacity,style=cfg.style,party=cfg.party,motion=cfg.motion,flair=cfg.flair,dazzle=cfg.dazzle,pizzazz=cfg.pizzazz,label_size=cfg.label_size,miss_size=cfg.miss_size,spark=cfg.spark,context=cfg.context,show_names=cfg.show_names,ma=ma,mb=mb,sa=sa,sb=sb,scroll=cfg.scroll,polish=cfg.polish,finale=cfg.finale,ea=ea,eb=eb,spacing=cfg.spacing,afterglow=cfg.afterglow,status_effects=cfg.status_effects,radiance=cfg.radiance,kinetic=cfg.kinetic,resonance=cfg.resonance,drift=cfg.drift,surge=cfg.surge,shock=cfg.shock,contrast=cfg.contrast,boom=cfg.boom,typeface=cfg.typeface,rev=status_revision};
                native_epoch=native_epoch+1;
                for _,h in ipairs(others) do if cfg.party or h.demo then draw_hit(h,t,screen.x,screen.y) end end
                for _,h in ipairs(own) do draw_hit(h,t,screen.x,screen.y) end
                if not native_failed then hide_native(true) end
            end
        else hide_native(false); last_layout=nil end
    elseif had_active then hide_native(false); last_layout=nil end
    had_active=active;
    if not active and #pending==0 and cfg.enabled then
        if fallback_font_pending and t>=warm_next then
            fallback_font_pending=false; warm_next=t+.25; load_font();
        else warm_native(t) end
    end
    draw_options()
end);
ashita.events.register('command','impact_command',function(e)
    local a=e.command:args(); if #a==0 or a[1]:lower()~='/impact' then return end; e.blocked=true;
    local c=(a[2] or 'settings'):lower(); local v=(a[3] or ''):lower();
    if c=='settings' then settings_open[1]=not settings_open[1]; return
    elseif c=='test' then cfg.enabled=true; if v=='shock' or v=='thunder' then clear(); local t=now();
        local samples={{'hit',3,'HIT'},{'critical',128,'CRITICAL HIT'},{'ws',438,'Blade: Rin'},{'ws',712,'Combo'},{'evade',0,'EVADE'},{'miss',0,'MISS'},{'hit',64,'RANGED HIT'},{'hit',78,'SQUARE HIT'},{'chain',219,'SKILLCHAIN: Scission'},{'burst',250,'BURST: Fire'}};
        for i,v in ipairs(samples) do queue({kind=v[1],value=v[2],label=v[3],who=true,name='You',target='Training target',source='Training target'},t+(i-1)*1.35) end
    elseif v=='ws' then clear(); local t=now(); for i,v in ipairs({{'Combo',712},{'Blade: Rin',945},{'Raging Fists',1140},{'Power Slash',1525}}) do queue({kind='ws',value=v[2],label=v[1],who=true,name='You',target='Training target'},t+(i-1)*1.5) end
    elseif v=='effects' then clear(); local t=now(); queue({kind='hit',value=64,label='RANGED HIT',who=true,name='You',target='Training target',effect_label='+ DEFENSE DOWN'},t); queue({kind='critical',value=168,label='CRITICAL HIT',who=true,name='You',target='Training target',effect_label='+ POISON'},t+.8) elseif v=='defense' then clear(); local t=now(); queue({kind='incoming',value=83,label='DAMAGE TAKEN',who=true,name='You',source='Training target',target='YOU',direction='incoming'},t); queue({kind='heal',value=135,label='HP RECOVERED',who=true,name='You',source='Training healer',target='YOU',direction='incoming'},t+.6); queue({kind='evade',value=0,label='EVADE',who=true,name='You',source='Training target',target='YOU',direction='incoming'},t+1.2) elseif v=='miss' then clear(); local t=now(); queue({kind='miss',value=0,label='MISS',who=true,name='You',target='Training target'},t); queue({kind='evade',value=0,label='EVADE',who=true,name='You',source='Training target',target='YOU',direction='incoming'},t+.6) else demo() end; return
    elseif c=='sizes' then
        local h=imgui.GetIO().DisplaySize.y; local scale=clamp(h/1080,.55,2);
        say(('Number setting %.1f; requested number height %d px; label %.1f; miss %.1f; screen height %d; renderer %s'):format(cfg.size,math.max(6,math.floor(cfg.size*scale+.5)),cfg.label_size,cfg.miss_size,math.floor(h),native_failed and 'ImGui fallback' or 'native'));
        for _,key in ipairs({'own1value','own2value'}) do
            local entry=native_fonts[key];
            if entry then local ok,height=pcall(function() return entry.f.font_height end); if ok then say(key..' font height reported by client: '..tostring(height)) end end
        end
        return
    elseif c=='clear' then clear(); return
    elseif c=='debug' then debug_mode=not debug_mode; say('Debug '..tostring(debug_mode)); return
    elseif c=='style' and (v=='impact' or v=='classic') then cfg.style=v; clear()
    elseif c=='on' or c=='off' then cfg.enabled=c=='on'; clear()
    elseif (c=='motion' or c=='scroll' or c=='polish' or c=='finale' or c=='spacing' or c=='afterglow' or c=='status_effects' or c=='radiance' or c=='kinetic' or c=='resonance' or c=='drift' or c=='surge' or c=='shock' or c=='contrast' or c=='typeface' or c=='boom' or c=='party_chains' or c=='flair' or c=='dazzle' or c=='pizzazz' or c=='spark' or c=='context' or c=='show_names' or c=='party' or c=='misses' or c=='pet' or c=='incoming' or c=='healing') and (v=='on' or v=='off') then cfg[c]=v=='on'; if c=='party' then others={} end
    elseif (c=='size' or c=='label_size' or c=='miss_size' or c=='seconds' or c=='x' or c=='y' or c=='delay' or c=='opacity' or c=='party_size') and tonumber(v) then cfg[c]=tonumber(v)
    elseif c=='reset' then settings.reset(); cfg=settings.load(defaults); migrate_readability(); clear()
    else say('Commands: test [miss/defense/effects/shock/thunder], sizes, settings, style impact/classic, on/off, motion/scroll/polish/finale/spacing/afterglow/status_effects/radiance/kinetic/resonance/drift/surge/shock/contrast/typeface/boom/party_chains/flair/dazzle/pizzazz/spark/context/show_names/party/pet/misses/incoming/healing on/off, size 6-220, label_size 8-60, miss_size 8-60, seconds 1.5-7, x .30-.65, y .18-.55, delay 0-2, party_size 6-100, opacity .55-1, clear, reset, debug'); return end
    save(); say('Saved '..c..' '..v)
end);
