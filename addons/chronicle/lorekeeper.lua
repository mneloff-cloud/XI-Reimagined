-- Chronicle Lore Compendium: discovery, character encounter and travel records.
local M={}
local categories={'Locations','Characters','Nations','History & Story','Current location'}
local function norm(s) return tostring(s or ''):lower():gsub('%s+',' '):gsub('^ ',''):gsub(' $','') end
local function hex(s) return (s:gsub('.',function(ch) return string.format('%02x',ch:byte()) end)) end
local function unhex(s) if #s%2~=0 then return '' end; return (s:gsub('..',function(x) return string.char(tonumber(x,16)) end)) end
local function clean(s) return tostring(s or ''):gsub('[%c]',' '):sub(1,160) end
function M.new(data)
 local self={data=data,byid={},zoneEntries={},profiles={},seen={},visits={},notified={},people={},pending={},owner=nil,zone=nil,stable=0,active=nil,archive=false,index=1,category=1,page='categories',ready=false,voice_pending=false}
 for _,v in ipairs(data) do
  self.byid[v.id]=v
  for _,z in ipairs(v.zones or {}) do self.zoneEntries[norm(z)]=v end
  for _,n in ipairs(v.aliases or {}) do self.profiles[norm(n)]=v end
 end
 function self:bind(owner,cfg)
  if self.owner==owner then return end
  self.cache={}; self.owner=owner; self.seen={}; self.visits={}; self.notified={}; self.people={}; self.pending={}; self.active=nil; self.archive=false; self.zone=nil; self.ready=false; self.page='categories'; self.category=1; self.index=1; self.safeSince=nil; self.nextAt=nil
  for token in tostring(cfg.lore_seen or ''):gmatch('[^;]+') do local who,key=token:match('^(%d+):([%w_]+)$'); if who==owner and self.byid[key] then self.seen[key]=true end end
  for token in tostring(cfg.lore_visits or ''):gmatch('[^;]+') do local who,z=token:match('^(%d+):([%da-f]+)$'); if who==owner then local name=unhex(z); self.visits[norm(name)]=name end end
  for token in tostring(cfg.lore_notified_zones or ''):gmatch('[^;]+') do local who,z=token:match('^(%d+):([%da-f]+)$'); if who==owner then self.notified[norm(unhex(z))]=true end end
  for token in tostring(cfg.lore_people or ''):gmatch('[^;]+') do local who,n,z=token:match('^(%d+):([%da-f]+):([%da-f]+)$'); if who==owner then local name=unhex(n); local v=self.profiles[norm(name)]; self.people[v and v.id or norm(name)]={name=name,zone=unhex(z),profile=v} end end
 end
 local function append(cfg,key,token,save)
  local old=tostring(cfg[key] or ''); cfg[key]=old..(old~='' and ';' or '')..token
  local ok=pcall(save); if not ok then self.saveFailed=true end
 end
 function self:record(id,cfg,save)
  if self.seen[id] or not self.owner then return end
  self.cache={}; self.seen[id]=true; append(cfg,'lore_seen',self.owner..':'..id,save)
 end
 function self:visit(zone,cfg,save)
  zone=clean(zone); local key=norm(zone); if key=='' or not self.owner or self.visits[key] then return false end
  self.cache={}; self.visits[key]=zone; append(cfg,'lore_visits',self.owner..':'..hex(zone),save); return true
 end
 function self:knownPerson(name) return self.profiles[norm(name)]~=nil end
 function self:encounter(name,zone,cfg,save)
  name,zone=clean(name),clean(zone); if name=='' or zone=='' or not self.owner then return end
  local v=self.profiles[norm(name)]; local key=v and v.id or norm(name)
  if self.people[key] then return end
  self.cache={}; self.people[key]={name=name,zone=zone,profile=v}
  append(cfg,'lore_people',self.owner..':'..hex(name)..':'..hex(zone),save)
  if v then self:record(v.id,cfg,save) end
 end
 function self:queue(v,zone)
  if not v or self.seen[v.id] or (self.active and self.active.id==v.id) then return end
  for _,p in ipairs(self.pending) do if p.v.id==v.id then return end end
  self.pending[#self.pending+1]={v=v,zone=zone}
 end
 function self:context(text)
  if not self.owner or not self.zone then return end
  text=norm(text)
  for _,v in ipairs(self.data) do for _,term in ipairs(v.terms or {}) do if text:find('%f[%w]'..term..'%f[%W]') then self:queue(v,self.zone); break end end end
 end
 function self:entries(category)
  self.cache=self.cache or {}; local cacheKey=category or '*'; if self.cache[cacheKey] then return self.cache[cacheKey] end
  local out={}; local function add(v) out[#out+1]=v end
  if category=='Current location' then
   local z=self.zone; if z and self.visits[norm(z)] then
    for _,v in ipairs(self:entries('Locations')) do if norm(v.title)==norm(z) then add(v) end end
    for _,p in pairs(self.people) do if norm(p.zone)==norm(z) then local v=p.profile; add({title=v and v.title or p.name,category='Characters',text=(v and v.text or 'Encounter recorded. A researched biography is not available yet.')..'\n\nFirst recorded encounter: '..p.zone,source=v and v.source or 'In-game NPC encounter',id=v and v.id or nil}) end end
   end
   table.sort(out,function(a,b) if a.category~=b.category then return a.category=='Locations' end; return norm(a.title)<norm(b.title) end); self.cache[cacheKey]=out; return out
  end
  if not category or category=='Locations' then
   -- Each visited zone has its own record, even if the historical note is shared.
   local included={}
   for key,z in pairs(self.visits) do
    local v=self.zoneEntries[key]; included[v and v.id or key]=true
    add({title=z,category='Locations',text=(v and v.text or 'You have visited this location. No researched lore entry is available yet.'),source=v and v.source or 'In-game travel record',id=v and v.id or nil})
   end
   -- Migrate previous discoveries without pretending each associated zone was visited.
   for _,v in ipairs(self.data) do if self.seen[v.id] and v.category=='Locations' and not included[v.id] then add(v) end end
  end
  if not category or category=='Characters' then
   for _,p in pairs(self.people) do local v=p.profile; add({title=v and v.title or p.name,category='Characters',text=(v and v.text or 'Encounter recorded. A researched biography is not available yet.')..'\n\nFirst recorded encounter: '..p.zone,source=v and v.source or 'In-game NPC encounter',id=v and v.id or nil}) end
  end
  for _,v in ipairs(self.data) do if self.seen[v.id] and (v.category=='Nations' or v.category=='History & Story') and (not category or category==v.category) then add(v) end end
  table.sort(out,function(a,b) return norm(a.title)<norm(b.title) end); self.cache[cacheKey]=out; return out
 end
 function self:openArchive() self.archive=true; self.index=1; self.category=1; self.page='categories'; self.active=nil; self.ready=false end
 function self:closeArchive() self.archive=false; self.ready=false; self.active=nil; self.nextAt=(self.lastNow or 0)+2 end
 function self:selectedEntry() return self:entries(categories[self.category])[self.index] end
 function self:input(action)
  if not self.ready then return false end
  if self.archive then
   local n=#self:entries(categories[self.category]); local step=action=='left' and -5 or action=='right' and 5 or action=='up' and -1 or action=='down' and 1 or 0
   if self.page=='categories' then
    if step~=0 then self.category=math.max(1,math.min(#categories,self.category+(step<0 and -1 or 1)))
    elseif action=='confirm' then self.page='list'; self.index=1
    elseif action=='back' then self:closeArchive() end
   elseif self.page=='list' then
    if step~=0 then self.index=math.max(1,math.min(math.max(1,n),self.index+step))
    elseif action=='confirm' and n>0 then self.page='detail'
    elseif action=='back' then self.page='categories' end
   else
    if action=='back' then self.page='list'
    elseif step~=0 or action=='confirm' then self.index=math.max(1,math.min(n,self.index+(action=='confirm' and 1 or (step<0 and -1 or 1)))) end
   end
   return true
  elseif self.active and (action=='back' or action=='confirm') then
   self.active=nil; self.ready=false; self.nextAt=(self.lastNow or 0)+4; return false -- passive discovery does not steal game input
  end
  return false
 end
 function self:archiveView()
  if self.page=='categories' then
   local lines={tostring(#self:entries())..' records in your compendium.',''}
   for i,cat in ipairs(categories) do lines[#lines+1]=(i==self.category and '>  ' or '    ')..cat..'  ('..#self:entries(cat)..')' end
   return {title='LORE COMPENDIUM',text=table.concat(lines,'\n'),controls='D-pad: Select  |  A: Open  |  B: Close'}
  end
  local cat=categories[self.category]; local rows=self:entries(cat); self.index=math.max(1,math.min(math.max(1,#rows),self.index))
  if self.page=='detail' and rows[self.index] then
   local v=rows[self.index]; local source=v.source:match('https?://([^/]+)') or v.source
   return {title=cat..' / '..v.title,text=v.text..'\n\nSource: '..source,controls='Up/Down: Previous / next  |  A: Next  |  B: Back'}
  end
  local lines={}; local first=math.floor((self.index-1)/5)*5+1
  for i=first,math.min(first+4,#rows) do local v=rows[i]; lines[#lines+1]=(i==self.index and '>  ' or '    ')..v.title..(not v.id and '  [record]' or '') end
  if #lines==0 then lines={'No discoveries in this category yet.'} end
  return {title=cat..'  /  '..(#rows>0 and self.index or 0)..' of '..#rows,text=table.concat(lines,'\n'),controls='Up/Down: Select  |  Left/Right: Page  |  A: Read  |  B: Back'}
 end
 function self:resetZone() self.zone=nil; self.pending={}; self.active=nil; self.ready=false; self.archive=false; self.stable=0; self.safeSince=nil; self.nextAt=nil end
 function self:tick(now,owner,zone,safe,cfg,save,draw,voice)
  self.ready=false; self.lastNow=now
  if not owner or not zone then self:resetZone(); self.owner=nil; return end
  self:bind(owner,cfg)
  if zone~=self.zone then
   local wanted=self.archive and self.zone==nil; self:resetZone(); self.cache={}; self.archive=wanted; self.zone=zone; self.stable=now+4
   if cfg.lore_enabled~=false then
    local key=norm(zone); local v=self.zoneEntries[key]
    if not self.notified[key] then
     self.pending[#self.pending+1]={zone=zone,v={id=v and v.id or nil,title=zone,text=v and v.text or 'New location recorded in your compendium.',source=v and v.source,zoneDiscovery=true,voiceId=v and v.id or nil}}
    end
    self:queue(self.byid.crystal_war,zone)
   end
  end
  -- A location visit is recorded after the zone settles, independently of the optional popups.
  if now>=self.stable and cfg.lore_enabled~=false then self:visit(zone,cfg,save) end
  if not safe or now<self.stable then
   if self.active then if (self.active.zoneDiscovery and not self.notified[norm(zone)]) or (not self.active.zoneDiscovery and not self.seen[self.active.id]) then self.pending[#self.pending+1]={v=self.active,zone=zone} end; self.active=nil end
   self.safeSince=nil; return
  end
  self.safeSince=self.safeSince or now
  if self.archive then self.ready=draw(self:archiveView(),true,self.index,0)==true; return end
  if cfg.lore_enabled==false then self.active=nil; self.pending={}; return end
  if self.active and now-self.started>(self.active.zoneDiscovery and not self.active.id and 6 or 26) then self.active=nil; self.nextAt=now+3 end
  if not self.active and now-self.safeSince>=2 and now>=(self.nextAt or 0) then
   while #self.pending>0 do local p=table.remove(self.pending,1); if p.zone==zone and ((p.v.zoneDiscovery and not self.notified[norm(zone)]) or (not p.v.zoneDiscovery and not self.seen[p.v.id])) then self.active=p.v; self.started=now; self.voice_pending=true; break end end
  end
  if self.active then
   self.ready=draw(self.active,false)==true
   if self.ready then
    local v=self.active
    if v.zoneDiscovery and not self.notified[norm(zone)] then self.notified[norm(zone)]=true; append(cfg,'lore_notified_zones',self.owner..':'..hex(zone),save) end
    if v.id then self:record(v.id,cfg,save) end
    if self.voice_pending then self.voice_pending=false; local id=v.zoneDiscovery and v.voiceId or (not v.zoneDiscovery and v.id); if cfg.lore_voice==true and voice and (id or v.zoneDiscovery) then pcall(voice,id or nil) end end
   end
  end
 end
 return self
end
return M
