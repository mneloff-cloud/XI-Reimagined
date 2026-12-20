-- Independent, testable Forever command workflow. No game or Aether file writes.
local M={}
local function int(v,lo,hi) local n=tonumber(v); if n and n%1==0 and n>=lo and n<=hi then return n end end
local function fields(s) local f={}; for v in (s..'|'):gmatch('(.-)|') do f[#f+1]=v end; return f end
local function equal(a,b) return a and b and a.slot==b.slot and a.id==b.id and a.job==b.job and a.name==b.name end
local function validTag(v) return type(v)=='string' and v~='' and v~='-' and #v<=100 end
local function msg(v) return tostring(v or ''):gsub('[%c]',' '):sub(1,180) end
function M.new(ctx,jobs)
    local S={active=false,page='members',index=1,mates={},builds={},notice='',lastSend=-1000,lastChat=-1000,nonce=0}
    function S:screen(page) self.page=page; self.index=1 end
    function S:busy() return self.q~=nil or self.wait~=nil end
    function S:token()
        self.nonce=(self.nonce+1)%90
        return tostring((ctx.epoch()%100000)*1000+800+self.nonce)
    end
    function S:queue(q)
        assert(not self.q and not self.wait,'Request overlap')
        q.queued=ctx.now(); self.q=q
    end
    function S:readMates(phase)
        local token=self:token()
        self:queue({kind='mates',phase=phase,token=token,cmd='/say !gsq mates '..token..' m1',rows={},seen={},count=0})
        self.notice='Reading squad from Forever...'
    end
    function S:readSet(phase)
        local token=self:token()
        self:queue({kind='sets',phase=phase,token=token,cmd='/say !gsq list '..token..' '..self.saved.job,count=0,found=false})
        self.notice='Checking saved ruleset identity...'
    end
    function S:findSaved()
        local token=self:token()
        self:queue({kind='find',phase='reuse',token=token,cmd='/say !gsq list '..token..' '..self.build.job,count=0,candidates={},seen={}})
        self.notice='Looking for an existing copy...'
    end
    function S:getCandidate(c)
        local token=self:token()
        self:queue({kind='get',token=token,cmd='/say !gsq get '..token..' '..c.num,candidate=c,parts={}})
        self.notice='Checking whether the saved build is identical...'
    end
    function S:tryCandidate()
        self.candidateIndex=(self.candidateIndex or 0)+1
        if self.candidateIndex>math.min(#self.candidates,3) then
            -- A same-named build may be a different edit. Never silently duplicate it.
            if #self.candidates>0 then
                self.autoUse=false; self.closeAsk=false; self:screen('differentCopy')
                self.notice='A saved build with this name differs. Choose whether to create a new copy.'
            else self:startSave() end
        elseif self.candidates[self.candidateIndex].count~=#self.build.rules then self:tryCandidate()
        else self:getCandidate(self.candidates[self.candidateIndex]) end
    end
    function S:createDifferent()
        if self.page~='differentCopy' or self:busy() or self.unknown then return end
        self.autoUse=true; self.stage='save'; self:startSave()
    end
    function S:checkCurrent()
        if self:busy() or not self.mate or not self.mate.chosen or self.mate.chosen<=0 then return end
        self.autoUse=true; self.stage='assign'; self.saved=nil; self.applied=false; self.assigned=false
        self.currentNum=self.mate.chosen; self.recallSent=false; self.skipped=nil
        self.build={name='Current gambits',job=self.mate.job,rules={},preview={}}
        self:screen('working'); self:readMates('current')
    end
    function S:listCurrent()
        local token=self:token()
        self:queue({kind='current',token=token,cmd='/say !gsq list '..token..' '..self.mate.job,count=0})
        self.notice="Checking the ally's assigned build..."
    end
    function S:open(owner,zone)
        self.active=true; self.owner=owner; self.zone=zone
        self.mates={}; self.mate=nil; self.build=nil; self.saved=nil; self.assigned=false; self.applied=false
        self.q=nil; self.wait=nil; self.unknown=false; self.closeAsk=false; self.autoUse=false; self.stage=nil; self.savePart=nil; self.saveTotal=nil; self.writeInFlight=false; self.skipped=nil; self.recallSent=false; self.status=nil; self.candidates=nil; self.currentNum=nil
        self:screen('members'); self:readMates('initial')
    end
    function S:close()
        local uncertain=self.q and self.q.sent and (self.q.kind=='save' or self.q.kind=='assign' or self.q.kind=='apply') or self.wait~=nil
        -- Do not resend a write when the outcome cannot be determined.
        if self.writeInFlight or uncertain or (self.autoUse and self.saved) then
            ctx.report('Operation interrupted. Check saved rulesets / assignment before retrying.')
        end
        self.active=false; self.q=nil; self.wait=nil; self.writeInFlight=false; self.closeAsk=false; self.autoUse=false
    end
    function S:fail(text,uncertain)
        self.q=nil; self.wait=nil; self.writeInFlight=false
        if self.autoUse then
            self.autoUse=false; self.closeAsk=false; self.unknown=not not uncertain; self:screen('useFailed')
        elseif uncertain then self.unknown=true; self:screen('uncertain') end
        self.notice=text
        if self.mate then ctx.report(self.mate.name..': '..text) end
    end
    function S:selectMate(m)
        if self:busy() or not m then return end
        self.mate=m; self.build=nil; self.saved=nil; self.assigned=false; self.applied=false; self.autoUse=false; self.stage=nil; self.savePart=nil; self.saveTotal=nil; self.unknown=false; self.skipped=nil; self.status=nil; self.recallSent=false; self.currentNum=nil
        self:screen('builds')
    end
    function S:selectBuild(b)
        if self:busy() or not self.mate or not b or b.job~=self.mate.job then return end
        self.build=b; self.rule=1; self:screen('preview')
    end
    function S:startUse()
        if self:busy() or self.unknown or self.saved or not self.mate or not self.build or self.build.error or self.build.job~=self.mate.job or #self.build.rules==0 then return end
        self.autoUse=true; self.stage='save'; self.savePart=nil; self.saveTotal=nil; self.skipped=nil; self.status=nil; self.recallSent=false
        self:screen('working'); self:findSaved()
    end
    function S:finishUse(status,notice)
        self.autoUse=false; self.closeAsk=false; self.stage='done'; self.status=status
        self:screen('done')
        self.notice=notice
        ctx.report(self.mate.name..': '..notice)
    end
    function S:activeResult(live)
        if live.out and live.chosen==self.saved.num and live.running==self.saved.num and live.state=='set' then
            self.applied=true; self.skipped=live.dropped
            local partial=self.skipped and self.skipped>0
            local notice=partial and ('Active. '..self.skipped..' rule(s) not usable at current job/level.') or
                (self.skipped==nil and 'Active. The server did not report skipped rules.' or 'Confirmed active by Forever.')
            self.notice=notice
            if self.autoUse then self:finishUse(partial and 'partial' or 'active',notice) end
            return true
        end
        return false
    end
    function S:canActivate()
        return self.saved and self.assigned and not self.applied and not self.recallSent and self.mate and
            self.mate.out and self.mate.chosen==self.saved.num and self.mate.state=='pending'
    end
    function S:finishAssignment()
        if not self.autoUse then return end
        local live=self.mate
        if self:activeResult(live) then return end
        if not live.out then
            self:finishUse('nextCall','Assigned. This ally will use the build on its next call.')
        elseif live.state=='fallback' then
            local reasons={[1]='Saved build unavailable.',[2]='Saved build identity changed.',[3]='No rules usable at this job/level.',[4]='This job cannot use custom rules.'}
            self:finishUse('fallback','Assigned, but not active. '..(reasons[live.fb] or 'Using stock rules.'))
        elseif live.state=='addon' then
            self:finishUse('blocked','Assigned, but another add-on controls this ally.')
        elseif live.state=='pending' then
            self:finishUse('nextCall','Assigned. It takes effect on next call. Use Activate now only if needed.')
        else
            self:finishUse('unconfirmed','Assigned. Live activation is not confirmed; check after the next call.')
        end
    end
    function S:activateNow()
        if self:busy() or not self:canActivate() then return end
        self.autoUse=true; self.stage='apply'; self.closeAsk=false
        self:screen('working'); self:requestApply()
    end
    function S:startSave()
        if self:busy() or self.unknown or not self.build or self.build.error or self.saved then return end
        if not self.mate or self.build.job~=self.mate.job then return end
        local b=self.build
        local name=b.name:gsub(' ','_')
        local stream=table.concat({'0','-',b.job,#b.rules,name},',')..';'..table.concat(b.rules,';')
        if #stream>6144 or not stream:match('^[%w_%.%,;%-]+$') then self:fail('Build exceeds the supported wire format.'); return end
        self.stream=stream; self:screen(self.autoUse and 'working' or 'result'); self:readMates('beforeSave')
    end
    function S:sendSave()
        local token=self:token(); local n=120-#('/say !gsq x '..token..' 64 64 ')
        local chunks={}; for i=1,#self.stream,n do chunks[#chunks+1]=self.stream:sub(i,i+n-1) end
        if #chunks>64 then self:fail('Too many save packets.'); return end
        self:queueSave(token,chunks,1)
    end
    function S:queueSave(token,chunks,i)
        self.savePart=i; self.saveTotal=#chunks
        self.notice=('Copying build: part %d of %d'):format(i,#chunks)
        self:queue({kind='save',token=token,chunks=chunks,part=i,cmd=('/say !gsq x %s %d %d %s'):format(token,i,#chunks,chunks[i])})
    end
    function S:requestAssign()
        if not self.saved or self:busy() or self.unknown then return end
        self:readSet('assign')
    end
    function S:requestApply()
        if not self.saved or not self.assigned or self:busy() or self.unknown then return end
        self:readSet('apply')
    end
    function S:write(kind,live)
        self:queue({kind=kind,cmd=kind=='assign' and ('/say !squad ruleset %d %d'):format(live.slot,self.saved.num) or ('/say !squad reapply %d'):format(live.slot)})
        self.notice=kind=='assign' and 'Assigning to '..live.name..'...' or 'Applying rules. Member may briefly recall...'
    end
    function S:afterMates(q)
        self.mates=q.rows
        table.sort(self.mates,function(a,b) return a.slot<b.slot end)
        if q.phase=='initial' then
            self.notice=#self.mates>0 and 'Choose a squad member.' or 'No recruited squad members reported.'
            return
        end
        local live
        for _,r in ipairs(self.mates) do if equal(r,self.mate) then live=r end end
        if not live then self:fail('Member or job changed. Return to squad and refresh.',q.phase=='verifyAssign' or q.phase=='verifyApply'); return end
        self.mate=live
        if q.phase=='current' then
            if live.chosen~=self.currentNum then self:fail('Assigned build changed. Refresh the ally.',false) else self:listCurrent() end
        elseif q.phase=='beforeSave' then self:sendSave()
        elseif q.phase=='beforeAssign' then
            if live.chosen==self.saved.num then self.assigned=true; self.notice='Assignment already confirmed.'; self:finishAssignment()
            else self:write('assign',live) end
        elseif q.phase=='beforeApply' then
            if live.chosen~=self.saved.num then self.assigned=false; self:fail('Assignment changed. Check the squad first.')
            elseif self:activeResult(live) then -- no recall is needed
            elseif not live.out then
                self.notice='Assigned. This ally will use the build on its next call.'
                if self.autoUse then self:finishUse('nextCall',self.notice) end
            elseif live.state=='pending' then self:write('apply',live)
            elseif self.autoUse then self:finishAssignment()
            else self:fail('Activation unavailable for the current live state.',false) end
        elseif q.phase=='verifyAssign' or q.phase=='verifyStay' then
            self.writeInFlight=false
            self.assigned=live.chosen==self.saved.num
            if self.assigned then
                self.notice='Assignment confirmed.'
                -- The newer character-body engine takes changes in place. One delayed
                -- read is enough; never recall the ally automatically.
                if self.autoUse and q.phase=='verifyAssign' and live.stays and live.out and live.state=='pending' then
                    self.stage='apply'; self.wait={phase='verifyStay',due=ctx.now()+5}
                    self.notice='Waiting for the ally to take the new settings...'
                else self:finishAssignment() end
            else self:fail('Assignment not confirmed. Check squad before retrying.',true) end
        elseif q.phase=='verifyApply' then
            self.writeInFlight=false
            if live.chosen~=self.saved.num then
                self.assigned=false; self:fail('The assigned build changed. Check the squad before retrying.',true)
            elseif self:activeResult(live) then
                -- Includes a correctly running set with skipped low-level rules.
            elseif live.state=='fallback' or live.state=='addon' then
                if self.autoUse then self:finishAssignment() else self:fail('Assigned, but the server is not using this build.',false) end
            elseif (not live.out or live.state=='pending') and self.applyChecks<2 then
                self.wait={phase='verifyApply',due=ctx.now()+8}; self.notice='Waiting for member to finish applying...'
            elseif self.autoUse then
                self:finishUse('unconfirmed','Assigned. Activation not confirmed. Check the ally after its next call.')
            else self:fail('Apply not confirmed. Check live Gambits before retrying.',true) end
        end
    end
    function S:tick()
        if not self.active then return end
        local t=ctx.now()
        if self.wait and t>=self.wait.due then local phase=self.wait.phase; self.wait=nil; if phase=='verifyApply' then self.applyChecks=(self.applyChecks or 0)+1 end; self:readMates(phase) end
        local q=self.q; if not q then return end
        if q.sent then
            if t-q.sent>16 then self:fail('No complete server reply. '..(self.writeInFlight and 'Check saved rules before retrying.' or 'Refresh and try again.'),self.writeInFlight) end
            return
        end
        if t-q.queued>25 then self:fail('Command was not sent. Close chat and refresh.',self.writeInFlight); return end
        if t-self.lastSend<3 or t-self.lastChat<3 or ctx.typing() then return end
        self.lastSend=t; q.sent=t
        if q.kind=='save' or q.kind=='assign' or q.kind=='apply' then self.writeInFlight=true end
        local ok,reason=pcall(ctx.send,q.cmd)
        if not ok then self:fail('Command failed: '..msg(reason),self.writeInFlight); return end
        if q.kind=='assign' or q.kind=='apply' then
            self.q=nil
            if q.kind=='apply' then self.recallSent=true; self.applyChecks=0 end
            self.wait={phase=q.kind=='assign' and 'verifyAssign' or 'verifyApply',due=t+(q.kind=='assign' and 4 or 8)}
        end
    end
    function S:chat(command)
        if type(command)=='string' and command:lower():match('^%s*/say%s') then self.lastChat=ctx.now() end
    end
    function S:text(raw)
        if not self.active or not self.q or not self.q.sent or not self.q.token or type(raw)~='string' then return false end
        local q=self.q
        if not raw:find('GSQ|',1,true) then return false end
        raw=raw:gsub('[\30\31].',''):gsub('%z',''):gsub('%s+$','')
        local pos=raw:find('GSQ|'..q.token..'|',1,true)
        if not pos then return false end
        local f=fields(raw:sub(pos))
        if f[3]=='err' then self:fail('Forever refused: '..msg(f[5] or f[4]),self.writeInFlight and q.kind~='save'); return true end
        if q.kind=='save' then
            if f[3]=='ack' and tonumber(f[4])==q.part and q.part<#q.chunks then self.q=nil; self:queueSave(q.token,q.chunks,q.part+1)
            elseif f[3]=='ok' and q.part==#q.chunks then
                local num=int(f[4],1,1000000)
                if not num or not f[5] or f[5]=='' or f[5]=='-' or not f[6] or f[6]=='' or f[6]=='-' then self:fail('Save response incomplete. Verify in the original editor.',true)
                else
                    self.saved={num=num,rev=f[5],id=f[6],job=self.build.job,name=self.build.name}
                    self.q=nil; self.writeInFlight=false; self.assigned=false; self.applied=false
                    self.notice='Saved as new ruleset #'..num..'. Nothing assigned yet.'
                    if self.autoUse then self.stage='assign'; self:requestAssign() end
                end
            end
            return true
        end
        if q.kind=='get' then
            if f[3]=='hdr' then
                local c=q.candidate
                if q.header or tonumber(f[4])~=c.num or f[5]~=c.job or f[7]~=c.rev or f[8]~=c.id or f[9]~=self.build.name then q.invalid=true end
                q.header=true
            elseif f[3]=='rule' then
                local i=int(f[4],1,#self.build.rules)
                local seg,total=(f[5] or ''):match('^(%d+)/(%d+)$')
                seg,total=int(seg,1,64),int(total,1,64)
                if not i or not seg or not total or seg>total or #f~=6 then q.invalid=true
                else
                    local p=q.parts[i] or {total=total,have={}}
                    if p.total~=total or p.have[seg]~=nil then q.invalid=true else p.have[seg]=f[6]; q.parts[i]=p end
                end
            elseif f[3]=='end' then
                self.q=nil
                if not q.header or q.invalid or tonumber(f[4])~=#self.build.rules then self:fail('Saved build changed or response incomplete. Nothing changed.',false); return true end
                local same=not q.held
                if same then
                    local all={}
                    for i=1,#self.build.rules do
                        local p=q.parts[i]
                        if not p then self:fail('Saved build rule missing from reply. Nothing changed.',false); return true end
                        local pieces={}
                        for j=1,p.total do if not p.have[j] then self:fail('Saved build rule incomplete. Nothing changed.',false); return true end; pieces[j]=p.have[j] end
                        all[i]=table.concat(pieces)
                    end
                    if same then same=ctx.sameRules and ctx.sameRules(all,self.build.rules) end
                end
                if same then
                    self.saved=q.candidate; self.stage='assign'
                    self.notice='Identical saved copy found. Reusing it.'
                    self:readMates('beforeAssign')
                else self:tryCandidate() end
            elseif f[3]=='held' then q.held=true
            else q.invalid=true end
            return true
        end
        if q.kind=='find' or q.kind=='current' then
            if f[3]=='set' then
                q.count=q.count+1
                if q.count>4096 then q.invalid=true; return true end
                local num=int(f[4],1,1000000)
                if not num or not validTag(f[8]) or not validTag(f[9]) or f[5]~=self.mate.job then q.invalid=true
                elseif q.kind=='current' and num==self.currentNum then
                    if q.match then q.invalid=true else q.match={num=num,job=f[5],rev=f[8],id=f[9],name=msg(f[10])} end
                elseif q.kind=='find' and f[10]==self.build.name and int(f[6],1,32) then
                    if q.seen[num] then q.invalid=true
                    else q.seen[num]=true; q.candidates[#q.candidates+1]={num=num,job=f[5],rev=f[8],id=f[9],name=self.build.name,count=tonumber(f[6])} end
                end
            elseif f[3]=='end' then
                self.q=nil
                if q.invalid or tonumber(f[4])~=q.count then self:fail('Incomplete saved-build response. No new copy was created.',false)
                elseif q.kind=='current' then
                    if not q.match then self:fail('The assigned build is not in your saved library.',false)
                    else self.saved=q.match; self.build.name=q.match.name; self.assigned=true; self:finishAssignment() end
                else
                    local chosen=self.mate.chosen
                    table.sort(q.candidates,function(a,b)
                        if a.count==#self.build.rules and b.count~=#self.build.rules then return true end
                        if b.count==#self.build.rules and a.count~=#self.build.rules then return false end
                        if a.num==chosen then return b.num~=chosen end
                        if b.num==chosen then return false end
                        return a.num>b.num
                    end)
                    self.candidates=q.candidates; self.candidateIndex=0; self:tryCandidate()
                end
            elseif f[3]~='prob' then q.invalid=true end
            return true
        end
        if f[3]=='end' then
            if tonumber(f[4])~=q.count or q.invalid then self:fail('Incomplete or conflicting server response. Refresh.',self.writeInFlight); return true end
            self.q=nil
            if q.kind=='mates' then self:afterMates(q)
            elseif q.kind=='sets' then
                if not q.found then self:fail('Saved set identity or revision changed. Check the original editor.',true)
                else self:readMates(q.phase=='assign' and 'beforeAssign' or 'beforeApply') end
            end
        elseif q.kind=='mates' and f[3]=='mate' then
            q.count=q.count+1
            if q.count>64 then q.invalid=true; return true end
            -- m1 marks players and bots explicitly. Older replies can be unidentified; reject those.
            if f[18]=='mate' then
                local slot,id=int(f[4],1,18),int(f[5],1,4294967295)
                if not slot or not id or not f[6] or f[6]=='' or not jobs[f[7]] or not int(f[8],1,255) or not int(f[10],-1,1000000) or (f[11]~='0' and f[11]~='1') or q.seen[slot] then q.invalid=true
                else q.seen[slot]=true; q.rows[#q.rows+1]={slot=slot,id=id,name=msg(f[6]),job=f[7],level=tonumber(f[8]),sub=f[9],chosen=tonumber(f[10]),out=f[11]=='1',state=f[13],why=f[14],running=tonumber(f[15]),fb=tonumber(f[16]),dropped=int(f[17],0,32),stays=f[20]=='1'} end
            elseif f[18]~='me' and f[18]~='bot' then q.invalid=true end
        elseif q.kind=='sets' and f[3]=='set' then
            q.count=q.count+1
            if tonumber(f[4])==self.saved.num then
                if q.found then q.invalid=true end
                q.found=f[5]==self.saved.job and f[8]==self.saved.rev and f[9]==self.saved.id
            end
        elseif q.kind=='sets' and f[3]=='prob' then
            -- Server reports unrelated stored set issues separately; never change them.
        else q.invalid=true end
        return true
    end
    return S
end
return M
