local M={}
function M.parse(raw, recent)
    if type(raw)~='string' then return nil end
    local s=raw:gsub('[\030\031].',''):gsub('\127[1234567]',''):gsub('[%z\001-\031\127]',' '):lower():gsub('^%s+',''):gsub('%s+',' ')
    local labelled=s:match('^play%s*time%f[%W]') or s:match('^total%s+play%s*time%f[%W]') or s:match('^your%s+total%s+play%s*time%f[%W]') or s:match('^your%s+play%s*time%f[%W]') or s:match('^you have played%s+for') or s:match('^cumulative%s+play%s*time%f[%W]') or s:match('^the%s+total%s+play%s*time%f[%W]') or s:match('^total%s+time%s+played%f[%W]') or s:match('^your%s+total%s+time%s+played%f[%W]') or s:match('^total%s+time%s+spent%s+playing%f[%W]') or s:match('^you have been playing%s+for') or s:match('^time%s+played%f[%W]')
    local d=s:match('(%d+)%s*days?'); local h=s:match('(%d+)%s*hours?'); local m=s:match('(%d+)%s*minutes?'); local sec=s:match('(%d+)%s*seconds?')
    local cd,ch,cm,cs=s:match('(%d+)%s*days?[, :]+(%d+):(%d%d):(%d%d)'); if cd then d,h,m,sec=cd,ch,cm,cs elseif not (d or h or m or sec) then h,m,sec=s:match('(%d+):(%d%d):(%d%d)') end
    if not labelled then
        -- A response without a heading is accepted only in the short native-request window and only with a complete time breakdown.
        if not recent or not (d and h and m and sec) then return nil end
        local rest=s:gsub('%d+%s*days?',''):gsub('%d+%s*hours?',''):gsub('%d+%s*minutes?',''):gsub('%d+%s*seconds?',''):gsub('%f[%a]and%f[%A]',''):gsub('[%s%p]','')
        if rest~='' then return nil end
    end
    if not (d or h or m or sec) then return nil end
    local n=(tonumber(d) or 0)*86400+(tonumber(h) or 0)*3600+(tonumber(m) or 0)*60+(tonumber(sec) or 0)
    if n<0 or n>3155760000 then return nil end
    return n
end
function M.format(n)
    if n==nil then return 'Awaiting /playtime' end
    n=math.max(0,math.floor(n)); local h=math.floor(n/3600); local m=math.floor(n/60)%60
    return string.format('%d:%02d:%02d',h,m,n%60)
end
function M.owner()
    local ok,id=pcall(function() local mm=AshitaCore:GetMemoryManager(); if mm:GetPlayer():GetLoginStatus()~=2 then return nil end; return tonumber(mm:GetParty():GetMemberServerId(0)) end)
    return ok and id and id>0 and id or nil
end
function M.new() return {owner=nil,seconds=nil,started=nil,requested=nil} end
function M.sync(st,t)
    local id=M.owner(); if id~=st.owner then st.owner=id; st.seconds=nil; st.requested=nil; st.started=id and t or nil end
    return id
end
function M.capture(st,raw,t)
    if not M.sync(st,t) then return false end
    local n=M.parse(raw,st.requested and t>=st.requested and t-st.requested<=12); if n==nil then return false end; st.seconds=n; return true
end
function M.captureEvent(st,e,t)
    if M.capture(st,e.message,t) then return true end
    if e.message_modified~=e.message then return M.capture(st,e.message_modified,t) end
    return false
end
return M
