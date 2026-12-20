-- XI Gambit Library: data-only imports, using the already installed Forever codec.
local L={}
local JOBS={}
for j in ('WAR MNK WHM BLM RDM THF PLD DRK BST BRD RNG SAM NIN DRG SMN BLU COR PUP DNC SCH GEO RUN'):gmatch('%S+') do JOBS[j]=true end
L.jobs=JOBS
local function clean(t) return tostring(t or ''):gsub('[%c]',' '):sub(1,160) end
function L.open(root)
    local base=root..'addons/Gambits/'
    local codec=assert(loadfile(base..'share_code.lua'))()
    local ed=assert(loadfile(base..'squad_editor.lua'))()
    assert(type(codec.decode)=='function' and type(ed.encode_rule)=='function' and type(ed.decode_rule)=='function','Unsupported Gambits installation')
    return {codec=codec,ed=ed}
end
function L.collect(paths)
    local lines,seen,notes={}, {}, {}
    for _,src in ipairs(paths) do
        local f=io.open(src.path,'rb')
        if f then
            local data=f:read(262145) or ''; f:close()
            if #data>262144 then notes[#notes+1]=src.label..' exceeds 256 KB; skipped.'
            else
                for line in data:gmatch('[^\r\n]+') do
                    line=line:gsub('^\239\187\191',''):match('^%s*(.-)%s*$')
                    if line~='' and line:sub(1,1)~='#' and line:sub(1,2)~='--' then
                        line=line:gsub('[%s`]', '')
                        if not seen[line] and #lines<100 then
                            lines[#lines+1]={code=line,source=src.label}; seen[line]=true
                        elseif #lines>=100 then notes[#notes+1]='First 100 unique builds shown.'; return lines,notes end
                    end
                end
            end
        end
    end
    return lines,notes
end
local function words(t) return tostring(t or ''):gsub('_',' ') end
local function safeLabel(fn, fallback, ...)
    if type(fn)=='function' then local ok,v=pcall(fn,...); if ok and type(v)=='string' and v~='' then return clean(v) end end
    return clean(fallback)
end
local function ruleDetails(ed,r)
    local detail={}
    local action=safeLabel(ed.action_text,words(r.kind)..' '..words(r.name),r)
    local target=safeLabel(ed.target_label,words(r.target),r.target)
    if r.rolesIn then target=target..' | Include: '..words(r.rolesIn) end
    if r.rolesOut then target=target..' | Exclude: '..words(r.rolesOut) end
    detail[#detail+1]='Target: '..target
    for i=1,8 do
        local key=i==1 and 'cond' or 'cond'..i
        local arg=i==1 and 'arg' or 'arg'..i
        if r[key] then
            local subject=r['of'..i]
            local who=subject and (ed.SUBJECT_NAMES and ed.SUBJECT_NAMES[subject] or words(subject)) or nil
            local label=safeLabel(ed.cond_text,words(r[key])..' '..words(r[arg]),r[key],r[arg])
            local prefix=i==1 and 'When ' or (r['or'..i] and 'OR ' or 'AND ')
            detail[#detail+1]=prefix..(who and (who..': ') or '')..label
        end
    end
    local flags={}
    if r.level then flags[#flags+1]='Min level '..r.level end
    if r.retry then flags[#flags+1]='Retry '..r.retry..'s' end
    if r.ooc then flags[#flags+1]='Out of combat' end
    if r.wake then flags[#flags+1]='Wake to act' end
    if r.early then flags[#flags+1]='Refresh early' end
    if #flags>0 then detail[#detail+1]=table.concat(flags,' | ') end
    if r.gs or r.gss then detail[#detail+1]='Gear binding: '..words(r.gs or r.gss) end
    return {title=action,detail=detail,on=r.on~=false,target=target}
end
function L.decode(api,item)
    local entry={name='Invalid build',source=item.source,rules={},preview={}}
    if #item.code>6000 or not item.code:match('^GS[%dA-Z][%w]+$') then entry.error='Expected one complete GS share code per line.'; return entry end
    local ok,d,why=pcall(api.codec.decode,item.code)
    if not ok or not d then entry.error=clean(ok and why or d); return entry end
    entry.name=clean(d.name); entry.job=d.job
    if not JOBS[d.job] or type(d.name)~='string' or #d.name>24 or not d.name:match('^[%w %-]+$') or not d.name:match('%w') or type(d.rules)~='table' or #d.rules<1 or #d.rules>32 then
        entry.error='Invalid job, name or rule count.'; return entry
    end
    if type(d.gear)=='table' and next(d.gear) then entry.error='Build has gear-set bindings; use the original editor for these.' end
    local enabled=false
    for i,r in ipairs(d.rules) do
        r.id=nil  -- never reuse another ruleset's row identities
        local good,p=pcall(ruleDetails,api.ed,r)
        entry.preview[i]=good and p or {title='Rule '..i,detail={'Preview unavailable.'},on=r.on~=false}
        if r.on~=false then enabled=true end
        local enc,w=pcall(api.ed.encode_rule,r)
        if not enc or type(w)~='string' or not w:match('^[%w_%.%,%-]+$') then entry.error='Rule '..i..' could not be encoded.'
        else
            local n=1; for _ in w:gmatch(',') do n=n+1 end
            local decoded=api.ed.decode_rule(w)
            if not decoded or not decoded.target or not decoded.cond then entry.error='Rule '..i..' is incomplete.'
            elseif n>16 or r.gs or r.gss then entry.error='Gear/alliance bindings require the original editor.'
            elseif (r.cond3 and not r.cond2) or (r.cond4 and not r.cond3) then entry.error='Rule '..i..' has a condition gap.'
            else
                -- Check the complete wire round trip. Never silently drop a rule.
                local again=api.ed.encode_rule(decoded)
                if again~=w then entry.error='Rule '..i..' could not be preserved exactly.' end
            end
            entry.rules[i]=w
        end
    end
    if not enabled then entry.error='At least one rule must be enabled.' end
    return entry
end
return L
