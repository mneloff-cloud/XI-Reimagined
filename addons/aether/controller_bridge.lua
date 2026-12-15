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
    local subject={S='Self: ',E='Enemy: ',T='Target: ',P='Party: '};
    local prefix=suffix and (subject[suffix:sub(1,1)] or '') or '';
    local stat,cmp=base:match('^([HMT]P[P]?)_([LG]TE?)$');
    local names={HPP='HP',MPP='MP',TP='TP'}; local ops={LT='below',LTE='at or below',GT='above',GTE='at or above'};
    if names[stat] and ops[cmp] and tonumber(arg) then return prefix..names[stat]..' '..ops[cmp]..' '..arg..(stat=='TP' and '' or '%') end
    if base=='MOD_LT' then local mod,num=arg:match('^(%u+)%.(%d+)$'); if mod=='UTSUSEMI' or mod=='BLINK' then return prefix..(mod=='UTSUSEMI' and 'Utsusemi shadows' or 'Blink images')..' below '..num end end
    local labels={ALWAYS='Always',NOT_HAS_TOP_ENMITY='Not highest enmity',HAS_TOP_ENMITY='Has highest enmity',STATUS='Has effect',NOT_STATUS='Missing effect',ERASABLE='Has erasable effect',NOT_IN_MELEE_REACH='Outside melee range'};
    return prefix..(labels[base] or displayName(base))..(arg~='' and (' '..displayName(arg)) or '');
end
local function integer(s,lo,hi) local n=tonumber(s); if n and n%1==0 and n>=lo and n<=hi then return n end end
local function same(a,b) return type(a)=='string' and type(b)=='string' and a:lower()==b:lower() end
local function clean(s) return tostring(s or ''):gsub('[%c]',''):sub(1,120) end
local function memberKey(m) return m and (tostring(m.id)..':'..m.name) end
function M.new(ctx)
    local B={active=false,page='members',selected=1,scroll=1,mates={},owner=nil,request=nil,queued=nil,lastSend=-1000,lastChat=-1000,nonce=0,down={},captured={},enabled=true,swap=false,notice='',pending=nil,section=nil,sheet=nil,items=nil,sets=nil,confirm=nil,mate=nil,eq=nil}
    local function t() return ctx.now() end
    local function log(s) if ctx.log then ctx.log('Command Deck: '..tostring(s)) end end
    local function say(s) B.notice=s; log(s) end
    local function view(page) B.page=page; B.selected=1; B.scroll=1; B.confirm=nil end
    local function cancelRequests() B.request=nil; B.queued=nil; B.pending=nil end
    local function dirty() return B.draft and B.draft.dirty end
    function B:close() self.active=false; self.confirm=nil; cancelRequests(); self.mate=nil; self.sheet=nil; self.items=nil; self.sets=nil; self.draft=nil; self.options=nil; self.editIndex=nil end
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
    local function askMates() return gsq('mates','mates',nil,{}) end
    local function askSheet(m) if not m then return end; B.sheet=nil; return request('sheet','/say !squad sheet '..m.slot,{slot=m.slot,name=m.name,key=memberKey(m)}) end
    local function askGear(m,eq) B.items=nil; return request('gear','/say !squad gearlist '..m.slot..' '..eq,{slot=m.slot,eq=eq,rows={},seen={}}) end
    local function askSets(m) B.sets=nil; if validJob[m.job] then return gsq('sets','list',m.job,{job=m.job,key=memberKey(m)}) end; say('This job is not available from the server.') end
    local function askRuleSet(m,num) return gsq('rules','get',tostring(num),{key=memberKey(m),job=m.job,num=num,parts={}}) end
    local function askCatalog(m) B.catalog=nil; return gsq('catalog','catm',m.slot..' jmfs',{key=memberKey(m),job=m.job,lines={}}) end
    local function askOptions(m) B.options=nil; return request('options','/say !squad panel '..m.slot,{slot=m.slot,key=memberKey(m),name=m.name,job=m.job,values={},caps={}}) end
    local function busy() return B.request~=nil or B.queued~=nil or B.pending~=nil end
    local function liveMate() if B.mate then for _,m in ipairs(B.mates) do if memberKey(m)==memberKey(B.mate) and m.slot==B.mate.slot then return m end end end end
    local function verifyPending(kind,data)
        local p=B.pending; if not p then return end
        if p.read~=kind then return end
        B.pending=nil
        local m=liveMate()
        if p.read=='mates' then
            local found; for _,v in ipairs(B.mates) do if memberKey(v)==p.key and v.slot==p.slot then found=v end end
            local yes=found and ((p.field=='chosen' and found.chosen==p.want) or (p.field=='out' and found.out==p.want) or (p.field=='job' and found.job==p.want) or (p.field=='sub' and found.sub==p.want))
            if p.field=='apply' then say('Apply requested; server now reports '..(found and found.live or 'no member')..'.')
            elseif yes then say('Confirmed by the server: '..p.label..'.') else say('Change not confirmed. Refresh before trying again.') end
        elseif p.read=='options' then
            if data and data.key==p.key and data.values[p.field]==p.want then say('Confirmed by server: '..p.label) else say('Setting not confirmed; refresh before retrying.') end
        elseif p.read=='sheet' then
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
        local m=liveMate(); if not c or not m or memberKey(m)~=c.key or m.slot~=c.slot or m.job~=c.job or not ctx.ready() then say('Member or game state changed. Nothing sent.'); return end
        local p=c.info; p.key=c.key; p.slot=c.slot; p.label=c.label
        if request('change',c.cmd,{pending=p}) then say('Queued: '..c.label) end
    end
    local function editable(d)
        if not d or d.flags~='o' or not d.rev or d.rev=='' or d.rev=='-' then return false end
        if #d.rules<1 or #d.rules>32 then return false end
        for _,r in ipairs(d.rules) do local f=csv(r); if not r:match('^[%w_%.%-,]+$') or (f[1]~='1' and f[1]~='0') or (#f<8 or (#f>11 and #f~=16 and #f~=17)) then return false end end
        return true
    end
    local function editRule(i,fn)
        local d=B.draft; if busy() or not editable(d) or not d.rules[i] then return end
        local f=csv(d.rules[i]); fn(f); d.rules[i]=table.concat(f,','); d.dirty=true; say('Draft changed. Save explicitly to commit.')
    end
    local function startSave()
        local d=B.draft; local m=liveMate(); if d and d.uncertain then say('Previous save outcome unknown. Reload before saving again.'); return end; if busy() or not editable(d) or not dirty() or not m or memberKey(m)~=d.key or m.job~=d.job then return end
        local on=false; for _,r in ipairs(d.rules) do if r:sub(1,1)=='1' then on=true end end
        if not on then say('Keep at least one rule enabled.'); return end
        local header=table.concat({d.num,d.rev,d.job,#d.rules,(d.name:gsub(' ','_'))},','); local stream=header..';'..table.concat(d.rules,';')
        if #stream>6144 or not stream:match('^[%w_%.%,;%-]+$') then say('Unsupported data; use the original editor. Draft retained.'); return end
        local token=tokenNext(); local chunkSize=120-#('/say !gsq x '..token..' 64 64 '); local chunks={}
        for i=1,#stream,chunkSize do chunks[#chunks+1]=stream:sub(i,i+chunkSize-1) end
        if #chunks>64 then say('Ruleset is too large to send safely.'); return end
        local meta={token=token,idx=1,chunks=chunks,key=d.key,num=d.num,job=d.job}; B.confirm=nil
        request('save','/say !gsq x '..token..' 1 '..#chunks..' '..chunks[1],meta)
        say('Saving draft. Do not leave the menu until the server replies.')
    end
    function B:open()
        if not self.enabled or not ctx.ready() then return false end
        self.active=true; self.owner=ctx.owner(); self.mates={}; self.mate=nil; self.sheet=nil; self.items=nil; self.sets=nil; self.notice='Reading squad members...'; cancelRequests(); view('members'); askMates(); return true
    end
    function B:tick()
        if not self.active then return end
        if not ctx.ready() or self.owner~=ctx.owner() then self:close(); return end
        local now=t()
        if self.request and now-self.request.sent>15 then if self.request.kind=='save' and self.draft then self.draft.uncertain=true end; self.request=nil; self.pending=nil; say('No complete server reply. Choose Refresh to retry.') end
        if self.queued and now-self.queued.created>25 then if self.queued.kind=='save' and self.draft then self.draft.uncertain=true end; self.queued=nil; self.pending=nil; say('Command expired before sending. Try again.') end
        if self.pending and not self.request and not self.queued and now>=self.pending.due then
            if self.pending.read=='mates' then askMates() elseif self.pending.read=='sheet' then local m=liveMate(); if m then askSheet(m) else self.pending=nil; say('Member no longer available.') end elseif self.pending.read=='options' then local m=liveMate(); if m then askOptions(m) else self.pending=nil end end
        end
        local q=self.queued
        if not q or now-self.lastSend<3 or now-self.lastChat<3 or ctx.typing() then return end
        self.queued=nil; self.lastSend=now
        if not ctx.ready() or self.owner~=ctx.owner() then self:close(); return end
        if q.kind=='change' then
            local m=liveMate(); if not m or memberKey(m)~=q.meta.pending.key or m.slot~=q.meta.pending.slot then say('Member changed. Command cancelled.'); return end
            self.pending=q.meta.pending; self.pending.due=now+3.2
        else self.request=q; q.sent=now end
        local ok,err=pcall(ctx.send,q.cmd)
        if not ok then self.request=nil; self.pending=nil; say('Command failed: '..tostring(err)) end
    end
    function B:chat(command) if type(command)=='string' and command:lower():match('^/say%s') then self.lastChat=t() end end
    function B:text(e)
        if not self.active or not self.request then return end
        local q=self.request; local meta=q.meta
        local v=e.message; if type(v)~='string' or v=='' then v=e.message_modified or '' end
        if type(v)~='string' then return end
        v=v:gsub('[\30\31].',''):gsub('%z',''):gsub('%s+$','')
        if meta.token then
            local a=v:find('GSQ|'..meta.token..'|',1,true); if not a then return end
            local f=split(v:sub(a)); e.blocked=true
            if q.kind=='save' then
                if f[3]=='err' then self.request=nil; if self.draft and f[4]=='stale' then self.draft.uncertain=true end; say('Save refused: '..clean(f[5] or f[4])..'. Draft retained.'); return end
                if f[3]=='ack' and tonumber(f[4])==meta.idx then
                    self.request=nil
                    if meta.idx>=#meta.chunks then if self.draft then self.draft.uncertain=true end; say('Save not confirmed. Reload the set in the original editor before retrying.'); return end
                    meta.idx=meta.idx+1; request('save','/say !gsq x '..meta.token..' '..meta.idx..' '..#meta.chunks..' '..meta.chunks[meta.idx],meta); return
                end
                if f[3]=='ok' and tonumber(f[4])==meta.num and meta.idx==#meta.chunks and self.draft and self.draft.num==meta.num then
                    self.request=nil; self.draft.rev=f[5]; self.draft.dirty=false; say('Saved (server confirmed). Apply configuration to use the new rules.'); return
                end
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
                    cat.key=meta.key; cat.job=meta.job; self.catalog=cat; say('Verified available choices received.'); return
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
                    self.draft=h; say(editable(h) and 'Rules loaded. Changes stay in draft until Save.' or 'Read-only or unsupported set. Use original editor to copy or edit.'); return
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
                    table.sort(meta.rows,function(a,b) return a.slot<b.slot end); self.mates=meta.rows
                    local m=liveMate(); if m then self.mate=m elseif self.mate then self.mate=nil; view('members') end
                    say(#self.mates==0 and 'No squad members reported.' or 'Squad data received.'); verifyPending('mates',self.mates)
                elseif q.kind=='sets' then
                    if liveMate() and memberKey(liveMate())==meta.key and liveMate().job==meta.job then self.sets=meta.rows; say('Saved rulesets received.') end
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
                local num=integer(f[4],1,1000000); if num and f[5]==meta.job and not meta.seen[num] then meta.seen[num]=true; meta.rows[#meta.rows+1]={num=num,name=clean(f[10]),rules=tonumber(f[6])} end
            end
            return
        end
        if q.kind=='sheet' then
            local a=v:find('squadsheet:',1,true); if not a then return end
            local f=split(v:sub(a+11)); e.blocked=true
            if f[1]=='slot' then meta.incoming={slot=tonumber(f[2]),eq={},jobs={}}; return end
            if f[1]=='hdr' then
                if not meta.incoming or meta.incoming.name then meta.incoming={eq={},jobs={}} end
                local d=meta.incoming; d.name=f[2]; d.job=f[3]; d.level=tonumber(f[4]); d.sub=f[5]; d.sublevel=tonumber(f[6]); return
            end
            local d=meta.incoming; if not d then return end
            if f[1]=='eq' then local eq=integer(f[2],0,15); if eq then d.eq[eq]={name=clean(f[4]),id=integer(f[5],0,65535)} end
            elseif f[1]=='job' then if validJob[f[2]] and integer(f[3],1,99) then d.jobs[#d.jobs+1]={job=f[2],level=tonumber(f[3])} end
            elseif f[1]=='exp' then d.exp={cur=tonumber(f[4]),needed=tonumber(f[5])}
            elseif f[1]=='end' then
                meta.incoming=nil
                if not same(d.name,meta.name) or (d.slot and d.slot~=meta.slot) then return end
                self.request=nil; d.key=meta.key; d.slot=meta.slot; self.sheet=d; say('Character sheet received.'); verifyPending('sheet',d)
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
                say('Equipment choices received.');
            end
        end
    end
    local function row(a,label,detail,action) a[#a+1]={label=label,detail=detail or '',action=action} end
    function B:rows()
        local a={}; local m=liveMate(); local d=self.sheet
        if self.confirm then
            row(a,'Cancel','Nothing will be changed.',function() self.confirm=nil; self.selected=1 end)
            row(a,'Confirm change',self.confirm.label,function()
                local c=self.confirm
                if c.save then startSave()
                elseif c.discard then self.confirm=nil; self.draft=nil; askRuleSet(m,self.setChoice.num)
                elseif c.remove then self.confirm=nil; table.remove(self.draft.rules,c.remove); self.draft.dirty=true; view('rules')
                else confirmChange() end
            end); return a
        end
        if self.page=='members' then
            for _,v in ipairs(self.mates) do local mate=v; row(a,mate.name,(mate.job or '?')..' Lv.'..tostring(mate.level or '?')..(mate.out and '   /   In party' or '   /   Away'),function() self.mate=mate; view('member') end) end
            row(a,'Refresh squad','Read the roster from Forever.',function() if not busy() then askMates() end end)
            row(a,'Return to adventure menu','Native game commands',function() self:close() end)
        elseif not m then row(a,'Return to squad','Member unavailable',function() view('members') end)
        elseif self.page=='member' then
            row(a,'Equipment','View equipped pieces and choose gear',function() view('equipment'); if not busy() then askSheet(m) end end)
            row(a,'Gambits','Edit or assign saved rulesets',function() view('gambits'); if not busy() then askSets(m) end end)
            row(a,'Settings','Attack, combat position and rest behavior',function() view('settings'); if not busy() then askOptions(m) end end)
            row(a,'Jobs','Choose an unlocked main or support job',function() view('jobs'); if not busy() then askSheet(m) end end)
            row(a,m.out and 'Dismiss member' or 'Call member',m.out and 'Send this member away' or 'Summon this member',function() beginChange((m.out and 'Dismiss ' or 'Call ')..m.name,'/say !squad '..(m.out and 'dismiss ' or 'call ')..m.slot,{read='mates',field='out',want=not m.out}) end)
            row(a,'Apply configuration','Reapply saved settings to this member (may recall)',function() if m.out then beginChange('Apply settings to '..m.name,'/say !squad reapply '..m.slot,{read='mates',field='apply'}) else say('Call the member to apply saved settings.') end end)
            row(a,'Refresh squad','Verify current jobs and assigned rules',function() if not busy() then askMates() end end)
        elseif self.page=='equipment' then
            if d and d.key==memberKey(m) then for i=0,15 do local eq=i; local item=d.eq[eq]; row(a,SLOT_LABEL[eq+1],item and (item.name~='' and item.name or 'Empty') or 'Not reported',function() if not busy() then self.eq=eq; view('gear'); askGear(m,eq) end end) end end
            row(a,'Refresh equipment','Read the member sheet again',function() if not busy() then askSheet(m) end end)
        elseif self.page=='gear' then
            local eq=self.eq
            if self.items then
                for _,v in ipairs(self.items) do local item=v; row(a,item.name,'Lv.'..tostring(item.level or '?')..'   /   '..SLOT_LABEL[eq+1],function() beginChange('Equip '..item.name..' on '..m.name,'/say !squad equip '..m.slot..' '..item.id..' '..SLOT_KEY[eq+1],{read='sheet',eq=eq,want=item.id}) end) end
                row(a,'Remove equipment','Leave this slot empty',function() beginChange('Remove '..SLOT_LABEL[eq+1]..' from '..m.name,'/say !squad unequip '..m.slot..' '..SLOT_KEY[eq+1],{read='sheet',eq=eq,want=0}) end)
            end
            row(a,'Refresh choices','Request gear allowed for this slot',function() if not busy() then askGear(m,eq) end end)
        elseif self.page=='gambits' then
            if self.sets then
                for _,v in ipairs(self.sets) do local set=v; row(a,set.name~='' and set.name or ('Rule Set '..set.num),(m.chosen==set.num and 'ASSIGNED   /   ' or '')..tostring(set.rules or '?')..' rules',function() if not busy() then self.setChoice=set; view('set'); end end) end
                row(a,'Default / stock job rules',m.chosen==0 and 'ASSIGNED' or 'Remove custom assignment',function() beginChange('Restore default rules for '..m.name,'/say !squad ruleset '..m.slot..' off',{read='mates',field='chosen',want=0}) end)
            end
            row(a,'Refresh saved rulesets','Reads saved sets only; drafts stay in Gambits',function() if not busy() then askSets(m) end end)
            row(a,'Full Gambits editor','Existing editor; mouse/keyboard for rule construction',function() if not busy() then self:close(); ctx.external('/gambits show '..m.slot) end end)
        elseif self.page=='set' then
            local set=self.setChoice
            if set then
                row(a,'Edit rules', 'Open a controller-editable draft',function() if not busy() then self.draft=nil; self.catalog=nil; view('rules'); askRuleSet(m,set.num) end end)
                row(a,'Assign to '..m.name,'Use this saved ruleset',function() beginChange('Assign saved set '..set.name..' to '..m.name,'/say !squad ruleset '..m.slot..' '..set.num,{read='mates',field='chosen',want=set.num}) end)
            end
        elseif self.page=='rules' then
            local d=self.draft
            if d then
                for i,v in ipairs(d.rules) do local index=i; local f=csv(v); row(a,string.format('%02d  %s  %s',i,f[1]=='1' and 'ON' or 'OFF',pretty(f[8]~='' and f[8] or f[7])),pretty(f[2])..' / '..pretty(f[3])..' '..(f[4] or ''),function() self.editIndex=index; view('rule') end) end
                if editable(d) then
                    row(a,'Save changes',d.dirty and 'Commit the draft to Forever' or 'No unsaved changes',function() if dirty() and not busy() then self.confirm={save=true,label='Save changes to '..d.name..' (shared by all users of this set)'}; self.selected=1 end end)
                    row(a,'Discard draft','Return to saved rules',function() if not busy() then self.confirm={discard=true,label='Discard unsaved changes?'}; self.selected=1 end end)
                end
            elseif self.setChoice then row(a,'Retry loading','Read saved rules again',function() if not busy() then askRuleSet(m,self.setChoice.num) end end) end
        elseif self.page=='rule' then
            local d=self.draft; local i=self.editIndex; local r=d and d.rules[i]; local f=r and csv(r) or {}
            if r then
                row(a,'Action: '..pretty(f[8]~='' and f[8] or f[7]),'Target: '..pretty(f[2]),function() end)
                if editable(d) then
                    row(a,f[1]=='1' and 'Disable rule' or 'Enable rule','Toggle without deleting',function() editRule(i,function(q) q[1]=q[1]=='1' and '0' or '1' end) end)
                    row(a,'Move earlier','Higher priority',function() if not busy() and i>1 then d.rules[i],d.rules[i-1]=d.rules[i-1],d.rules[i]; self.editIndex=i-1; d.dirty=true end end)
                    row(a,'Move later','Lower priority',function() if not busy() and i<#d.rules then d.rules[i],d.rules[i+1]=d.rules[i+1],d.rules[i]; self.editIndex=i+1; d.dirty=true end end)
                    for _,k in ipairs({4,6,13,15}) do local pos=k; local cond=f[pos-1] or ''; if cond:match('^[HM]PP_[LG][TE]') or cond:match('^TP_[LG][TE]') then
                        if tonumber(f[pos]) then row(a,'Threshold: '..pretty(cond),'Current: '..f[pos],function() self.numberField=pos; self.numberMin=0; self.numberStep=cond:match('^TP') and 100 or 5; self.numberMax=cond:match('^TP') and 3000 or 100; view('number') end) end
                    end end
                    row(a,'Change target',pretty(f[2]),function() if not busy() then view('target'); if not self.catalog then askCatalog(m) end end end)
                    row(a,'Change action',pretty(f[8]),function() if not busy() then view('actiontype'); if not self.catalog then askCatalog(m) end end end)
                    row(a,'Change first condition',pretty(f[3]),function() if not busy() then view('condition'); if not self.catalog then askCatalog(m) end end end)
                    row(a,'Duplicate rule','New disabled copy, with a fresh identity',function() if not busy() and #d.rules<32 then local q=csv(d.rules[i]); q[1]='0'; if #q>=11 then q[11]='' end; table.insert(d.rules,i+1,table.concat(q,',')); d.dirty=true; self.editIndex=i+1; say('New draft rule created; edit and enable it.') end end)
                    row(a,'Retry delay' , (f[9] or '')~='' and f[9]..' seconds' or 'Default',function() self.numberField=9; self.numberMin=0; self.numberStep=5; self.numberMax=3600; view('number') end)
                    if #f>=10 then row(a,'Minimum level', (f[10] or '')~='' and f[10] or 'Any',function() self.numberField=10; self.numberMin=0; self.numberStep=1; self.numberMax=75; view('number') end) end
                    if #f>=16 then for _,flag in ipairs({{'w','Wake to act'},{'o','Out of combat'},{'e','Refresh early'}}) do local code,label=flag[1],flag[2]; row(a,label,(f[16] or ''):find(code,1,true) and 'Enabled' or 'Disabled',function() editRule(i,function(q) local old=q[16] or ''; local v=''; for c in ('woe'):gmatch('.') do if (c==code)~=(old:find(c,1,true)~=nil) then v=v..c end end; q[16]=v end) end) end end
                    row(a,'Remove rule','Delete from draft only',function() if #d.rules>1 and not busy() then self.confirm={remove=i,label='Remove rule '..i..' from draft?'}; self.selected=1 else say('A set must contain at least one rule.') end end)
                end
            end
        elseif self.page=='target' or self.page=='condition' or self.page=='actiontype' or self.page=='actionlist' then
            local cat=self.catalog; local idx=self.editIndex
            if cat and cat.key==memberKey(m) and cat.job==m.job then
                if self.page=='target' then for _,v in ipairs(cat.t) do local target=v; row(a,pretty(target),'Use this server-provided target',function() editRule(idx,function(q) q[2]=target end); view('rule') end) end
                elseif self.page=='condition' then for _,v in ipairs(cat.c) do local key,kind,lo,hi=v:match('^([^:]+):([^:]+):?(%d*):?(%d*)$'); if key and (kind=='n' or kind=='r') then local k=key; local n=kind=='r' and tonumber(lo) or nil; row(a,pretty(k),kind=='n' and 'No argument' or ('Adjust numeric value after selection'),function() editRule(idx,function(q) q[3]=k; q[4]=n and tostring(n) or '' end); if n then self.numberField=4; self.numberMin=n; self.numberMax=tonumber(hi) or n; self.numberStep=1; view('number') else view('rule') end end) end end
                elseif self.page=='actiontype' then for _,v in ipairs({{'s','Spells'},{'j','Job abilities'},{'f','Spell families'}}) do local kind,label=v[1],v[2]; row(a,label,'Choose from available actions',function() self.actionKind=kind; view('actionlist') end) end
                elseif self.page=='actionlist' then local k=self.actionKind; for _,v in ipairs(cat[k] or {}) do local name,level=v:match('^([%w_]+):?(%d*)s?$'); if name then row(a,pretty(name),level~='' and ('Lv.'..level) or 'Spell family',function() editRule(idx,function(q) q[7]=k; q[8]=name end); view('rule') end) end end end
            else row(a,'Load choices','Ask Forever for supported targets, conditions and actions',function() if not busy() then askCatalog(m) end end) end
        elseif self.page=='number' then
            local d=self.draft; local i=self.editIndex; local f=d and d.rules[i] and csv(d.rules[i]) or {}; local k=self.numberField; local v=tonumber(f[k]) or 0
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
            row(a,'Refresh unlocked jobs','Read member sheet',function() if not busy() then askSheet(m) end end)
        elseif self.page=='mainjob' or self.page=='subjob' then
            local main=self.page=='mainjob'; if d and d.key==memberKey(m) then for _,v in ipairs(d.jobs) do local j=v; row(a,j.job,'Unlocked Lv.'..j.level,function() beginChange('Change '..(main and 'main' or 'support')..' job to '..j.job,'/say !squad '..(main and 'job ' or 'sub ')..m.slot..' '..j.job,{read='mates',field=main and 'job' or 'sub',want=j.job}) end) end end
        end
        if self.page~='members' then row(a,'Back','Return to previous screen',function() self:back() end) end
        return a
    end
    function B:back()
        if self.confirm then self.confirm=nil; self.selected=1; return end
        if self.page=='members' then self:close(); return end
        if (self.request and self.request.kind=='save') or (self.queued and self.queued.kind=='save') then say('Saving; wait for reply.'); return end
        if self.page=='rules' and dirty() then say('Save or discard the draft before leaving.'); return end
        if self.pending or (self.queued and self.queued.kind=='change') then say('Change pending. Wait for readback, or use /aether close to leave.'); return end
        cancelRequests()
        if self.page=='actionlist' then view('actiontype')
        elseif self.page=='target' or self.page=='condition' or self.page=='actiontype' or self.page=='number' then view('rule')
        elseif self.page=='rule' then view('rules')
        elseif self.page=='rules' then self.draft=nil; view('set')
        elseif self.page=='set' then view('gambits')
        elseif self.page=='setting' then view('settings')
        elseif self.page=='gear' then view('equipment')
        elseif self.page=='mainjob' or self.page=='subjob' then view('jobs')
        elseif self.page=='member' then self.mate=nil; view('members')
        else view('member') end
    end
    function B:input(action)
        if not self.active then if action=='open' then return self:open() end; return false end
        if action=='back' or action=='open' then self:back(); return true end
        local rows=self:rows(); if #rows==0 then return true end
        if action=='up' then self.selected=((self.selected-2)%#rows)+1
        elseif action=='down' then self.selected=(self.selected%#rows)+1
        elseif action=='left' then self.selected=math.max(1,self.selected-(self.visibleRows or 5))
        elseif action=='right' then self.selected=math.min(#rows,self.selected+(self.visibleRows or 5))
        elseif action=='ok' then self.selected=math.max(1,math.min(#rows,self.selected)); rows[self.selected].action() end
        return true
    end
    -- Consume only recognized button events while our menu owns them, including their releases.
    function B:button(kind,e)
        if e.injected then return end
        local id=tonumber(e.button); local state=tonumber(e.state); if not id or state==nil then return end
        local key=kind..':'..id; local action,pressed
        if kind=='x' then action=({[0]='up',[1]='down',[2]='left',[3]='right',[12]='ok',[13]='back',[15]='open',[4]='back'})[id]; pressed=state==1
        elseif id==32 then action=({[0]='up',[9000]='right',[18000]='down',[27000]='left'})[state]; pressed=action~=nil
        else action=({[49]=self.swap and 'back' or 'ok',[50]=self.swap and 'ok' or 'back',[51]='open',[57]='back'})[id]; pressed=state==128 end
        if kind=='d' and id==32 then
            if self.active or self.captured[key] then e.blocked=true; self.captured[key]=pressed end
            if self.active and action and self.down[key]~=action then self:input(action) end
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
        if self.down[key] then return end; self.down[key]=true
        if self.active or (action=='open' and not e.blocked and self.enabled and ctx.ready()) then
            e.blocked=true; self.captured[key]=true; self:input(action)
        end
    end
    function B:draw(g)
        local rect,text,fit,diamond,corner,portrait,C=g.rect,g.text,g.fit,g.diamond,g.corner,g.portrait,g.C
        local width,hh=g.width,g.hh; local rows=self:rows(); self.selected=math.max(1,math.min(math.max(#rows,1),self.selected)); local current=liveMate()
        local function bound(x,y,value,span,size,min,col)
            value=tostring(value or ''); local n=fit(value,span,size,min)
            if #value*n*.62>span then local count=math.max(1,math.floor(span/(n*.62))-3); while count>0 and value:byte(count+1) and value:byte(count+1)>=128 and value:byte(count+1)<192 do count=count-1 end; value=value:sub(1,count)..'...' end
            text(x,y,value,n,col)
        end
        local function wrapped(value,span,size)
            value=tostring(value or ''); local max=math.max(8,math.floor(span/(size*.62))); local out={}; local rest=value
            while #rest>max and #out<1 do
                local cut; for pos in rest:sub(1,max):gmatch('()%s') do cut=pos end
                cut=(cut and cut>max*.35) and cut or max+1
                while cut>1 and rest:byte(cut) and rest:byte(cut)>=128 and rest:byte(cut)<192 do cut=cut-1 end; local head=rest:sub(1,cut-1); out[#out+1]=head; rest=rest:sub(cut):gsub('^%s+','')
            end
            out[#out+1]=rest; return out
        end
        rect(0,0,width,hh,C.bg); rect(12,12,width-24,hh-24,C.panel,6)
        for j=0,7 do local v=j/7; rect(14,14+j*6,width-28,6,{.085-.026*v,.145-.045*v,.175-.045*v,1}) end
        rect(12,12,width-24,2,C.gold); rect(12,12,3,hh-24,C.teal)
        corner(19,19,1,1,20,C.gold); corner(width-20,hh-20,-1,-1,20,C.gold)
        diamond(39,39,15,C.teal,C.gold)
        bound(63,21,"VANA'DIEL  /  SQUAD",width-245,30,17,C.gold)
        local state=dirty() and 'UNSAVED DRAFT' or 'ADVENTURE MENU'; bound(width-177,30,state,150,17,12,dirty() and C.gold or C.teal)
        local title=({members='Squad roster',member='Member commands',equipment='Equipment',gear='Choose equipment',gambits='Gambits / Saved rule sets',jobs='Job selection',mainjob='Main job',subjob='Support job',set='Saved Gambit set',rules='Gambit rules',rule='Edit rule',number='Adjust value',settings='Character settings',setting='Choose setting',target='Select target',condition='Select condition',actiontype='Select action type',actionlist='Select action'})[self.page] or self.page
        local selected=current; if self.page=='members' and self.selected<=#self.mates then selected=self.mates[self.selected] end
        local x=27; local rw=width-54; local hy=66; local headerH=98
        rect(x,hy,rw,headerH,C.card,5); rect(x,hy,2,headerH,C.teal); rect(x+2,hy,rw-4,1,C.gold)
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
        else bound(tx,hy+49,'Choose an adventurer',rw-25,24,17,C.text) end
        local y=hy+headerH+8; local rh=80; local footer=hh-88; local visible=math.max(1,math.floor((footer-y-8)/rh)); self.visibleRows=visible
        if self.selected<self.scroll then self.scroll=self.selected elseif self.selected>=self.scroll+visible then self.scroll=self.selected-visible+1 end
        self.scroll=math.max(1,math.min(self.scroll,math.max(1,#rows-visible+1)))
        for i=self.scroll,math.min(#rows,self.scroll+visible-1) do
            local r=rows[i]; local yy=y+(i-self.scroll)*rh; local sel=i==self.selected
            rect(x,yy,rw,rh-4,sel and {.12,.27,.30,1} or (i%2==0 and C.card or {.06,.085,.113,1}),4)
            rect(x+3,yy+rh-5,rw-6,1,sel and C.gold or C.line)
            if sel then rect(x,yy,4,rh-4,C.teal); rect(x+4,yy+1,rw-8,1,C.gold); diamond(x+16,yy+16,7,C.teal,C.gold); corner(x+rw-4,yy+4,-1,1,10,C.gold) end
            local label,detail=r.label,r.detail
            -- Presentation only: keep the rule wire data and action callbacks untouched.
            if self.page=='rules' and not self.confirm and self.draft and self.draft.rules[i] then
                local f=csv(self.draft.rules[i]);
                label=string.format('%02d  %s  %s',i,f[1]=='1' and 'ON' or 'OFF',displayName(f[8]~='' and f[8] or f[7]));
                local targetNames={SELF='Self',TARGET='Enemy',PARTY='Party',PARTY_LOWEST_HPP='Lowest HP ally',ENEMY_ADD='Additional enemy'};
                detail=(targetNames[f[2]] or displayName(f[2]))..'  /  '..conditionLabel(f[3],f[4]);
                local extra=0; for _,k in ipairs({5,12,14}) do if f[k] and f[k]~='' then extra=extra+1 end end
                if extra>0 then detail=detail..'  + '..extra..' condition'..(extra==1 and '' or 's') end
            end
            -- Keep the primary row large, with a slightly stronger equipment value line.
            if not self.confirm and self.page=='equipment' and i<=16 and self.sheet then
                detail=displayName(detail);
            elseif not self.confirm and self.page=='gear' and self.items and self.items[i] then
                label=displayName(label);
            end
            bound(x+29,yy+2,label,rw-48,30,20,sel and C.gold or C.text)
            local detailSize=(self.page=='equipment' and not self.confirm) and 24 or 22; local parts=wrapped(detail,rw-48,detailSize)
            for j,v in ipairs(parts) do bound(x+29,yy+30+(j-1)*22,v,rw-48,detailSize,17,sel and C.text or C.dim) end
        end
        -- Page position and scroll track keep long gear/rule lists oriented.
        if #rows>visible then
            local th=visible*rh-4; local h=math.max(12,th*visible/#rows); local offset=(th-h)*(self.scroll-1)/math.max(1,#rows-visible)
            rect(width-21,y,3,th,C.track,1); rect(width-21,y+offset,3,h,C.teal,1)
        end
        bound(width-177,47,string.format('%d / %d',#rows>0 and self.selected or 0,#rows),150,16,12,C.dim)
        rect(x,footer,width-54,74,{.035,.060,.082,1},4); rect(x,footer,width-54,1,C.gold)
        local msg=(self.request or self.queued) and 'Awaiting reply from the server...' or self.notice
        if self.confirm then msg='Review the change above, then confirm or cancel.' end
        if msg and msg~='' then local lines=wrapped(msg,rw-22,20); for j,v in ipairs(lines) do bound(x+10,footer+4+(j-1)*19,v,rw-22,20,15,C.gold) end end
        local hint=self.swap and 'D-PAD Move / Page     A / Circle Select     B / Cross Back' or 'D-PAD Move / Page     A / Cross Select     B / Circle Back'
        bound(x+10,footer+48,hint,rw-20,23,15,C.teal)
    end
    return B
end
return M
