-- XI: Aether - Command Deck, original controller-first UI for Forever's public command protocol.
-- This module does not load, modify or redistribute Gambits or servermenu code.
-- The native main menu remains open; we own only explicit management-mode input.
local M={}
local SLOT_LABEL={'Main hand','Off hand','Ranged','Ammo','Head','Body','Hands','Legs','Feet','Neck','Waist','Ear 1','Ear 2','Ring 1','Ring 2','Back'}
local SLOT_KEY={'main','sub','range','ammo','head','body','hands','legs','feet','neck','waist','ear1','ear2','ring1','ring2','back'}
local JOB={'WAR','MNK','WHM','BLM','RDM','THF','PLD','DRK','BST','BRD','RNG','SAM','NIN','DRG','SMN','BLU','COR','PUP','DNC','SCH','GEO','RUN'}
local validJob={}; for _,v in ipairs(JOB) do validJob[v]=true end
local function split(s) local a={}; for v in (s..'|'):gmatch('(.-)|') do a[#a+1]=v end; return a end
local function csv(s) local a={}; for v in (s..','):gmatch('(.-),') do a[#a+1]=v end; return a end
local function normalizeWire(wire)
    local f=csv(wire); local extended=false
    for _,i in ipairs({3,5,12,14}) do
        if (f[i] or ''):match('^%u[%u%d_]*%.[SETP]?O?$') then extended=true end
    end
    if extended and #f<16 then while #f<16 do f[#f+1]='' end end
    return table.concat(f,',')
end
local function pretty(s) return tostring(s or ''):gsub('_',' ') end
-- Display-only labels: never transform the server's item IDs or Gambit wire strings.
local function displayName(s)
    s=pretty(s):gsub('%s+',' '):gsub('^%s+',''):gsub('%s+$','');
    local roman={i='I',ii='II',iii='III',iv='IV',v='V',vi='VI'};
    return (s:gsub('[%a][%w]*',function(w)
        local lower=w:lower(); return roman[lower] or (lower:sub(1,1):upper()..lower:sub(2));
    end):gsub('Utsusemi (Ichi)','Utsusemi: %1'):gsub('Utsusemi (Ni)','Utsusemi: %1'):gsub('Utsusemi (San)','Utsusemi: %1'):gsub(' %+',' +'));
end
local function conditionLabel(key,arg)
    key=tostring(key or ''); arg=tostring(arg or '');
    local base,suffix=key:match('^([A-Z][A-Z0-9_]*)%.([SETP]?O?)$'); base=base or key;
    local subject={S='Self: ',E='Enemy: ',T='Enemy target: ',P='Pet: '};
    local prefix=suffix and (subject[suffix:sub(1,1)] or '') or ''; if key=='' then return 'Not set (optional)' end
    local stat,cmp=base:match('^([HMT]P[P]?)_([LG]TE?)$');
    local names={HPP='HP',MPP='MP',TP='TP'}; local ops={LT='below',LTE='at or below',GT='above',GTE='at or above'};
    if names[stat] and ops[cmp] and tonumber(arg) then return prefix..names[stat]..' '..ops[cmp]..' '..arg..(stat=='TP' and '' or '%') end
    if base=='MOD_LT' then local mod,num=arg:match('^(%u+)%.(%d+)$'); if mod=='UTSUSEMI' or mod=='BLINK' then return prefix..(mod=='UTSUSEMI' and 'Utsusemi shadows' or 'Blink images')..' below '..num end end
    local labels={SC_AVAILABLE='Skillchain open',NOT_SC_AVAILABLE='No open skillchain',SC_PARTNER_READY='Skillchain partner ready',MB_AVAILABLE='Magic burst available',ALWAYS='Always',NOT_HAS_TOP_ENMITY='Not highest enmity',HAS_TOP_ENMITY='Has highest enmity',STATUS='Has effect',NOT_STATUS='Missing effect',ERASABLE='Has erasable effect',NOT_IN_MELEE_REACH='Outside melee range'};
    return prefix..(labels[base] or displayName(base))..(arg~='' and (' '..displayName(arg)) or '');
end
local function integer(s,lo,hi) local n=tonumber(s); if n and n%1==0 and n>=lo and n<=hi then return n end end
local function same(a,b) return type(a)=='string' and type(b)=='string' and a:lower()==b:lower() end
local function clean(s) return tostring(s or ''):gsub('[%c]',''):sub(1,120) end
local WS_MODES={'Open','Close','Open + Close','Independent'}
local WS_TPS={1000,1500,2000,3000}
local roleNames={'Tank','Melee','Mage','Ranged','Healer'}
local roleLetters={'T','M','C','R','H'}
local function roleMask(v) if v>16 then return v-16 elseif v>0 then return 2^(v-1) end; return 0 end
local function roleValue(mask) for i=1,5 do if mask==2^(i-1) then return i end end; return mask>0 and mask+16 or 0 end
local function roleHas(mask,i) return math.floor(mask/2^(i-1))%2==1 end
local function roleWords(v,auto)
    local a={}; for i,n in ipairs(roleNames) do if (v==0 and (auto or ''):find(roleLetters[i],1,true)) or (v~=0 and roleHas(roleMask(v),i)) then a[#a+1]=n end end
    return (v==0 and 'Auto: ' or '')..(#a>0 and table.concat(a,' + ') or 'None')
end
local function validRole(v) return integer(v,0,5) or integer(v,17,47) end
local function memberKey(m) return m and (tostring(m.id)..':'..m.name) end
function M.new(ctx)
    local B={active=false,page='hub',selected=1,scroll=1,mates={},owner=nil,request=nil,queued=nil,lastSend=-1000,lastChat=-1000,nonce=0,down={},captured={},enabled=true,swap=false,notice='',pending=nil,section=nil,sheet=nil,items=nil,sets=nil,confirm=nil,mate=nil,eq=nil}
    local function t() return ctx.now() end
    local cache={}
    local function cacheKey(m) return tostring(B.owner)..':'..memberKey(m)..':'..m.job..':'..tostring(m.level)..':'..tostring(m.sub)..':'..tostring(m.sublevel) end
    local function cached(m,kind) local e=cache[cacheKey(m)..':'..kind]; if e and t()-e.at<60 then return e.data end end
    local function remember(m,kind,data) if m then cache[cacheKey(m)..':'..kind]={at=t(),data=data} end end
    local function jobText(id)
        local mask=ctx.itemJobs and ctx.itemJobs(id); if not mask or mask<=0 then return 'Jobs: unknown' end
        local a={}; for i,j in ipairs(JOB) do if math.floor(mask/2^i)%2==1 then a[#a+1]=j end end
        if #a==#JOB then return 'Jobs: ALL' end
        return 'Jobs: '..(#a>0 and table.concat(a,' ') or 'unknown')
    end
    local function itemDetails(id)
        local v=ctx.itemInfo and ctx.itemInfo(id); if not v then return 'Item details unavailable' end
        local parts={}; if v.level and v.level>0 then parts[#parts+1]='Lv. '..v.level end
        if v.damage and v.damage>0 then parts[#parts+1]='DMG '..v.damage end
        if v.delay and v.delay>0 then parts[#parts+1]='Delay '..v.delay end
        if type(v.description)=='string' and v.description:find('%S') then parts[#parts+1]=v.description:gsub('%c',' ') end
        return #parts>0 and table.concat(parts,' / ') or 'Item details unavailable'
    end
    local function ready() if B.tactical then return ctx.fieldReady and ctx.fieldReady() end; return ctx.ready() end
    local function log(s) if ctx.log then ctx.log('Command Deck: '..tostring(s)) end end
    local function say(s) B.notice=s; log(s) end
    local function view(page)
        if B.page and B.page:match('^journal') and page:match('^journal') and B.page~=page then B.journalNav=B.journalNav or {}; B.journalNav[B.page]={B.selected,B.scroll} end
        B.page=page; B.selected=1; B.scroll=1; B.confirm=nil
    end
    local function journalBack(page) local old=B.journalNav and B.journalNav[page]; view(page); if old then B.selected,B.scroll=old[1],old[2] end end
    local function cancelRequests() B.request=nil; B.queued=nil; B.pending=nil end
    local function abandonRequests()
        local q=B.request or B.queued
        local sent=B.request~=nil or (q and q.kind=='save' and q.meta and (q.meta.idx or 1)>1) or B.pending~=nil
        local writing=q and ({save=true,delete=true,wss=true,wsa=true,wps=true,prs=true,change=true,groupwrite=true,campwrite=true})[q.kind]
        if sent and writing and B.draft and (q.kind=='save' or q.kind=='delete') then B.draft.uncertain=true end
        local verify=sent and (writing or B.pending~=nil)
        cancelRequests()
        if verify then say('Left a server change before verification. Refresh before retrying.') end
        return verify
    end
    -- Park local drafts, never send on navigation. Owner + member + job scope prevents cross-character edits.
    B.parked={}
    local function matching(entry,m)
        return m and entry.owner==B.owner and entry.draft.key==memberKey(m) and entry.draft.job==m.job
    end
    local function parkedCount(m)
        local n=0; for _,entry in ipairs(B.parked) do if matching(entry,m) then n=n+1 end end; return n
    end
    local function dirty() return (B.draft and B.draft.dirty) or (B.ws and B.ws.dirty) end
    local function parkDraft()
        local d=B.draft
        if d and (d.dirty or d.uncertain or d.pendingName~=nil) then
            B.parked[#B.parked+1]={owner=B.owner,draft=d,choice=B.setChoice,origin=B.rulesOrigin}
        end
        B.draft=nil; B.catalog=nil; B.nameDraft=nil; B.editIndex=nil; B.copyRequested=nil
    end
    local function resumeDraft(entry,origin)
        for i,v in ipairs(B.parked) do if v==entry then table.remove(B.parked,i); break end end
        B.draft=entry.draft; B.setChoice=entry.choice; B.catalog=nil; B.rulesOrigin=origin or entry.origin or 'gambits'; B.copyRequested=nil
        view('rules'); say(B.draft.uncertain and 'Save outcome unknown. Verify or discard and reload before saving.' or 'Draft resumed. Changes remain local until Save.')
    end
    local function savedDraft(m,num)
        for _,entry in ipairs(B.parked) do if matching(entry,m) and entry.draft.num==num then return entry end end
    end
    function B:close()
        self.navHold=nil
        if self.page=='progression' then AshitaCore:GetChatManager():QueueCommand(-1,'/xiprogbridge close') end
        -- A forced close during a transmitted write must not silently encourage retrying it.
        abandonRequests()
        if self.page=='name' and self.draft and self.nameDraft~=self.draft.name then self.draft.pendingName=self.nameDraft end
        parkDraft(); self.hubRead=nil; self.active=false; self.systemOrigin=nil; self.tactical=false; self.tacticalZone=nil; self.confirm=nil; cancelRequests(); self.mate=nil; self.sheet=nil; self.items=nil; self.sets=nil; self.setChoice=nil; self.options=nil; self.ws=nil; self.pref=nil; self.rulesOrigin=nil; self.quickWS=nil; self.quickReturn=nil; self.quickAfterLoad=nil
    end
    local function request(kind,command,meta)
        if B.request or B.queued then say('Still waiting for the server.'); return false end
        B.queued={kind=kind,cmd=command,meta=meta or {},created=t()}; return true
    end
    local function tokenNext()
        B.nonce=(B.nonce+1)%90
        return tostring((os.time()%100000)*1000+900+B.nonce)
    end
    local function gsq(kind,verb,tail,meta)
        -- Numeric tokens use the same width as Forever; reserve the high suffix to avoid the usual editor sequence.
        local token=tokenNext()
        meta=meta or {}; meta.token=token; meta.rows={}; meta.seen={}
        return request(kind,'/say !gsq '..verb..' '..token..(tail and (' '..tail) or ''),meta)
    end
    local function askRoles() B.roleData=nil; return gsq('prl','prl',nil,{items={}}) end
    local function askMates() return gsq('mates','mates',nil,{}) end
    local function askSheet(m,force) if not m then return end; B.sheet=not force and not B.pending and cached(m,'sheet') or nil; if B.sheet then say('Cached member sheet.'); return true end; return request('sheet','/say !squad sheet '..m.slot,{slot=m.slot,name=m.name,key=memberKey(m)}) end
    local function askGear(m,eq,force) B.items=not force and cached(m,'gear:'..eq) or nil; if B.items then say('Cached gear choices; refresh if needed.'); return true end; return request('gear','/say !squad gearlist '..m.slot..' '..eq,{slot=m.slot,eq=eq,rows={},seen={}}) end
    local function askSets(m,force) B.sets=not force and cached(m,'sets') or nil; if B.sets then say('Cached saved rulesets.'); return true end; if validJob[m.job] then return gsq('sets','list',m.job,{job=m.job,key=memberKey(m)}) end; say('This job is not available from the server.') end
    local function askRuleSet(m,num) return gsq('rules','get',tostring(num),{key=memberKey(m),job=m.job,num=num,parts={}}) end
    local function askCatalog(m) B.catalog=cached(m,'catalog'); if B.catalog then say('Cached verified job choices.'); return true end; return gsq('catalog','catm',m.slot..' jmfsohg',{key=memberKey(m),job=m.job,lines={}}) end
    local function askWS(m,verb,edit)
        local tail=tostring(m.slot)
        if edit then tail=tail..' '..edit.control..' '..edit.mode..' '..edit.tp..' '..edit.ws end
        return gsq(verb,verb,tail,{slot=m.slot,key=memberKey(m),job=m.job,items={},expected=edit and {control=edit.control,mode=edit.mode,tp=edit.tp,ws=edit.ws} or nil})
    end
    local function wsDirty(w)
        local d,e=w.data,w.edit
        w.dirty=d.control~=e.control or d.mode~=e.mode or d.tp~=e.tp or d.ws~=e.ws
    end
    local function setWS(field,value)
        local w=B.ws; if not w or not w.edit then return end
        w.edit[field]=value; wsDirty(w); say('Weapon skill draft changed. Save to store.')
    end
    local function askPref(m,ids)
        local tail=tostring(m.slot); local verb='wpg'
        if ids then verb='wps'; tail=tail..' '..(#ids>0 and table.concat(ids,'.') or '-') end
        return gsq(verb,verb,tail,{key=memberKey(m),job=m.job,slot=m.slot,items={},expected=ids})
    end
    local function askOptions(m) B.options=nil; return request('options','/say !squad panel '..m.slot,{slot=m.slot,key=memberKey(m),name=m.name,job=m.job,values={},caps={}}) end
    local function busy() return B.request~=nil or B.queued~=nil or B.pending~=nil end
    local function liveMate() if B.mate then for _,m in ipairs(B.mates) do if memberKey(m)==memberKey(B.mate) and m.slot==B.mate.slot then return m end end end end
    local function verifyPending(kind,data)
        local p=B.pending; if not p then return end
        if p.read~=kind then return end
        B.pending=nil
        local m=liveMate()
        if p.read=='mates' then
            if p.field=='allout' then
                local total,out=0,0; for _,v in ipairs(B.mates) do total=total+1; if v.out then out=out+1 end end
                if not p.want and out==0 then say('All squad members dismissed (server confirmed).')
                elseif p.want then say('Call all requested; server reports '..out..' / '..total..' members out. Party capacity may limit calls.')
                else say('Dismiss not fully confirmed: '..out..' member(s) remain out. Refresh.') end
                return
            end
            local found; for _,v in ipairs(B.mates) do if memberKey(v)==p.key and v.slot==p.slot then found=v end end
            local yes=found and ((p.field=='chosen' and found.chosen==p.want) or (p.field=='out' and found.out==p.want) or (p.field=='job' and found.job==p.want) or (p.field=='sub' and found.sub==p.want))
            if p.field=='apply' then say('Apply requested; server now reports '..(found and found.live or 'no member')..'.')
            elseif yes then say('Confirmed by the server: '..p.label..'.') else say('Change not confirmed. Refresh before trying again.') end
        elseif p.read=='options' then
            if data and data.key==p.key and data.values[p.field]==p.want then say('Confirmed by server: '..p.label) else say('Setting not confirmed; refresh before retrying.') end
        elseif p.read=='sheet' then
            if p.field=='gearlock' then
                local mask=data and data.lock; local locked=mask~=nil and math.floor(mask/2^p.eq)%2==1
                if data and data.key==p.key and mask~=nil and locked==p.want then say('Equipment lock confirmed by server.') else say('Lock change not confirmed. Refresh equipment.') end; return
            end
            local actual=data and data.eq and data.eq[p.eq]; local id=actual and actual.id;
            if data and data.key==p.key and id==p.want then say('Equipment confirmed. Apply if your mate needs to be recalled.')
            else say('Equipment change not confirmed; check the current gear.') end
        end
    end
    local function beginChange(label,cmd,info)
        if busy() then say('Wait for the current server request.'); return end
        local m=liveMate(); if not m then say('Member data is missing; refresh first.'); return end
        B.confirm={label=label,cmd=cmd,info=info,key=memberKey(m),slot=m.slot,job=m.job}
        B.selected=1
    end
    local function confirmChange()
        local c=B.confirm; B.confirm=nil; B.selected=1
        local m=liveMate(); if not c or not m or memberKey(m)~=c.key or m.slot~=c.slot or m.job~=c.job or not ready() then say('Member or game state changed. Nothing sent.'); return end
        local p=c.info; p.key=c.key; p.slot=c.slot; p.label=c.label
        if request('change',c.cmd,{pending=p}) then say('Queued: '..c.label) end
    end
    local function editable(d)
        if not d or d.flags~='o' or (d.num~=0 and (not d.rev or d.rev=='' or d.rev=='-')) then return false end
        if #d.rules>32 then return false end
        for _,r in ipairs(d.rules) do local f=csv(r); if not r:match('^[%w_%.%-,]+$') or (f[1]~='1' and f[1]~='0') or (#f<8 or (#f>11 and #f~=16 and #f~=17)) then return false end end
        return true
    end
    local function newDraft(m,name,rules)
        B.draft={num=0,rev='-',job=m.job,flags='o',name=name,key=memberKey(m),rules=rules or {},dirty=true}
        B.catalog=nil; B.setChoice=nil; if B.page=='gambits' or B.page=='wsmodern' or B.page=='set' then B.rulesOrigin=B.page=='set' and 'gambits' or B.page end; view('rules')
        say('New unsaved rule set. Add rules, choose a name, then save.')
    end
    local function addRule()
        local d=B.draft
        if busy() or not editable(d) or #d.rules>=32 then return end
        -- Empty action is a deliberate draft placeholder. Save rejects it until configured.
        d.rules[#d.rules+1]='0,PARTY,HPP_LT,50,,,f,,'; d.dirty=true
        B.editIndex=#d.rules; view('rule'); say('Choose an action, target and conditions. Enable the rule when ready.')
    end
    local function addWSRules(mode)
        local d=B.draft; if busy() or not editable(d) then return end
        local rows={}
        if mode=='chain' or mode=='close' then rows[#rows+1]='1,SELF,TP_GTE,1000,SC_AVAILABLE.E,,w,BEST,' end
        if mode=='chain' or mode=='open' then rows[#rows+1]='1,SELF,TP_GTE,1000,NOT_SC_AVAILABLE.E,,w,BEST,,,,SC_PARTNER_READY,,,,' end
        if mode=='chain' then rows[#rows+1]='1,SELF,TP_GTE,1500,,,w,BEST,'
        elseif mode=='plain' then rows[#rows+1]='1,SELF,TP_GTE,1000,,,w,BEST,' end
        if #d.rules+#rows>32 then say('Not enough room: maximum 32 rules.'); return end
        -- Append, so existing priorities do not change unexpectedly.
        local first=#d.rules+1; for _,r in ipairs(rows) do d.rules[#d.rules+1]=normalizeWire(r) end
        d.dirty=true; B.editIndex=first; view('rules'); B.selected=1; say('Weapon skill rules added to draft. Edit, Save, then Assign and Apply.')
    end
    local function quickStart(origin)
        local d=B.draft; if busy() or not editable(d) or d.uncertain then say('Load an editable rule set first.'); return end
        B.quickWS={mode='chain',tp=1000,fallback=1500,skill='BEST',replace=false,source=d}
        B.quickReturn=origin or 'rules'; view('wsquick')
    end
    local function quickRows(q)
        local function ws(tp,c2,c3)
            local fields={'1','SELF','TP_GTE',tostring(tp),c2 or '','','w',q.skill,''}
            if c2 or c3 then while #fields<16 do fields[#fields+1]='' end; fields[12]=c3 or '' end
            return normalizeWire(table.concat(fields,','))
        end
        local rows={}
        if q.mode=='chain' or q.mode=='close' then rows[#rows+1]=ws(q.tp,'SC_AVAILABLE.E') end
        if q.mode=='chain' or q.mode=='open' then rows[#rows+1]=ws(q.tp,'NOT_SC_AVAILABLE.E','SC_PARTNER_READY') end
        if q.mode=='chain' then rows[#rows+1]=ws(q.fallback) elseif q.mode=='plain' then rows[#rows+1]=ws(q.tp) end
        return rows
    end
    local function simpleWS(v)
        local f=csv(v); if f[7]~='w' or f[2]~='SELF' or f[3]~='TP_GTE' or not tonumber(f[4]) then return false end
        if f[5]~='' and f[5]~='SC_AVAILABLE.E' and f[5]~='NOT_SC_AVAILABLE.E' then return false end
        if (f[6] or '')~='' or (f[9] or '')~='' or (f[10] or '')~='' or (f[13] or '')~='' or (f[14] or '')~='' or (f[15] or '')~='' or (f[16] or '')~='' or (f[17] or '')~='' then return false end
        if (f[12] or '')~='' and not (f[5]=='NOT_SC_AVAILABLE.E' and f[12]=='SC_PARTNER_READY') then return false end
        return true
    end
    local function quickCommit()
        local q,d=B.quickWS,B.draft; if busy() or not q or q.source~=d or not editable(d) or d.uncertain then return end
        local generated=quickRows(q); local kept,at={},nil
        for _,v in ipairs(d.rules) do if q.replace and simpleWS(v) then at=at or (#kept+1) else kept[#kept+1]=v end end
        if #kept+#generated>32 then say('Not enough room: maximum 32 rules.'); return end
        at=at or (#kept+1); for i=#generated,1,-1 do table.insert(kept,at,generated[i]) end
        d.rules=kept; d.dirty=true; B.quickWS=nil; view('rules'); say('Weapon skill rules ready. Review, then Save. Other rules kept.')
    end
    local function editRule(i,fn)
        local d=B.draft; if busy() or not editable(d) or not d.rules[i] then return end
        local f=csv(d.rules[i]); fn(f); d.rules[i]=normalizeWire(table.concat(f,',')); d.dirty=true; say('Draft changed. Save explicitly to commit.')
    end
    local function startSave()
        local d=B.draft; local m=liveMate(); if d and d.uncertain then say('Previous save outcome unknown. Reload before saving again.'); return end; if busy() or not editable(d) or not d.dirty or not m or memberKey(m)~=d.key or m.job~=d.job then return end
        if not d.name:match('^[%w %-]+$') or #d.name>24 or not d.name:match('%w') then say('Name must be 1-24 letters, digits, spaces or hyphens.'); return end
        local on=false; local named={s=true,j=true,f=true,c=true,p=true,i=true,t=true,w=true,a=true,z=true,x=true,k=true}; local unnamed={r=true,n=true,b=true,g=true,e=true,h=true}
        for i,r in ipairs(d.rules) do
            local f=csv(r); if f[1]=='1' then on=true end
            if (f[12] and f[12]~='' and f[5]=='') or (f[14] and f[14]~='' and (not f[12] or f[12]=='')) then say('Rule '..i..' has a gap between conditions.'); return end
            if (f[7]=='w' and f[2]~='SELF' and f[2]~='TARGET') or (f[7]=='k' and f[2]~='SELF') then say('Rule '..i..' weapon skill requires Self or Enemy (SATA requires Self).'); return end
            if f[2]=='' or f[3]=='' or (not named[f[7]] and not unnamed[f[7]]) or (named[f[7]] and f[8]=='') or (unnamed[f[7]] and f[8]~='') then B.confirm=nil; B.editIndex=i; view('rule'); say('Rule '..i..' is incomplete. Choose a valid action, target and condition.'); return end
        end
        if not on then say('Keep at least one rule enabled.'); return end
        local wire={}; for i,v in ipairs(d.rules) do wire[i]=normalizeWire(v) end
        local header=table.concat({d.num,d.rev,d.job,#wire,(d.name:gsub(' ','_'))},','); local stream=header..';'..table.concat(wire,';')
        if #stream>6144 or not stream:match('^[%w_%.%,;%-]+$') then say('Unsupported data; use the original editor. Draft retained.'); return end
        local token=tokenNext(); local chunkSize=120-#('/say !gsq x '..token..' 64 64 '); local chunks={}
        for i=1,#stream,chunkSize do chunks[#chunks+1]=stream:sub(i,i+chunkSize-1) end
        if #chunks>64 then say('Ruleset is too large to send safely.'); return end
        local meta={token=token,idx=1,chunks=chunks,key=d.key,num=d.num,job=d.job}; B.confirm=nil
        request('save','/say !gsq x '..token..' 1 '..#chunks..' '..chunks[1],meta)
        say('Saving draft. You can leave; verify server state if interrupted.')
    end
    local function askCamp()
        return request('camp','/say !squad panel',{camp={kinds={},wants={},bots={},spells={},caps={}}})
    end
    local function campCommand(command)
        if busy() then say('Wait for the current camp refresh.'); return end
        if request('campwrite','/say !squad '..command,{}) then say('Sending camp change; refreshing server values...') end
    end
    local function parseCamp(f,d)
        local k=f[1]
        if k=='camp' and (f[2]=='0' or f[2]=='1') and tonumber(f[3]) and (f[4]=='0' or f[4]=='1') then d.on=f[2]=='1'; d.puller=tonumber(f[3]); d.paused=f[4]=='1'; d.pulls=tonumber(f[5]); d.valid=true
        elseif k=='campst' then d.state=f[4]; d.pullAt=tonumber(f[6]); d.healerMp=tonumber(f[7]); d.on=f[2]=='1'; d.paused=f[3]=='1'; d.pulls=tonumber(f[5])
        elseif k=='campbots' then for n in (f[2] or ''):gmatch('[^,]+') do if n:match('^[%w_]+$') and n~='-' then d.bots[#d.bots+1]=n end end; d.botPuller=f[3]~='-' and f[3] or nil
        elseif k=='plvl' then d.levelLow=tonumber(f[2]); d.levelHigh=tonumber(f[3]); d.levelOwn=f[4]=='1'
        elseif k=='plvlfrom' then d.levelFrom=f[2]=='1' and 'you' or 'lowest'; d.levelBase=tonumber(f[3]); d.levelWho=f[4]
        elseif k=='campwant' then d.wants={}; for n in (f[2] or ''):gmatch('[^,]+') do if n~='-' then d.wants[n:lower():gsub('_',' ')]=true end end
        elseif k=='campmob' then if f[2] and f[2]:match("^[%w _%-'%.]+$") and tonumber(f[3]) and tonumber(f[4]) and tonumber(f[5]) then d.kinds[#d.kinds+1]={name=f[2],lo=f[3],hi=f[4],count=f[5],fits=f[6]=='1'} end
        elseif k=='pullspells' then local part,total=(f[2] or ''):match('^(%d+)/(%d+)$'); part,total=tonumber(part),tonumber(total); if part==1 then d.spellParts={}; d.spellNext=1 end; if d.spellParts and part==d.spellNext then for id,name in (f[3] or ''):gmatch('(%d+)=([^;]+)') do d.spellParts[#d.spellParts+1]={id=tonumber(id),name=name} end; d.spellNext=part+1; if part==total then d.spells=d.spellParts; d.spellParts=nil end end
        elseif k=='cap' or k=='cap2' or k=='cap3' then for c in (f[2] or ''):gmatch('[%w_]+') do d.caps[c]=true end
        elseif k=='campwait' then d.wait=f[2]~='-' and f[2] or nil
        elseif k=='engage' or k=='fighton' or k=='auto' or k=='idle' or k=='idlerest' then
            if f[2]=='0' or f[2]=='1' then d[k]=f[2]=='1' end
        elseif k=='adv' then if f[3]=='0' or f[3]=='1' then d.camprest=f[3]=='1' end; d.order=f[4]
        elseif k=='preset' then local n=integer(f[2],1,5); if n then d.presets=d.presets or {}; d.presets[n]={name=clean(f[3]),members=clean(f[4])} end
        else local fields={camprange='range',campfight='fight',camplinks='links',campreadyhp='readyhp',campothersmp='othersmp',pullopen='opener',pullspell='spell'}; if fields[k] then d[fields[k]]=tonumber(f[2]) end end
    end
    function B:openTactical()
        if self.active or not self.enabled or not ctx.fieldReady or not ctx.fieldReady() then return false end
        self.tactical=true; self.active=true; self.owner=ctx.owner(); self.tacticalZone=ctx.zone and ctx.zone(); self.camp=nil; self.campRefresh=nil; self.mates={}; self.rosterLoaded=false; self.rosterComplete=false; self.hubRead=nil; self.confirm=nil; self.notice='Choose an order. Reading camp status...'; cancelRequests(); view('tactical'); askCamp(); return true
    end
    function B:openSystem()
        if self.active or not self.enabled or not ready() then return false end
        self.active=true; self.owner=ctx.owner(); self.tactical=false; self.notice="System settings"; view("system"); return true
    end
    function B:open()
        if not self.enabled or not ready() then return false end
        self.active=true; self.owner=ctx.owner(); self.roleData=nil; self.roleDraft=nil; self.camp=nil; self.campRefresh=nil; self.mates={}; self.rosterLoaded=false; self.rosterComplete=false; self.mate=nil; self.sheet=nil; self.items=nil; self.sets=nil; self.notice='Reading squad members...'; cancelRequests(); view('hub'); askMates(); return true
    end
    function B:tick()
        if not self.active then return end
        if not ready() or self.owner~=ctx.owner() or (self.tactical and ctx.zone and self.tacticalZone~=ctx.zone()) then self:close(); return end
        local now=t()
        local h=self.navHold
        if h then
            if not self.down[h.key] or not self.captured[h.key] or h.page~=self.page or ctx.typing() then self.navHold=nil
            elseif now>=h.next then
                h.next=now+(now-h.start>1.2 and .075 or .12)
                self:input(h.action)
            end
        end
        if self.request and now-self.request.sent>15 then
            local kind=self.request.kind
            if (kind=='save' or kind=='delete') and self.draft then self.draft.uncertain=true end
            if kind=='wss' or kind=='wsa' then self.ws=nil end
            if kind=='wps' then self.pref=nil end
            if kind=='prs' then self.roleData=nil; self.roleDraft=nil; view('partyroles') end
            self.request=nil; self.pending=nil; say('No complete server reply. Refresh / verify saved state before retrying.')
        end
        if self.queued and now-self.queued.created>25 then if self.queued.kind=='save' and self.draft then self.draft.uncertain=true end; self.queued=nil; self.pending=nil; say('Command expired before sending. Try again.') end
        if self.pending and not self.request and not self.queued and now>=self.pending.due then
            if self.pending.read=='mates' then askMates() elseif self.pending.read=='sheet' then local m=liveMate(); if m then askSheet(m,true) else self.pending=nil; say('Member no longer available.') end elseif self.pending.read=='options' then local m=liveMate(); if m then askOptions(m) else self.pending=nil end end
        end
        if self.hubRead and not busy() then local read=self.hubRead; self.hubRead=nil; read() end
        if self.campRefresh and now>=self.campRefresh and not busy() then self.campRefresh=nil; if self.page:match('^camp') or self.page=='tactical' then askCamp() end end
        local q=self.queued
        if not q or now-self.lastSend<3 or now-self.lastChat<3 or ctx.typing() then return end
        self.queued=nil
        if q.kind~='gear' and q.kind~='catalog' and q.kind~='mates' and q.kind~='sheet' and q.kind~='sets' and q.kind~='rules' and q.kind~='options' then cache={} end
        if not ready() or self.owner~=ctx.owner() or (self.tactical and ctx.zone and self.tacticalZone~=ctx.zone()) then self:close(); return end
        if q.meta.target and (not ctx.enemyTarget or ctx.enemyTarget()~=q.meta.target) then say('Target changed. Attack order cancelled.'); return end
        self.lastSend=now
        if q.kind=='groupwrite' then
            self.pending=q.meta.pending; self.pending.due=now+3.2
        elseif q.kind=='campwrite' then self.campRefresh=now+3.2; if self.tactical then say('Order sent; awaiting refreshed server state.') end
        elseif q.kind=='change' then
            local m=liveMate(); if not m or memberKey(m)~=q.meta.pending.key or m.slot~=q.meta.pending.slot then say('Member changed. Command cancelled.'); return end
            self.pending=q.meta.pending; self.pending.due=now+3.2
        else self.request=q; q.sent=now end
        local ok,err=pcall(ctx.send,q.cmd)
        if not ok then self.request=nil; self.pending=nil; say('Command failed: '..tostring(err)) end
    end
    function B:chat(command) if type(command)=='string' and command:lower():match('^/say%s') then self.lastChat=t() end end
    local function loadGuild()
        if B.xih then return true end
        local ok, result = pcall(function()
            return dofile(AshitaCore:GetInstallPath()..'addons/aether/xih_ledger.lua')(ctx)
        end)
        if ok and type(result)=='table' then B.xih=result; return true end
        log('Guild unavailable: '..tostring(result)); return false
    end
    function B:text(e)
        if type(e.message)=='string' and e.message:find('XIH2|',1,true) and loadGuild() then self.xih.receive(e); return end
        if not self.active or not self.request then return end
        local q=self.request; local meta=q.meta
        local v=e.message; if type(v)~='string' or v=='' then v=e.message_modified or '' end
        if type(v)~='string' then return end
        v=v:gsub('[\30\31].',''):gsub('%z',''):gsub('%s+$','')
        if meta.token then
            local a=v:find('GSQ|'..meta.token..'|',1,true); if not a then return end
            local f=split(v:sub(a)); e.blocked=true
            if q.kind=='prl' or q.kind=='prs' then
                if f[3]=='err' then self.request=nil; if q.kind=='prs' then self.roleData=nil; self.roleDraft=nil; view('partyroles') end; say('Party roles: '..clean(f[5] or f[4])..'. Refresh to verify.'); return end
                if f[3]~='end' then meta.items[#meta.items+1]=f; return end
                self.request=nil
                local data={rows={},byWho={},party={}}; local valid=tonumber(f[4])==#meta.items
                for _,z in ipairs(meta.items) do
                    if z[3]=='pr' then
                        local who=integer(z[4],0,1000000000); local level=integer(z[7],0,255); local set=validRole(z[8]); local live=validRole(z[11]);
                        if #z~=11 or not who or not level or not set or data.byWho[who] or not z[5] or z[5]=='' or not (z[6] or ''):match('^[%u%-]+$') or not (z[9] or ''):match('^[TMCRH]*$') or (z[10]~='0' and z[10]~='1') or (z[11]~='-' and not live) then valid=false; break end
                        local r={who=who,name=clean(z[5]),job=z[6],level=level,set=set,auto=z[9],out=z[10]=='1',live=live}; data.byWho[who]=r; data.rows[#data.rows+1]=r
                    elseif z[3]=='pm' and #z==7 and (z[7] or ''):match('^[TMCRH]*$') then data.party[#data.party+1]={name=clean(z[4]),job=clean(z[5]),auto=z[7]}
                    else valid=false; break end
                end
                if q.kind=='prl' then
                    if not valid or not data.byWho[0] then self.roleData=nil; say('Incomplete party roles reply. Refresh.'); return end
                    table.sort(data.rows,function(x,y) return x.who<y.who end); self.roleData=data; say('Choose a member to assign roles.')
                else
                    local r=data.byWho[meta.who]; local old=self.roleData and self.roleData.byWho[meta.who]
                    if not valid or #data.rows~=1 or #data.party~=0 or not r or not old or r.name~=old.name or r.job~=old.job then self.roleData=nil; self.roleDraft=nil; view('partyroles'); say('Role change not verified. Refresh before retrying.'); return end
                    for i,v in ipairs(self.roleData.rows) do if v.who==r.who then self.roleData.rows[i]=r; break end end; self.roleData.byWho[r.who]=r; self.roleDraft=nil; view('partyroles')
                    say(r.set==meta.expected and ('Saved: '..r.name..' / '..roleWords(r.set,r.auto)..((r.out and r.live==r.set) and ' (active)' or ' (next call)')) or 'Server returned different roles. Review the confirmed values.')
                end
                return
            end
            if q.kind=='save' then
                if f[3]=='err' then self.request=nil; if self.draft and f[4]=='stale' then self.draft.uncertain=true end; say('Save refused: '..clean(f[5] or f[4])..'. Draft retained.'); return end
                if f[3]=='ack' and tonumber(f[4])==meta.idx then
                    self.request=nil
                    if meta.idx>=#meta.chunks then if self.draft then self.draft.uncertain=true end; say('Save not confirmed. Reload the set in the original editor before retrying.'); return end
                    meta.idx=meta.idx+1; request('save','/say !gsq x '..meta.token..' '..meta.idx..' '..#meta.chunks..' '..meta.chunks[meta.idx],meta); return
                end
                if f[3]=='ok' and meta.idx==#meta.chunks and self.draft and self.draft.num==meta.num then
                    local num=integer(f[4],1,1000000); local m=liveMate()
                    self.request=nil
                    if not num or (meta.num~=0 and num~=meta.num) or not f[5] or f[5]=='' or f[5]=='-' or not m or memberKey(m)~=meta.key or m.job~=meta.job then self.draft.uncertain=true; say('Save outcome unknown. Check the original editor before retrying.'); return end
                    self.draft.num=num; self.draft.rev=f[5]; self.draft.id=f[6]; self.draft.dirty=false; for i,v in ipairs(self.draft.rules) do self.draft.rules[i]=normalizeWire(v) end
                    self.setChoice={num=num,name=self.draft.name,rules=#self.draft.rules}; askSets(m,true); say('Saved (server confirmed). Assign and Apply to use the new rules.'); return
                end
                return
            end
            if q.kind=='wpg' or q.kind=='wps' then
                if f[3]=='err' then self.request=nil; say('Preferred skills: '..clean(f[5] or f[4])); return end
                if f[3]~='end' then meta.items[#meta.items+1]=f; return end
                self.request=nil; local m=liveMate(); local z=meta.items[1]
                if not m or memberKey(m)~=meta.key or m.job~=meta.job or tonumber(f[4])~=1 or #meta.items~=1 or not z or z[3]~='wp' or #z<9 or tonumber(z[4])~=m.slot or z[5]~=m.job then say('Preferred list not verified. Refresh.'); return end
                local ids,names={},{}; if z[6]~='-' then for _,entry in ipairs(csv(z[6])) do local id,name=entry:match('^(%d+):([%w_]+)$'); id=integer(id,1,65535); if not id or names[id] or #ids>=6 then say('Invalid preferred list. Refresh.'); return end; ids[#ids+1]=id; names[id]=name end end
                self.pref={ids=ids,names=names,key=meta.key,job=meta.job,out=z[7]=='1',engine=z[8]=='1'}
                if meta.expected and table.concat(meta.expected,'.')~=table.concat(ids,'.') then say('Server returned a different preference list. Review it.') else say(q.kind=='wps' and 'Preferred skills saved (server confirmed).' or 'Preferred skills loaded.') end
                return
            end
            if q.kind=='wsg' or q.kind=='wss' or q.kind=='wsa' or q.kind=='wsl' then
                if f[3]=='err' then self.request=nil; say('Weapon skills: '..clean(f[5] or f[4])); return end
                if f[3]~='end' then meta.items[#meta.items+1]=f; return end
                self.request=nil; local m=liveMate()
                if not m or memberKey(m)~=meta.key or m.job~=meta.job or tonumber(f[4])~=#meta.items then say('Incomplete weapon skill response. Refresh.'); return end
                if q.kind=='wsl' then
                    local list,seen={},{}
                    for _,line in ipairs(meta.items) do
                        if line[3]~='wsl' then say('Invalid weapon skill list. Refresh.'); return end
                        for _,entry in ipairs(csv(line[4] or '')) do
                            local id,name=entry:match('^(%d+):([%w_]+)$'); id=integer(id,1,65535)
                            if not id or seen[id] then say('Invalid weapon skill list. Refresh.'); return end
                            seen[id]=true; list[#list+1]={id=id,name=displayName(name),code=name:upper()}
                        end
                    end
                    self.ws=self.ws or {}; self.ws.list=list; self.ws.key=meta.key; self.ws.job=meta.job; say('Available weapon skills loaded.'); return
                end
                local z=meta.items[1]
                if #meta.items~=1 or not z or z[3]~='ws' or #z<16 or tonumber(z[4])~=m.slot or z[5]~=m.job or not ({c=true,d=true,l=true})[z[6]] then say('Invalid weapon skill settings. Refresh.'); return end
                local d={control=z[6]=='c' and 1 or 0,mode=integer(z[8],1,4),tp=integer(z[9],0,3000),ws=integer(z[10],0,65535),out=z[13]=='1',usable=z[14],applied=z[15],engine=z[16]=='1'}
                if not d.mode or not d.tp or not d.ws then say('Invalid weapon skill settings. Refresh.'); return end
                local list=self.ws and self.ws.list
                self.ws={data=d,edit={control=d.control,mode=d.mode,tp=d.tp,ws=d.ws},list=list,dirty=false}
                if q.kind=='wsg' then if d.out then askWS(m,'wsl') end; say('Weapon skill settings received.')
                elseif q.kind=='wss' then local e=meta.expected; if e and d.control==e.control and (e.control==0 or (d.mode==e.mode and d.tp==e.tp and d.ws==e.ws)) then say('Weapon skill settings saved. '..(d.applied=='1' and 'In use.' or 'Apply or summon to use them.')) else say('Server returned different saved settings. Review before applying.') end
                else say(d.applied=='1' and 'Weapon skills applied (server confirmed).' or 'Apply not confirmed; refresh.') end
                return
            end
            if q.kind=='delete' then
                if f[3]=='err' then self.request=nil; say('Delete refused: '..clean(f[5] or f[4])); return end
                if f[3]=='ok' then self.request=nil; local m=liveMate(); self.draft=nil; self.setChoice=nil; view('gambits'); if m and memberKey(m)==meta.key then askSets(m,true) end; say('Set deleted (server confirmed).'); return end
                return
            end
            if q.kind=='catalog' then
                if f[3]=='err' then self.request=nil; say('Choices unavailable: '..clean(f[5] or f[4])); return end
                if f[3]=='cat' then local i=integer(f[4],1,10000); if not i or #f~=6 or meta.lines[i] then meta.bad=true else meta.lines[i]=f end; return end
                if f[3]=='end' then
                    self.request=nil; local count=integer(f[4],1,10000); local counts={}; for v in (f[5] or ''):gmatch('[^.]+') do counts[#counts+1]=tonumber(v) end
                    if meta.bad or not count or (#counts~=5 and #counts~=6) or not liveMate() or memberKey(liveMate())~=meta.key then say('Incomplete choices; refresh.'); return end
                    local order={'t','c','f','j','s','u'}; local cat={t={},c={},f={},j={},s={},u={}}; local hash=7; local last=1; local seen={}
                    for i=1,count do local q=meta.lines[i]; if not q then say('Missing catalog line.'); return end; local kind=q[5]; local ki; for n,v in ipairs(order) do if v==kind then ki=n end end; if not ki or ki<last or ki>#counts then say('Invalid catalog order.'); return end; last=ki
                        for _,entry in ipairs(csv(q[6])) do if entry=='' or not entry:match('^[%w_:%-]+$') or seen[kind..':'..entry] then say('Invalid catalog entry.'); return end; seen[kind..':'..entry]=true; cat[kind][#cat[kind]+1]=entry; local str=kind..':'..entry..'\n'; for j=1,#str do hash=(hash*31+str:byte(j))%1000000007 end end
                    end
                    for i,n in ipairs(counts) do if #cat[order[i]]~=n then say('Catalog count mismatch.'); return end end
                    if hash~=tonumber(f[6]) then say('Catalog checksum mismatch.'); return end
                    cat.key=meta.key; cat.job=meta.job; self.catalog=cat; remember(liveMate(),'catalog',cat); say('Verified available choices received.'); return
                end
                return
            end
            if q.kind=='rules' then
                if f[3]=='err' then self.request=nil; say('Cannot open rules: '..clean(f[5] or f[4])); return end
                if f[3]=='hdr' then meta.hdr={num=tonumber(f[4]),job=f[5],flags=f[6],rev=f[7],id=f[8],name=clean(f[9]),key=meta.key}; return end
                if f[3]=='rule' then
                    local i=integer(f[4],1,32); local a,b=(f[5] or ''):match('^(%d+)/(%d+)$'); a=integer(a,1,64); b=integer(b,1,64)
                    if not i or not a or not b or a>b or #f~=6 then meta.bad=true; return end
                    local r=meta.parts[i] or {n=b,p={}}; meta.parts[i]=r; if r.n~=b or r.p[a] then meta.bad=true else r.p[a]=f[6] end; return
                end
                if f[3]=='end' then
                    self.request=nil; local h=meta.hdr; local count=integer(f[4],0,32); local m=liveMate()
                    if meta.bad or not h or not count or h.num~=meta.num or h.job~=meta.job or not m or memberKey(m)~=meta.key then say('Incomplete ruleset; refresh.'); return end
                    h.rules={}; for i=1,count do local r=meta.parts[i]; if not r then say('Missing rule; refresh.'); return end; for n=1,r.n do if not r.p[n] then say('Missing rule segment; refresh.'); return end end; h.rules[i]=table.concat(r.p) end
                    h.name=pretty(h.name)
                    if self.copyRequested then
                        self.copyRequested=nil
                        local copy={num=0,rev='-',job=h.job,flags='o',name=('Copy of '..h.name):sub(1,24),key=h.key,rules={},dirty=true}
                        for i,r in ipairs(h.rules) do local q=csv(r); if #q>=11 then q[11]='' end; copy.rules[i]=table.concat(q,',') end
                        if not editable(copy) then self.draft=nil; say('Unsupported rules in source set. Copy in the original editor.'); return end
                        newDraft(m,copy.name,copy.rules); return
                    end
                    self.draft=h; if self.quickAfterLoad then self.quickAfterLoad=nil; quickStart('rules'); return end; say(editable(h) and 'Rules loaded. Changes stay in draft until Save.' or 'Read-only or unsupported set. Use original editor to copy or edit.'); return
                end
                return
            end
            if f[3]=='err' then self.request=nil; self.pending=nil; say('Server: '..clean(f[5] or f[4])); return end
            if f[3]=='end' then
                self.request=nil
                if tonumber(f[4])~=meta.count then -- count defaults to zero below
                    if tonumber(f[4])~=0 or (meta.count or 0)~=0 then self.pending=nil; say('Incomplete response; refresh.'); return end
                end
                if q.kind=='mates' then
                    if self.pending and self.pending.field=='allout' and #meta.rows~=(meta.count or 0) then self.pending=nil; say('Roster contains unsupported entries; refresh to verify all members.'); return end
                    table.sort(meta.rows,function(a,b) return a.slot<b.slot end); self.mates=meta.rows; self.rosterLoaded=true; self.rosterComplete=#meta.rows==(meta.count or 0)
                    local m=liveMate(); if m then self.mate=m elseif self.mate then self.mate=nil; view('members') end
                    say(#self.mates==0 and 'No squad members reported.' or 'Squad data received.'); verifyPending('mates',self.mates)
                elseif q.kind=='sets' then
                    if liveMate() and memberKey(liveMate())==meta.key and liveMate().job==meta.job then self.sets=meta.rows; remember(liveMate(),'sets',self.sets); say('Saved rulesets received.') end
                end
                return
            end
            if f[3]=='mate' and q.kind=='mates' then
                meta.count=(meta.count or 0)+1
                local slot=integer(f[4],1,18); local id=integer(f[5],1,4294967295); local name=clean(f[6]); local job=f[7]
                if slot and id and name~='' and validJob[job] and (not f[18] or f[18]=='' or f[18]=='mate') and not meta.seen[slot] then
                    meta.seen[slot]=true; meta.rows[#meta.rows+1]={slot=slot,id=id,name=name,job=job,level=tonumber(f[8]),sub=f[9],chosen=tonumber(f[10]) or 0,out=f[11]=='1',sublevel=tonumber(f[12]),live=f[13] or 'not reported',running=tonumber(f[15])}
                end
            elseif f[3]=='set' and q.kind=='sets' then
                meta.count=(meta.count or 0)+1
                local num=integer(f[4],1,1000000); if num and f[5]==meta.job and not meta.seen[num] then meta.seen[num]=true; meta.rows[#meta.rows+1]={num=num,name=pretty(clean(f[10])),rules=tonumber(f[6])} end
            end
            return
        end
        if q.kind=='camp' then
            local a=v:find('squadpanel:',1,true); if not a then return end
            local f=split(v:sub(a+11)); local d=meta.camp
            if f[1]=='page' or f[1]=='dlt' then meta.other=true end
            if f[1]=='end' then if not meta.other and d.valid then self.request=nil; self.camp=d; say(d.wait or 'Camp settings received from Forever.') else self.request=nil; say('Incomplete camp response. Refresh camp.') end; return end
            parseCamp(f,d); e.blocked=true; return
        elseif q.kind=='sheet' then
            local a=v:find('squadsheet:',1,true); if not a then return end
            local f=split(v:sub(a+11)); e.blocked=true
            if f[1]=='slot' then meta.incoming={slot=tonumber(f[2]),eq={},jobs={}}; return end
            if f[1]=='hdr' then
                if not meta.incoming or meta.incoming.name then meta.incoming={eq={},jobs={}} end
                local d=meta.incoming; d.name=f[2]; d.job=f[3]; d.level=tonumber(f[4]); d.sub=f[5]; d.sublevel=tonumber(f[6]); return
            end
            local d=meta.incoming; if not d then return end
            if f[1]=='eq' then local eq=integer(f[2],0,15); if eq then d.eq[eq]={name=clean(f[4]),id=integer(f[5],0,65535)} end
            elseif f[1]=='lock' then d.lock=integer(f[2],0,65535)
            elseif f[1]=='job' then if validJob[f[2]] and integer(f[3],1,99) then d.jobs[#d.jobs+1]={job=f[2],level=tonumber(f[3])} end
            elseif f[1]=='exp' then d.exp={cur=tonumber(f[4]),needed=tonumber(f[5])}
            elseif f[1]=='end' then
                meta.incoming=nil
                if not same(d.name,meta.name) or (d.slot and d.slot~=meta.slot) then return end
                self.request=nil; d.key=meta.key; d.slot=meta.slot; self.sheet=d; remember(liveMate(),'sheet',d); say('Character sheet received.'); verifyPending('sheet',d)
            end
        elseif q.kind=='options' then
            local a=v:find('squadpanel:',1,true); if not a then return end
            local f=split(v:sub(a+11)); e.blocked=true
            if f[1]=='page' then meta.pageSeen=true; meta.pageOK=false; for n in (f[2] or ''):gmatch('%d+') do if tonumber(n)==meta.slot then meta.pageOK=true end end; return end
            if f[1]=='full' or f[1]=='dlt' then meta.other=true; return end
            if f[1]=='end' then
                if meta.other or (meta.pageSeen and not meta.pageOK) or not meta.identity then return end
                self.request=nil; self.options={key=meta.key,values=meta.values,caps=meta.caps}; say('Character settings received.'); verifyPending('options',self.options); return
            end
            if f[1]=='cap' or f[1]=='cap2' or f[1]=='cap3' then for c in (f[2] or ''):gmatch('[%w_]+') do meta.caps[c]=true end end
            if tonumber(f[1])==meta.slot and same(f[2],meta.name) and f[3]==meta.job then meta.identity=true end
            if tonumber(f[2])==meta.slot then
                if f[1]=='opt' then meta.values.range=tonumber(f[6])
                elseif f[1]=='pos' or f[1]=='atk' or f[1]=='rf' then meta.values[f[1]]=tonumber(f[3]) end
            end
        elseif q.kind=='gear' then
            local a=v:find('squadpanel:',1,true); if not a then return end
            local f=split(v:sub(a+11)); if tonumber(f[2])~=meta.slot or tonumber(f[3])~=meta.eq then return end
            if f[1]=='gl' then local id=integer(f[4],1,65535); if id and not meta.seen[id] then meta.seen[id]=true; meta.rows[#meta.rows+1]={id=id,level=tonumber(f[5]),name=clean(f[6])} end; e.blocked=true
            elseif f[1]=='gle' then
                self.request=nil; self.items=meta.rows; self.total=tonumber(f[4]); e.blocked=true
                table.sort(self.items,function(a,b) if a.level==b.level then return a.name<b.name end; return (a.level or 0)>(b.level or 0) end)
                local m=liveMate(); if m and m.slot==meta.slot then remember(m,'gear:'..meta.eq,self.items) end; say('Equipment choices received.');
            end
        end
    end
    local function row(a,label,detail,action)
        detail=detail or ''; local d=detail:upper()
        local active=d:match('^SELECTED') or d:match('^CURRENT') or d:match('^ASSIGNED') or d:match(' / EQUIPPED') or d=='ON' or d:match(' / IN PARTY')
        a[#a+1]={label=label,detail=detail,action=action,active=not not active}
    end
    -- Pixel glyphs drawn using the existing renderer; no font or texture dependencies.
    local glyphs={weapon={'00001','00011','00110','01100','11000','10100','01000'},armor={'11111','10001','10101','10101','10001','01110','00100'},gambit={'11111','10001','10111','10001','11101','10001','11111'},magic={'00100','01110','11111','01110','00100','00100','01010'},squad={'01010','01010','00000','11111','10101','10101','00000'},camp={'00100','01110','01110','11111','10101','10101','11111'},gear={'01110','11011','10101','11011','01110','00100','00000'},other={'00100','01110','11011','10001','11011','01110','00100'}}
    local extraGlyphs={shield={'11111','10001','10001','10101','10001','01110','00100'},bow={'00100','00010','00001','11111','00001','00010','00100'},ammo={'00100','01110','10101','00100','00100','01110','01010'},head={'01110','11111','11011','10001','10001','00000','00000'},body={'11011','11111','01110','01110','01110','01110','01110'},hands={'10101','10101','11111','11111','01110','01110','00000'},legs={'11111','11111','11011','11011','11011','11011','11011'},feet={'11000','11000','11000','11110','11111','00000','00000'},neck={'10001','10001','01010','00100','01110','00100','00000'},waist={'00000','11111','10101','11111','00000','00000','00000'},ear={'01110','01010','00100','00100','01110','01110','00000'},ring={'00100','01110','10001','10001','10001','01110','00000'},back={'01110','11111','10101','10101','10101','11111','00000'},heal={'00100','00100','11111','11111','00100','00100','00000'},target={'01110','10001','10101','11111','10101','10001','01110'},item={'01110','00100','01110','10001','10001','10001','01110'}}
    for k,v in pairs(extraGlyphs) do glyphs[k]=v end
    glyphs.quest={'00100','01110','11111','11111','01110','00100','00100'}
    glyphs.book={'11011','10101','10101','10101','10101','11011','00100'}
    glyphs.map={'11001','10111','10101','10101','11101','10011','00000'}
    glyphs.star={'00100','00100','11111','01110','01110','01010','00000'}
    local slotIcons={'weapon','shield','bow','ammo','head','body','hands','legs','feet','neck','waist','ear','ear','ring','ring','back'}
    local function icon(rect,x,y,r,page,col,scale)
        local l=r.label:lower(); local k='other'
        if l:find('weapon') or l=='main' or l=='sub' or page:match('^ws') then k='weapon'
        elseif l:find('gambit') or l:find('rule') or page=='rules' or page=='gambits' then k='gambit'
        elseif l:find('spell') or l:find('magic') then k='magic'
        elseif l:find('equipment') or page=='gear' or page=='equipment' then k='armor'
        elseif l:find('squad') or l:find('role') or page=='members' then k='squad'
        elseif l:find('camp') or page:match('^camp') then k='camp'
        elseif l:find('setting') then k='gear' end
        if page:match('^journal') then k='quest'; if l:find('map') or l:find('atlas') or l:find('discovery') then k='map' elseif l:find('favorite') or l:find('track') then k='star' elseif l:find('guide') or l:find('archive') or l:find('notes') or l:find('details') then k='book' end end; if page=='gear' and B.eq then k=slotIcons[B.eq+1] or k end; for i,v in ipairs(SLOT_LABEL) do if l==v:lower() then k=slotIcons[i] end end; if l:find('heal') or l:find('cure') then k='heal' elseif l:find('target') then k='target' elseif l:find('item') or l:find('potion') then k='item' end; for iy,line in ipairs(glyphs[k]) do for ix=1,#line do if line:sub(ix,ix)=='1' then rect(x+(ix-1)*scale,y+(iy-1)*scale,scale,scale,col) end end end
    end
    local function openSet(m,set,origin,quick)
        if busy() then return end
        local parked=savedDraft(m,set.num)
        if parked then resumeDraft(parked,origin); if quick then quickStart('rules') end; return end
        B.setChoice=set; B.draft=nil; B.catalog=nil; B.copyRequested=nil; B.rulesOrigin=origin; B.quickAfterLoad=quick and true or nil; view('rules'); askRuleSet(m,set.num)
    end
    local function tacticalOrder(word, label, target)
        if not B.tactical or not ready() or B.owner~=ctx.owner() then return end
        local q=B.request or B.queued
        if q and (q.kind=='camp' or q.kind=='mates') and not B.pending then B.request=nil; B.queued=nil; B.hubRead=nil end
        if busy() then say('Previous order pending. Wait or cancel.'); return end
        B.campRefresh=nil; B.camp=nil
        if request('campwrite','/say !squad '..word,{target=target}) then say('Queued: '..label..' (server chat rate limit applies).') end
    end
    local function journalRows()
        local party=AshitaCore:GetMemoryManager():GetParty()
        local name=tostring(party:GetMemberName(0) or '')
        local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-atlas-current.tsv','r'); if not f then return {} end
        local function split(line) local a={}; for v in (line..'\t'):gmatch('(.-)\t') do a[#a+1]=v end; return a end
        local h=split(f:read('*l') or ''); local out={}; local done=false
        if h[1]=='XIATLAS1' and h[2]==name and tonumber(h[3])==party:GetMemberZone(0) and math.abs(os.time()-(tonumber(h[4]) or 0))<60 then
            for line in f:lines() do if line=='END' then done=true; break end; local r=split(line); if #r==13 then out[#out+1]=r end end
        end
        f:close(); return done and out or {}
    end
    local function questDetails(r)
        local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-journal-details.tsv','r'); local out={}; if not f then return out end
        local function split(line) local a={}; for v in (line..'\t'):gmatch('(.-)\t') do a[#a+1]=v end; return a end
        local h=split(f:read('*l') or ''); local key=table.concat({r[1],r[2],r[3]},'|'); local done=false
        if h[1]=='XIJDETAIL1' and h[2]==tostring(AshitaCore:GetMemoryManager():GetParty():GetMemberName(0)) and math.abs(os.time()-(tonumber(h[3]) or 0))<120 then
            for line in f:lines() do if line=='END' then done=true; break end; local v=split(line); if v[1]==key then if v[2]=='META' then out.npc=v[3]; out.reward=v[4] elseif #v==11 then out[#out+1]=v end end end
        end
        f:close(); return done and out or {}
    end
    local function objectiveMap(r,st)
        local v={}; for i=1,13 do v[i]=r[i] end
        if st then v[5]=st[11]; v[6]=st[3]; for i=8,13 do v[i]=st[i-3] end end
        local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-aether-map.tsv','w'); if not f then return false end
        f:write(tostring(os.time()),'\t',tostring(AshitaCore:GetMemoryManager():GetParty():GetMemberName(0)),'\t',table.concat(v,'\t'),'\n'); f:close(); return true
    end
    local referenceCache={}
    local function reference(name)
        if referenceCache[name] then return referenceCache[name] end
        local f=loadfile(AshitaCore:GetInstallPath()..'addons/journal/data/'..name..'.lua')
        if not f then return {} end; local ok,v=pcall(f); if ok and type(v)=='table' then referenceCache[name]=v; return v end; return {}
    end
    local function paragraphs(a,value)
        local text=tostring(value or '')
        while #text>0 do
            local cut=math.min(100,#text); if cut<#text then local n=text:sub(1,cut):match('^.*()%s'); if n and n>30 then cut=n end end
            while cut<#text and text:byte(cut+1)>=128 and text:byte(cut+1)<192 do cut=cut-1 end
            a[#a+1]=text:sub(1,cut); text=text:sub(cut+1):gsub('^%s+','')
        end
    end
    local function notesSnapshot()
        local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-journal-notes.tsv','r'); if not f then return {} end
        local name=tostring(AshitaCore:GetMemoryManager():GetParty():GetMemberName(0)); if f:read('*l')~=name then f:close(); return {} end
        local out={}; for line in f:lines() do local title,body=line:match('^(.-)\t(.*)$'); if title then out[#out+1]={title=title,body=body} end end; f:close(); return out
    end
    function B:openColiseum(origin)
        if not self.enabled or not ready() then return false end
        if not self.xic then
            local ok,mod=pcall(dofile,AshitaCore:GetInstallPath()..'addons/aether/xic_coliseum.lua')
            if not ok then say('Coliseum client files missing.'); return false end
            self.xic=mod(ctx)
        end
        self.active=true; self.owner=ctx.owner(); self.tactical=false; view('coliseum'); self.xic.open(origin); return true
    end
    function B:openJourney(group,origin)
        if not self.xij then
            local ok,mod=pcall(dofile,AshitaCore:GetInstallPath()..'addons/aether/xij_journey.lua')
            if not ok then say('Expanded Vana diel client missing.'); return false end
            self.xij=mod(ctx)
        end
        self.xij.open(origin,group); view('xijourney'); return true
    end
    function B:openGuild()
        if not self.enabled or not ready() then return false end
        if not loadGuild() then say('Install XI Hunts to access the Adventurers Guild.'); return false end
        self.active=true; self.owner=ctx.owner(); self.tactical=false; self.guildOrigin=nil; view('journalguildhome'); return true
    end
    function B:openObjectiveMap()
        self.mapSerial=(self.mapSerial or 0)+1
        local token=tostring(os.time())..'-'..self.mapSerial
        self.mapReturn={token=token,owner=ctx.owner(),page=self.page,selected=self.selected,scroll=self.scroll}
        self.active=false; self.navHold=nil; ctx.external('/atlas journalfocus '..token)
    end
    function B:returnMap(token)
        local r=self.mapReturn; self.mapReturn=nil
        if not r or r.token~=token or r.owner~=ctx.owner() or not ready() then return false end
        self.active=true; self.owner=r.owner; self.tactical=false; self.page=r.page; self.selected=r.selected; self.scroll=r.scroll; return true
    end
    function B:openJournal()
        if not self.enabled or not ready() then return false end
        self.active=true; self.owner=ctx.owner(); self.tactical=false; self.notice='Adventure Journal'; self.journalNav={}; self.mapReturn=nil; view('journalhome'); self.journalRows=journalRows(); return true
    end
    function B:journalMenuRows(a)
        if self.journalItem and (self.page=='journaldetail' or self.page=='journalstep') and (not self.questRefresh or t()>=self.questRefresh) then
            self.questRefresh=t()+2; local d=questDetails(self.journalItem); if #d>0 then self.questDetails=d; if self.questStep and tonumber(self.questStep[2]) then for _,st in ipairs(d) do if st[2]==self.questStep[2] then self.questStep=st; break end end end end
        end
        if self.page=='journalguildhome' then
            row(a,'Hunts & Camps','Guild marks, training and rewards',function() if loadGuild() then view('journalhunts'); self.xih.open() end end)
            row(a,'Regional camps & hunts','Local camps and regional marks',function() self:openJourney('fields','journalguildhome') end)
            row(a,'Abyssea','Regional quests and boss encounters',function() self:openJourney('aby','journalguildhome') end)
            row(a,'Coliseum','Tournaments and rivals',function() self:openColiseum('journalguildhome') end)
            return
        end
        if self.page=='journalhome' then
            row(a,'Forge & Ascension','Upgrade equipment and legendary weapons',function() self:openJourney('forge','journalhome') end)
            row(a,'Adventure Rewards','Claim earned rewards',function() self:openJourney('rewards','journalhome') end)
            row(a,'Adventurers Guild','Hunts, camps and tournaments',function() self.guildOrigin='journalhome'; view('journalguildhome') end)
            for _,v in ipairs({{'Active objectives','active'},{'Main story and missions','mission'},{'Side quests','quest'},{'Nearby discovery','available'}}) do local label,filter=v[1],v[2]; row(a,label,({active='Continue your tracked adventures',mission='Nation and story progression',quest='Optional adventures and rewards',available='Find adventures in this area'})[filter],function() self.journalFilter=filter; self.journalRows=journalRows(); view('journallist') end) end
            for _,v in ipairs({{'Mission archive','/journal'},{'Quest archive / search','/journal quest'},{'Favorites','/journal favorites'},{'Progress and active history','/journal active'},{'Adventurer guides','/journal guide'},{'Leveling camps','/journal camps'},{'Personal notes','/journal notes'},{'Vana dex','/journal monsters'},{'Item catalog','/journal items'},{'Community chat','/journal chat'},{'Journal settings','/journal settings'}}) do local label,cmd=v[1],v[2]; local native=({['Leveling camps']='camps',['Adventurer guides']='guide',['Personal notes']='notes'})[label]; row(a,label,native and 'Browse in Adventure Journal' or 'Original reference / B to exit',function() if native then self.refKind=native; self.refData=native=='notes' and notesSnapshot() or reference(native); view('journalreference') else self:close(); ctx.external(cmd) end end) end
        elseif self.page=='journalreference' then
            if self.refKind=='camps' then
                for _,b in ipairs(self.refData.brackets or {}) do local v=b; row(a,'Level '..b.level,'Standard and alternate expeditions',function() self.refGroup=v; view('journalrefgroup') end) end
            elseif self.refKind=='guide' then
                for _,b in ipairs(self.refData.sections or {}) do local v=b; row(a,b.title,b.level==1 and 'Handbook chapter' or 'Guide section',function() self.refGroup=v; view('journalrefgroup') end) end
            elseif self.refKind=='notes' then
                for _,b in ipairs(self.refData or {}) do local v=b; row(a,b.title,'Personal record',function() self.refTitle=v.title; self.refText={}; paragraphs(self.refText,v.body); view('journalrefread') end) end
                row(a,'Edit notes','Open original editor / B to exit',function() self:close(); ctx.external('/journal notes') end)
            end
            if #a==0 then row(a,'No records available','Back to Journal',function() view('journalhome') end) end
        elseif self.page=='journalrefgroup' then
            local b=self.refGroup or {}
            if self.refKind=='camps' then
                for _,kind in ipairs({'standard','alternate'}) do for _,c in ipairs(b[kind] or {}) do local v=c; local k=kind; row(a,c.area,('Lv %s-%s / %s'):format(c.from,c.to,c.monsters),function() self.refTitle=v.area; self.refText={k:upper()..' CAMP','Level '..v.from..' - '..v.to,v.monsters,v.loc or 'Grid not supplied',v.note or ''}; view('journalrefread') end) end end
            else
                self.refTitle=b.title; self.refText={}
                for _,block in ipairs(b.blocks or {}) do for _,key in ipairs({'h','p','note','bullets','pairs','quests'}) do local v=block[key]; if type(v)=='string' then paragraphs(self.refText,v) elseif type(v)=='table' then for _,entry in ipairs(v) do if type(entry)=='string' then paragraphs(self.refText,entry) elseif type(entry)=='table' then for _,k in ipairs({'label','name','start','what','reward','text',1,2}) do if type(entry[k])=='string' then paragraphs(self.refText,entry[k]) end end end end end end end
                for i,line in ipairs(self.refText) do row(a,line,'',function() end) end
            end
        elseif self.page=='journalrefread' then
            for _,line in ipairs(self.refText or {}) do row(a,line,'',function() end) end
        elseif self.page=='journallist' then
            local count=0
            for _,r in ipairs(self.journalRows or {}) do if r[7]==self.journalFilter or r[1]==self.journalFilter then local item=r; count=count+1; row(a,r[4],r[7]..' / '..r[6],function() self.journalItem=item; self.questDetails=questDetails(item); view('journaldetail') end) end end
            if count==0 then row(a,'No matching objectives','Refresh after Journal has received game progress',function() self.journalRows=journalRows() end) end
            row(a,'Refresh list','Read latest local snapshot',function() self.journalRows=journalRows() end)
        elseif self.page=='journaldetail' then
            local r=self.journalItem
            if r then
                row(a,'Show on Atlas',r[12]=='unknown' and 'Location not verified; map opens normally' or 'Open objective navigation',function()
                    if objectiveMap(r) then self:openObjectiveMap() else say('Unable to write objective map request.') end
                end)
                if r[7]=='active' then row(a,'Track this objective','Display beneath Atlas minimap',function() local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-atlas-tracker.txt','w'); if f then f:write('1\n',table.concat({r[1],r[3],r[2],r[5]},'|'),'\n'); f:close() end; self.notice='Tracker preference saved' end) end
                local d=self.questDetails or {}; local current=false; for _,st in ipairs(d) do local step=st; local label=st[4]=='done' and 'Completed ' or (not current and 'Next unchecked ' or 'Upcoming '); if st[4]~='done' then current=true end; row(a,label..st[2],st[3],function() self.questStep=step; view('journalstep') end) end
                if d.reward and d.reward~='' then row(a,'Rewards',d.reward,function() self.questStep={nil,'Rewards',d.reward}; view('journalstep') end) end
                row(a,'Original quest tools','Checklist editing, notes and favorites',function() self:close(); ctx.external('/journal atlas-open '..r[1]..' '..r[2]..' '..r[3]) end)
            end
        elseif self.page=='journalstep' then
            local st=self.questStep; local r=self.journalItem
            if st and r and tonumber(st[2]) then row(a,'Show this objective on Atlas',st[9]=='unknown' and 'Destination not verified' or 'Navigate to selected step',function() if objectiveMap(r,st) then self:openObjectiveMap() end end) end
            if st and r and r[7]=='active' and tonumber(st[2]) then row(a,st[4]=='done' and 'Mark incomplete' or 'Mark objective complete','Personal checklist; does not alter server quest state',function() ctx.send('/xiguild atlas-mark '..r[1]..' '..r[2]..' '..(r[3]~='' and r[3] or '-')..' '..st[2]); self.questRefresh=t()+1 end) end
            row(a,'Back to quest','All objectives and rewards',function() journalBack('journaldetail') end)
        end
    end
    local progPath=AshitaCore:GetInstallPath()..'addons/xifedit/xi_progression_state.txt'
    local function progSend(cmd) AshitaCore:GetChatManager():QueueCommand(-1,'/xiprogbridge '..cmd) end
    local function progRead()
        local f=io.open(progPath,'r'); if not f then return nil end
        local header=f:read('*l') or ''; local token,page,name,count=header:match('^(%d+)\t([^\t]+)\t([^\t]*)\t(%d+)$'); local rows={}; for line in f:lines() do local a,b=line:match('^([^\t]*)\t(.*)$'); if a then rows[#rows+1]={a,b} end end; f:close(); if token then return {token=token,page=page,name=name,count=count,rows=rows} end
    end
    function B:rows()
        local a={}; local m=liveMate(); local d=self.sheet
        if self.page=='progression' then
            local p=progRead(); self.progressData=p
            if p and p.token~=self.progressWait then
                if self.progressPage~=p.page then self.selected=1; self.scroll=1; self.progressPage=p.page end
                for i,v in ipairs(p.rows) do local idx=i; row(a,v[1],v[2],function() self.progressWait=p.token; progSend('select '..p.token..' '..idx) end) end
            else row(a,'Connecting / updating','Wait for Character Editor; B returns to System',function() progSend('refresh') end) end
            return a
        end
        local function draftRows(origin)
            for _,entry in ipairs(self.parked) do
                if matching(entry,m) then local e=entry; local draft=e.draft
                    row(a,'Resume: '..draft.name,(draft.uncertain and 'VERIFY SAVE / ' or 'UNSAVED / ')..#draft.rules..' rules',function() if not busy() then resumeDraft(e,origin) end end)
                end
            end
        end
        if self.confirm then
            row(a,'Cancel','Nothing will be changed.',function() self.confirm=nil; self.selected=1 end)
            row(a,'Confirm change',self.confirm.label,function()
                local c=self.confirm
                if c.quick then self.confirm=nil; quickCommit()
                elseif c.group then
                    self.confirm=nil; self.selected=1
                    if not busy() and ready() and self.owner==ctx.owner() then
                        if request('groupwrite',c.cmd,{pending={read='mates',field='allout',want=c.want,label=c.label}}) then say('Queued: '..c.label) end
                    end
                elseif c.campglobal then self.confirm=nil; self.selected=1; campCommand(c.campglobal)
                elseif c.save then startSave()
                elseif c.discard then self.confirm=nil; local num=self.draft and self.draft.num; self.draft=nil; self.nameDraft=nil; if num and num>0 and self.setChoice then askRuleSet(m,num) else self.setChoice=nil; view(self.rulesOrigin=='wsmodern' and 'wsmodern' or 'gambits'); askSets(m) end; say('Draft discarded.')
                elseif c.delete then self.confirm=nil; local d=self.draft; if not busy() and d and editable(d) and d.num>0 and not d.dirty and not d.uncertain and m and d.key==memberKey(m) then gsq('delete','del',d.num..' '..d.rev,{key=d.key}) end
                elseif c.pref then self.confirm=nil; if not busy() and m then view('wspref'); askPref(m,c.pref) end
                elseif c.ws then self.confirm=nil; local w=self.ws; if not busy() and m and w and w.edit then askWS(m,c.ws,c.ws=='wss' and w.edit or nil) end
                elseif c.wsdiscard then self.confirm=nil; self.ws=nil; view('member')
                elseif c.remove then self.confirm=nil; table.remove(self.draft.rules,c.remove); self.draft.dirty=true; view('rules')
                else confirmChange() end
            end); return a
        end
        if self.page=='partyroles' or self.page=='roleedit' then
            local data=self.roleData; local draft=self.roleDraft
            if self.page=='roleedit' and data and draft and data.byWho[draft.who] then
                local r=data.byWho[draft.who]
                row(a,'Automatic / by job',draft.mask==0 and 'SELECTED / '..roleWords(0,r.auto) or roleWords(0,r.auto),function() if not busy() then draft.mask=0 end end)
                for i,n in ipairs(roleNames) do local k=i; row(a,n,roleHas(draft.mask,k) and 'SELECTED / Confirm to remove' or 'Confirm to add',function() if not busy() then local bit=2^(k-1); draft.mask=draft.mask+(roleHas(draft.mask,k) and -bit or bit) end end) end
                row(a,'Save roles',roleWords(roleValue(draft.mask),r.auto),function() if not busy() then local v=roleValue(draft.mask); if v==r.set then self.roleDraft=nil; view('partyroles'); return end; gsq('prs','prs',string.format('%d %d',r.who,v),{items={},who=r.who,expected=v}); say('Saving roles. Waiting for Forever...') end end)
            elseif data then
                for _,v in ipairs(data.rows) do local r=v; row(a,r.who==0 and ('You / '..r.name) or r.name,r.job..' / '..roleWords(r.set,r.auto)..(r.live and r.live~=r.set and ' / Next call' or ''),function() if not busy() then self.roleDraft={who=r.who,mask=roleMask(r.set)}; view('roleedit') end end) end
                for _,r in ipairs(data.party) do row(a,r.name,r.job..' / '..roleWords(0,r.auto)..' / Read only',function() say('This party member is not controlled by your squad.') end) end
                row(a,'Refresh roles','Read the current server assignments',function() if not busy() then askRoles() end end)
            else row(a,'Refresh roles','Read party role assignments from Forever',function() if not busy() then self.roleDraft=nil; view('partyroles'); askRoles() end end) end
            row(a,'Back','Return to previous menu',function() self:back() end)
        elseif self.page=='tactical' then
            local c=self.camp
            local function enter(page,needMates)
                if busy() or self.campRefresh then say('Wait for the server reply.'); return end
                self.camp=nil; view(page)
                if needMates then self.hubRead=askCamp; askMates() else askCamp() end
            end
            local function group(want)
                local q=self.request or self.queued
                if q and (q.kind=='camp' or q.kind=='mates') and not self.pending then self.request=nil; self.queued=nil; self.hubRead=nil end
                if busy() then say('Previous order pending.'); return end
                self.campRefresh=nil
                self.confirm={group=true,want=want,cmd=want and '/say !squad call all' or '/say !squad dismiss',label=want and 'Call all squad members' or 'Dismiss all squad members'}
            end
            row(a,'Set / move camp here','Establish camp at your current position',function() if not self.camp then if not busy() then askCamp() end; say('Read camp status first.'); return end; local v=self.camp; tacticalOrder(v.on and v.caps.campmove and 'camp move' or 'camp','Set / move camp here') end)
            row(a,'Start / resume pulling','Begin new pulls with the assigned puller',function() if not c or not c.on then say('Set camp first.'); return end; if c.puller==0 and not c.botPuller then say('Choose an automated puller first.'); return end; if not c.paused then say('Pulling is already enabled.'); return end; tacticalOrder((c.pulls or 0)==0 and 'camp start' or 'camp resume','Start / resume pulling') end)
            row(a,'Pause pulling','Stop new pulls; current fight may continue',function() tacticalOrder('camp pause','Pause pulling') end)
            row(a,'End camp','Disable camp and return to following',function() tacticalOrder('camp off','End camp') end)
            row(a,'Camp & pulling settings','Puller, enemy levels, distance, readiness',function() enter('camp',true) end)
            row(a,'Call allies','Summon available squad members',function() group(true) end)
            row(a,'Dismiss allies','Send all squad members home',function() group(false) end)
            row(a,'Attack my target','Order squad to attack selected enemy',function() local target=ctx.enemyTarget and ctx.enemyTarget(); if target then tacticalOrder('attack','Attack my target',target) else say('Select a living enemy first.') end end)
            row(a,'Stop fighting','Stop fighting; pause pulls separately',function() tacticalOrder('stop','Stop fighting') end)
            row(a,'Combat & rest settings','Engagement, defense, rest and idle',function() enter('campcombat',false) end)
            row(a,'More squad commands','Group commands and behavior',function() if not busy() then view('campgroup'); askMates() end end)
            row(a,'Refresh status',c and (c.on and (c.paused and 'Camp paused' or 'Camp active') or 'Camp off') or 'Read current camp state',function() if not busy() and not self.campRefresh then askCamp() end end)
            row(a,'Close','Return to gameplay',function() self:close() end)
        elseif self.page=='campformation' or self.page=='campformationmove' or self.page=='camppresets' or self.page=='campgroup' or self.page=='campcombat' or self.page=='campbehavior' or self.page=='camp' or self.page=='camppuller'  or self.page=='campenemy' or self.page=='campvalue' or self.page=='camplevels' or self.page=='campopener' or self.page=='campspell' then
            local c=self.camp
            local function send(word) if not self.campRefresh then campCommand(word) else say('Waiting for camp refresh.') end end
            local function choice(label,field,verb,values,unit,zero)
                if c[field]==nil then return end
                row(a,label,(c[field]==0 and zero or nil) or tostring(c[field])..unit,function() self.campChoice={label=label,field=field,verb=verb,values=values,unit=unit,zero=zero}; view('campvalue') end)
            end
            if self.page=='campformation' then
                -- Only send a complete roster order, from a verified full panel and roster.
                local order={}; local valid=c and c.order~=nil and self.rosterComplete and #self.mates>0 and not busy() and not self.campRefresh
                local by={}; for _,v in ipairs(self.mates) do by[v.slot]=v end
                if valid then
                    local seen={}; local raw=c.order
                    if raw~='-' and raw~='' then
                        if not raw:match('^[%d,]+$') then valid=false end
                        local pat=raw:find(',',1,true) and '%d+' or '%d'
                        if not raw:find(',',1,true) then for slot in pairs(by) do if slot>=10 then valid=false end end end
                        for v in raw:gmatch(pat) do local n=tonumber(v); if not by[n] or seen[n] then valid=false; break end; order[#order+1]=n; seen[n]=true end
                    end
                    local rest={}; for slot in pairs(by) do if not seen[slot] then rest[#rest+1]=slot end end; table.sort(rest); for _,slot in ipairs(rest) do order[#order+1]=slot end
                    if #order~=#self.mates then valid=false end
                end
                if valid then
                    for i,slot in ipairs(order) do local idx=i; local mate=by[slot]
                        row(a,string.format('%02d  %s',i,mate.name),(mate.job or '?')..' / '..(mate.out and 'In party' or 'Away'),function() self.formationIndex=idx; self.formationOrder=order; view('campformationmove') end)
                    end
                    row(a,'Reset call order','Restore default slot order',function() if not busy() and not self.campRefresh then self.confirm={campglobal='order reset',label='Reset squad call order?'}; self.selected=1 end end)
                else row(a,'Order unavailable','Refresh the complete roster and server panel first',function() end) end
                row(a,'Refresh order','Read current server order',function() if not busy() and not self.campRefresh then askCamp() end end)
            elseif self.page=='campformationmove' then
                local order=self.formationOrder or {}; local idx=self.formationIndex
                local function move(label,to)
                    if not idx or not order[idx] or to==idx or to<1 or to>#order then return end
                    row(a,label,'Save the complete call order',function()
                        if busy() or self.campRefresh then return end
                        local new={}; for i,v in ipairs(order) do new[i]=v end; table.insert(new,to,table.remove(new,idx)); view('campformation'); self.confirm={campglobal='order '..table.concat(new,','),label='Change squad call order?'}; self.selected=1
                    end)
                end
                if idx then move('Move to first',1); move('Move up',idx-1); move('Move down',idx+1); move('Move to last',#order) end
            elseif self.page=='camppresets' then
                local function cmd(label,detail,word)
                    row(a,label,detail,function() if not busy() and not self.campRefresh then self.confirm={campglobal=word,label=label}; self.selected=1 end end)
                end
                if c and c.caps.presets1 then
                    local count=0; for _,mate in ipairs(self.mates) do if mate.out then count=count+1 end end
                    local presets=c.presets or {}
                    for i=1,5 do local n=i; local preset=presets[n]
                        if preset then
                            local name=preset.name~='' and preset.name or ('Preset '..n)
                            cmd('Call: '..name,'Changes party members and jobs; out of combat only','preset call '..n)
                            if count>0 then cmd('Overwrite: '..name,'Save current called members, jobs and food','preset save '..n) end
                            cmd('Delete: '..name,'Delete preset only; does not delete members','preset delete '..n)
                        elseif count>0 then cmd('Save party to slot '..n,'Save current party with the server default name','preset save '..n) end
                    end
                else row(a,'Party presets unavailable','Requires the server presets1 feature and a complete refresh',function() end) end
                row(a,'Refresh presets','Read saved presets from Forever',function() if not busy() and not self.campRefresh then askCamp() end end)
            elseif self.page=='campgroup' then
                local count=0; for _,mate in ipairs(self.mates) do if mate.out then count=count+1 end end
                local function all(want)
                    if not busy() and not self.campRefresh then self.confirm={group=true,want=want,cmd=want and '/say !squad call all' or '/say !squad dismiss',label=want and 'Call all squad members?' or 'Dismiss all squad members?'}; self.selected=1 end
                end
                row(a,'Call all','Summon available members up to party capacity',function() all(true) end)
                row(a,'Dismiss all','Send all squad members away / '..count..' currently out',function() all(false) end)
                row(a,'Combat orders','Attack, stop, engagement and defense',function() if not busy() then view('campcombat'); self.camp=nil; askCamp() end end)
                row(a,'Squad behavior','Auto-equip, idle and resting',function() if not busy() then view('campbehavior'); self.camp=nil; askCamp() end end)
                row(a,'Refresh squad','Verify roster and call status',function() if not busy() then askMates() end end)
            elseif self.page=='campcombat' or self.page=='campbehavior' then
                local function command(label,detail,word)
                    row(a,label,detail,function() if not busy() and not self.campRefresh then self.confirm={campglobal=word,label=label}; self.selected=1 end end)
                end
                if self.page=='campcombat' then
                    command('Attack my target','Squad attacks your selected monster','attack')
                    command('Stop fighting','Call squad back from the fight','stop')
                end
                if c then
                    local function toggle(label,key,verb,off,on)
                        if c[key]~=nil then command(label,c[key] and 'ON / '..on or 'OFF / '..off,verb..' '..(c[key] and 'off' or 'on')) end
                    end
                    if self.page=='campcombat' then
                    if c.engage~=nil then command('Engagement',c.engage and 'Squad engages first' or 'When you engage','engage '..(c.engage and 'normal' or 'first')) end
                    toggle('Defend party','fighton','fighton','Only when you engage','Defend while sheathed')
                    else
                    toggle('Auto-equip','auto','autoequip','Manual gear','Automatic gear')
                    toggle('Idle behavior','idle','idle','Stand still','Idle emotes')
                    toggle('Rest outside combat','idlerest','idlerest','Manual rest','Automatic rest')
                    toggle('Rest at camp','camprest','camp rest','Disabled','Enabled')
                    end
                end
                row(a,'Refresh squad settings','Read actual server settings',function() if not busy() and not self.campRefresh then askCamp() end end)
            elseif not c then row(a,'Refresh camp','Read camp options from Forever',function() if not busy() then askCamp() end end)
            elseif self.page=='camp' then
                local puller=c.botPuller or (c.puller==0 and 'You' or ('Slot '..c.puller)); for _,m in ipairs(self.mates) do if m.slot==c.puller then puller=m.name end end
                row(a,c.on and 'Move camp here' or 'Set camp here',c.on and 'Keep party at your current location' or 'Establish a camp at your position',function() send(c.on and c.caps.campmove and 'camp move' or 'camp') end)
                row(a,'Puller',puller,function() view('camppuller') end)
                if c.on and (c.puller~=0 or c.botPuller) then row(a,c.paused and ((c.pulls or 0)==0 and 'Start pulling' or 'Resume pulling') or 'Pause pulling',pretty(c.state or '')..' / '..tostring(c.pulls or 0)..' pulls',function() send(c.paused and ((c.pulls or 0)==0 and 'camp start' or 'camp resume') or 'camp pause') end) end
                if c.levelLow and c.levelHigh then
                    row(a,'Enemy level range',string.format('%+d to %+d relative to %s',c.levelLow,c.levelHigh,c.levelFrom=='you' and 'you' or 'lowest party level'),function() self.levelDraft={low=c.levelLow,high=c.levelHigh}; view('camplevels') end)
                end
                if c.on then
                    row(a,'Choose enemies',next(c.wants) and 'Selected enemy types' or 'Anything suitable',function() view('campenemy') end)
                    choice('Next pull at enemy HP','pullAt','pullat',{0,25,40,50,60,75},'%', 'Off'); choice('Minimum healer MP','healerMp','healermp',{0,20,30,40,50,60,80},'%', 'Default'); choice('Other members MP','othersmp','othersmp',{0,10,20,30,40,50,60,70,80},'%', 'No wait'); choice('Minimum party HP','readyhp','readyhp',{0,30,40,50,60,70,80,90},'%', 'No wait')
                    if c.opener~=nil and c.puller~=0 then row(a,'Pull opener',({'Auto','Ranged','Spell','Provoke'})[c.opener+1] or 'Unknown',function() view('campopener') end) end
                    if c.opener==2 and c.spell~=nil then row(a,'Opener spell',c.spell==0 and 'Auto' or ('Spell #'..c.spell),function() view('campspell') end) end
                    choice('Enemy search distance','range','range',{30,45,60,90,120,200},' yalms'); choice('Fight distance from camp','fight','fight',{5,10,15,20},' yalms'); choice('Avoid links','links','avoidlinks',{0,8,12,16,20,25},' yalms','Off')
                    row(a,'Camp off','Stop camp and return to following',function() send('camp off') end)
                end
                row(a,'Refresh camp','Read current state and nearby enemies',function() if not busy() and not self.campRefresh then askCamp() end end)
            elseif self.page=='camppuller' then
                row(a,'You',c.puller==0 and not c.botPuller and 'CURRENT' or 'Pull manually',function() send('pull me') end)
                for _,v in ipairs(self.mates) do local m=v; if m.out then row(a,m.name,c.puller==m.slot and 'CURRENT' or 'Choose squad puller',function() send('pull '..m.slot) end) end end
                for _,v in ipairs(c.bots) do local name=v; row(a,name,c.botPuller==name and 'CURRENT' or 'Choose bot puller',function() send('pull '..name) end) end
            elseif self.page=='campenemy' then
                row(a,'Anything',not next(c.wants) and 'SELECTED' or 'Clear selected enemy types',function() send('camp want any') end)
                for _,v in ipairs(c.kinds) do local k=v; if k.fits then local key=k.name:lower():gsub('_',' '); row(a,pretty(k.name),(c.wants[key] and 'SELECTED / ' or '')..'Lv.'..k.lo..'-'..k.hi..' / '..k.count..' available',function()
                    -- Send the complete desired filter, not just the last clicked enemy.
                    local names={}; local wanted={}; for n,v in pairs(c.wants) do if v then wanted[n]=true end end
                    wanted[key]=not wanted[key]
                    for n,v in pairs(wanted) do if v then names[#names+1]=n:gsub(' ','_') end end
                    table.sort(names); local arg=#names==0 and 'any' or table.concat(names,',')
                    if #arg>95 then say('Too many enemy names for one server command.'); return end
                    send('camp want '..arg)
                end) end end
                row(a,'Refresh enemy list','Read nearby enemies again',function() if not busy() and not self.campRefresh then askCamp() end end)
            elseif self.page=='camplevels' then
                local g=self.levelDraft
                if g then
                    row(a,'Minimum level offset',string.format('%+d / Left or right to adjust',g.low),function() say('Use Left / Right to adjust.') end)
                    row(a,'Maximum level offset',string.format('%+d / Left or right to adjust',g.high),function() say('Use Left / Right to adjust.') end)
                    row(a,'Apply level range',string.format('%+d to %+d / Send to server',g.low,g.high),function() if g.low<=g.high then send('camp levels '..g.low..' '..g.high) else say('Minimum must not exceed maximum.') end end)
                    row(a,'Restore default range','Server default: -6 to +2',function() send('camp levels reset'); g.low=-6; g.high=2 end)
                    if c.caps.pullfrom and c.levelFrom then row(a,'Count levels from',c.levelFrom=='you' and 'Your level' or 'Lowest party member',function() send('camp levels from '..(c.levelFrom=='you' and 'lowest' or 'you')) end) end
                    if c.levelBase then row(a,'Current base level',tostring(c.levelBase)..' / '..tostring(c.levelWho or ''),function() end) end
                end
            elseif self.page=='campvalue' then
                local g=self.campChoice; if g then for _,n in ipairs(g.values) do local val=n; local word=tostring(val); if val==0 then if g.verb=='pullat' or g.verb=='avoidlinks' then word='off' elseif g.verb=='healermp' then word='default' end end; row(a,(val==0 and g.zero or nil) or tostring(val)..g.unit,c[g.field]==val and 'CURRENT' or 'Select value',function() send('camp '..g.verb..' '..word) end) end end
            elseif self.page=='campopener' then
                for i,v in ipairs({'auto','ranged','spell','provoke'}) do local n=i-1; local word=v; row(a,displayName(word),c.opener==n and 'CURRENT' or 'Select opener',function() send('camp opener '..word) end) end
            elseif self.page=='campspell' then
                row(a,'Auto',c.spell==0 and 'CURRENT' or 'Use default spell',function() send('camp opener spell auto') end)
                for _,v in ipairs(c.spells) do local spell=v; row(a,displayName(spell.name),c.spell==spell.id and 'CURRENT' or 'Select opener spell',function() send('camp opener spell #'..spell.id) end) end
            end
            row(a,'Back','Return to previous menu',function() self:back() end)
        elseif self.page=='hub' then
            local count=0; for _,mate in ipairs(self.mates) do if mate.out then count=count+1 end end
            local function enter(page,ask)
                -- Keep roster reads intact; a child page can be entered while the initial read is in flight.
                if busy() then
                    local q=self.request or self.queued
                    if not self.pending and q and q.kind=='mates' then
                        view(page); self.hubRead=ask; return
                    end
                    say('Waiting for the server. You can still browse Squad Members.'); return
                end
                view(page); if ask then ask() end
            end
            row(a,'Manage individual allies',self.rosterLoaded and (tostring(count)..' called / '..#self.mates..' registered | Gear, jobs and Gambits') or 'Gear, jobs and Gambits / Reading roster',function() view('members'); if not busy() and #self.mates==0 then askMates() end end)
            row(a,'Camp & pulling setup','Puller, enemies, readiness and camp controls',function() enter('camp',function() self.camp=nil; askCamp() end) end)
            row(a,'Assign party roles','Assign Tank, Melee, Mage, Ranged and Healer',function() enter('partyroles',function() self.roleDraft=nil; askRoles() end) end)
            row(a,'Call, dismiss & combat orders','Call or dismiss all, combat orders and behavior',function() view('campgroup') end)
            row(a,'Saved party presets','Save and recall party configurations',function() enter('camppresets',function() self.camp=nil; askCamp() end) end)
            row(a,'Party call order','Change call order; combat positions remain in member settings',function() enter('campformation',function() self.camp=nil; askCamp() end) end)
            row(a,'Combat reference','Monster field guide and party TP readiness',function() view('adventuretools') end)
            -- External launcher only: the library owns its own screen and controller focus.
            row(a,'Gambit Library','Import downloaded builds for any squad member',function()
                local q=self.request or self.queued
                if busy() and (self.pending or not q or q.kind~='mates') then say('Wait for the current change to finish.'); return end
                if not ctx.external then say('Gambit Library launcher unavailable.'); return end
                self:close(); ctx.external('/xigambits frommenu')
            end)
            row(a,'Gearshift / Action equipment','Equip ability-specific gear, then restore your combat set',function()
                if self.pending then say('Wait for the current change to finish.'); return end
                if not ctx.external then say('Gearshift launcher unavailable.'); return end
                self:close(); ctx.external('/gearshift frommenu')
            end)
            row(a,'Coliseum / The Crown','Adventure tournament registry',function() if not busy() then self:openColiseum('hub') end end)
            row(a,'Return to adventure menu','Native game commands',function() self:close() end)
        elseif self.page=='system' then
            row(a,'Streamlined Progression','Optional offline character customization',function() os.remove(progPath); self.progressWait=nil; self.progressPage=nil; view('progression'); progSend('open') end)
            row(a,'Add-on settings','Interface, HUD, tactical and add-on controls',function() self.systemOrigin=true; view('interface') end)
            row(a,'Return to adventure menu','Close system settings',function() self:close() end)
        elseif self.page=='adventuretools' then
            row(a,'Monster field guide','Browse local MobDB data for this zone',function()
                self.guideRows,self.guideError,self.guideZone,self.guideTarget=nil,nil,nil,nil
                if ctx.fieldGuide then self.guideRows,self.guideError,self.guideZone,self.guideTarget=ctx.fieldGuide() end
                view('fieldguide')
            end)
            row(a,'Weapon skill readiness','Party TP and HP; does not predict compatible chains',function() view('readiness') end)
        elseif self.page:match('^journal') then
            self:journalMenuRows(a)
        elseif self.page=='fieldguide' then
            if self.guideRows then
                row(a,self.guideZone or 'Current zone',#self.guideRows..' entries / Local MobDB reference, not confirmed encounters',function() end)
                if self.guideTarget then for _,v in ipairs(self.guideRows) do if same(v.name,self.guideTarget.name) then local entry=v; local target=self.guideTarget
                    row(a,'Current target: '..entry.name,'Last observed HP '..tostring(target.hp or '?')..'% / Open monster reference',function() self.guideEntry=entry; self.guideDetail=ctx.guideDetails and ctx.guideDetails(entry.data) or {}; view('fielddetail') end); break end end end
                for _,v in ipairs(self.guideRows) do local entry=v; local d=entry.data; local lo,hi=tonumber(d.MinLevel),tonumber(d.MaxLevel)
                    row(a,entry.name,(lo and hi and ('Lv. '..lo..'-'..hi) or 'Level unknown')..(d.Notorious==true and ' / NM' or ''),function() self.guideEntry=entry; self.guideDetail=ctx.guideDetails and ctx.guideDetails(entry.data) or {}; view('fielddetail') end)
                end
            else row(a,'No local monster data',self.guideError or 'MobDB is optional; install its Forever data first',function() end) end
        elseif self.page=='fielddetail' then
            row(a,self.guideEntry and self.guideEntry.name or 'Monster','Reference data only / possible drops, not guaranteed',function() end)
            for _,v in ipairs(self.guideDetail or {}) do row(a,v.label,v.detail,function() end) end
        elseif self.page=='readiness' then
            for _,v in ipairs(ctx.party and ctx.party() or {}) do local tp=tonumber(v.tp); local hp=tonumber(v.hp); row(a,v.name,(hp==0 and 'KO' or (tp and tp>=1000 and 'TP READY' or 'Building TP'))..' / '..tostring(tp or '?')..' TP / HP '..tostring(hp or '?'),function() end) end
            row(a,'About readiness','1000 TP is not a guarantee of an available or compatible skillchain',function() end)
        elseif self.page=='interface' then
            for _,v in ipairs({{'Display & target HUD','display','Adventure menu, shading and target information'},{'Party HUD','party','Size, position and member visibility'},{'Atlas main map & theme','map','Map size, markers, colors and zoom speed'},{'Atlas minimap','mini','Footprint, position, coordinates and clock'},{'Tactical & controller','tactical','Field shortcuts and panel size'},{'Echo notifications','echocontrols','Message categories, size and placement'},{'Other add-ons','other','Existing add-on configuration windows'}}) do local label,page,desc=v[1],v[2],v[3]; row(a,label,desc,function() view(page=='echocontrols' and page or 'cfg_'..page) end) end
        elseif self.page:match('^cfg_') then
            local function toggle(key,label,desc)
                local current=ctx.preferences(key); row(a,label,(current and 'ON' or 'OFF')..' / '..desc,function() ctx.preferences(key,not current) end)
            end
            local function numeric(key,label,desc,values,mult)
                local current=ctx.preferences(key); row(a,label,math.floor(current*mult+.5)..'% / '..desc,function() self.uiChoice={key=key,label=label,values=values,mult=mult}; self.uiParent=self.page; view('interfacewidth') end); a[#a].adjust=function(delta) local v=ctx.preferences(key); local best=1; for i,x in ipairs(values) do if math.abs(x-v)<math.abs(values[best]-v) then best=i end end; ctx.preferences(key,values[math.max(1,math.min(#values,best+delta))]) end
            end
            if ctx.preferences then
                if self.page=='cfg_display' then
                numeric('width','Adventure menu width','Width of main and controller menus',{.55,.60,.65,.70,.725,.78,.82},100)
                numeric('dim','Command-side shading','Darken native command area',{0,.05,.10,.15,.20,.25,.35},100)
                numeric('dock','Command passthrough height','100% preserves native command area',{50,60,70,80,90,100},1)
                toggle('target','Target HUD','Show target information')
                    row(a,'Restore category defaults','Open reset confirmation',function() self.cfgReset={width=.725,dim=0,dock=100,target=true}; self.cfgParent=self.page; view('cfg_reset') end)
                elseif self.page=='cfg_party' then
                numeric('partyX','Party HUD horizontal position','0 left / 100 right',{0,25,50,75,100},1)
                numeric('partyY','Party HUD vertical position','0 top / 100 bottom',{0,25,50,75,100},1)
                numeric('partyOpacity','Party HUD background opacity','Panel background',{50,65,80,96,100},1)
                for i=1,6 do local n=i; local mask=ctx.preferences('partyMask'); local on=math.floor(mask/2^(n-1))%2==1; row(a,'Party HUD slot '..n,on and 'Visible / A to hide' or 'Hidden / A to show',function() local v=ctx.preferences('partyMask'); local bit=2^(n-1); ctx.preferences('partyMask',v+(math.floor(v/bit)%2==1 and -bit or bit)) end) end
                numeric('partyScale','Party HUD size','Scale combat and field party display',{75,85,90,100,110},1)
                toggle('battle','Battle party HUD','Show party overlay during combat')
                    row(a,'Restore category defaults','Open reset confirmation',function() self.cfgReset={partyX=100,partyY=100,partyOpacity=96,partyMask=63,partyScale=100,battle=true}; self.cfgParent=self.page; view('cfg_reset') end)
                elseif self.page=='cfg_map' then
                numeric('atlasFull','Atlas main map size','Full map window scale',{85,90,95,100},1)
                numeric('atlasMarker','Atlas player and objective markers','Marker size',{70,85,100,115,140},1)
                numeric('atlasParty','Atlas party markers','0 hides party arrows',{0,70,85,100,115,140},1)
                numeric('atlasOpacity','Atlas panel opacity','Background opacity',{50,65,80,97,100},1)
                numeric('atlasSpeed','Atlas zoom step','Higher means faster zoom',{105,110,118,125,135},1)
                row(a,'Atlas color theme','Current theme: '..({'Classic','Sapphire','Amber','Amethyst'})[ctx.preferences('atlasTheme')],function() self.uiChoice={key='atlasTheme',label='Atlas color theme',values={1,2,3,4},mult=1,names={'Classic','Sapphire','Amber','Amethyst'}}; self.uiParent=self.page; view('interfacewidth') end)
                    row(a,'Restore category defaults','Open reset confirmation',function() self.cfgReset={atlasFull=100,atlasMarker=100,atlasParty=100,atlasOpacity=97,atlasSpeed=118,atlasTheme=1}; self.cfgParent=self.page; view('cfg_reset') end)
                elseif self.page=='cfg_mini' then
                numeric('atlasX','Minimap horizontal position','0 left / 100 right',{0,25,50,75,100},1)
                numeric('atlasY','Minimap vertical position','Adjust top offset',{0,5,10,20,40,100},1)
                numeric('atlasMini','Atlas minimap size','Adjust map footprint',{70,80,90,100,110,120},1)
                numeric('atlasInfo','Atlas position and clock text','Increase information text',{100,105,115,125,135},1)
                numeric('atlasZoom','Atlas minimap zoom','Adjust map magnification',{25,35,46,55,65},1)
                    row(a,'Restore category defaults','Open reset confirmation',function() self.cfgReset={atlasX=100,atlasY=10,atlasMini=100,atlasInfo=100,atlasZoom=46}; self.cfgParent=self.page; view('cfg_reset') end)
                elseif self.page=='cfg_tactical' then
                numeric('tacticalScale','Tactical menu size','Scale the field command panel',{80,90,100,110,120,130},1)
                toggle('tacticalHint','Tactical shortcut hint','Show field button reminder')
                toggle('tacticalField','Field tactical shortcut','Enable LB/L1 in field (XInput)')
                    row(a,'Restore category defaults','Open reset confirmation',function() self.cfgReset={tacticalScale=100,tacticalHint=true,tacticalField=true}; self.cfgParent=self.page; view('cfg_reset') end)
                elseif self.page=='cfg_reset' then
                    row(a,'Keep current settings','Return without changes',function() view(self.cfgParent or 'interface') end)
                    row(a,'Restore defaults','Reset this category only',function() for k,v in pairs(self.cfgReset or {}) do ctx.preferences(k,v) end; view(self.cfgParent or 'interface') end)
                end
            end
            if self.page=='cfg_other' then
            for _,v in ipairs({{'Chronicle settings','/chronicle settings'},{'Impact settings','/impact settings'},{'Journal settings','/journal settings'},{'tCrossBar settings','/tc'}}) do local label,cmd=v[1],v[2]; row(a,label,'Open existing settings (some controls require mouse)',function() if ctx.external then self:close(); ctx.external(cmd) end end) end
            end
        elseif self.page=='echocontrols' then
            local function control(key,label,values)
                local v=ctx.echoControl(key); if v==nil then return end
                local function adjust(delta) local cur=ctx.echoControl(key); if type(cur)~='number' then return end; local best=1; for i,x in ipairs(values) do if math.abs(x-cur)<math.abs(values[best]-cur) then best=i end end; ctx.echoControl(key,values[math.max(1,math.min(#values,best+delta))]) end
                row(a,label,tostring(v)..' / Left or right to adjust',function() adjust(1) end); a[#a].adjust=adjust
            end
            if ctx.echoControl and ctx.echoControl('font')~=nil then
                control('font','Notification font',{24,28,32,36,40,44,48,52,56,60,64})
                control('seconds','Notification duration (seconds)',{3,4,5,6,8,10,15,20})
                control('opacity','Notification opacity',{.6,.7,.8,.9,.96,1})
                control('height','Notification height',{.3,.5,1,1.5,1.8,2,3,4})
                control('battlex','Legacy battle horizontal position',{35,45,55,65,75,85,95,99})
                control('battley','Legacy battle vertical position',{6,15,25,35,48,55,65})
                local placement=ctx.echoControl('placement'); if placement then row(a,'Notification placement',placement=='legacy' and 'Legacy / adjustable battle position' or 'Side / automatic layout',function() ctx.echoControl('placement',placement=='legacy' and 'side' or 'legacy') end) end
                for _,k in ipairs({'hide','world','combat','compact','system','status','emotes'}) do local key=k; local v=ctx.echoControl(key); if type(v)=='boolean' then row(a,key:sub(1,1):upper()..key:sub(2),v and 'ON' or 'OFF',function() ctx.echoControl(key,not ctx.echoControl(key)) end) end end
            else row(a,'Echo settings unavailable','Load Echo before adjusting',function() end) end
        elseif self.page=='interfacewidth' then
            local q=self.uiChoice; if q then for _,v in ipairs(q.values) do local value=v; row(a,q.names and q.names[value] or math.floor(value*q.mult+.5)..'%',math.abs(ctx.preferences(q.key)-value)<.001 and 'CURRENT' or q.label,function() ctx.preferences(q.key,value); view(self.uiParent or 'interface') end) end end
        elseif self.page=='members' then
            for _,v in ipairs(self.mates) do local mate=v; row(a,mate.name,(mate.job or '?')..' Lv.'..tostring(mate.level or '?')..(mate.out and '   /   In party' or '   /   Away'),function() if busy() then abandonRequests() end; self.mate=mate; self.sheet=nil; self.items=nil; self.options=nil; self.sets=nil; self.setChoice=nil; self.catalog=nil; self.ws=nil; self.pref=nil; self.quickWS=nil; view('member') end) end
            row(a,'Refresh squad','Read the roster from Forever',function() if not busy() then askMates() end end)
        elseif not m then row(a,'Return to squad','Member unavailable',function() view('members') end)
        elseif self.page=='member' then
            row(a,'Gambits','Active rules, create new, edit or assign'..(parkedCount(m)>0 and (' / '..parkedCount(m)..' parked') or ''),function() if not busy() then view('gambits'); askSets(m) end end)
            row(a,'Weapon skills','Quick setup, custom rules and skill preferences',function() if not busy() then self.ws=nil; self.pref=nil; view('wsmodern'); askSets(m) end end)
            row(a,'Settings','Combat behavior: attack, position, distance and rest',function() view('settings'); if not busy() then askOptions(m) end end)
            row(a,'Character & equipment','Character sheet, equipped gear and item details',function() view('equipment'); if not busy() then askSheet(m) end end)
            row(a,'Jobs','Choose an unlocked main or support job',function() view('jobs'); if not busy() then askSheet(m) end end)
            row(a,m.out and 'Dismiss member' or 'Call member',m.out and 'Send this member away' or 'Summon this member',function() beginChange((m.out and 'Dismiss ' or 'Call ')..m.name,'/say !squad '..(m.out and 'dismiss ' or 'call ')..m.slot,{read='mates',field='out',want=not m.out}) end)
            row(a,'Apply configuration','Reapply saved settings to this member (may recall)',function() if m.out then beginChange('Apply settings to '..m.name,'/say !squad reapply '..m.slot,{read='mates',field='apply'}) else say('Call the member to apply saved settings.') end end)
            row(a,'Refresh squad','Verify current jobs and assigned rules',function() if not busy() then askMates() end end)
        elseif self.page=='equipment' then
            if d and d.key==memberKey(m) then
                for _,i in ipairs({0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15}) do
                    local eq=i; local item=d.eq[eq]; local locked=d.lock~=nil and math.floor(d.lock/2^eq)%2==1
                    local name=item and (item.name~='' and item.name or 'Empty') or 'Not reported'
                    row(a,SLOT_LABEL[eq+1]..(locked and '  [LOCKED]' or ''),name,function() if not busy() then self.eq=eq; view('gear'); askGear(m,eq) end end)
                end
            else row(a,'Equipment not loaded','Refresh to read the actual equipped items',function() if not busy() then askSheet(m,true) end end) end
            row(a,'Refresh equipment','Read current gear and locks from Forever',function() if not busy() then askSheet(m,true) end end)
            row(a,'Advanced gear management','Original Squads window: gear sets, appearance and weapon types',function() if not busy() then self:close(); ctx.external('/sq on') end end)
        elseif self.page=='gear' then
            local eq=self.eq; local current=d and d.key==memberKey(m) and d.eq[eq]; local currentLevel
            if current then row(a,'Currently equipped',(current.name~='' and current.name or 'Empty')..' / '..itemDetails(current.id),function() end) end
            if d and d.key==memberKey(m) and d.lock~=nil then
                local locked=math.floor(d.lock/2^eq)%2==1
                row(a,locked and 'Unlock this slot' or 'Lock this slot',locked and 'Allow Auto-equip to replace this piece' or 'Keep this piece when Auto-equip runs',function() beginChange((locked and 'Unlock ' or 'Lock ')..SLOT_LABEL[eq+1],'/say !squad gearlock '..m.slot..' '..SLOT_KEY[eq+1]..' '..(locked and 'off' or 'on'),{read='sheet',field='gearlock',eq=eq,want=not locked}) end)
            else row(a,'Lock status unavailable','Refresh equipment; server must report gear locks',function() if not busy() then askSheet(m,true) end end) end
            if self.items then
                if current then for _,v in ipairs(self.items) do if v.id==current.id then currentLevel=v.level; break end end end
                for _,v in ipairs(self.items) do local item=v; local detail='Required level '..tostring(item.level or '?')
                    if current and current.id==item.id then detail=detail..' / EQUIPPED' end
                    detail=detail..' / '..itemDetails(item.id)..' / '..jobText(item.id); row(a,item.name,detail,function() beginChange('Equip '..item.name..' on '..m.name,'/say !squad equip '..m.slot..' '..item.id..' '..SLOT_KEY[eq+1],{read='sheet',eq=eq,want=item.id}) end)
                end
                row(a,'Remove equipment','Leave this slot empty',function() beginChange('Remove '..SLOT_LABEL[eq+1]..' from '..m.name,'/say !squad unequip '..m.slot..' '..SLOT_KEY[eq+1],{read='sheet',eq=eq,want=0}) end)
            end
            row(a,'Refresh choices','Request gear allowed for this slot',function() if not busy() then askGear(m,eq,true) end end)
        elseif self.page=='wsmodern' then
            if self.sets then
                local active; for _,v in ipairs(self.sets) do if m.chosen==v.num then active=v; break end end
                if active then local set=active; row(a,'Quick setup: '..set.name,'Edit weapon skills in the assigned set; other rules stay intact',function() openSet(m,set,'wsmodern',true) end)
                elseif m.chosen==0 then row(a,'Using default job rules','Choose a saved set or open the full editor to copy a stock set',function() if not busy() then self:close(); if ctx.external then ctx.external('/gambits show '..m.slot) end end end) end
            end
            draftRows('wsmodern')
            row(a,'Create weapon skill rule set','Advanced: new set with only weapon skills; add other job rules before assigning',function() if not busy() then newDraft(m,m.job..' weapon skills'); quickStart('rules') end end)
            for _,v in ipairs(self.sets or {}) do local set=v; row(a,'Edit: '..set.name,(m.chosen==set.num and 'ASSIGNED / ' or '')..tostring(set.rules or '?')..' rules',function() if not busy() then local parked=savedDraft(m,set.num); if parked then resumeDraft(parked,'wsmodern') else self.setChoice=set; self.draft=nil; self.catalog=nil; self.rulesOrigin='wsmodern'; view('rules'); askRuleSet(m,set.num) end end end) end
            row(a,'Preferred weapon skills','Ordered list for Best available (up to six)',function() if not busy() then self.pref=nil; view('wspref'); askPref(m) end end)
            row(a,'Refresh rule sets','Read saved rules for this job',function() if not busy() then askSets(m,true) end end)
            row(a,'Advanced: full Gambits editor','Original editor: gear sets, roles and more',function() if not busy() then self:close(); ctx.external('/gambits show '..m.slot) end end)
        elseif self.page=='wsquick' then
            local q=self.quickWS
            if q and q.source==self.draft then
                local modes={chain='Open & close with fallback',plain='Use whenever TP is ready',open='Open skillchains only',close='Close skillchains only'}
                row(a,'Combat strategy',modes[q.mode],function() view('wsquickmode') end)
                row(a,'Weapon skill',q.skill=='BEST' and 'Best available' or displayName(q.skill),function() if not busy() then view('wsquickskill'); if not self.ws or not self.ws.list or self.ws.key~=memberKey(m) or self.ws.job~=m.job then self.ws={}; askWS(m,'wsl') end end end)
                row(a,'Minimum TP',tostring(q.tp)..' TP',function() self.quickTP='tp'; view('wsquicktp') end)
                if q.mode=='chain' then row(a,'Fallback TP',tostring(q.fallback)..' TP (when no chain is ready)',function() self.quickTP='fallback'; view('wsquicktp') end) end
                row(a,'Existing weapon skill rules',q.replace and 'Replace simple TP / chain rules only' or 'Keep all existing rules; add new ones',function() q.replace=not q.replace end)
                row(a,'Review & add rules',tostring(#quickRows(q))..' new rules; no server change yet',function() if not busy() then self.confirm={quick=true,label=q.replace and 'Replace simple weapon skill rules? Other and advanced rules stay.' or 'Add these weapon skill rules to the draft?'}; self.selected=1 end end)
            end
        elseif self.page=='wsquickmode' then
            local q=self.quickWS; if q then for _,v in ipairs({{'chain','Open & close','Coordinate chains; fallback spends TP without a partner'},{'plain','Independent','Use selected skill whenever enough TP'},{'open','Opener','Wait for a ready skillchain partner'},{'close','Closer','Wait for an open skillchain'}}) do local mode,label,detail=v[1],v[2],v[3]; row(a,label,detail,function() q.mode=mode; view('wsquick') end) end end
        elseif self.page=='wsquicktp' then
            local q=self.quickWS; if q then local field=self.quickTP or 'tp'; for n=1000,3000,250 do local tp=n; if field~='fallback' or tp>=q.tp then row(a,tp..' TP',q[field]==tp and 'CURRENT' or 'Choose this threshold',function() q[field]=tp; if q.fallback<q.tp then q.fallback=q.tp end; view('wsquick') end) end end end
        elseif self.page=='wsquickskill' then
            local q=self.quickWS; if q then local function choose(code) q.skill=code; view('wsquick') end
                row(a,'Best available','Let Forever choose the skill',function() if not busy() then choose('BEST') end end)
                for _,v in ipairs(self.ws and self.ws.list or {}) do local code=v.code; row(a,v.name,'Use this learned weapon skill',function() if not busy() then choose(code) end end) end
                row(a,'Refresh available skills','Call the member if their skills are unavailable',function() if not busy() then self.ws={}; askWS(m,'wsl') end end)
            end
        elseif self.page=='wstemplate' then
            row(a,'Open + close + fallback','Close at 1000, open with partner, spend at 1500',function() addWSRules('chain') end)
            row(a,'Independent weapon skill','Best available at 1000 TP',function() addWSRules('plain') end)
            row(a,'Close skillchain','Wait for an open chain at 1000 TP',function() addWSRules('close') end)
            row(a,'Open skillchain','Wait for a ready partner at 1000 TP',function() addWSRules('open') end)
        elseif self.page=='wspref' or self.page=='wpadd' or self.page=='wpedit' then
            local p=self.pref; local w=self.ws
            if p and p.key==memberKey(m) and p.job==m.job then
                local function change(ids) if not busy() then self.confirm={pref=ids,label='Save ordered preferred weapon skills?'}; self.selected=1 end end
                local function copy() local a={}; for i,v in ipairs(p.ids) do a[i]=v end; return a end
                if self.page=='wspref' then
                    for i,id in ipairs(p.ids) do local n=i; row(a,string.format('%02d  %s',i,displayName(p.names[id])),'Edit priority or remove',function() self.prefIndex=n; view('wpedit') end) end
                    if #p.ids<6 then row(a,'Add preferred weapon skill','Choose from skills the member can use',function() if not busy() then view('wpadd'); self.ws={}; askWS(m,'wsl') end end) end
                    row(a,'Refresh preferred list',p.engine and 'Server stored list' or 'Server engine reports disabled',function() if not busy() then askPref(m) end end)
                    if #p.ids>0 then row(a,'Clear preference list','Best may choose any usable weapon skill',function() change({}) end) end
                elseif self.page=='wpadd' then
                    local seen={}; for _,id in ipairs(p.ids) do seen[id]=true end
                    for _,v in ipairs(w and w.list or {}) do local id=v.id; if not seen[id] then row(a,v.name,'Append to preference list',function() local ids=copy(); ids[#ids+1]=id; change(ids) end) end end
                    row(a,'Refresh available skills','Summon member if no skills are returned',function() if not busy() then askWS(m,'wsl') end end)
                elseif self.page=='wpedit' then
                    local i=self.prefIndex; if p.ids[i] then
                        if i>1 then row(a,'Move earlier','Higher preference',function() local ids=copy(); ids[i],ids[i-1]=ids[i-1],ids[i]; change(ids) end) end
                        if i<#p.ids then row(a,'Move later','Lower preference',function() local ids=copy(); ids[i],ids[i+1]=ids[i+1],ids[i]; change(ids) end) end
                        row(a,'Remove preferred skill',displayName(p.names[p.ids[i]]),function() local ids=copy(); table.remove(ids,i); change(ids) end)
                    end
                end
            else row(a,'Refresh preferred list','Read list from Forever',function() if not busy() then askPref(m) end end) end
        elseif self.page=='gambits' then
            if self.sets then for _,v in ipairs(self.sets) do if m.chosen==v.num then local set=v; row(a,'Edit active rules: '..set.name,'Currently assigned to this member',function() openSet(m,set,'gambits',false) end); break end end end
            draftRows('gambits')
            row(a,'Create rule set','Start a new set for '..m.job,function() if not busy() then newDraft(m,'New '..m.job..' set') end end)
            if self.sets then
                for _,v in ipairs(self.sets) do local set=v; row(a,set.name~='' and set.name or ('Rule Set '..set.num),(m.chosen==set.num and 'ASSIGNED   /   ' or '')..tostring(set.rules or '?')..' rules',function() if not busy() then self.setChoice=set; view('set'); end end) end
                row(a,'Default / stock job rules',m.chosen==0 and 'ASSIGNED' or 'Remove custom assignment',function() beginChange('Restore default rules for '..m.name,'/say !squad ruleset '..m.slot..' off',{read='mates',field='chosen',want=0}) end)
            end
            row(a,'Refresh saved rulesets','Reads saved sets only; drafts stay in Gambits',function() if not busy() then askSets(m,true) end end)
            row(a,'Advanced: full Gambits editor','Original editor: all native rule options',function() if not busy() then self:close(); ctx.external('/gambits show '..m.slot) end end)
        elseif self.page=='rulepreset' then
            local d=self.draft; local c=self.catalog
            if editable(d) and not d.uncertain and #d.rules<32 then
                local function insert(wire) if not busy() then d.rules[#d.rules+1]=wire; d.dirty=true; self.editIndex=#d.rules; view('rule'); say('Rule added to draft. Adjust it, then save the set.') end end
                local function has(kind,name) for _,v in ipairs(c and c[kind] or {}) do if v==name or v:match('^([^:]+):')==name then return true end end end
                row(a,'Weapon skills','Guided TP and skillchain setup',function() quickStart('rulepreset') end)
                if c and c.key==memberKey(m) and c.job==m.job then
                    if has('f','CURE') then row(a,'Heal lowest HP ally','Cure when ally HP falls below 50%',function() insert('1,PARTY_LOWEST_HPP,HPP_LT,50,,,f,CURE,') end) end
                    if has('j','PROVOKE') then row(a,'Provoke enemy','Use Provoke when not highest enmity',function() insert('1,TARGET,NOT_HAS_TOP_ENMITY,,,,j,PROVOKE,') end) end
                else row(a,'Load job actions','Show relevant presets for this member',function() if not busy() then askCatalog(m) end end) end
                row(a,'Custom rule','Choose action, target and conditions yourself',addRule)
            end
        elseif self.page=='set' then
            local set=self.setChoice
            if set then
                row(a,savedDraft(m,set.num) and 'Resume unsaved rules' or 'Edit rules', 'Open a controller-editable draft',function() if not busy() then local parked=savedDraft(m,set.num); if parked then resumeDraft(parked,'set') else self.copyRequested=nil; self.draft=nil; self.catalog=nil; self.rulesOrigin='set'; view('rules'); askRuleSet(m,set.num) end end end)
                row(a,'Quick weapon skill setup','Add or revise TP and skillchain rules',function() openSet(m,set,'set',true) end)
                row(a,'Copy rule set','Create a separate unsaved copy',function() if not busy() then self.copyRequested=true; self.draft=nil; self.catalog=nil; self.rulesOrigin='gambits'; view('rules'); askRuleSet(m,set.num) end end)
                row(a,'Assign to '..m.name,'Use this saved ruleset',function() beginChange('Assign saved set '..set.name..' to '..m.name,'/say !squad ruleset '..m.slot..' '..set.num,{read='mates',field='chosen',want=set.num}) end)
                if m.chosen==set.num and m.out then row(a,'Apply assigned set','Reapply the saved configuration to this member',function() beginChange('Apply settings to '..m.name,'/say !squad reapply '..m.slot,{read='mates',field='apply'}) end) end
            end
        elseif self.page=='rules' then
            local d=self.draft
            if d then
                if editable(d) then
                    if d.dirty then row(a,d.num==0 and 'Save new rule set' or 'Save changes','Store draft on Forever; assignment is separate',function() if not busy() and not d.uncertain then self.confirm={save=true,label=d.num==0 and ('Create '..d.name) or ('Save '..d.name..' (affects all users of this set)')}; self.selected=1 end end)
                    elseif d.num>0 and not d.uncertain then
                        row(a,'Assign to '..m.name,m.chosen==d.num and 'Already assigned' or 'Choose this saved set for the member',function() if m.chosen~=d.num then beginChange('Assign '..d.name..' to '..m.name,'/say !squad ruleset '..m.slot..' '..d.num,{read='mates',field='chosen',want=d.num}) else say('Already assigned. Apply if needed.') end end)
                        if m.chosen==d.num and m.out then row(a,'Apply assigned set','Use these saved rules in gameplay',function() beginChange('Apply settings to '..m.name,'/say !squad reapply '..m.slot,{read='mates',field='apply'}) end) end
                    end
                    if #d.rules<32 then row(a,'Add rule: quick setup','Guided actions or a custom rule',function() if not busy() then view('rulepreset') end end) end
                    row(a,'Quick weapon skill setup','Choose strategy, skill and TP together',function() quickStart('rules') end)
                end
                for i,v in ipairs(d.rules) do local index=i; local f=csv(v); row(a,string.format('%02d  %s  %s',i,f[1]=='1' and 'ON' or 'OFF',pretty(f[8]~='' and f[8] or f[7])),pretty(f[2])..' / '..pretty(f[3])..' '..(f[4] or ''),function() self.editIndex=index; view('rule') end); a[#a].ruleIndex=index end
                if editable(d) then
                    if #d.rules<32 then row(a,'Add rule','Create a new disabled rule',addRule); row(a,'Add weapon skill rules','TP threshold and skillchain presets',function() if not busy() then view('wstemplate') end end) end
                    row(a,'Name / rename',d.name,function() if not busy() then self.nameDraft=d.pendingName or d.name; view('name') end end)
                    if d.num>0 and not d.dirty and not d.uncertain then row(a,'Delete saved rule set','Members using this set return to job rules',function() if not busy() then self.confirm={delete=true,label='Permanently delete '..d.name..'?'}; self.selected=1 end end) end
                    row(a,'Discard draft','Return to saved rules',function() if not busy() then self.confirm={discard=true,label='Discard unsaved changes?'}; self.selected=1 end end)
                end
            elseif self.setChoice then row(a,'Retry loading','Read saved rules again',function() if not busy() then askRuleSet(m,self.setChoice.num) end end) end
        elseif self.page=='name' then
            local n=self.nameDraft or ''
            row(a,'Confirm name',n,function() if not busy() and n:match('%w') and n:match('^[%w %-]+$') and #n<=24 then self.draft.name=n; self.draft.dirty=true; self.draft.pendingName=nil; self.nameDraft=nil; view('rules') else say('Enter 1-24 letters, digits, spaces or hyphens.') end end)
            row(a,'Erase last character',n,function() self.nameDraft=n:sub(1,-2) end)
            row(a,'Clear name',n,function() self.nameDraft='' end)
            if #n<24 then for ch in ('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 -'):gmatch('.') do local c=ch; row(a,c==' ' and '[Space]' or c,'Append to: '..n,function() self.nameDraft=n..c end) end end
        elseif self.page=='ws' or self.page=='wsmode' or self.page=='wstp' or self.page=='wschoice' then
            local w=self.ws; local e=w and w.edit; local d=w and w.data
            local function wsName(id) if id==0 then return 'Best available' end; for _,v in ipairs(w.list or {}) do if v.id==id then return v.name end end; return 'Weapon skill #'..id end
            if self.page=='ws' then
                if e and d then
                    row(a,'Control',e.control==1 and 'Custom' or 'Squad default',function() if not busy() then if e.control==1 or d.engine then setWS('control',1-e.control) else say('Server does not support custom weapon skill settings.') end end end)
                    if e.control==1 then
                        row(a,'Skillchain mode',WS_MODES[e.mode],function() if not busy() then view('wsmode') end end)
                        if e.mode~=2 then row(a,'TP threshold',tostring(e.tp)..' TP',function() if not busy() then view('wstp') end end) end
                        row(a,'Preferred weapon skill',wsName(e.ws),function() if not busy() then view('wschoice'); if d.out and not w.list then askWS(m,'wsl') end end end)
                    end
                    row(a,'Save weapon skill settings',w.dirty and 'Unsaved changes' or 'Store current choices',function() if not busy() then self.confirm={ws='wss',label='Save weapon skill settings for '..m.name..'?'}; self.selected=1 end end)
                    row(a,'Apply weapon skill settings',d.out and 'Use the saved settings now' or 'Summon member first',function() if not busy() and d.out and not w.dirty then self.confirm={ws='wsa',label='Apply saved weapon skills to '..m.name..'?'}; self.selected=1 elseif w.dirty then say('Save the draft first.') end end)
                    row(a,'Reset to squad default','Draft change; save to commit',function() if not busy() then setWS('control',0) end end)
                    if d.usable=='0' then row(a,'Saved weapon skill unavailable','Server uses best available until usable',function() end) end
                end
                row(a,'Refresh weapon skills','Read saved settings from server',function() if not busy() and not (w and w.dirty) then self.ws=nil; askWS(m,'wsg') else say('Save or discard draft before refreshing.') end end)
                row(a,'Discard weapon skill draft','Return to member commands',function() if not busy() then self.confirm={wsdiscard=true,label='Discard weapon skill changes?'}; self.selected=1 end end)
            elseif e and d and self.page=='wsmode' then
                for i,v in ipairs(WS_MODES) do local mode=i; row(a,v,({'Start chains when a closer is ready','Close an open chain from 1000 TP','Close or open depending on chain state','Use at your TP threshold'})[i],function() if not busy() then setWS('mode',mode); view('ws') end end) end
            elseif e and d and self.page=='wstp' then
                for _,v in ipairs(WS_TPS) do local tp=v; row(a,tp..' TP',e.tp==tp and 'SELECTED' or 'Set threshold',function() if not busy() then setWS('tp',tp); view('ws') end end) end
            elseif e and d and self.page=='wschoice' then
                row(a,'Best available','Let the server choose',function() if not busy() then setWS('ws',0); view('ws') end end)
                for _,v in ipairs(w.list or {}) do local item=v; row(a,item.name,e.ws==item.id and 'SELECTED' or 'Available weapon skill',function() if not busy() then setWS('ws',item.id); view('ws') end end) end
                if not d.out then row(a,'Summon member to load skills','Saved choice is retained',function() end) end
            end
        elseif self.page=='rule' then
            local d=self.draft; local i=self.editIndex; local r=d and d.rules[i]; local f=r and csv(r) or {}
            if r then
                row(a,'Action: '..pretty(f[8]~='' and f[8] or f[7]),'Target: '..pretty(f[2]),function() end)
                if editable(d) then
                    row(a,'Change action',pretty(f[8]),function() if not busy() then view('actiontype') end end)
                    row(a,'Change target',pretty(f[2]),function() if not busy() then view('target'); if not self.catalog then askCatalog(m) end end end)
                    if f[7]=='w' or f[7]=='k' then row(a,'Choose weapon skill',displayName(f[8]),function() if not busy() then self.actionKind=f[7]; self.wsRuleReturn='rule'; view('wsrulechoice'); self.ws={}; askWS(m,'wsl') end end) end
                    for _,pos in ipairs(#f>=16 and {3,5,12,14} or {3,5}) do local k=pos; local ordinal=({[3]=1,[5]=2,[12]=3,[14]=4})[k]; row(a,'Condition '..ordinal,conditionLabel(f[k],f[k+1]),function() if not busy() then self.conditionField=k; view('condition'); if not self.catalog then askCatalog(m) end end end) end
                    for _,k in ipairs({4,6,13,15}) do local pos=k; local cond=f[pos-1] or ''; if cond:match('^[HM]PP_[LG][TE]') or cond:match('^TP_[LG][TE]') then
                        if tonumber(f[pos]) then row(a,'Threshold: '..pretty(cond),'Current: '..f[pos],function() self.numberField=pos; self.numberMin=0; self.numberStep=cond:match('^TP') and 100 or 5; self.numberMax=cond:match('^TP') and 3000 or 100; view('number') end) end
                    end end
                    row(a,f[1]=='1' and 'Disable rule' or 'Enable rule','Toggle without deleting',function() editRule(i,function(q) q[1]=q[1]=='1' and '0' or '1' end) end)
                    if #f<16 then row(a,'Add advanced conditions','Unlock conditions 3 and 4 in this draft',function() editRule(i,function(q) while #q<16 do q[#q+1]='' end end) end) end
                    row(a,'Move earlier','Higher priority',function() if not busy() and i>1 then d.rules[i],d.rules[i-1]=d.rules[i-1],d.rules[i]; self.editIndex=i-1; d.dirty=true end end)
                    row(a,'Move later','Lower priority',function() if not busy() and i<#d.rules then d.rules[i],d.rules[i+1]=d.rules[i+1],d.rules[i]; self.editIndex=i+1; d.dirty=true end end)
                    row(a,'Duplicate rule','New disabled copy, with a fresh identity',function() if not busy() and #d.rules<32 then local q=csv(d.rules[i]); q[1]='0'; if #q>=11 then q[11]='' end; table.insert(d.rules,i+1,table.concat(q,',')); d.dirty=true; self.editIndex=i+1; say('New draft rule created; edit and enable it.') end end)
                    row(a,'Retry delay' , (f[9] or '')~='' and f[9]..' seconds' or 'Default',function() self.numberField=9; self.numberMin=0; self.numberStep=5; self.numberMax=3600; view('number') end)
                    if #f>=10 then row(a,'Minimum level', (f[10] or '')~='' and f[10] or 'Any',function() self.numberField=10; self.numberMin=0; self.numberStep=1; self.numberMax=75; view('number') end) end
                    if #f>=16 then for _,flag in ipairs({{'w','Wake to act'},{'o','Out of combat'},{'e','Refresh early'}}) do local code,label=flag[1],flag[2]; row(a,label,(f[16] or ''):find(code,1,true) and 'Enabled' or 'Disabled',function() editRule(i,function(q) local old=q[16] or ''; local v=''; for c in ('woe'):gmatch('.') do if (c==code)~=(old:find(c,1,true)~=nil) then v=v..c end end; q[16]=v end) end) end end
                    row(a,'Remove rule','Delete from draft only',function() if not busy() then self.confirm={remove=i,label='Remove rule '..i..' from draft?'}; self.selected=1 end end)
                end
            end
        elseif self.page=='wsrulechoice' then
            local function choose(code) editRule(self.editIndex,function(q) if q[7]=='f' and q[8]=='' and q[2]=='PARTY' and q[3]=='HPP_LT' and q[4]=='50' then q[3]='TP_GTE'; q[4]='1000' end; q[7]=self.actionKind or 'w'; q[8]=code; if q[2]~='SELF' and q[2]~='TARGET' then q[2]='SELF' end; if q[7]=='k' then q[2]='SELF' end end); view('rule') end
            row(a,'Best available','Use the best skill for the current chain',function() if not busy() then choose('BEST') end end)
            for _,v in ipairs(self.ws and self.ws.list or {}) do local code=v.code; row(a,v.name,'Use this specific weapon skill',function() if not busy() then choose(code) end end) end
            row(a,'Refresh available skills','Summon member first if list is empty',function() if not busy() then askWS(m,'wsl') end end)
        elseif self.page=='target' or self.page=='condition' or self.page=='actiontype' or self.page=='actionlist' then
            local cat=self.catalog; local idx=self.editIndex
            if self.page=='actiontype' then
                row(a,'Weapon skill','Best or a specific learned skill',function() if not busy() then self.actionKind='w'; self.wsRuleReturn='actiontype'; view('wsrulechoice'); self.ws={}; askWS(m,'wsl') end end)
                if m.job=='THF' or m.sub=='THF' then row(a,'Sneak + Trick Attack, then WS','Combined weapon skill action',function() if not busy() then self.actionKind='k'; self.wsRuleReturn='actiontype'; view('wsrulechoice'); self.ws={}; askWS(m,'wsl') end end) end
                if cat and cat.key==memberKey(m) and cat.job==m.job then
                    for _,v in ipairs({{'s','Spells'},{'j','Job abilities'},{'f','Spell families'}}) do local kind,label=v[1],v[2]; row(a,label,'Choose from available actions',function() self.actionKind=kind; view('actionlist') end) end
                else row(a,'Load spell and ability choices','Read the server catalog',function() if not busy() then askCatalog(m) end end) end
            elseif cat and cat.key==memberKey(m) and cat.job==m.job then
                if self.page=='target' then for _,v in ipairs(cat.t) do local target=v; row(a,pretty(target),'Use this server-provided target',function() editRule(idx,function(q) q[2]=target end); view('rule') end) end
                elseif self.page=='condition' then
                    local pos=self.conditionField or 3
                    if pos~=3 then row(a,'Remove this and following conditions','Earlier conditions stay unchanged',function() editRule(idx,function(q) for _,k in ipairs({5,12,14}) do if k>=pos and #q>=k+1 then q[k]=''; q[k+1]='' end end end); view('rule') end) end
                    for _,v in ipairs(cat.c) do local key,kind,lo,hi=v:match('^([^:]+):([^:]+):?(%d*):?(%d*)$'); if key and (kind=='n' or kind=='r') then local k=key; local n=kind=='r' and tonumber(lo) or nil; row(a,displayName(k),kind=='n' and 'No argument' or 'Adjust numeric value after selection',function() editRule(idx,function(q) local suffix=(q[pos] or ''):match('(%.[SETP]?O?)$'); q[pos]=k..(suffix or ''); q[pos+1]=n and tostring(n) or '' end); if n then self.numberField=pos+1; self.numberMin=n; self.numberMax=tonumber(hi) or n; self.numberStep=1; view('number') else view('rule') end end) end end
                elseif self.page=='actionlist' then local k=self.actionKind; for _,v in ipairs(cat[k] or {}) do local name,level=v:match('^([%w_]+):?(%d*)s?$'); if name then row(a,pretty(name),level~='' and ('Lv.'..level) or 'Spell family',function() editRule(idx,function(q) q[7]=k; q[8]=name end); view('rule') end) end end end
            else row(a,'Load choices','Ask Forever for supported targets, conditions and actions',function() if not busy() then askCatalog(m) end end) end
        elseif self.page=='number' then
            local d=self.draft; local i=self.editIndex; local f=d and d.rules[i] and csv(d.rules[i]) or {}; local k=self.numberField; local v=tonumber(f[k]) or 0
            row(a,'Done', 'Keep '..tostring(v)..' and return to the rule',function() view('rule') end)
            for _,delta in ipairs({-self.numberStep*10,-self.numberStep,self.numberStep,self.numberStep*10}) do local step=delta; local n=math.max(self.numberMin or 0,math.min(self.numberMax,v+step)); row(a,(step>0 and '+' or '')..step..'  ->  '..n,'Current value: '..v,function() editRule(i,function(q) while #q<k do q[#q+1]='' end; q[k]=tostring(n) end) end) end
        elseif self.page=='settings' then
            local o=self.options
            if o and o.key==memberKey(m) then
                local groups={{field='range',verb='range',title='Combat distance',cap='range7',choices={{'auto','By job',0},{'melee','Melee',1},{'close','Close / 6 yalms',4,'range7'},{'near','Near / 10 yalms',5,'range7'},{'mid','Mid / 15 yalms',2},{'long','Long / 18 yalms',6,'range7'},{'far','Far / 20 yalms',3}}},{field='atk',verb='autoattack',title='Normal attacks',cap='autoattack',choices={{'auto','By job',0},{'on','On',1},{'off','Off',2}}},{field='pos',verb='position',title='Combat position',cap='matepos',choices={{'normal','Normal',0},{'behind','Behind enemy',1},{'ta','Trick Attack partner',2},{'withyou','With you',3,'withyou'},{'tank','Behind tank',4,'behindtank'}}},{field='rf',verb='restfight',title='Rest in battle',cap='restfight',choices={{'off','Off',0},{'20','MP below 20%',20},{'30','MP below 30%',30},{'40','MP below 40%',40},{'50','MP below 50%',50},{'60','MP below 60%',60}}}}
                for _,v in ipairs(groups) do local group=v; if o.caps[group.cap] or o.values[group.field]~=nil then
                    local current='Not reported'; for _,c in ipairs(group.choices) do if c[3]==o.values[group.field] then current=c[2] end end
                    row(a,group.title,current,function() self.settingGroup=group; view('setting') end)
                end end
            end
            row(a,'Refresh settings','Read the server settings',function() if not busy() then askOptions(m) end end)
            row(a,'More squad settings','Open original Squads window',function() if not busy() then self:close(); ctx.external('/sq on') end end)
        elseif self.page=='setting' then
            local g=self.settingGroup; if g and self.options then for _,v in ipairs(g.choices) do local c=v; if not c[4] or self.options.caps[c[4]] then row(a,c[2],self.options.values[g.field]==c[3] and 'CURRENT' or 'Select this setting',function() beginChange(g.title..': '..c[2],'/say !squad '..g.verb..' '..m.slot..' '..c[1],{read='options',field=g.field,want=c[3]}) end) end end end
        elseif self.page=='jobs' then
            if d and d.key==memberKey(m) then
                row(a,'Main job',m.job or '',function() view('mainjob') end)
                row(a,'Support job',m.sub or '',function() view('subjob') end)
            end
            row(a,'Refresh unlocked jobs','Read member sheet',function() if not busy() then askSheet(m,true) end end)
        elseif self.page=='mainjob' or self.page=='subjob' then
            local main=self.page=='mainjob'; if d and d.key==memberKey(m) then for _,v in ipairs(d.jobs) do local j=v; row(a,j.job,((main and m.job or m.sub)==j.job and 'CURRENT / ' or '')..'Unlocked Lv.'..j.level,function() beginChange('Change '..(main and 'main' or 'support')..' job to '..j.job,'/say !squad '..(main and 'job ' or 'sub ')..m.slot..' '..j.job,{read='mates',field=main and 'job' or 'sub',want=j.job}) end) end end
        end
        if self.page~='hub' and (not a[#a] or a[#a].label~='Back') then row(a,'Back','Return to previous screen',function() self:back() end) end
        return a
    end
    function B:back()
        if self.page=='xijourney' and self.xij then return self.xij.input('back',self,view) end
        if self.page=='journalguildhome' then if self.guildOrigin then view(self.guildOrigin); self.guildOrigin=nil else self:close() end; return end
        if self.page=='coliseum' and self.xic then self.xic.input('back',self,view);return end
        if self.page=="journalhunts" then view("journalguildhome"); return end
        if self.page=='progression' then local p=progRead(); if not p or p.page=='home' then progSend('close'); view('system') else self.progressWait=p.token; progSend('back') end; return end
        if self.confirm then self.confirm=nil; self.selected=1; return end
        if self.tactical then
            if self.page=='tactical' then self:close(); return end
            self.hubRead=nil; abandonRequests(); self.campRefresh=nil
            if self.page=='campvalue' or self.page=='camplevels' or self.page=='campopener' or self.page=='campspell' then view('camp'); if not self.camp then askCamp() end
            else view('tactical') end
            return
        end
        if self.page=='journalrefread' then journalBack(self.refKind=='notes' and 'journalreference' or 'journalrefgroup'); return end
        if self.page=='journalrefgroup' then journalBack('journalreference'); return end
        if self.page=='journalreference' then journalBack('journalhome'); return end
        if self.page=='journalhome' then self:close(); return end
        if self.page=='journallist' then journalBack('journalhome'); return end
        if self.page=='journalstep' then journalBack('journaldetail'); return end
        if self.page=='journaldetail' then journalBack('journallist'); return end
        if self.page=='system' then self:close(); return end
        if self.page=='interface' and self.systemOrigin then self.systemOrigin=nil; view('system'); return end
        if self.page=='hub' then self:close(); return end
        self.hubRead=nil
        if self.page=='members' then view('hub'); return end
        if self.page=='adventuretools' or self.page=='interface' then local from=self.page; view('hub'); self.selected=from=='adventuretools' and 7 or 8; return end
        if self.page=='fieldguide' or self.page=='readiness' then view('adventuretools'); return end
        if self.page=='fielddetail' then view('fieldguide'); return end
        if self.page=='interfacewidth' then view(self.uiParent or 'interface'); return end
        if self.page=='cfg_reset' then view(self.cfgParent or 'interface'); return end
        if self.page:match('^cfg_') or self.page=='echocontrols' then view('interface'); return end
        if self.page=='campformationmove' then view('campformation'); return end
        local unverified=abandonRequests()
        self.copyRequested=nil; self.quickAfterLoad=nil
        if self.page=='partyroles' then self.roleDraft=nil; self.roleData=nil; view('hub'); self.selected=3
        elseif self.page=='roleedit' then self.roleDraft=nil; view('partyroles'); if unverified then self.roleData=nil; askRoles() end
        elseif self.page=='camplevels' then view('camp')
        elseif self.page=='campformation' or self.page=='camppresets' or self.page=='camp' or self.page=='campgroup' then local from=self.page; self.campRefresh=nil; view('hub'); self.selected=({camp=2,campgroup=4,camppresets=5,campformation=6})[from]; if not busy() then askMates() end
        elseif self.page=='campcombat' or self.page=='campbehavior' then local from=self.page; self.campRefresh=nil; view('campgroup'); self.selected=from=='campcombat' and 3 or 4
        elseif self.page:match('^camp') then view('camp'); if not self.campRefresh and not self.camp then askCamp() end
        elseif self.page=='wsquickmode' or self.page=='wsquicktp' or self.page=='wsquickskill' then view('wsquick')
        elseif self.page=='wsquick' then self.quickWS=nil; view(self.quickReturn or 'rules')
        elseif self.page=='rulepreset' then view('rules')
        elseif self.page=='wstemplate' then view('rules')
        elseif self.page=='wsrulechoice' then view(self.wsRuleReturn or 'rule')
        elseif self.page=='wpadd' or self.page=='wpedit' then view('wspref')
        elseif self.page=='wspref' then view('wsmodern')
        elseif self.page=='wsmodern' then view('member')
        elseif self.page=='name' then if self.draft then self.draft.pendingName=self.nameDraft~=self.draft.name and self.nameDraft or nil end; self.nameDraft=nil; view('rules'); say('Name entry kept locally; confirm it when ready.')
        elseif self.page=='wsmode' or self.page=='wstp' or self.page=='wschoice' then view('ws')
        elseif self.page=='ws' then view('member')
        elseif self.page=='actionlist' then view('actiontype')
        elseif self.page=='target' or self.page=='condition' or self.page=='actiontype' or self.page=='number' then view('rule')
        elseif self.page=='rule' then view('rules')
        elseif self.page=='rules' then local origin=self.rulesOrigin or (self.setChoice and 'set' or 'gambits'); if origin=='set' and not self.setChoice then origin='gambits' end; local keep=self.draft and (self.draft.dirty or self.draft.uncertain or self.draft.pendingName~=nil); parkDraft(); view(origin); if keep then say(unverified and 'Draft parked; verify interrupted server change before retrying.' or 'Draft parked. Resume anytime this session.') end
        elseif self.page=='set' then view('gambits')
        elseif self.page=='setting' then view('settings')
        elseif self.page=='gear' then view('equipment')
        elseif self.page=='mainjob' or self.page=='subjob' then view('jobs')
        elseif self.page=='member' then local slot=self.mate and self.mate.slot; self.mate=nil; view('members'); for i,m in ipairs(self.mates) do if m.slot==slot then self.selected=i; break end end
        else view('member') end
    end
    function B:input(action)
        if self.active and self.page=='xijourney' and self.xij then return self.xij.input(action,self,view) end
        if self.active and self.page=='journalhunts' and action=='back' and self.xih and not self.xih.confirm and not self.xih.previousTab then view('journalguildhome'); return true end
        if self.active and self.page=='coliseum' and self.xic then return self.xic.input(action,self,view) end
        if self.active and self.page=="journalhunts" and self.xih then self.xih.input(action,self,view); return true end
        if not self.active then
            if action=='open' then return self:open() end
            if action=='journal' then return self:openJournal() end
            if action=='ledger' and self.enabled and ready() and ctx.external then ctx.external('/xecho summary'); return true end
            if action=='lore' and self.enabled and ready() and ctx.external then ctx.external('/chronicle lore compendium'); return true end
            return false
        end
        if self.page=='equipment' and not self.confirm and (action=='ledger' or action=='lore') then
            if busy() then return true end
            local m=liveMate(); for i,v in ipairs(self.mates) do if m and memberKey(v)==memberKey(m) then
                local nextMate=self.mates[((i-1+(action=='ledger' and -1 or 1))%#self.mates)+1]
                self.mate=nextMate; self.sheet=nil; self.items=nil; self.options=nil; self.sets=nil; self.setChoice=nil; self.catalog=nil; self.ws=nil; self.pref=nil; self.quickWS=nil; view('equipment'); askSheet(nextMate); break
            end end; return true
        end
        if action=='journal' or action=='lore' or action=='ledger' then return true end
        if action=='open' then self:close(); return true end
        if action=='back' then self:back(); return true end
        local rows=self:rows(); if #rows==0 then return true end
        if (self.page=='interface' or self.page:match('^cfg_') or self.page=='echocontrols') and (action=='left' or action=='right') and rows[self.selected] and rows[self.selected].adjust then rows[self.selected].adjust(action=='left' and -1 or 1); return true end
        if self.page=='progression' and (action=='left' or action=='right') and self.selected==1 and self.progressData and (self.progressData.page=='level' or self.progressData.page=='gil') then progSend('adjust '..action); return true end
        if self.page=='campvalue' and (action=='left' or action=='right') then self.selected=math.max(1,math.min(#rows,self.selected+(action=='left' and -1 or 1))); return true end
        if self.page=='camplevels' and self.levelDraft and (action=='left' or action=='right') and self.selected<=2 then
            local g=self.levelDraft; local delta=action=='left' and -1 or 1
            if self.selected==1 then g.low=math.max(-30,math.min(0,g.high,g.low+delta)) else g.high=math.max(-10,g.low,math.min(10,g.high+delta)) end
            return true
        end
        if self.page=='equipment' and not self.confirm and #rows==18 then
            if action=='left' then self.selected=math.max(1,self.selected-1); return true end
            if action=='right' then self.selected=math.min(#rows,self.selected+1); return true end
            if action=='up' then self.selected=math.max(1,self.selected-4); return true end
            if action=='down' then self.selected=math.min(#rows,self.selected+4); return true end
        end
        if action=='up' then self.selected=((self.selected-2)%#rows)+1
        elseif action=='down' then self.selected=(self.selected%#rows)+1
        elseif action=='left' then self.selected=math.max(1,self.selected-(self.visibleRows or 5))
        elseif action=='right' then self.selected=math.min(#rows,self.selected+(self.visibleRows or 5))
        elseif action=='ok' then self.selected=math.max(1,math.min(#rows,self.selected)); rows[self.selected].action(); if self.tactical and self.confirm and (self.confirm.group or self.confirm.campglobal) then local confirmRows=self:rows(); if confirmRows[2] then confirmRows[2].action() end end end
        return true
    end
    -- Consume only recognized button events while our menu owns them, including their releases.
    function B:button(kind,e)
        if e.injected then return end
        local id=tonumber(e.button); local state=tonumber(e.state); if not id or state==nil then return end
        local key=kind..':'..id; local action,pressed; local wasBlocked=e.blocked
        if kind=='x' then action=({[0]='up',[1]='down',[2]='left',[3]='right',[12]='ok',[13]='back',[14]='journal',[15]='open',[8]='ledger',[9]='lore',[4]='back'})[id]; pressed=state==1
        elseif id==32 then action=({[0]='up',[9000]='right',[18000]='down',[27000]='left'})[state]; pressed=action~=nil
        else action=({[48]='journal',[49]=self.swap and 'back' or 'ok',[50]=self.swap and 'ok' or 'back',[51]='open',[52]='ledger',[53]='lore',[57]='back'})[id]; pressed=state==128 end
        local directional=action=='up' or action=='down' or action=='left' or action=='right'
        local function arm()
            if directional and self.active then local at=t(); self.navHold={key=key,action=action,start=at,next=at+.32,page=self.page} end
        end
        if self.navHold and self.navHold.key==key and (not pressed or self.navHold.action~=action) then self.navHold=nil end
        if kind=='d' and id==32 then
            if self.active or self.captured[key] then e.blocked=true; self.captured[key]=pressed end
            if self.active and action and self.down[key]~=action then self:input(action); arm() end
            self.down[key]=action; return
        end
        if not action then
            -- While the management page owns the pad, keep sticks, shoulders and unmapped controls
            -- out of the underlying native menu as well. Outside this page they pass through unchanged.
            if self.active then e.blocked=true end
            return
        end
        if not pressed then if self.captured[key] then e.blocked=true; self.captured[key]=nil end; self.down[key]=nil; return end
        if self.captured[key] then e.blocked=true; return end
        if self.down[key] or (wasBlocked and not self.active) then return end; self.down[key]=true
        if self.active and self.tactical and kind=='x' and id==8 then
            self:close(); e.blocked=true; self.captured[key]=true; return
        end
        if not self.active and kind=='x' and id==8 and not e.blocked and self.enabled and ctx.fieldShortcut and ctx.fieldShortcut(kind) then
            if self:openTactical() then e.blocked=true; self.captured[key]=true; return end
        end
        if self.active and self.tactical and action=='open' then e.blocked=true; self.captured[key]=true; return end
        if self.active or ((action=='open' or action=='journal' or action=='lore' or action=='ledger') and not e.blocked and self.enabled and ready()) then
            e.blocked=true; self.captured[key]=true; self:input(action); arm()
        end
    end
    -- Compact field hint uses the same lower-left anchor as the expanded menu.
    function B:drawTacticalHint(g,key,label)
        local rect,text,fit,C=g.rect,g.text,g.fit,g.C
        local x,y,w,h=18,g.hh-61,335,33
        local kw=key=='TACTICAL' and 100 or 139
        rect(x,y,w,h,{.025,.039,.057,.91},4); rect(x,y,2,h,C.teal,1); rect(x+5,y+1,w-10,1,C.line)
        rect(x+7,y+4,kw,h-8,{.12,.25,.28,1},3)
        text(x+12,y+4,key,fit(key,kw-10,20,15),C.teal)
        text(x+kw+15,y+4,label,fit(label,w-kw-23,20,15),C.text)
    end
    function B:drawTactical(g)
        local rect,text,fit,C=g.rect,g.text,g.fit,g.C
        local rows=self:rows(); self.selected=math.max(1,math.min(math.max(#rows,1),self.selected))
        local x,w=20,492; local rh=41; local visible=math.min(8,math.max(1,math.floor((g.hh-205)/rh)),math.max(1,#rows)); self.visibleRows=visible
        if self.selected<self.scroll then self.scroll=self.selected elseif self.selected>=self.scroll+visible then self.scroll=self.selected-visible+1 end
        self.scroll=math.max(1,math.min(self.scroll,math.max(1,#rows-visible+1)))
        if g.battle then visible=math.min(visible,6); self.visibleRows=visible; if self.selected>=self.scroll+visible then self.scroll=self.selected-visible+1 end; self.scroll=math.max(1,math.min(self.scroll,math.max(1,#rows-visible+1))) end
        local h=170+rh*visible; local y=g.hh-h-28; if g.battle then x=math.floor(((g.ww or 1280)-w)/2); y=math.max(8,math.min(222,g.hh-h-12)) end
        local function label(xx,yy,v,span,size,col)
            v=tostring(v or ''); local n=fit(v,span,size,13); if #v*n*.62>span then v=v:sub(1,math.max(1,math.floor(span/(n*.62))-3))..'...' end; text(xx,yy,v,n,col)
        end
        rect(x-3,y+3,w+6,h+2,{0,0,0,.34},8); rect(x,y,w,h,C.gold,7); rect(x+1,y+1,w-2,h-2,C.bg,6); rect(x+4,y+4,w-8,h-8,C.panel,5)
        for j=0,9 do local v=j/9; rect(x+6,y+5+j*6,w-12,6,{.10-.047*v,.19-.09*v,.23-.105*v,1}) end
        rect(x+7,y+68,w-14,1,C.gold); rect(x+8,y+6,28,2,C.teal); rect(x+w-36,y+6,28,2,C.teal)
        rect(x+7,y+h-8,28,1,C.gold); rect(x+w-35,y+h-8,28,1,C.gold)
        local titles={tactical='TACTICAL COMMANDS',camppuller='SELECT PULLER',campenemy='PULL TARGETS',camp='CAMP ORDERS',campgroup='CALL / DISMISS',campcombat='COMBAT ORDERS',campbehavior='SQUAD BEHAVIOR',campvalue='ADJUST SETTING',camplevels='ENEMY LEVEL RANGE',campopener='PULL OPENER',campspell='OPENER SPELL'}
        label(x+12,y+14,self.confirm and 'CONFIRM ORDER' or (titles[self.page] or 'SQUAD COMMANDS'),w-82,24,C.gold); label(x+w-60,y+15,tostring(self.selected)..'/'..tostring(#rows),48,15,C.dim)
        local c=self.camp; local st=c and (c.on and (c.paused and 'Camp paused' or 'Camp active') or 'Camp off') or 'Camp status not read'; if c then local puller=c.botPuller or (c.puller==0 and 'Manual' or ('Puller '..tostring(c.puller))); for _,mate in ipairs(self.mates) do if c.puller==mate.slot and not c.botPuller then puller=mate.name end end; st=st..' | '..puller end
        label(x+12,y+43,st,w-24,18,c and c.on and (c.paused and C.gold or C.teal) or C.dim)
        for i=self.scroll,math.min(#rows,self.scroll+visible-1) do local yy=y+76+(i-self.scroll)*rh; local selected=i==self.selected; local active=rows[i].active; rect(x+8,yy,w-16,rh-2,selected and {.13,.37,.40,1} or (active and {.10,.24,.19,1} or (i%2==0 and {.065,.13,.18,1} or {.08,.155,.20,1})),3); if selected then rect(x+8,yy,3,rh-2,C.gold); rect(x+12,yy+rh-3,w-24,1,C.teal); label(x+17,yy+6,'>',18,22,C.gold) end; icon(rect,x+39,yy+10,rows[i],self.page,C.teal,2.5); label(x+62,yy+5,rows[i].label,w-125,25,selected and C.gold or C.text); if active then label(x+w-57,yy+8,'ON',42,18,{.52,1,.66,1}) end end
        local bottom=y+76+visible*rh; rect(x+9,bottom+2,w-18,1,C.line); label(x+12,bottom+7,rows[self.selected] and rows[self.selected].detail or '',w-24,21,C.text); label(x+12,bottom+34,(self.request or self.queued) and 'Waiting / queued...' or (self.notice or ''),w-24,18,C.dim)
        rect(x+8,bottom+57,w-16,32,{.04,.09,.12,1},4); label(x+16,bottom+62,(self.page=='camplevels' and 'Left/Right Adjust / A Apply' or (self.page=='campenemy' and 'A Toggle' or 'A Select'))..'   /   B Back   /   LB Close',w-32,21,C.teal)
    end
    function B:draw(g)
        if self.page=='xijourney' and self.xij then return self.xij.draw(g,self) end
        if self.page=='coliseum' and self.xic then return self.xic.draw(g,self) end
        if self.page=="journalhunts" and self.xih then return self.xih.draw(g) end
        local rect,text,fit,diamond,corner,portrait,C=g.rect,g.text,g.fit,g.diamond,g.corner,g.portrait,g.C
        local width,hh=g.width,g.hh; local rows=self:rows(); self.selected=math.max(1,math.min(math.max(#rows,1),self.selected)); local journalPage=self.page:match("^journal")~=nil; local current=not journalPage and liveMate() or nil
        local function bound(x,y,value,span,size,min,col)
            value=tostring(value or ''); local n=fit(value,span,size,min)
            if #value*n*.62>span then local count=math.max(1,math.floor(span/(n*.62))-3); while count>0 and value:byte(count+1) and value:byte(count+1)>=128 and value:byte(count+1)<192 do count=count-1 end; value=value:sub(1,count)..'...' end
            text(x,y,value,n,col)
        end
        local function wrapped(value,span,size)
            value=tostring(value or ''); local max=math.max(8,math.floor(span/(size*.62))); local out={}; local rest=value
            while #rest>max and #out<8 do
                local cut; for pos in rest:sub(1,max):gmatch('()%s') do cut=pos end
                cut=(cut and cut>max*.35) and cut or max+1
                while cut>1 and rest:byte(cut) and rest:byte(cut)>=128 and rest:byte(cut)<192 do cut=cut-1 end; local head=rest:sub(1,cut-1); out[#out+1]=head; rest=rest:sub(cut):gsub('^%s+','')
            end
            out[#out+1]=rest; return out
        end
        if self.page=='equipment' and not self.confirm and current and self.sheet and self.sheet.key==memberKey(current) and #rows==18 and width>=480 and hh>=450 then
            local d=self.sheet; local x=24; local w=width-48; local live
            for _,p in ipairs(g.people or {}) do if same(p.name,current.name) then live=p; break end end
            rect(0,0,width,hh,C.bg); rect(12,12,width-24,hh-24,C.panel,6); rect(12,12,width-24,2,C.gold)
            bound(x,24,'CHARACTER / EQUIPMENT',w,24,16,C.gold)
            if live then portrait(x,55,58,70,live) end
            local tx=live and x+70 or x
            bound(tx,55,current.name,w-(tx-x),28,18,C.text)
            bound(tx,85,(current.job or '?')..' Lv.'..tostring(current.level or '?')..' / '..(current.sub or '-')..' Lv.'..tostring(current.sublevel or '?'),w-(tx-x),20,14,C.dim)
            bound(tx,108,live and ('HP '..tostring(live.hp or '-')..'   MP '..tostring(live.mp or '-')..'   TP '..tostring(live.tp or '-')) or 'Not currently in party',w-(tx-x),19,13,C.teal)
            local top=139; local cellH=math.min(64,math.floor((hh-top-150)/4)); local cw=(w-12)/4
            for i=1,16 do
                local xx=x+((i-1)%4)*(cw+4); local yy=top+math.floor((i-1)/4)*cellH; local sel=self.selected==i
                rect(xx,yy,cw,cellH-4,sel and {.12,.27,.30,1} or C.card,4); if sel then rect(xx,yy,3,cellH-4,C.gold) end
                icon(rect,xx+6,yy+5,rows[i],'equipment',C.teal,2)
                bound(xx+22,yy+3,rows[i].label,cw-25,17,11,sel and C.gold or C.dim)
                bound(xx+6,yy+21,rows[i].detail,cw-12,18,12,C.text)
            end
            local y=top+4*cellH+4; local r=self.selected
            if r<=16 then local item=d.eq[r-1]; bound(x,y,rows[r].label..' / '..rows[r].detail,w,21,14,C.gold)
                local detail=item and item.id and item.id>0 and itemDetails(item.id) or 'No equipped item details'
                for j,line in ipairs(wrapped(detail,w,16)) do if j<=3 then bound(x,y+23+(j-1)*17,line,w,16,12,C.text) end end
            else bound(x,y,rows[r].label,w,22,14,C.gold); bound(x,y+24,rows[r].detail,w,18,12,C.text) end
            bound(x,hh-54,'17 Refresh gear / 18 Advanced gear',w,16,12,C.dim)
            bound(x,hh-33,'D-PAD Move / A Select / B Back / Lore-Ledger: switch member',w,16,11,C.teal)
            return
        end
        if self.page=='progression' then
            local gold=C.gold; local dim=C.dim; local x=24; local w=width-48; local p=self.progressData
            rect(0,0,width,hh,C.bg); rect(12,12,width-24,hh-24,C.panel,6)
            for j=0,7 do local v=j/7; rect(14,14+j*6,width-28,6,{.085-.026*v,.145-.045*v,.175-.045*v,1}) end
            rect(12,12,width-24,2,C.gold); rect(12,12,3,hh-24,C.teal)
            corner(24,24,1,1,24,gold); corner(width-24,24,-1,1,24,gold)
            diamond(x+22,43,15,C.teal,C.gold); bound(x+48,24,'STREAMLINED PROGRESSION',w-60,34,23,gold)
            bound(x+12,68,(p and (p.name..'  /  '..p.page:upper()..'  /  '..p.count..' PENDING') or 'Connecting'),w-24,24,18,C.teal)
            local y=108; local footer=hh-55; local rh=62; local visible=math.max(1,math.floor((footer-y)/rh)); self.visibleRows=visible
            if self.selected<self.scroll then self.scroll=self.selected elseif self.selected>=self.scroll+visible then self.scroll=self.selected-visible+1 end
            self.scroll=math.max(1,math.min(self.scroll,math.max(1,#rows-visible+1)))
            for i=self.scroll,math.min(#rows,self.scroll+visible-1) do local q=rows[i]; local yy=y+(i-self.scroll)*rh; local sel=i==self.selected
                rect(x,yy,w,rh-4,sel and {.12,.27,.30,1} or C.card,4)
                for j=0,4 do local v=j/4; rect(x+5,yy+2+j*((rh-9)/5),w-10,(rh-9)/5,sel and {.15-.05*v,.32-.09*v,.34-.08*v,1} or {.080-.022*v,.115-.027*v,.145-.025*v,1}) end
                rect(x+5,yy+rh-6,w-10,1,sel and gold or C.line); if sel then rect(x,yy,4,rh-4,C.teal); rect(x+4,yy+1,w-8,1,gold); corner(x+w-4,yy+4,-1,1,10,gold) end
                diamond(x+26,yy+30,15,C.panel,C.teal); icon(rect,x+17,yy+21,q,self.page,C.teal,3)
                bound(x+53,yy+4,q.label,w-70,28,19,sel and gold or C.text); bound(x+53,yy+32,q.detail,w-70,21,15,q.detail:match("^PENDING") and gold or dim)
            end
            if #rows>visible then local th=visible*rh-4; local h=math.max(12,th*visible/#rows); rect(width-19,y,3,th,C.track,1); rect(width-19,y+(th-h)*(self.scroll-1)/math.max(1,#rows-visible),3,h,C.teal,1) end
            rect(x,footer,w,42,C.panel,4); rect(x,footer,w,1,gold); bound(x,footer+10,(p and (p.page=='level' or p.page=='gil')) and 'LEFT / RIGHT Adjust   |   A Select   |   B Back' or (self.swap and 'D-PAD Browse / Circle Select / Cross Back' or 'D-PAD Browse / A Select / B Back'),w-100,21,15,C.teal); bound(x+w-95,footer+10,self.selected..' / '..#rows,95,22,16,dim); return
        end
        if journalPage then
            local gold={.94,.77,.45,1}; local teal={.59,.83,.79,1}; local dim={.67,.72,.75,1}; local x=24; local w=width-48
            rect(0,0,width,hh,{.035,.038,.052,1}); rect(12,12,width-24,hh-24,{.075,.065,.065,1},8)
            rect(18,18,width-36,hh-36,{.045,.052,.069,1},6)
            corner(24,24,1,1,24,gold); corner(width-24,24,-1,1,24,gold); corner(24,hh-24,1,-1,24,gold); corner(width-24,hh-24,-1,-1,24,gold)
            rect(x+12,92,w-24,1,gold); diamond(x+22,55,19,{.23,.17,.10,1},gold); icon(rect,x+12,45,{label='Guide'},'journalhome',gold,3)
            bound(x+56,28,self.page=='journalguildhome' and 'ADVENTURERS GUILD' or 'ADVENTURE JOURNAL',w-70,38,24,gold)
            bound(x+56,67,'VANA’DIEL  •  THE ADVENTURER’S RECORD',w-55,18,14,teal)
            local r=self.journalItem; local detail=(self.page=='journaldetail' or self.page=='journalstep') and r
            local y=110; local footer=hh-58; local rh=60; local left=w; local panelX
            if self.page:match('^journalref') then
                local titles={camps='EXPEDITION PLANNER',guide='ADVENTURER HANDBOOK',notes='PERSONAL NOTEBOOK'}; local accents={camps={.55,.78,.43,1},guide={.65,.76,.96,1},notes={.86,.64,.48,1}}; teal=accents[self.refKind] or teal; rect(x,y,w,48,{.12,.13,.14,1},5); bound(x+12,y+8,titles[self.refKind] or 'REFERENCE',w-24,28,20,teal); y=y+58; if self.page=='journalrefread' or (self.page=='journalrefgroup' and self.refKind=='guide') then rh=48 end
            elseif detail then
                rect(x,y,w,math.min(190,hh*.31),{.105,.095,.085,1},7); rect(x,y,3,math.min(190,hh*.31),gold)
                bound(x+16,y+10,r[4],w-32,31,20,gold)
                local d=self.questDetails or {}; local done=0; for _,s in ipairs(d) do if s[4]=='done' then done=done+1 end end
                bound(x+16,y+45,r[1]:upper()..' / '..r[7]:upper()..' / '..done..' OF '..#d..' CHECKED (PERSONAL)',w-32,17,14,teal)
                rect(x+16,y+66,w-32,3,{.20,.22,.25,1}); if #d>0 then rect(x+16,y+66,(w-32)*done/#d,3,teal) end
                local yy=y+76; local st=self.page=='journalstep' and self.questStep; local description=st and st[3] or r[6]; for _,line in ipairs(wrapped(description,w-32,19)) do if yy+22>y+math.min(190,hh*.31)-32 then break end; bound(x+16,yy,line,w-32,23,19,C.text); yy=yy+24 end
                local dest=tonumber(st and st[5] or r[8]); local zn='Location not verified'; if dest and dest>0 then local ok,v=pcall(function() return AshitaCore:GetResourceManager():GetString('zones.names',dest) end); if ok and v then zn=tostring(v) end end
                bound(x+16,y+math.min(190,hh*.31)-30,zn..(r[13]~='' and '  /  '..r[13] or ''),w-32,20,15,teal)
                y=y+math.min(190,hh*.31)+12
            elseif self.page=='journalhome' then
                local active,near=0,0; for _,q in ipairs(self.journalRows or {}) do if q[7]=='active' then active=active+1 else near=near+1 end end
                rect(x,y,w*.49,65,{.12,.10,.085,1},6); rect(x+w*.51,y,w*.49,65,{.12,.10,.085,1},6)
                bound(x+12,y+7,tostring(active)..' ACTIVE',w*.49-24,27,18,gold); bound(x+12,y+36,'Continue your adventure',w*.49-24,17,13,dim)
                bound(x+w*.51+12,y+7,tostring(near)..' NEARBY',w*.49-24,27,18,teal); bound(x+w*.51+12,y+36,'Discover new quests',w*.49-24,17,13,dim); y=y+77
            else
                bound(x,y,({active='ACTIVE OBJECTIVES',mission='STORY & MISSIONS',quest='SIDE QUESTS',available='NEARBY DISCOVERY'})[self.journalFilter] or 'QUESTS',w,23,17,teal); y=y+35
            end
            local cols=1
            local gap=10; local cw=(w-gap*(cols-1))/cols
            local bands=math.max(1,math.floor((footer-y-6)/rh)); local visible=bands*cols; self.visibleRows=visible
            if self.selected<self.scroll then self.scroll=self.selected elseif self.selected>=self.scroll+visible then self.scroll=self.selected-visible+1 end
            self.scroll=math.floor((math.max(1,self.scroll)-1)/cols)*cols+1
            local maxStart=math.max(1,(math.ceil(#rows/cols)-bands)*cols+1); self.scroll=math.min(self.scroll,maxStart)
            for i=self.scroll,math.min(#rows,self.scroll+visible-1) do
                local q=rows[i]; local offset=i-self.scroll; local yy=y+math.floor(offset/cols)*rh; local xx=x+(offset%cols)*(cw+gap); local sel=i==self.selected
                local done=q.label:match('^Completed')~=nil; local col=done and {.52,.79,.58,1} or (sel and gold or teal)
                rect(xx,yy,cw,rh-6,sel and {.22,.17,.105,1} or {.085,.092,.112,1},5)
                rect(xx+1,yy+1,cw-2,1,sel and gold or {.24,.23,.23,1}); if sel then rect(xx,yy,3,rh-6,gold); rect(xx+3,yy+rh-7,cw-6,1,gold) end
                diamond(xx+23,yy+28,15,{.12,.13,.15,1},col); icon(rect,xx+14,yy+19,q,self.page,col,3)
                if rh==48 then local lines=wrapped(q.label,cw-66,16); for j=1,math.min(2,#lines) do bound(xx+48,yy+3+(j-1)*18,lines[j],cw-66,18,15,C.text) end else bound(xx+48,yy+4,q.label,cw-66,28,20,sel and gold or C.text); bound(xx+48,yy+33,q.detail,cw-64,21,16,dim) end
            end
            if #rows>visible then local track=math.max(1,footer-y-8); local thumb=math.max(12,track*visible/#rows); rect(x+w-3,y,3,track,C.track,1); rect(x+w-3,y+(track-thumb)*(self.scroll-1)/math.max(1,#rows-visible),3,thumb,teal,1) end
            rect(x,footer,w,1,gold); bound(x,footer+9,'D-PAD Browse   /   A Select   /   B Back',w-80,21,15,teal); bound(x+w-75,footer+9,self.selected..' / '..#rows,75,18,13,dim)
            return
        end
        rect(0,0,width,hh,C.bg); rect(12,12,width-24,hh-24,C.panel,6)
        for j=0,7 do local v=j/7; rect(14,14+j*6,width-28,6,{.085-.026*v,.145-.045*v,.175-.045*v,1}) end
        rect(12,12,width-24,2,C.gold); rect(12,12,3,hh-24,C.teal)
        corner(19,19,1,1,20,C.gold); corner(width-20,hh-20,-1,-1,20,C.gold)
        diamond(39,39,15,C.teal,C.gold)
        bound(63,21,journalPage and "VANA'DIEL  /  JOURNAL" or (self.page=='system' or self.page=='interface' or self.page=='interfacewidth' or self.page:match('^cfg_') or self.page=='echocontrols') and "VANA'DIEL  /  SYSTEM" or "VANA'DIEL  /  SQUAD",width-245,30,17,C.gold)
        local count=0; for _,entry in ipairs(self.parked) do if entry.owner==self.owner then count=count+1 end end; local state=dirty() and 'UNSAVED DRAFT' or (count>0 and (count..' PARKED DRAFT'..(count==1 and '' or 'S')) or (journalPage and 'QUEST LOG' or 'ADVENTURE MENU')); rect(width-188,24,161,43,{.035,.075,.095,1},4); rect(width-188,24,2,43,dirty() and C.gold or C.teal); bound(width-177,30,state,150,17,12,dirty() and C.gold or C.teal)
        local title=({system='System settings',journalhome='Adventure Journal',journallist='Quest objectives',journaldetail='Objective details',campformation='Party call order',campformationmove='Move member',adventuretools='Adventure tools',fieldguide='Monster field guide',fielddetail='Monster information',readiness='Weapon skill readiness',interface='Add-on settings',cfg_display='Display & target HUD',cfg_party='Party HUD',cfg_map='Atlas main map & theme',cfg_mini='Atlas minimap',cfg_tactical='Tactical & controller',cfg_other='Other add-ons',cfg_reset='Restore category defaults',echocontrols='Echo settings',interfacewidth='Adjust display setting',hub='Squad management',members='Squad members',campgroup='Squad commands',campcombat='Combat orders',campbehavior='Squad behavior',camppresets='Party presets',partyroles='Party roles',roleedit='Assign roles',camp='Camp management',camppuller='Choose puller',campenemy='Choose enemies',campvalue='Adjust camp setting',camplevels='Enemy level range',campopener='Pull opener',campspell='Choose opener spell',member='Member commands',equipment='Equipment',gear='Choose equipment',gambits='Gambits / Rule sets',rulepreset='Add a rule',wsquick='Weapon skill setup',wsquickmode='Combat strategy',wsquicktp='Choose TP threshold',wsquickskill='Choose weapon skill',jobs='Job selection',mainjob='Main job',subjob='Support job',set='Saved Gambit set',rules='Gambit rules',rule='Edit rule',number='Adjust value',settings='Character settings',setting='Choose setting',target='Select target',condition='Select condition',actiontype='Select action type',actionlist='Select action',name='Name rule set',wsmodern='Weapon skill rules',wstemplate='Weapon skill presets',wspref='Preferred weapon skills',wpadd='Add preferred skill',wpedit='Change skill priority',wsrulechoice='Choose weapon skill',ws='Weapon skill settings',wsmode='Skillchain mode',wstp='TP threshold',wschoice='Select weapon skill'})[self.page] or self.page
        local selected=current; if self.page=='members' and not self.confirm then selected=self.mates[self.selected] end
        local x=27; local rw=width-54; local hy=72; local headerH=98
        rect(x,hy,rw,headerH,C.card,5); for j=0,9 do local v=j/9; rect(x+3,hy+3+j*9,rw-6,9,{.09-.035*v,.15-.06*v,.18-.065*v,1}) end; rect(x,hy,3,headerH,C.teal); rect(x+3,hy,rw-6,1,C.gold); rect(x+5,hy+headerH-2,rw-10,1,C.line)
        local live; if selected then for _,p in ipairs(g.people) do if same(p.name,selected.name) then live=p; break end end end
        local tx=x+14
        if live then portrait(x+8,hy+5,70,87,live); corner(x+8,hy+5,1,1,12,C.gold); corner(x+78,hy+92,-1,-1,12,C.gold); tx=x+90 end
        local right=width-30; local infoW=math.max(110,math.min(235,rw*.28)); local ix=right-infoW; local leftW=math.max(50,ix-tx-10)
        bound(tx,hy+7,self.confirm and 'Confirm change' or title,leftW,29,19,C.gold)
        if selected then
            bound(tx,hy+39,selected.name,leftW,30,19,C.text)
            local jobs=(selected.job or '?')..' Lv.'..tostring(selected.level or '?')..' / '..(selected.sub or '-')
            bound(tx,hy+71,jobs,leftW,22,15,C.dim)
            bound(ix,hy+11,selected.out and 'IN PARTY' or 'AWAY',infoW-10,21,14,C.teal)
            if live then
                bound(ix,hy+38,'HP '..tostring(live.hp or '-')..'   MP '..tostring(live.mp or '-'),infoW-10,23,15,C.text)
                local ex=live.exp; if ex and ex.needed and ex.needed>0 then bound(ix,hy+66,'EXP '..ex.cur..' / '..ex.needed,infoW-10,21,14,C.gold) end
            elseif self.page=='gambits' then bound(ix,hy+42,'Set '..(selected.chosen==0 and 'Default' or ('#'..selected.chosen)),infoW-10,21,14,C.gold) end
        else bound(tx,hy+49,(self.page=='roleedit' and self.roleDraft and self.roleData and self.roleData.byWho[self.roleDraft.who] and self.roleData.byWho[self.roleDraft.who].name) or (self.page=='partyroles' and 'Choose a character to configure') or self.page:match('^camp') and (self.camp and (self.camp.on and ('Camp / '..displayName(self.camp.state or 'active')) or 'No active camp') or 'Reading camp settings...') or (self.page=='hub' and 'Choose a management category') or (self.page=='members' and 'Select a squad member') or (journalPage and 'Quests, missions and exploration' or 'Choose an option'),rw-25,24,17,C.text) end
        local y=hy+headerH+12; local rh=(self.page=='gear' and 100 or self.page=='equipment' and 78) or ((self.page=='hub' or self.page=='members' or self.page=='system' or self.page=='interface' or self.page=='member') and 62 or (journalPage and 62 or 74)); local footer=hh-88; local visible=math.max(1,math.floor((footer-y-8)/rh)); self.visibleRows=visible
        if self.selected<self.scroll then self.scroll=self.selected elseif self.selected>=self.scroll+visible then self.scroll=self.selected-visible+1 end
        self.scroll=math.max(1,math.min(self.scroll,math.max(1,#rows-visible+1)))
        for i=self.scroll,math.min(#rows,self.scroll+visible-1) do
            local r=rows[i]; local yy=y+(i-self.scroll)*rh; local sel=i==self.selected
            rect(x,yy,rw,rh-4,sel and {.12,.27,.30,1} or (i%2==0 and C.card or {.06,.085,.113,1}),4)
            for j=0,4 do local v=j/4; rect(x+5,yy+2+j*((rh-9)/5),rw-10,(rh-9)/5,sel and {.15-.05*v,.32-.09*v,.34-.08*v,1} or {.080-.022*v,.115-.027*v,.145-.025*v,1}) end; rect(x+5,yy+rh-6,rw-10,1,sel and C.gold or C.line); if not sel then rect(x+5,yy+1,rw-10,1,{.16,.24,.28,1}) end
            if sel then rect(x,yy,4,rh-4,C.teal); rect(x+4,yy+1,rw-8,1,C.gold); diamond(x+16,yy+16,7,C.teal,C.gold); corner(x+rw-4,yy+4,-1,1,10,C.gold) end
            local label,detail=r.label,r.detail; local active=r.active
            -- Presentation only: keep the rule wire data and action callbacks untouched.
            if self.page=='rules' and not self.confirm and self.draft and r.ruleIndex and self.draft.rules[r.ruleIndex] then
                local f=csv(self.draft.rules[r.ruleIndex]); active=f[1]=='1';
                local action=(f[7]=='w' and 'WS: ' or f[7]=='k' and 'SATA + WS: ' or '')..(f[8]=='BEST' and 'Best available' or displayName(f[8]~='' and f[8] or f[7])); label=string.format('%02d  %s  %s',r.ruleIndex,f[1]=='1' and 'ON' or 'OFF',action);
                local targetNames={SELF='Self',TARGET='Enemy',PARTY='Party',PARTY_LOWEST_HPP='Lowest HP ally',ENEMY_ADD='Additional enemy'};
                detail=(targetNames[f[2]] or displayName(f[2]))..'  /  '..conditionLabel(f[3],f[4]);
                local extra=0; for _,k in ipairs({5,12,14}) do if f[k] and f[k]~='' then extra=extra+1 end end
                if extra>0 then detail=detail..'  + '..extra..' condition'..(extra==1 and '' or 's') end
            end
            -- Keep the primary row large, with a slightly stronger equipment value line.
            if not self.confirm and self.page=='equipment' and label:find('[LOCKED]',1,true) then active=false end
            icon(rect,x+29,yy+9,r,self.page,C.teal,3); if active then rect(x+rw-61,yy+5,53,24,{.10,.30,.20,1},3); bound(x+rw-56,yy+7,'ON',44,18,13,{.60,1,.70,1}); rect(x+5,yy+rh-6,rw-10,2,{.35,.75,.45,1}) end; bound(x+52,yy+3,label,rw-120,29,20,sel and C.gold or C.text)
            local detailSize=(self.page=='equipment' and not self.confirm) and 22 or 20; local parts=rh<74 and {detail} or wrapped(detail,rw-48,detailSize)
            for j,v in ipairs(parts) do if j<=math.floor((rh-30)/19) then bound(x+29,yy+30+(j-1)*19,v,rw-48,detailSize,16,sel and C.text or C.dim) end end
        end
        -- Page position and scroll track keep long gear/rule lists oriented.
        if #rows>visible then
            local th=visible*rh-4; local h=math.max(12,th*visible/#rows); local offset=(th-h)*(self.scroll-1)/math.max(1,#rows-visible)
            rect(width-21,y,3,th,C.track,1); rect(width-21,y+offset,3,h,C.teal,1)
        end
        bound(width-177,47,string.format('%d / %d',#rows>0 and self.selected or 0,#rows),150,16,12,C.dim)
        rect(x,footer,width-54,74,{.035,.060,.082,1},4); rect(x,footer,width-54,1,C.gold); rect(x+5,footer+44,rw-10,1,C.line); rect(x+5,footer+49,3,19,C.teal)
        local msg=(self.request or self.queued) and 'Awaiting reply from the server...' or self.notice
        if self.confirm then msg='Review the change above, then confirm or cancel.' end
        if msg and msg~='' then local lines=wrapped(msg,rw-22,20); for j,v in ipairs(lines) do if j<=2 then bound(x+10,footer+4+(j-1)*19,v,rw-22,20,15,C.gold) end end end
        local hint=self.swap and 'D-PAD Move  /  Circle Select  /  Cross Back  /  Menu Close' or 'D-PAD Move  /  A Select  /  B Back  /  Menu Close'
        bound(x+10,footer+48,hint,rw-20,23,15,C.teal)
    end
    return B
end
return M
