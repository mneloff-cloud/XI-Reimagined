-- Transaction engine: no Ashita dependencies; host adapter owns all I/O.
local M={}
function M.new(io)
    local E={state='idle'}
    local function finish(message)
        E.state='idle'; E.tx=nil; io.notice(message)
    end
    local function restore(message)
        local t=E.tx
        if not t then return end
        if io.context()~=t.context then finish('Character or zone changed; check your equipment.'); return end
        local pending=E.state=='equipping'
        E.state='restoring'; t.reason=message; t.deadline=io.now()+5; t.restored={}; t.restoreAfter=io.now()+(pending and 2 or .5)
        for _,v in ipairs(t.changes) do
            -- Never overwrite a different item manually equipped during the action.
            if io.equipped(v.slot)==v.want then io.equip(v.slot,v.old);t.restored[v.slot]=io.now() end
        end
    end
    function E:start(cmd,kind,id,gear)
        if self.state~='idle' then return false,'Gearshift is already handling an action.' end
        local ctx=io.context()
        if not ctx then return false,'Character unavailable.' end
        local t={cmd=cmd,kind=kind,id=id,context=ctx,target=io.target(),changes={},deadline=io.now()+4}
        local used={}
        for slot,want in pairs(gear) do
            local old=io.equipped(slot)
            if old==nil then return false,'Equipment not ready.' end
            if old~=want then
                if not io.available(want) or (old~=0 and not io.available(old)) then return false,'Gear missing or duplicate item name; no changes made.' end
                if used[want] then return false,'An item cannot occupy two slots.' end
                for other=1,16 do if other~=slot and io.equipped(other)==want then return false,'Selected item is equipped in another slot.' end end
                used[want]=true
                t.changes[#t.changes+1]={slot=slot,old=old,want=want}
            end
        end
        if #t.changes==0 then return false end -- native action can proceed
        table.sort(t.changes,function(a,b) return a.slot<b.slot end)
        self.tx=t; self.state='equipping'
        for _,v in ipairs(t.changes) do io.equip(v.slot,v.want) end
        io.notice('Preparing action equipment...')
        return true
    end
    function E:loadout(gear)
        if self.state~='idle' then return false,'Another gear transaction is active.' end
        local ctx=io.context(); if not ctx then return false,'Character unavailable.' end
        local t={context=ctx,changes={},deadline=io.now()+5}
        local used={}
        for slot,want in pairs(gear) do
            local old=io.equipped(slot)
            if old==nil then return false,'Equipment not ready.' end
            if old~=want and want~=0 then
                for other=1,16 do if other~=slot and io.equipped(other)==want then return false,'Move the item out of its other slot first.' end end
                if used[want] or not io.available(want) then return false,'Duplicate or unavailable item; no changes made.' end
                used[want]=true
            end
            if old~=want then t.changes[#t.changes+1]={slot=slot,old=old,want=want} end
        end
        table.sort(t.changes,function(a,b)return a.slot<b.slot end)
        if #t.changes==0 then return false,'Loadout already equipped.' end
        self.tx=t;self.state='loadout'
        for _,v in ipairs(t.changes) do io.equip(v.slot,v.want) end
        io.notice('Applying saved equipment loadout.')
        return true
    end
    function E:tick()
        local t=self.tx; if not t then return end
        if io.context()~=t.context then finish('Character or zone changed; check your equipment.'); return end
        local n=io.now()
        if self.state=='loadout' then
            local ready=true;for _,v in ipairs(t.changes) do if io.equipped(v.slot)~=v.want then ready=false;break end end
            if ready then finish('Loadout confirmed.') elseif n>=t.deadline then finish('Loadout incomplete. Check equipment.') end
        elseif self.state=='equipping' then
            local ready=true
            for _,v in ipairs(t.changes) do if io.equipped(v.slot)~=v.want then ready=false; break end end
            if io.target()~=t.target then restore('Target changed; action cancelled.')
            elseif ready then
                self.state='acting'; t.deadline=n+(t.kind=='ma' and 45 or 9)
                io.notice('Action equipment confirmed.'); io.action(t.cmd)
            elseif n>=t.deadline then restore('Equip not confirmed; action cancelled.')
            end
        elseif self.state=='acting' and n>=t.deadline then
            restore('No action result received; restoring gear.')
        elseif self.state=='restoring' then
            local ready=true
            for _,v in ipairs(t.changes) do
                local current=io.equipped(v.slot)
                if current==nil then ready=false elseif current==v.want then
                    ready=false
                    if not t.restored[v.slot] or n-t.restored[v.slot]>=1.5 then io.equip(v.slot,v.old);t.restored[v.slot]=n end
                end
            end
            if ready and n>=t.restoreAfter then finish(t.reason..' Gear restored or manually changed.')
            elseif n>=t.deadline then finish('Restore not confirmed. Check your equipment.')
            end
        end
    end
    function E:complete(kind,id)
        local t=self.tx
        if self.state=='acting' and t.kind==kind and (id==t.id or (kind=='ja' and (id+512==t.id or id-512==t.id))) then
            restore('Action resolved.')
        end
    end
    function E:cancel() if self.state=='loadout' then finish('Loadout cancelled. Check equipment.') elseif self.state~='idle' and self.state~='restoring' then restore('Gearshift cancelled.') end end
    return E
end
return M
