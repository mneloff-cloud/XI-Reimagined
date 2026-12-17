-- Personal counters. Data-only file, never execute saved content.
local M={}
local keys={'started','seconds','xp','lp','gil','rewards','learned','levels','notices','deaths','crits','hits','misses','damage','besthit','kills','spent','crafts','failedcrafts'}
local function fresh() local r={zones={}}; for _,k in ipairs(keys) do r[k]=0 end; r.started=os.time(); return r end
function M.new(root) return {root=root,owner=nil,data=fresh(),dirty=false,last=0,clock=nil} end
local function path(s,id) return s.root..'/config/addons/xi-ledger-'..id..'.txt' end
local function read(p)
 local f=io.open(p,'r'); if not f then return nil end
 local r=fresh(); local valid=f:read('*l')=='XILEDGER1'; local done=false
 if valid then for line in f:lines() do
   if line=='END' then done=true; break end
   local k,v=line:match('^(%a+)=(%d+)$'); local n=tonumber(v)
   if n and n<=1e15 then if k=='zone' and n>0 and n<10000 then r.zones[n]=true elseif type(r[k])=='number' then r[k]=n end end
 end end; f:close(); return done and r or nil
end
function M.save(s)
 if not s.owner or not s.dirty then return true end
 local p=path(s,s.owner); local f=io.open(p..'.tmp','w'); if not f then return false end
 f:write('XILEDGER1\n'); for _,k in ipairs(keys) do f:write(k,'=',string.format('%.0f',s.data[k]),'\n') end
 for z in pairs(s.data.zones) do f:write('zone=',z,'\n') end; f:write('END\n'); f:close()
 -- Preserve last good record if replacement fails.
 local old=io.open(p,'r'); if old then old:close(); os.remove(p..'.bak'); if not os.rename(p,p..'.bak') then return false end end
 if not os.rename(p..'.tmp',p) then os.rename(p..'.bak',p); return false end
 s.dirty=false; return true
end
function M.sync(s,id,t,zone)
 if id and (type(id)~='number' or id<=0 or id%1~=0) then id=nil end
 if s.owner~=id then M.save(s); s.owner=id; s.data=id and (read(path(s,id)) or read(path(s,id)..'.bak')) or fresh(); s.data=s.data or fresh(); s.dirty=false; s.clock=t; s.last=t end
 if not id then return end
 if s.clock and t-s.clock>=1 then local dt=math.floor(t-s.clock); if dt<=120 then s.data.seconds=s.data.seconds+dt; s.dirty=true end; s.clock=t end
 if type(zone)=='number' and zone>0 and not s.data.zones[zone] then s.data.zones[zone]=true; s.dirty=true end
 if t-s.last>=30 then s.last=t; M.save(s) end
end
function M.add(s,k,n) if not s.owner or type(s.data[k])~='number' then return end; s.data[k]=s.data[k]+(n or 1); s.dirty=true end
local function amount(v) return v and tonumber((v:gsub(',',''))) end
function M.combat(s,line,name)
 if not s.owner or not name or name=='' then return end
 local l=line:lower(); name=name:lower(); local who,rest=l:match('^([%w_%-]+) (.+)$'); if not who then return end
 local own=who=='you' or who==name
 if own then
  if rest:match('^was defeated by .+[%.!]$') or rest:match('^were defeated by .+[%.!]$') or rest=='fall to the ground.' or rest=='falls to the ground.' then M.add(s,'deaths'); return end
  if rest:match('^defeats? .+[%.!]$') then M.add(s,'kills'); return end
  if rest:match('^miss ') or rest:match('^misses ') then M.add(s,'misses'); return end
  local crit=rest:match('^scores? a critical hit')~=nil
  local n=amount(rest:match('^hits? .- for ([%d,]+) points? of damage[%.!]$') or rest:match('^scores? a critical hit[!%.]? .- takes? ([%d,]+) points? of damage[%.!]$'))
  if crit then M.add(s,'crits') end
  if n then M.add(s,'hits'); M.add(s,'damage',n); if n>s.data.besthit then s.data.besthit=n; s.dirty=true end end
  local spend=amount(rest:match('^buy .+ for ([%d,]+) gil%.$') or rest:match('^pay ([%d,]+) gil%.$')); if spend then M.add(s,'spent',spend) end
  if rest:match('^synthesized .+[%.!]$') or rest:match('^synthesize .+[%.!]$') then M.add(s,'crafts') end
  if rest:match('^fail[s]? to synthesize .+[%.!]$') or rest:match('^failed to synthesize .+[%.!]$') then M.add(s,'failedcrafts') end
 elseif l:sub(1,#name+1)==name.."'" and l:sub(#name+2):match('^s ranged attack scores a critical hit') then M.add(s,'crits') end
end
function M.zonecount(s) local n=0; for _ in pairs(s.data.zones) do n=n+1 end; return n end
function M.progress(s,name)
 if not s.owner or not name then return nil end
 local f=io.open(s.root..'/config/addons/xi-ledger-progress.tsv','r'); if not f then return nil end
 local l=f:read('*l'); f:close(); if not l then return nil end
 local who,id,stamp,q,a,m,b=l:match('^XILEDGER1\t([^\t]+)\t(%d+)\t(%d+)\t(%d+)\t(%d+)\t(%d+)\t(%d+)$')
 if who~=name or tonumber(id)~=s.owner or not stamp or math.abs(os.time()-tonumber(stamp))>60 then return nil end
 return {quests=tonumber(q),active=tonumber(a),missions=tonumber(m),activeM=tonumber(b)}
end
return M
