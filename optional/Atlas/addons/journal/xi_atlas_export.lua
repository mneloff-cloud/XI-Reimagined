-- XI: Atlas 0.15 Guild R2 | Journal bridge. Uses installed Journal data, not copied quest content.
local M={}
-- Track the actual Journal window, not its always-on tracker/compass.
local focus=assert(loadfile(AshitaCore:GetInstallPath()..'addons/aether/xi_focus.lua'))()
local function journalFocus()
 local ok,open=pcall(function()
  local logic=require('logic'); local w=logic.GetJournalWindowState()
  return w and w.visible==true
 end)
 if ok and open then focus.hold('journal') else focus.release('journal') end
end
ashita.events.register('d3d_present','xi_journal_focus',journalFocus)
ashita.events.register('unload','xi_journal_focus_release',function() focus.release('journal') end)
local function clean(v) return tostring(v or ''):gsub('[\t\r\n]',' '):sub(1,700) end
local function finite(v) return type(v)=='number' and v==v and math.abs(v)<100000 end
local function identity()
 local p=AshitaCore:GetMemoryManager():GetParty()
 return tostring(p:GetMemberName(0) or ''),tonumber(p:GetMemberZone(0)) or 0
end
local posdb,normal,byname
local function index()
 if byname then return byname end
 local ok,p=pcall(require,'data.npc_positions'); if not ok or type(p)~='table' then return {} end
 local ok2,z=pcall(require,'zonematch'); normal=ok2 and z.normalize or function(s) return tostring(s):lower() end
 posdb=p; byname={}; for name,entries in pairs(p) do byname[normal(name)]=entries end
 return byname
end
local function resolve(npc,zone,step,zname)
 if not npc or npc=='' then return nil end
 local db=index(); if not normal then return nil end
 local matches=db[normal(npc)] or {}; local current,other={},{}
 local hint=normal(step or '')
 for _,p in ipairs(matches) do
  if finite(p[2]) and finite(p[3]) and finite(p[4]) then
   local z=tonumber(p[1]); if z==zone then current[#current+1]=p end
   local name=type(zname)=='function' and zname(z) or nil
   if name and #name>2 and hint:find(normal(name),1,true) then other[#other+1]=p end
  end
 end
 -- Explicit zone in the step takes priority; ambiguous points are not guessed.
 local list=#other>0 and other or current
 if #list==0 and #matches==1 then local p=matches[1]; if finite(p[2]) and finite(p[3]) and finite(p[4]) then list={p} end end
 if #list==0 then return nil end
 local a=list[1]; for i=2,#list do local b=list[i]; if b[1]~=a[1] or math.abs(b[2]-a[2])>1 or math.abs(b[3]-a[3])>1 or math.abs(b[4]-a[4])>1 then return nil end end
 return a
end
local zoneNames
local function namedZone(step,zname)
 if not normal or type(zname)~='function' then return nil end
 if not zoneNames then zoneNames={}; for z=1,300 do local ok,n=pcall(zname,z); if ok and type(n)=='string' and #n>3 and not n:match('^Zone %d') then zoneNames[#zoneNames+1]={z,normal(n)} end end end
 local hint=normal(step or ''); local best,len=nil,0
 for _,v in ipairs(zoneNames) do if #v[2]>len and hint:find(v[2],1,true) then best,len=v[1],#v[2] end end
 return best
end
-- Shared resolver for tracker, objective list and legacy navigation.
local function locate(logic,step,previous)
 step=tostring(step or '')
 local npc,grid=logic.compass.ParseStep(step,logic.GetStyles())
 local l,n=step:upper():match('%f[%a]([A-P])%s*%-%s*(%d%d?)%f[^%d]')
 if not grid and l and tonumber(n)>=1 and tonumber(n)<=16 then grid=l..'-'..tonumber(n) end
 local z=namedZone(step,logic.GetCompassZoneName)
 local pos=resolve(npc,z or previous,step,logic.GetCompassZoneName)
 if z and pos and pos[1]~=z then pos=nil end
 if pos then return pos[1],pos[2],pos[3],pos[4],'npc',grid,npc end
 if z or (grid and previous) then return z or previous,'','','',grid and 'grid' or 'zone',grid,npc end
 return 0,'','','','unknown',grid,npc
end
local function rows(logic,zone)
 local out,seen={},{}
 index() -- initialize normalizer even if no named NPC was found
 local function add(kind,id,area,title,npc,step,status,grid)
  local key=table.concat({kind,tostring(area or ''),tostring(id or ''),tostring(npc or '')},':'); if seen[key] then return end; seen[key]=true
  local rz,x,y,h,accuracy
  if status=='available' then
   local pos=resolve(npc,zone,step,logic.GetCompassZoneName); if not pos or pos[1]~=zone then return end
   rz,x,y,h,accuracy=pos[1],pos[2],pos[3],pos[4],'npc'
  else rz,x,y,h,accuracy,grid,npc=locate(logic,step,nil) end
  out[#out+1]={kind=kind,id=id,area=area,title=title,npc=npc,step=step,status=status,zone=rz,x=x,y=y,h=h,accuracy=accuracy,grid=grid}
 end
 local pins={}; for _,p in ipairs(logic.GetPins() or {}) do pins[tostring(p.kind):lower()..':'..tostring(p.id)..':'..tostring(p.name)] = p end
 for _,r in ipairs(logic.GetActiveNow() or {}) do
  local p=pins[tostring(r.kind):lower()..':'..tostring(r.id)..':'..tostring(r.name)]
  local step=r.step_text
  -- A pin is a navigation preference, not evidence of quest progression.
  if r.all_done then step='Checklist complete; confirm quest turn-in in game.' end
  local npc,grid=logic.compass.ParseStep(step or '',logic.GetStyles())
  add(r.kind,r.id,r.area,r.name,npc,step,'active',grid)
 end
 -- Quest availability is Journal's own estimate, not a guarantee of server eligibility.
 local tracker=require('tracker')
 for _,q in ipairs(tracker.GetQuestList() or {}) do
  if type(q.npc)=='string' and q.id~=nil then
   local npc=q.npc:match('^%s*([^/]+)'); npc=npc and npc:gsub('%s+$','')
   local p=resolve(npc,zone,nil,logic.GetCompassZoneName)
   if p and p[1]==zone and logic.GetQuestIconKind(q.id)=='available' then
    add('quest',q.id,'',q.name,npc,'Possible quest start; confirm requirements with NPC.','available',nil)
   end
  end
 end
 table.sort(out,function(a,b) if a.status~=b.status then return a.status=='active' end; return tostring(a.title)<tostring(b.title) end)
 return out
end
local function progress(name)
 local t=require('tracker'); if not (t.IsReady and t.IsReady()) then return end
 local q,qa,mi,ma=0,0,0,0; local seen={}
 for _,v in ipairs(t.GetQuestList() or {}) do
   if v.trackable~=false and v.tracker_area~=nil and v.tracker_id~=nil then local k=tostring(v.tracker_area)..':'..tostring(v.tracker_id); if not seen[k] then seen[k]=true; if v.status=='completed' then q=q+1 elseif v.status=='active' then qa=qa+1 end end end
 end
 for _,area in ipairs(t.GetMissionAreas() or {}) do for _,v in ipairs(t.GetMissionArea(area) or {}) do if v.trackable~=false then if v.status=='completed' then mi=mi+1 elseif v.status=='active' then ma=ma+1 end end end end
 local id=AshitaCore:GetMemoryManager():GetParty():GetMemberServerId(0); if not id or id<=0 then return end
 local path=AshitaCore:GetInstallPath()..'config/addons/xi-ledger-progress.tsv'; local f=io.open(path..'.tmp','w'); if not f then return end
 f:write('XILEDGER1\t',clean(name),'\t',id,'\t',os.time(),'\t',q,'\t',qa,'\t',mi,'\t',ma,'\n'); f:close(); os.remove(path); os.rename(path..'.tmp',path)
end
function M.open(logic,kind,id,area)
 if kind=='quest' then if logic.OpenQuestFromCompass(id) then return true end; local n=tonumber(id); return n and logic.OpenQuestFromCompass(n) or false end
 if kind=='mission' and area and id then
  local t=require('tracker'); for _,v in ipairs(t.GetMissionArea(area) or {}) do
   if tostring(v.id)==tostring(id) and logic.JumpToMission(area,v.id,v.name,true) then logic.SetJournalMini(false); logic.SetJournalVisible(true); return true end
  end
 end
 return false
end
local function exportDetails(logic,list,name)
 local t=require('tracker'); local quests={}; for _,q in ipairs(t.GetQuestList() or {}) do quests[tostring(q.id)]=q end
 local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-journal-details.tsv.tmp','w'); if not f then return end
 f:write('XIJDETAIL1\t',clean(name),'\t',os.time(),'\n')
 for _,r in ipairs(list) do
  local item=r.kind=='mission' and t.GetMission(r.area,r.id) or quests[tostring(r.id)]
  if item and tostring(item.name)==tostring(r.title) then
   local key=table.concat({r.kind,tostring(r.id),tostring(r.area or '')},'|')
   local marks=logic.GetStepMarks(r.kind,tostring(r.id),item.name,item.steps or {}) or {}
   local reward=item.reward; if type(reward)=='table' then local rr={}; for _,v in ipairs(reward) do if type(v)=='string' then rr[#rr+1]=v end end; reward=table.concat(rr,', ') end
   f:write(table.concat({key,'META',clean(item.npc),clean(reward)},'\t'),'\n')
   local previous=nil
   for i,st in ipairs(item.steps or {}) do
    local step=type(st)=='table' and st.text or st
    if type(step)=='string' then
     local rz,x,y,h,acc,grid,npc=locate(logic,step,previous)
     if rz>0 then previous=rz end
     local fields={key,tostring(i),clean(step),marks[i] and 'done' or 'open',tostring(rz),tostring(x),tostring(y),tostring(h),acc,grid or '',clean(npc)}
     f:write(table.concat(fields,'\t'),'\n')
    end
   end
  end
 end
 f:write('END\n'); f:close(); local path=AshitaCore:GetInstallPath()..'config/addons/xi-journal-details.tsv'; os.remove(path); os.rename(path..'.tmp',path)
end
function M.export(logic)
 local name,zone=identity(); if name=='' or zone<=0 then return end
 pcall(function() local f=io.open(AshitaCore:GetInstallPath().."config/addons/xi-journal-notes.tsv","w"); if not f then return end; f:write(name,"\n"); for i=1,logic.notes.Count() do local n=logic.notes.Get(i); f:write(clean(n.title),"\t",tostring(n.text or ""):gsub("[\t\r\n]"," "),"\n") end; f:close() end)
 pcall(progress,name); local list=rows(logic,zone); pcall(exportDetails,logic,list,name)
 local path=AshitaCore:GetInstallPath()..'config/addons/xi-atlas-current.tsv'
 local f=assert(io.open(path..'.tmp','w')); f:write('XIATLAS1\t',clean(name),'\t',zone,'\t',os.time(),'\n')
 for i,r in ipairs(list) do if i>500 then break end
  local fields={r.kind,r.id,r.area,r.title,r.npc,r.step,r.status,r.zone,r.x,r.y,r.h,r.accuracy,r.grid}
  for j=1,13 do if j>1 then f:write('\t') end; f:write(clean(fields[j])) end; f:write('\n')
 end
 f:write('END\n'); f:close(); os.remove(path); assert(os.rename(path..'.tmp',path))
end
function M.mark(logic,kind,id,area,index)
 local t=require('tracker'); local item
 if kind=='mission' then item=t.GetMission(area,id) elseif kind=='quest' then for _,v in ipairs(t.GetQuestList() or {}) do if tostring(v.id)==tostring(id) then if item then return false end; item=v end end end
 if not item or not tonumber(index) then return false end
 return logic.ToggleStepMark(kind,tostring(item.id),item.name,item.steps or {},tonumber(index))
end
function M.navigate(logic,kind,item,i)
 local name,zone=identity(); if name=='' or zone<=0 then return false end
 local step=(item.steps or {})[i]; if type(step)=='table' then step=step.text end
 if type(step)~='string' then print('[Journal] No objective selected'); return false end
 index()
 local previous=nil
 local rz,x,y,h,accuracy,grid
 for j=1,i do
  local st=item.steps[j]; if type(st)=='table' then st=st.text end
  rz,x,y,h,accuracy,grid=locate(logic,st,previous)
  if rz>0 then previous=rz end
 end
 local destination=rz>0 and logic.GetCompassZoneName(rz) or step
 local path=AshitaCore:GetInstallPath()..'config/addons/xi-quest-focus.tsv'
 local f=assert(io.open(path,'w')); local fields={name,os.time(),rz,x,y,h,accuracy,grid or '',item.name or '',destination or step}
 for j=1,10 do if j>1 then f:write('\t') end; f:write(clean(fields[j])) end; f:write('\n'); f:close(); return true
end

-- Handle the R1 command here so the upstream Journal entry point stays intact.
ashita.events.register('command','xi_journal_mark',function(e)
 local args=e.command:args()
 if (args[1] or ''):lower()~='/xiguild' or (args[2] or ''):lower()~='atlas-mark' or e.blocked then return end
 e.blocked=true
 local logic=require('logic')
 local ok,changed=pcall(M.mark,logic,args[3],args[4],args[5],args[6])
 if ok and changed then pcall(M.export,logic) end
end)
return M
