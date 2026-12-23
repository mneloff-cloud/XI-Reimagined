-- Engage targeting/UI. The paired Anatomy mod confirms gameplay through local files.
return function(C)
local img,bit,now=C.img,C.bit,C.now
local labels={'Torso','Head','Eyes','Main arm','Guard arm','Legs','Wings','Tail','Shell','Pincers','Core'}
local short={'TORSO','HEAD','EYES','MAIN ARM','GUARD ARM','LEGS','WINGS','TAIL','SHELL','PINCERS','CORE'}
local rates={100,1,32,85,85,90,76,84,92,85,61}
local effects={'Full accuracy','Fatal strike','Blind enemy','Weaken weapon strikes','Break guard','Immobilize enemy','Stop wing moves','Stop tail moves','Shatter defense','Weaken claw strikes','Disrupt magic'}
local state,session,desired,swap,uid=nil,nil,nil,nil,0
local root=C.root
local epoch=0
local function newClient()
    epoch=epoch+1
    return tostring(os.time())..string.format('%07d%03d',math.floor(now()*1000)%10000000,epoch%1000)
end
local client=newClient()
local seq,ack,lastEvent=0,0,0
local nextRead,nextWrite,lastWrite,nextCheck,nextScan,nextNative=0,0,0,0,0,0
local pendingNative
local dirty,mode,linked,enabled,pad=false,0,true,true,true
local preference,assignment,assignmentSeq=0,nil,0
local world,fx,stick=true,'full',true
local displayAllowed,holdAt,stickAt,stickActive=false,nil,0,false
local visual={preset='balanced',intensity=.75,opacity=.78,scale=1,headerY=158,headerX=0,headerW=190,detail=false,squad=true,sound=true}
local prefs=C.loadPrefs and C.loadPrefs() or {}
if type(prefs)=='table' then
    for k,v in pairs(visual) do
        if type(prefs[k])==type(v) then visual[k]=prefs[k] end
    end
    if prefs.fx=='full' or prefs.fx=='clean' or prefs.fx=='off' then fx=prefs.fx end
    if type(prefs.world)=='boolean' then world=prefs.world end
    if type(prefs.stick)=='boolean' then stick=prefs.stick end
end
local function savePrefs()
    if C.savePrefs then
        local v={};for k,x in pairs(visual) do v[k]=x end
        v.fx=fx;v.world=world;v.stick=stick;pcall(C.savePrefs,v)
    end
end
local preview,precisionSid,precisionSpawn,buttonHeld,rawHeld,leaseAt,lastInput,precisionBlocked=nil,0,0,false,false,0,0,false
local analogCandidate,analogSince,checkPadAt,rawDown=nil,0,0,false
local gate=C.gate or {}
local function lease(mode)
    if gate.set then pcall(gate.set,mode) end
end
local function clearLease()
    if gate.clear then pcall(gate.clear) end
end
local function clearPrecision()
    holdAt=nil;stickActive=false;preview=nil;precisionSid=0;precisionSpawn=0
    buttonHeld=false;rawHeld=false;rawDown=false;analogCandidate=nil;analogSince=0
    if C.focusRelease then pcall(C.focusRelease) end
    clearLease()
end

local breakPart,breakSid,fullUntil,lastFull,fullSid=0,0,0,0,0
local hud=C.hudFactory and C.hudFactory(C,short,rates,effects)

local captured,entities,ring,cache={},{},{},{}
local scanIndex,scanned=1,false
local notice,noticeUntil,burst='',0,0
local allowed,animHp,animPart,lastFrame=false,100,0,now()
local lastRaw,lastSeen,requestedSid,requestedPart=nil,0,0,0
local pendingSteps,pendingCycle,confirmUntil,endedAt,lastCombatSid=0,nil,0,nil,0
local net={reads=0,writes=0,switches=0,scans=0}
local function flash(s,t) notice=s; noticeUntil=now()+(t or 1.2) end
local function invalidate()
    state,session,desired,swap,uid=nil,nil,nil,nil,0
    nextRead,nextWrite,lastWrite,seq,ack,lastEvent=0,0,0,0,0,0
    lastRaw,lastSeen=nil,0
    dirty=false; cache={}; ring={}; animPart=0; animHp=100; mode=preference
    assignment=nil; assignmentSeq=0; clearPrecision(); precisionBlocked=false; breakPart=0;breakSid=0;fullUntil=0;lastFull=0;fullSid=0
    pendingSteps,pendingCycle,confirmUntil,endedAt,lastCombatSid=0,nil,0,nil,0
    client=newClient(); pendingNative=nil; nextNative=0
    notice,noticeUntil,burst='',0,0
end
local function current()
    local e=C.target()
    return e and C.mob(e,C.friendsCached()) and C.id(e) or 0,e
end
local function path(suffix)
    local id=C.playerId()
    if id<=0 then return end
    return root..'xi-anatomy-'..id..'-'..suffix..'.txt'
end
local function intent(sid,part,newMode)
    requestedSid,requestedPart=sid or 0,part or 0
    if newMode~=nil then mode=newMode end
    seq=seq+1; dirty=true
end
local function publish(t,force)
    if not session or not linked then return end
    if not force and (t<nextWrite or (not dirty and t-lastWrite<1.25)) then return end
    local p=path('request'); if not p then return end
    local f=io.open(p,'w')
    if not f then nextWrite=t+.25; return end
    local fields={'XIAQ',session,client,seq,os.time(),requestedSid,requestedPart,mode}
    if assignment then fields[#fields+1]=assignment end
    fields[#fields+1]='END'
    f:write(table.concat(fields,'|'),'\n')
    f:close()
    dirty=false; lastWrite=t; nextWrite=t+.075; net.writes=net.writes+1
    if mode==3 then session=nil end
end
local function parse(line)
    local token,zone,owner,received,id,spawn,aim,fatal,event,eventSid,broken,eventFatal,data,style,assigned,profile,injuryFlags,full,fullEvent,fullSid,strikes,stamp=line:match(
        '^XIAS|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|([01])|(%d+)|(%d+)|(%d+)|([01])|([%d:,-]+)|(%d+)|([012])|(%d+)|(%d+)|([01])|(%d+)|(%d+)|([%a%d:,-]+)|(%d+)|END\n$')
    if not token then
        -- 0.1.3 compatibility: old snapshots remain usable without new effects metadata.
        token,zone,owner,received,id,spawn,aim,fatal,event,eventSid,broken,eventFatal,data,style,assigned,stamp=line:match(
            '^XIAS|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|([01])|(%d+)|(%d+)|(%d+)|([01])|([%d:,-]+)|(%d+)|([012])|(%d+)|END\n$')
    end
    if not token or tonumber(zone)~=C.zone() or math.abs(os.time()-tonumber(stamp))>3 then return end
    local r={token=token,owner=owner,seq=tonumber(received),id=tonumber(id),spawn=tonumber(spawn),
        aim=tonumber(aim),fatal=fatal=='1',event=tonumber(event),eventSid=tonumber(eventSid),
        broken=tonumber(broken),eventFatal=eventFatal=='1',list={},hp={},styles={},eventStyle=tonumber(style),assigned=tonumber(assigned),
        profile=tonumber(profile) or 0,injuryFlags=tonumber(injuryFlags) or 0,full=full=='1',fullEvent=tonumber(fullEvent) or 0,fullSid=tonumber(fullSid) or 0,strikes={}}
    for i,h,st in data:gmatch('(%d+):(%d+):(%d+)') do
        i,h,st=tonumber(i),tonumber(h),tonumber(st)
        if not labels[i] or h>100 or st>13 or r.hp[i]~=nil then return end
        r.list[#r.list+1]=i; r.hp[i]=h; r.styles[i]=st
    end
    if #r.list>0 and not r.hp[r.aim] then return end
    for k,n,name in (strikes or ''):gmatch('(%d+):(%d+):([%a%-]+)') do
        k,n=tonumber(k),tonumber(n)
        if r.hp[k] and #name<=20 then r.strikes[k]={seq=n,name=name} end
    end
    return r
end
local function readState(t)
    if t<nextRead or not linked then return end
    nextRead=t+.09
    local p=path('state'); if not p then return end
    local f=io.open(p,'r'); if not f then return end
    local line=f:read(1024); f:close(); net.reads=net.reads+1
    if not line or line==lastRaw then return end
    local r=parse(line); if not r then return end
    lastRaw=line; lastSeen=t
    if session~=r.token then
        session=r.token; seq=0; ack=0; lastEvent=r.event
        cache={}; desired=nil; state=nil; lastFull=r.fullEvent
        intent(0,0,preference)
    end
    if r.owner==client then
        ack=math.max(ack,r.seq)
        if assignment and ack>=assignmentSeq then
            if r.assigned==1 then flash('Squad assignment updated',1.3)
            elseif r.assigned==2 then flash('Squad member not found',1.5) end
            assignment=nil
        end
    end
    local total=r.fullEvent>lastFull and r.fullSid~=0
    if r.fullEvent>lastFull then lastFull=r.fullEvent end
    if r.event>lastEvent then
        lastEvent=r.event
        if labels[r.broken] and (r.eventSid==uid or r.eventSid==r.id or r.eventSid==lastCombatSid) then
            burst=t+1.25; breakPart=r.broken;breakSid=r.eventSid
            if not total and visual.sound and C.play then pcall(C.play,'break') end
            flash((r.broken==2 and r.eventFatal and 'VITAL BREAK' or 'PART DESTROYED')..'  /  '..short[r.broken],1.8)
        end
    end
    if total then
        fullUntil=t+2.8;fullSid=r.fullSid
        burst=fullUntil
        flash('TOTAL BREAK  /  TORSO EXPOSED',2.8)
        if visual.sound and C.play then pcall(C.play,'total') end
    end
    if r.id==0 then cache={}
    elseif #r.list>0 then
        local prev=cache[r.id]
        r.hitAt={};r.breakAt={};r.actorAt={}
        if prev and prev.spawn==r.spawn then
            for _,k in ipairs(r.list) do
                if prev.hp[k] and r.hp[k]<prev.hp[k] then
                    r.hitAt[k]=t
                    if r.hp[k]==0 then r.breakAt[k]=t end
                elseif prev.hitAt and prev.hitAt[k] and t-prev.hitAt[k]<.45 then r.hitAt[k]=prev.hitAt[k] end
                if not r.breakAt[k] and prev.breakAt and prev.breakAt[k] and t-prev.breakAt[k]<.9 then r.breakAt[k]=prev.breakAt[k] end
                local h,old=r.strikes[k],prev.strikes and prev.strikes[k]
                if h and (not old or old.seq~=h.seq) then r.actorAt[k]=t
                elseif prev.actorAt and prev.actorAt[k] and t-prev.actorAt[k]<.65 then r.actorAt[k]=prev.actorAt[k] end
            end
        end
        cache[r.id]=r
    else cache[r.id]=nil end
    if swap and r.id==swap.id then
        swap=nil; confirmUntil=t+.22
    end
    if r.id==uid then
        if state and state.spawn~=r.spawn then desired=nil; pendingSteps=0 end
        state=#r.list>0 and r or nil
        if state then
            if desired and (not state.hp[desired] or state.hp[desired]==0) then desired=nil end
            if ack>=seq then desired=nil end
        else desired=nil end
    end
end
local function remember(i)
    if i>0 and i<0x8FF then entities[i]=true end
end
local function warm(t)
    if t<nextScan then return end
    nextScan=t+.035
    -- Amortize discovery across frames. Packet updates seed nearby indices immediately.
    for _=1,100 do
        if C.mobIndex(scanIndex) then entities[scanIndex]=true else entities[scanIndex]=nil end
        scanIndex=scanIndex+1
        if scanIndex>=0x8FF then scanIndex=1; scanned=true; net.scans=net.scans+1; nextScan=t+2.5; break end
    end
end
local function flushNative(t)
    if not pendingNative or t<nextNative then return end
    local n=pendingNative; pendingNative=nil
    local ent=GetEntity(n.index)
    if not ent or C.id(ent)~=n.id or not C.eligible(ent,C.friendsCached()) then return end
    if C.switchPacket(n.bytes) then
        nextNative=t+.10
        net.switches=net.switches+1
        if swap and swap.id==n.id then swap.at=t end
    else flash('Unable to switch target') end
end
local function switch(dir)
    local found,live={},{}
    local friends=C.friendsCached()
    for i in pairs(entities) do
        local e=GetEntity(i)
        if C.eligible(e,friends) then
            local sid=C.id(e)
            if not live[sid] then
                local v={index=i,id=sid,name=e.Name or 'Enemy',distance=C.distance(e)}
                live[sid]=v; found[#found+1]=v
            end
        end
    end
    local ordered={}
    for _,sid in ipairs(ring) do if live[sid] then ordered[#ordered+1]=live[sid]; live[sid]=nil end end
    table.sort(found,function(a,b) if a.distance==b.distance then return a.id<b.id end; return a.distance<b.distance end)
    for _,v in ipairs(found) do if live[v.id] then ordered[#ordered+1]=v; live[v.id]=nil end end
    ring={}
    local j
    local sid=swap and swap.id or uid
    for k,v in ipairs(ordered) do ring[k]=v.id; if v.id==sid then j=k end end
    if #ordered==0 or (#ordered==1 and j) then
        if not scanned then pendingCycle={dir=dir,untilAt=now()+1.5}; flash('Finding nearby enemies')
        else pendingCycle=nil; flash('No other nearby enemy') end
        return
    end
    pendingCycle=nil
    local goal=ordered[j and ((j-1+dir)%#ordered+1) or (dir>0 and 1 or #ordered)]
    local ent=GetEntity(goal.index)
    if not ent or C.id(ent)~=goal.id or not C.eligible(ent,friends) then return end
    C.cancel('Switching enemy')
    local bytes={0x1A,0x0E,0,0}
    local function put(n,count) for _=1,count do bytes[#bytes+1]=n%256; n=math.floor(n/256) end end
    put(goal.id,4); put(goal.index,2); put(15,2); put(0,16)
    pendingNative={index=goal.index,id=goal.id,bytes=bytes}
    swap=linked and session and {id=goal.id,index=goal.index,at=now()} or nil
    flushNative(now())
    C.select(ent) -- immediate local feedback; server snapshot confirms actual battle target
    uid=goal.id; state=cache[uid]; desired=nil; animPart=0; pendingSteps=0; confirmUntil=now()+.22
    if linked then intent(uid,0) end
    flash('Target  /  '..goal.name:sub(1,35),.7)
end
local function aim(dir)
    if not linked then return end
    if not state or #state.list==0 then
        if session then pendingSteps=math.max(-12,math.min(12,pendingSteps+dir)) end
        flash('Acquiring anatomy'); return
    end
    local start=desired or state.aim
    local pos=1
    for j,i in ipairs(state.list) do if i==start then pos=j; break end end
    for n=1,#state.list do
        local i=state.list[(pos-1+dir*n)%#state.list+1]
        if state.hp[i]>0 then
            desired=i; intent(uid,i); return
        end
    end
end
local function operate(k)
    if not enabled or not C.battle() then return end
    if k=='part' or k=='down' then aim(1)
    elseif k=='up' then aim(-1)
    elseif k=='enemy' or k=='right' then switch(1)
    elseif k=='left' then switch(-1)
    elseif k=='torso' and state then desired=1; intent(uid,1) end
end
-- R1 is the exclusive precision modifier. Keep the native D-pad goals intact.
-- Selection is previewed locally, then committed exactly once on release.
local aimPoints={[2]={0,-1},[3]={.43,-.9},[4]={-1,-.15},[5]={1,-.15},
    [6]={0,1},[7]={-1,-.25},[8]={.8,.65},[9]={-.65,.4},[10]={1,.12},[11]={.4,.3}}
local function canPrecision()
    return enabled and linked and pad and stick and state and session and allowed and C.battle() and state.id==uid
        and current()==uid
end
local precisionMask=0
local function stepPreview(dir)
    if not state or #state.list==0 then return end
    local pos=1
    for j,k in ipairs(state.list) do if k==preview then pos=j;break end end
    for n=1,#state.list do
        local k=state.list[(pos-1+dir*n)%#state.list+1]
        if (state.hp[k] or 0)>0 then preview=k;return end
    end
end
local function beginPrecision(t)
    if holdAt then return true end
    if precisionBlocked or not canPrecision() then return false end
    if C.focusHold and not C.focusHold() then return false end
    holdAt=t; lastInput=t;precisionSid=uid;precisionSpawn=state.spawn
    precisionMask=0;preview=desired or state.aim;stickActive=true;analogCandidate=nil;stickAt=0
    lease('H');leaseAt=t;checkPadAt=t+.12
    if visual.sound and C.play then pcall(C.play,'aim') end
    return true
end
local function endPrecision(commit)
    local part=preview
    local same=holdAt and state and state.id==precisionSid and state.spawn==precisionSpawn and uid==precisionSid and current()==uid
    clearPrecision()
    if commit and same and part and (state.hp[part] or 0)>0 and C.battle() then
        if part~=(desired or state.aim) then desired=part;intent(uid,part);publish(now(),false) end
    end
    if not precisionBlocked and canPrecision() then lease('A');leaseAt=now() end
end
local function input(e)
    if e.injected then return end
    local b=tonumber(e.button)
    local pressed=tonumber(e.state)==1
    if b==9 then
        if pressed then
            if beginPrecision(now()) then buttonHeld=true;lastInput=now();e.blocked=true end
        else
            precisionBlocked=false
            if holdAt or buttonHeld then e.blocked=true;endPrecision(true) end
        end
        return
    end
    if holdAt then
        -- All buttons belong to precision mode. Left stick click centers the aim.
        e.blocked=true
        if b and b>=0 and b<=3 then
            local v=2^b
            local was=math.floor(precisionMask/v)%2==1
            if pressed and not was then
                precisionMask=precisionMask+v
                stepPreview((b==0 or b==2) and -1 or 1)
            elseif not pressed and was then precisionMask=precisionMask-v end
        end
        if b==6 and pressed and state and (state.hp[1] or 0)>0 then preview=1 end
        return
    end
    if b~=2 and b~=3 then return end
    if not pressed then if captured[b] then e.blocked=true end;captured[b]=nil;return end
    if captured[b] then e.blocked=true;return end
    if e.blocked or not enabled or not pad or not C.battle() or not C.chord() or not C.visible() then return end
    local sid=current()
    if sid==0 and not swap then return end
    if b==2 and linked and not session then readState(now()) end
    if b==2 and (not linked or not session) then return end
    captured[b]=true;e.blocked=true
    operate(b==2 and 'part' or 'enemy');publish(now(),false)
end
local function stickInput(e)
    if not C.readInput or (not holdAt and (not enabled or not linked or not pad or not stick or not allowed or not state)) then return end
    local buttons,x,y,neutral=C.readInput(e)
    if buttons==nil then
        if holdAt then precisionBlocked=true;endPrecision(false);flash('Precision input unavailable',1.2) end
        return
    end
    local down=math.floor(buttons/512)%2==1
    local t=now()
    rawDown=down
    if down then
        if not beginPrecision(t) then return end
        rawHeld=true
    elseif holdAt and rawHeld then
        -- True released raw shoulder, unless the button event is still latched
        -- (some Ashita builds mask the button from subsequent state callbacks).
        if not buttonHeld then endPrecision(true);precisionBlocked=false;return end
    elseif not holdAt then precisionBlocked=false;return end
    if not holdAt then return end
    if not allowed or not state or not enabled or state.spawn~=precisionSpawn or uid~=precisionSid then
        precisionBlocked=true;endPrecision(false);return
    end
    lastInput=t
    if not neutral() then precisionBlocked=true;endPrecision(false);return end
    stickActive=true
    if C.precisionPoll then return end
    y=-y
    local length=math.sqrt(x*x+y*y)
    if length<6553 then analogCandidate=nil;return end
    if length<13107 then return end
    local best,score=nil,.55
    local layout=C.aimLayout and C.aimLayout.id==uid and C.aimLayout.points or aimPoints
    for _,k in ipairs(state.list) do
        local pt=layout[k] or aimPoints[k]
        if k~=1 and pt and state.hp[k]>0 then
            local mag=math.sqrt(pt[1]^2+pt[2]^2)
            if mag>.001 then
                local q=(x*pt[1]+y*pt[2])/(length*mag)
                if k==preview then q=q+.075 end
                if q>score then best,score=k,q end
            end
        end
    end
    if best and best~=preview then
        if analogCandidate~=best then analogCandidate=best;analogSince=t
            -- Immediate first directional selection; later changes need a tiny
            -- stable dwell to keep diagonal boundary transitions from flickering.
            if stickAt==0 then preview=best;stickAt=t end
        elseif t-analogSince>=.035 then preview=best;stickAt=t end
    else analogCandidate=nil end
end
local function release()
    if session and linked then intent(0,1,3); publish(now(),true) end
end
local function command(e)
    local c=(e.command or ''):lower()
    if c~='/anatomy' and not c:match('^/anatomy%s') then return end
    e.blocked=true
    local k=c:match('^/anatomy%s+(%w+)')
    if k=='off' then release(); enabled=false; invalidate()
    elseif k=='on' or k=='link' then enabled=true; linked=true; invalidate()
    elseif k=='standalone' then release(); linked=false; invalidate()
    elseif k=='pad' then pad=not pad;clearPrecision(); C.say('Anatomy controller '..(pad and 'on' or 'off'))
    elseif k=='solo' or k=='squad' or k=='focus' then
        preference=k=='solo' and 1 or k=='focus' and 4 or 2
        if linked then intent(uid,desired or (state and state.aim) or 0,preference) end
        C.say(k=='solo' and 'Personal targeting' or k=='focus' and 'Squad focus' or 'Independent squad targeting')
    elseif k=='assign' then
        local name,part=c:match('^/anatomy%s+assign%s+([%a%-]+)%s+(.+)$')
        local lookup={auto=0,focus=12,torso=1,head=2,eyes=3,arm=4,main=4,guard=5,legs=6,wings=7,tail=8,shell=9,pincers=10,core=11}
        local value=part and lookup[part]
        if session and name and #name<=24 and value~=nil then
            assignment=name..':'..value;intent(uid,desired or (state and state.aim) or 0,preference);assignmentSeq=seq
        else C.say('/anatomy assign Name arm|guard|legs|head|eyes|shell|core|auto|focus (in combat)') end
    elseif k=='preset' then
        local v=c:match('^/anatomy%s+preset%s+(%w+)$')
        if v=='low' or v=='balanced' or v=='cinematic' then
            visual.preset=v;visual.intensity=v=='low' and .35 or v=='cinematic' and 1 or .75
            visual.squad=v~='low';fx=v=='low' and 'clean' or 'full'; C.say('Anatomy preset '..v)
        end
    elseif k=='intensity' or k=='opacity' or k=='size' or k=='headery' or k=='headerx' or k=='headerw' then
        local v=tonumber(c:match('^/anatomy%s+%w+%s+([%-%.%d]+)$'))
        if v then
            if k=='intensity' then visual.intensity=math.max(0,math.min(1,v/100));visual.preset='custom'
            elseif k=='opacity' then visual.opacity=math.max(.2,math.min(1,v/100));visual.preset='custom'
            elseif k=='size' then visual.scale=math.max(.7,math.min(1.35,v/100))
            elseif k=='headery' then visual.headerY=math.max(140,math.min(300,v))
            elseif k=='headerx' then visual.headerX=math.max(-350,math.min(350,v))
            elseif k=='headerw' then visual.headerW=math.max(170,math.min(280,v)) end
        end
    elseif k=='detail' then visual.detail=not visual.detail
    elseif k=='squadfx' then visual.squad=not visual.squad
    elseif k=='sound' then visual.sound=not visual.sound
    elseif k=='fx' then
        local choice=c:match('^/anatomy%s+fx%s+(%w+)$')
        if choice=='full' or choice=='clean' or choice=='off' then fx=choice; C.say('Injury effects '..fx) end
    elseif k=='world' then world=not world; C.say('World markers '..(world and 'on' or 'off'))
    elseif k=='stick' then stick=not stick;clearPrecision();C.say('Stick aim '..(stick and 'on' or 'off'))
    elseif k=='sync' then invalidate()
    elseif k=='status' then C.say(string.format('Anatomy %s | reads %d | writes %d | switches %d | index passes %d | ack %d/%d',session and 'linked' or 'waiting',net.reads,net.writes,net.switches,net.scans,ack,seq))
    elseif k then operate(k)
    else C.say('/anatomy part | enemy | torso | solo | squad | focus | assign | fx full/clean/off | preset low/balanced/cinematic | detail | size | headery | headerx | intensity | opacity | squadfx | sound | world | stick | pad | sync | status | standalone | link | on | off') end
    if ({preset=true,intensity=true,opacity=true,size=true,headery=true,headerx=true,headerw=true,detail=true,squadfx=true,sound=true,fx=true,world=true,stick=true})[k] then savePrefs() end
end
local palette,flags,explicitText
local function draw(t,cur)
    if not img or not (displayAllowed or allowed or t<fullUntil) then return end
    local banner=t<noticeUntil
    if not state and not banner and not swap then return end
    if hud then
        local i=state and (preview or desired or state.aim) or 1
        local hp=state and state.hp[i] or 100
        if i==1 and cur and C.id(cur)==uid then hp=tonumber(cur.HPPercent) or 100 end
        hp=math.max(0,math.min(100,hp))
        if animPart~=i then animPart=i;animHp=hp else animHp=animHp+(hp-animHp)*math.min(1,math.max(.10,(t-lastFrame)*18)) end
        hud(t,cur and C.id(cur)==uid and cur or nil,state,i,hp,banner and notice or '',burst,{world=world,fx=fx,menu=not allowed,pending=desired~=nil or swap~=nil,anim=animHp,pad=pad,breakPart=breakSid==uid and breakPart or 0,stick=stickActive,visual=visual,preview=preview~=nil,fullUntil=fullUntil})
        return
    end
    local ds=img.GetIO().DisplaySize
    local scale=math.min(ds.x/1280,ds.y/720)
    if scale<=0 then return end
    local w,h=440,156
    local x,y=ds.x/2-w*scale/2,125*scale
    if not palette then
        local function c(r,g,b,a) return img.GetColorU32({r,g,b,a or 1}) end
        palette={bg=c(.025,.049,.075,.94),edge=c(.55,.46,.29),gold=c(.96,.82,.53),ink=c(.96,.96,.91),
        muted=c(.65,.72,.77),teal=c(.45,.94,.84),red=c(1,.43,.32),track=c(.12,.17,.21),
        selected=c(.12,.27,.31),chip=c(.065,.105,.14),dark=c(.075,.04,.045),alert=c(.24,.071,.055)}
        flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,
        ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoBackground,
        ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_NoFocusOnAppearing)
    end
    local P=palette
    local function pt(a,b) return {x+a*scale,y+b*scale} end
    img.SetNextWindowPos({x,y},ImGuiCond_Always); img.SetNextWindowSize({w*scale,h*scale},ImGuiCond_Always)
    local opened=img.Begin('##XIA_CombatFocus',nil,flags)
    local ok,err=pcall(function()
        if not opened then return end
        local d=img.GetWindowDrawList(); local font=img.GetFont()
        local function rect(a,b,c,z,col) d:AddRectFilled(pt(a,b),pt(a+c,b+z),col,3*scale) end
        local function txt(a,b,s,size,col)
            if explicitText==nil then
                explicitText=pcall(function() d:AddText(font,size*scale,pt(a,b),col,s) end)
                if explicitText then return end
            end
            if explicitText then d:AddText(font,size*scale,pt(a,b),col,s)
            else d:AddText(pt(a,b),col,s) end
        end
        rect(0,0,w,h,P.bg); rect(0,0,w,2,P.gold); rect(0,h-1,w,1,P.edge)
        local i=state and (desired or state.aim) or 1
        local hp=state and state.hp[i] or 100
        if i==1 and cur and C.id(cur)==uid then hp=tonumber(cur.HPPercent) or 100 end
        hp=math.max(0,math.min(100,hp))
        if animPart~=i then animPart=i; animHp=hp else animHp=animHp+(hp-animHp)*math.min(1,math.max(.06,(t-lastFrame)*14)) end
        local base=rates[i]
        if state and state.hp[6]==0 then if i==2 then base=base+1 elseif i==3 then base=base+8 end end
        if state and state.hp[3]==0 and i==2 then base=base+1 end
        txt(14,8,state and short[i] or (swap and 'SWITCHING' or t<burst and 'BREAKPOINT' or 'TARGET'),24,P.ink)
        if state then txt(220,12,base..'% AIM',17,P.gold) end
        if state then txt(353,10,math.floor(hp+.5)..'%',20,hp<=25 and P.red or P.teal) end
        rect(14,38,412,7,P.track); if state then rect(14,38,412*animHp/100,7,hp<=25 and P.red or P.teal) end
        if state then txt(14,51,i==2 and not state.fatal and 'Disorient enemy' or effects[i],18,P.muted) end
        if desired or swap then txt(332,54,'SYNC',15,P.gold) end
        if state then
            local n=#state.list
            local columns=math.min(4,math.ceil(n/2))
            local cw=(412-(columns-1)*5)/columns
            for j,k in ipairs(state.list) do
                local v=state.hp[k]; if k==1 and cur and C.id(cur)==uid then v=tonumber(cur.HPPercent) or 100 end
                local px=14+((j-1)%columns)*(cw+5)
                local py=77+math.floor((j-1)/columns)*28
                rect(px,py,cw,25,k==i and P.selected or v==0 and P.dark or P.chip)
                if k==i then rect(px,py,3,25,P.gold) end
                txt(px+6,py+2,short[k],math.min(15,(cw-10)/(#short[k]*.58)),v==0 and P.muted or k==i and P.ink or P.muted)
                rect(px+5,py+21,cw-10,2,P.track)
                if v>0 then rect(px+5,py+21,(cw-10)*v/100,2,v<=25 and P.red or k==i and P.gold or P.teal)
                else rect(px+5,py+11,cw-10,2,P.red) end
            end
        else txt(14,88,swap and 'Changing enemy...' or 'Standard combat',18,P.muted) end
        if banner then
            rect(9,135,422,18,t<burst and P.alert or P.chip)
            txt(15,135,notice,15,t<burst and P.red or P.gold)
        else txt(14,135,pad and 'LEFT  Body part    /    RIGHT  Enemy' or 'Controller shortcuts off',15,P.gold) end
    end)
    img.End()
    if not ok then error(err) end
end
local function tick()
    if not enabled then return end
    local t=now()
    local fighting=C.battle()
    if not fighting then
        if holdAt then precisionBlocked=true;clearPrecision() elseif t-leaseAt>.15 then clearLease();leaseAt=t end;pendingNative=nil
        if uid~=0 or session then
            endedAt=endedAt or t
            readState(t)
            if t<burst or t-endedAt<.7 then
                state=nil
                if t<noticeUntil then draw(t,nil) end
                return
            end
            release(); invalidate()
        end
        -- Discover targets incrementally while idle too, avoiding a first-press full scan.
        if C.ready() then warm(t) end
        return
    end
    endedAt=nil
    flushNative(t)
    warm(t)
    if t>=nextCheck then allowed=C.visible(); displayAllowed=C.displayVisible and C.displayVisible() or allowed; nextCheck=t+.075 end
    local sid,cur=current()
    if sid>0 then lastCombatSid=sid end
    if cur and cur.TargetIndex then remember(tonumber(cur.TargetIndex) or 0) end
    if not swap and t>=confirmUntil and sid~=uid and (allowed or sid~=0 and not state) then
        uid=sid; state=cache[uid]; desired=nil; animPart=0; pendingSteps=0
        if linked and session then intent(uid,0) end
    end
    readState(t)
    if holdAt then
        local disconnected,physicalRelease=false,false
        if C.controllerLive and t>=checkPadAt then
            checkPadAt=t+.10
            local live,down=C.controllerLive()
            disconnected=not live
            -- Raw state or the independently sampled pad can prove a release
            -- when another addon swallowed the discrete release event.
            physicalRelease=live and down==false and t-holdAt>.22
        end
        if C.precisionPoll then
            local mask,rx,ry=C.precisionPoll()
            if mask and math.floor(mask/512)%2==1 then
                lastInput=t
                local d=mask%16
                for _,v in ipairs({1,2,4,8}) do
                    if math.floor(d/v)%2==1 and math.floor(precisionMask/v)%2==0 then
                        stepPreview((v==1 or v==4) and -1 or 1)
                    end
                end
                precisionMask=d
                local length=math.sqrt(rx*rx+ry*ry)
                if length>13107 then
                    local best,score=nil,.55
                    local layout=C.aimLayout and C.aimLayout.id==uid and C.aimLayout.points or aimPoints
                    for _,k in ipairs(state.list) do
                        local pt=layout[k] or aimPoints[k]
                        if k~=1 and pt and state.hp[k]>0 then
                            local mag=math.sqrt(pt[1]^2+pt[2]^2)
                            if mag>.001 then
                                local q=(rx*pt[1]-ry*pt[2])/(length*mag)+(k==preview and .075 or 0)
                                if q>score then best,score=k,q end
                            end
                        end
                    end
                    if best then preview=best end
                end
            end
        end
        if not canPrecision() or state.spawn~=precisionSpawn or uid~=precisionSid or t-lastInput>.55 or disconnected then
            precisionBlocked=true;endPrecision(false)
        elseif physicalRelease then endPrecision(true)
        else
            if preview and (state.hp[preview] or 0)<=0 then preview=state.aim end
            if t-leaseAt>.08 then
                lease('H');leaseAt=t
                if C.focusHold then C.focusHold() end
            end
        end
    elseif t-leaseAt>.08 then
        if canPrecision() and not precisionBlocked then lease('A') else clearLease() end
        leaseAt=t
    end
    if pendingSteps~=0 and state then
        local dir=pendingSteps>0 and 1 or -1
        for _=1,math.abs(pendingSteps) do aim(dir) end
        pendingSteps=0
    end
    if pendingCycle then
        if t>=pendingCycle.untilAt then pendingCycle=nil
        elseif scanned and allowed then local dir=pendingCycle.dir; pendingCycle=nil; switch(dir) end
    end
    if swap and t-swap.at>1.15 then
        local actual=state and state.id or 0
        -- If the server didn't accept the switch, use its last reported battle target.
        if lastRaw then local r=parse(lastRaw); actual=r and r.id or actual end
        if actual~=0 and actual~=swap.id then
            for i in pairs(entities) do local ent=GetEntity(i); if C.id(ent)==actual then C.select(ent); break end end
            uid=actual; state=cache[actual]; desired=nil; intent(actual,0)
        end
        swap=nil; flash('Target not confirmed')
    end
    if session and t-lastSeen>3 then clearPrecision();session=nil; state=nil; desired=nil; pendingSteps=0; lastRaw=nil; flash('Anatomy waiting for server') end
    publish(t,false)
    draw(t,cur); lastFrame=t
end
local function bind(event,fn)
    local warned=false
    ashita.events.register(event,'engage_anatomy_'..event,function(e)
        local ok,err=pcall(fn,e)
        if not ok then clearPrecision() end
        if not ok and not warned then warned=true; C.say('Anatomy '..event..' '..tostring(err)) end
    end)
end
bind('command',command)
bind('xinput_button',input)
bind('xinput_state',stickInput)
bind('d3d_present',tick)
bind('packet_in',function(e)
    if e.id==0x00A or e.id==0x00B then invalidate(); captured={}; entities={}; scanIndex=1; scanned=false; nextScan=0
    elseif e.id==0x00E and type(e.data)=='string' and #e.data>=10 then
        local i=e.data:byte(9)+256*e.data:byte(10)
        remember(i)
    end
end)
bind('unload',function() clearPrecision();release() end)
-- Also suppress old server records if installed over an older setup; never hide arbitrary chat.
bind('text_in',function(e)
    if type(e.message)=='string' and (e.message:match('^XIA[02]|%d+|Z$') or e.message:match('^XIA1|%d+|%d+|[01]|%d+|[%d:,]+|Z$')) then e.blocked=true end
end)
end
