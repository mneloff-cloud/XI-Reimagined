-- XI: Atlas 0.15 Wayfinder | Independent map UI on a locally installed Boussole engine.
local M={}
local imgui=require('imgui'); local ffi=require('ffi'); local bit=require('bit')
local focus=assert(loadfile(AshitaCore:GetInstallPath()..'addons/aether/xi_focus.lua'))()
local shortcuts; pcall(function() shortcuts=assert(loadfile(AshitaCore:GetInstallPath()..'addons/aether/field_shortcuts.lua'))() end)
local map=require('src.map'); local ui=require('src.ui'); local texture=require('src.texture')
local clockLib,clockNext,clockLabel=nil,0,'Vana --:--'
local clockDays={'Firesday','Earthsday','Watersday','Windsday','Iceday','Lightningday','Lightsday','Darksday'}
local function vanaClock()
 local t=os.time(); if t<clockNext then return clockLabel end; clockNext=t+1
 if not clockLib then local ok,v=pcall(require,'ffxi.time'); if ok then clockLib=v else clockNext=t+10; return clockLabel end end
 local ok,v=pcall(function()
  local raw=clockLib.get_game_time_raw(); local h=tonumber(clockLib.get_game_hours(raw)); local m=tonumber(clockLib.get_game_minutes(raw)); local d=tonumber(clockLib.get_game_weekday(raw));
  if not h or not m or not d or h<0 or h>23 or m<0 or m>59 or d<0 or d>7 then return 'Vana --:--' end
  return string.format('%s %02d:%02d',clockDays[d+1],h,m)
 end)
 clockLabel=ok and v or 'Vana --:--'; return clockLabel
end
local preview=nil
local function imageState() return preview or ui end
local cfg={visible=false,mini=true,focus='map',zoom=1,centerX=.5,centerY=.5,selected=1,filter='all',rows={},drawRows={},lastRead=-100,lastRequest=-100,captured={},down={}}
-- Safe command interception; optional direct XInput binding only when native field state is known.
local field=true; local redirect=true; local menuSig=0; local lastMod=-100; local held={}; local xlib=nil
pcall(function()
 ffi.cdef[[typedef struct { uint32_t packet; uint16_t buttons; uint8_t lt; uint8_t rt; int16_t lx,ly,rx,ry; } XIAtlasPadState; uint32_t __stdcall XInputGetState(uint32_t, XIAtlasPadState*);]]
 for _,name in ipairs({'xinput1_4','xinput1_3','xinput9_1_0'}) do local ok,v=pcall(ffi.load,name); if ok then xlib=v; break end end
end)
local function nativeMenu()
 local ok,result=pcall(function()
  if menuSig==0 then menuSig=tonumber(ashita.memory.find('FFXiMain.dll',0,'8B480C85C974??8B510885D274??3B05',16,0)) or 0 end
  if menuSig<0x10000 then return nil end
  local pp=ashita.memory.read_uint32(menuSig); if not pp or pp<0x10000 then return nil end
  local obj=ashita.memory.read_uint32(pp); if obj==0 then return '' end; if not obj or obj<0x10000 then return nil end
  local h=ashita.memory.read_uint32(obj+4); if not h or h<0x10000 then return nil end
  local name=ashita.memory.read_string(h+0x46,16); if type(name)=='string' then return name:gsub('%z',''):match('^%s*(.-)%s*$') end
 end); if ok then return result end
end
local journalOverlay=false
local function rootMenu() local m=nativeMenu(); local id=type(m)=="string" and m:lower():match("(%S+)%s*$"); return id=="menuwind" or id=="socialme" end
local function fieldSafe(allowRoot)
 if focus.other('atlas') then return false end
 if not boussole or boussole.zoning or boussole.visible[1] or (nativeMenu()~='' and not (allowRoot and rootMenu())) then return false end
 local ok,safe=pcall(function()
  local me=GetPlayerEntity(); local state=me and tonumber(me.Status); if state~=0 and state~=5 and state~=85 then return false end
  local typing=AshitaCore:GetChatManager():IsInputOpen(); if typing==nil or typing==true or (tonumber(typing) or 0)~=0 then return false end
  local mm=AshitaCore:GetMemoryManager(); local p=mm:GetParty(); if mm:GetPlayer():GetLoginStatus()~=2 then return false end
  for i=1,5 do local idx=p:GetMemberTargetIndex(i); if idx and idx>0 then local e=GetEntity(idx); if e and tonumber(e.Status)==1 then return false end end end
  return true
 end); return ok and safe
end
local function xinputSafe(clear)
 if not xlib then return false end
 local ok,safe=pcall(function()
  local pad=ffi.new('XIAtlasPadState[1]'); local count=0
  for i=0,3 do if xlib.XInputGetState(i,pad)==0 then count=count+1; local p=pad[0]; if clear and (p.lt>15 or p.rt>15 or bit.band(p.buttons,0xBFFF)~=0) then return false end end end
  return count==1
 end); return ok and safe
end
local function say(s) print('[Atlas] '..s) end
local function preferencesPath() return AshitaCore:GetInstallPath()..'config/addons/xi-atlas-preferences.txt' end
local function savePreferences()
 local ok=pcall(function() local f=assert(io.open(preferencesPath(),'w')); f:write(field and '1' or '0','\n',redirect and '1' or '0','\n',cfg.mini and '1' or '0','\n','2\n'); f:close() end)
 if not ok then say('Could not save shortcut preferences; session settings still apply.') end
end
pcall(function() local f=io.open(preferencesPath(),'r'); if not f then return end; local a,b,c,rev=f:read('*l','*l','*l','*l'); f:close(); if (a=='0' or a=='1') and (b=='0' or b=='1') and (c=='0' or c=='1') then field=a=='1'; redirect=b=='1'; cfg.mini=c=='1'; if rev~='2' then savePreferences() end end end)
local padAt=-100; local padPresent=false; local safeHint=false
local function mapHint() local t=os.time(); if t~=padAt then padAt=t; padPresent=xinputSafe(false); safeHint=fieldSafe() end; return 'X / Square',not (padPresent and field and safeHint) end
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
local view={x=.5,y=.5,z=1}; local motion={}; local function ease(a,b,dt,speed) return a+(b-a)*(1-math.exp(-speed*dt)) end
local function frameDT() local ok,v=pcall(function() return tonumber(imgui.GetIO().DeltaTime) end); return clamp(ok and v or 1/60,1/240,.10) end
local function color(r,g,b,a) return imgui.GetColorU32({r,g,b,a or 1}) end
local function point(x,y) return {x,y} end
local function rect(d,x,y,w,h,c,r) if w>0 and h>0 then d:AddRectFilled(point(x,y),point(x+w,y+h),c,r or 0) end end
local function text(d,x,y,s,size,c)
 s=tostring(s or ''); if not pcall(function() d:AddText(imgui.GetFont(),size,point(x,y),c,s) end) then d:AddText(point(x,y),c,s) end
end
local function fit(s,w,size) s=tostring(s or ''); local n=math.max(5,math.floor(w/(size*.57))); if #s>n then return s:sub(1,n-3)..'...' end; return s end
local function identity() local p=AshitaCore:GetMemoryManager():GetParty(); if not p then return '',0 end; return tostring(p:GetMemberName(0) or ''),tonumber(p:GetMemberZone(0)) or 0 end
local function request() if os.time()-cfg.lastRequest>3 then cfg.lastRequest=os.time(); AshitaCore:GetChatManager():QueueCommand(-1,'/journal atlas-export') end end
local function split(s) local a={}; for part in (s..'\t'):gmatch('(.-)\t') do a[#a+1]=part end; return a end
local function read()
 local name,z=identity(); local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-atlas-current.tsv','r'); if not f then cfg.rows={}; cfg.status='Journal snapshot unavailable'; return end
 local head=split(f:read('*l') or ''); if head[1]~='XIATLAS1' or head[2]~=name or tonumber(head[3])~=z or math.abs(os.time()-(tonumber(head[4]) or 0))>45 then f:close(); cfg.rows={}; cfg.status='Waiting for current Journal data'; return end
 local rows,done={},false
 for line in f:lines() do if line=='END' then done=true; break end; local a=split(line); if #a==13 and #rows<500 then rows[#rows+1]={kind=a[1],id=a[2],area=a[3],title=a[4],npc=a[5],step=a[6],status=a[7],zone=tonumber(a[8]),x=tonumber(a[9]),y=tonumber(a[10]),h=tonumber(a[11]),accuracy=a[12],grid=a[13]} end end
 f:close(); if done then cfg.rows=rows; if not cfg.destination then cfg.status=nil end else cfg.status='Incomplete Journal snapshot'; cfg.rows={} end
end
local function entry() if cfg.visible and preview then return preview.entry end; local m=map.current_map_data; if m and m.entry and ui.texture_id and ui.map_texture and m.entry.ZoneId==map.get_player_zone() then return m.entry end end
local function refsize(e) return e._isCustomMap and e._customData and e._customData.referenceSize or 512 end
local function normalized(e,x,y,h)
 local mx,my=map.world_to_map_coords(e,x,y,h); if not mx or not my then return end
 local s=refsize(e); local nx,ny=(mx-e.OffsetX)/s,(my-e.OffsetY)/s*imageState().map_texture.width/imageState().map_texture.height
 if nx>=0 and nx<=1 and ny>=0 and ny<=1 then return nx,ny end
end
local function player(e) if preview then return end; local x,y,z=map.get_player_position(); if x and y and z then return normalized(e,x,y,z) end end
local function location(e)
 if preview then return "--","Destination preview" end
 local x,y,z=map.get_player_position(); if not x or not y or not z then return '--','Position unavailable' end
 local ok,a,b=pcall(function()
  if type(map.get_player_grid_position)=='function' then return map.get_player_grid_position() end
  if type(map.map_to_grid_coords)=='function' then local mx,my=map.world_to_map_coords(e,x,y,z); return map.map_to_grid_coords(e,mx,my) end
 end)
 local grid=ok and type(a)=='string' and tonumber(b) and (a..'-'..tostring(b)) or '--'
 return grid,string.format('X %.1f  Y %.1f',x,y)
end
local function marker(e,r)
 if r.zone~=e.ZoneId then return end
 if r.accuracy=='npc' and r.x and r.y and r.h then
  if preview then local floors=map.get_floors_for_zone(e.ZoneId); if #floors~=1 then local f=map.get_custom_floor_id(e.ZoneId,r.x,r.y,r.h); if f~=e.FloorId then return end end else local ok,f=pcall(map.get_floor_id,r.x,r.y,r.h); if not ok or f~=e.FloorId then return end end
  return normalized(e,r.x,r.y,r.h)
 elseif r.accuracy=='grid' and r.grid then
  local ok,floors=pcall(map.get_floors_for_zone,e.ZoneId); if not ok or type(floors)~='table' or #floors~=1 then return end
  local l,n=r.grid:match('^([A-P])%-(%d+)$'); n=tonumber(n); if l and n and n>=1 and n<=16 then local x,y=(l:byte()-64)/16,n/16*imageState().map_texture.width/imageState().map_texture.height; if x<=1 and y<=1 then return x,y end end
 end
end
local function rowkey(r) return r and table.concat({r.kind,r.area,r.id,r.npc},'|') end
local filters={'all','active','quests','missions','available'}
local function cycleFilter(delta) local n=1; for i,v in ipairs(filters) do if cfg.filter==v then n=i end end; cfg.filter=filters[(n-1+delta)%#filters+1]; cfg.selected=1; cfg.status=nil end
local function selectedRows(e)
 local stamp=tostring(e.ZoneId)..":"..tostring(e.FloorId)..":"..tostring(e.OffsetX)..":"..tostring(e.OffsetY)..":"..tostring(e.Scale)..":"..tostring(cfg.rows)..":"..cfg.filter
 if cfg.rowStamp==stamp then return cfg.drawRows end
 cfg.rowStamp=stamp
 local key=rowkey(cfg.drawRows[cfg.selected]); local found=nil
 local rows={}; for _,r in ipairs(cfg.rows) do if cfg.filter=='all' or (cfg.filter=='active' and r.status=='active') or (cfg.filter=='quests' and r.kind=='quest') or (cfg.filter=='missions' and r.kind=='mission') or (cfg.filter=='available' and r.status=='available') then r.mx,r.my=marker(e,r); rows[#rows+1]=r; if rowkey(r)==key then found=#rows end end end
 cfg.drawRows=rows; cfg.selected=found or clamp(cfg.selected,1,math.max(1,#rows)); return rows
end
local npcTracker,npcUtils; pcall(function() npcTracker=require('src.tracker'); npcUtils=require('src.utils') end)
local npcCache={key='',at=-100,rows={}}; local showNPC=true
local function localNPCs(e)
 if preview then return {} end
 local key=tostring(e.ZoneId)..':'..tostring(e.FloorId)
 if npcCache.key==key and os.time()==npcCache.at then return npcCache.rows end
 npcCache={key=key,at=os.time(),rows={}}
 if not showNPC or not npcTracker or not npcUtils or type(npcTracker.get_npc_entities)~='function' or type(npcUtils.is_entity_rendered)~='function' then return npcCache.rows end
 local ok,list=pcall(npcTracker.get_npc_entities); if not ok or type(list)~='table' then return npcCache.rows end
 local px,py=player(e); if not px then return npcCache.rows end
 for _,n in pairs(list) do
  pcall(function()
   if not n.draw or n.zoneId~=e.ZoneId or not n.index then return end
   local ent=GetEntity(n.index); if not ent or not npcUtils.is_entity_rendered(ent) then return end
   local p=ent.Movement.LocalPosition; if map.get_floor_id(p.X,p.Y,p.Z)~=e.FloorId then return end
   local nx,ny=normalized(e,p.X,p.Y,p.Z); if not nx then return end
   local name=tostring(n.alias or n.name or 'NPC'):gsub('[%c]',' ')
   npcCache.rows[#npcCache.rows+1]={x=nx,y=ny,name=name,dist=(nx-px)^2+(ny-py)^2}
  end)
 end
 table.sort(npcCache.rows,function(a,b) return a.dist<b.dist end)
 while #npcCache.rows>16 do table.remove(npcCache.rows) end
 return npcCache.rows
end
local visual={mini=100,info=100,zoom=46,theme=1,full=100,marker=100,party=100,opacity=97,speed=118,x=100,y=10}
local xihPins; do local ok,v=pcall(dofile,AshitaCore:GetInstallPath()..'addons/aether/xih_pins.lua'); if ok then xihPins=v end end
local function drawMap(d,e,x,y,w,h,zoom,cx,cy,mini,rows)
 local tw,th=imageState().map_texture.width,imageState().map_texture.height
 local scale=(mini and math.max or math.min)(w/tw,h/th)*zoom
 local iw,ih=tw*scale,th*scale
 local ox=x+(w-iw)/2; local oy=y+(h-ih)/2
 if iw>w then ox=x+clamp(w/2-cx*iw,w-iw,0) end; if ih>h then oy=y+clamp(h/2-cy*ih,h-ih,0) end
 local x1,y1,x2,y2=math.max(x,ox),math.max(y,oy),math.min(x+w,ox+iw),math.min(y+h,oy+ih)
 rect(d,x,y,w,h,color(.03,.06,.08),4)
 if x2>x1 and y2>y1 then
  d:AddImage(tonumber(ffi.cast('uint32_t',imageState().texture_id)),point(x1,y1),point(x2,y2),point((x1-ox)/iw,(y1-oy)/ih),point((x2-ox)/iw,(y2-oy)/ih),color(1,1,1))
 end
 local function arrow(nx,ny,heading,c,isPlayer)
  if not nx or not ny then return end
  local px,py=ox+nx*iw,oy+ny*ih; local r=mini and (isPlayer and 13 or 7) or (isPlayer and 18 or 10); r=r*(isPlayer and visual.marker or visual.party)/100; if r==0 then return end
  if px<x+r+2 or py<y+r+2 or px>x+w-r-2 or py>y+h-r-2 then return end
  if type(heading)~='number' or not d.AddTriangleFilled then
   rect(d,px-r*.65-1,py-r*.65-1,r*1.3+2,r*1.3+2,color(.025,.06,.10),4); rect(d,px-r*.65,py-r*.65,r*1.3,r*1.3,c,3); return
  end
  -- Same heading convention used by Boussole's player/party cursor.
  local a=heading+math.pi/2; local ca,sa=math.cos(a),math.sin(a)
  local function q(u,v) return point(px+u*ca-v*sa,py+u*sa+v*ca) end
  if isPlayer then
   if d.AddCircleFilled then d:AddCircleFilled(point(px,py),r*.88,color(.02,.04,.06,.78),20) end
   d:AddTriangleFilled(q(0,-r-3),q(-r*.70-2,r*.62+2),q(0,r*.18+2),color(.015,.025,.045))
   d:AddTriangleFilled(q(0,-r-3),q(0,r*.18+2),q(r*.70+2,r*.62+2),color(.015,.025,.045))
   d:AddTriangleFilled(q(0,-r),q(-r*.70,r*.62),q(0,r*.10),color(.96,.99,1))
   d:AddTriangleFilled(q(0,-r),q(0,r*.10),q(r*.70,r*.62),color(.32,.68,1))
  else
   d:AddTriangleFilled(q(0,-r-2),q(-r*.72-2,r*.65+2),q(r*.72+2,r*.65+2),color(.025,.055,.075))
   d:AddTriangleFilled(q(0,-r),q(-r*.68,r*.63),q(r*.68,r*.63),c)
  end
 end
 local function dot(nx,ny,c,label,sel)
  if not nx or not ny then return end; local px,py=ox+nx*iw,oy+ny*ih; local r=(mini and 4 or 9)*visual.marker/100
  if px<x+r or py<y+r or px>x+w-r or py>y+h-r then return end
  rect(d,px-r-2,py-r-2,2*r+4,2*r+4,color(.03,.04,.05),3)
  rect(d,px-r,py-r,2*r,2*r,c,3)
  if not mini and label then text(d,px-r*.45,py-r-1,label,14,color(.02,.05,.06)) end
  if sel and not mini then d:AddRect(point(px-r-5,py-r-5),point(px+r+5,py+r+5),color(1,1,1),4,0,2) end
 end
 -- Nearby visible NPCs are deliberately small and subordinate to Journal objectives.
 for i,n in ipairs(localNPCs(e)) do
  local px,py=ox+n.x*iw,oy+n.y*ih
  if px>=x+5 and py>=y+5 and px<=x+w-5 and py<=y+h-5 then
   if d.AddCircleFilled then d:AddCircleFilled(point(px,py),mini and 3 or 4,color(.02,.04,.06),12); d:AddCircleFilled(point(px,py),mini and 2 or 3,color(.80,.83,.93),12) end
   if not mini and view.z>=2 and i<=6 and px<x+w-95 and py>y+18 then text(d,px+5,py-12,fit(n.name,math.min(95,x+w-px-8),12),12,color(.95,.96,1)) end
  end
 end
 if cfg.destination then local dx,dy=marker(e,cfg.destination); if cfg.destination.xih and xihPins then dx=nil end; if dx then dot(dx,dy,color(1,.75,.25),'!',true) end end
 for i,r in ipairs(rows) do if r.mx then dot(r.mx,r.my,r.status=='active' and color(.4,.95,.8) or color(.95,.78,.35),r.accuracy=='grid' and '~' or tostring(i),i==cfg.selected and not mini) end end
 if xihPins then pcall(xihPins,d,e,x,y,w,h,ox,oy,iw,ih,mini,marker,point,color,text,cfg.destination,npcUtils) end
 -- Show current party members only; no hidden enemy or entity tracking.
 local mm=AshitaCore:GetMemoryManager(); local party=mm:GetParty(); local ent=mm:GetEntity()
 for i=1,(preview and 0 or 5) do
  local ok,px,py,heading=pcall(function()
   if party:GetMemberZone(i)~=e.ZoneId then return end
   local idx=party:GetMemberTargetIndex(i); if not idx or idx<=0 then return end
   local a,b,c=ent:GetLocalPositionX(idx),ent:GetLocalPositionY(idx),ent:GetLocalPositionZ(idx)
   if a and b and c and map.get_floor_id(a,b,c)==e.FloorId then local nx,ny=normalized(e,a,b,c); local member=GetEntity(idx); return nx,ny,member and tonumber(member.Heading) end
  end)
  if ok and px then arrow(px,py,heading,color(.30,.84,.95),false) end
 end
 local px,py=player(e); local me=GetPlayerEntity(); arrow(px,py,me and tonumber(me.Heading),color(.22,.52,1),true)
end
local function zoneName(e)
 local ok,v=pcall(function() return AshitaCore:GetResourceManager():GetString('zones.names',e.ZoneId) end)
 return ok and v and tostring(v) or ('Zone '..e.ZoneId)
end
local links
local function routeTo(from,goal)
 if not links then local ok,v=pcall(function() return assert(loadfile(AshitaCore:GetInstallPath()..'addons/journal/data/zone_links.lua'))() end); if ok then links=v end end
 if not links or not goal or goal<=0 then return {} end
 local q={from}; local seen={[from]=true}; local prev={}; local i=1
 while i<=#q do local z=q[i]; i=i+1; if z==goal then local r={}; while z~=from do table.insert(r,1,z); z=prev[z] end; return r end; for _,n in ipairs(links[z] or {}) do if not seen[n] then seen[n]=true; prev[n]=z; q[#q+1]=n end end end
 return {}
end
local function wrap(s,width)
 local lines={}; local line=''; for word in tostring(s or ''):gmatch('%S+') do if #line+#word+1>width and line~='' then lines[#lines+1]=line; line='' end; line=(line=='' and word or line..' '..word) end; if line~='' then lines[#lines+1]=line end; return lines
end
-- XI COMPACT TRACKER
local trackerOn=true; local trackerKey=nil
local trackerPath=AshitaCore:GetInstallPath()..'config/addons/xi-atlas-tracker.txt'
pcall(function() local f=io.open(trackerPath,'r'); if f then trackerOn=f:read('*l')~='0'; trackerKey=f:read('*l'); f:close() end end)
local function saveTracker() pcall(function() local f=assert(io.open(trackerPath,'w')); f:write(trackerOn and '1' or '0','\n',trackerKey or '','\n'); f:close() end) end
local trackerReadAt=0
local function tracked()
 if os.time()-trackerReadAt>=2 then trackerReadAt=os.time(); local f=io.open(trackerPath,'r'); if f then trackerOn=f:read('*l')~='0'; trackerKey=f:read('*l'); f:close() end end
 if not trackerOn or not fieldSafe() then return nil end
 local first
 for _,r in ipairs(cfg.rows) do if r.status=='active' and r.step~='' then
  first=first or r; if rowkey(r)==trackerKey then return r end
 end end
 return first
end
local visualAt=0
local function readVisual()
 local t=os.time(); if t==visualAt then return end; visualAt=t
 pcall(function() local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-atlas-visual.txt','r'); if not f then return end; local a,b,c,d,e,g,h,i,j,k,l=f:read('*n','*n','*n','*n','*n','*n','*n','*n','*n','*n','*n'); f:close(); visual.full=clamp(e or 100,85,100); visual.marker=clamp(g or 100,70,140); visual.party=clamp(h or 100,0,140); visual.opacity=clamp(i or 97,50,100); visual.speed=clamp(j or 118,105,135); visual.x=clamp(k or 100,0,100); visual.y=clamp(l or 10,0,100); visual.mini=clamp(a or 100,70,120); visual.info=clamp(b or 100,100,135); visual.zoom=clamp(c or 46,25,65); visual.theme=clamp(d or 1,1,4) end)
end
local function draw()
 readVisual()
 local e=entry(); local ds=imgui.GetIO().DisplaySize; local W,H=ds.x,ds.y; if W<640 or H<420 then return end
 if not e and not cfg.visible then return end
 local name,zone=identity(); local key=name..':'..zone
 if cfg.zoneKey~=key then cfg.zoneKey=key; cfg.rows={}; cfg.drawRows={}; cfg.rowStamp=nil; cfg.selected=1; cfg.lastRead=-100; cfg.lastRequest=-100; cfg.miniX=nil; cfg.miniY=nil; request() end
 if os.time()-cfg.lastRead>=1 then cfg.lastRead=os.time(); read() end
 if (cfg.visible or (cfg.mini and trackerOn)) and os.time()-cfg.lastRequest>=15 then request() end
 local rows=e and selectedRows(e) or {}; if not e then cfg.drawRows={}; cfg.rowStamp=nil end
 if not cfg.visible and not cfg.mini then return end
 local full=cfg.visible; local menu=nativeMenu(); local playerEntity=GetPlayerEntity(); local battleRoot=playerEntity and tonumber(playerEntity.Status)==1 and type(menu)=='string' and menu:lower():match('(%S+)%s*$')=='playermo'; if not full and (focus.other('atlas') or not e or boussole.visible[1] or boussole.zoning or (menu~='' and not battleRoot)) then return end
 local objective=not full and tracked() or nil
 local s=math.min(W/1280,H/720); local size=math.floor(206*s*visual.mini/100); local x,y,w,h
 local titleLines,stepLines={},{}
 if objective then titleLines=wrap(objective.title,math.max(10,math.floor(186/(17*.57)))); stepLines=wrap(objective.step,math.max(10,math.floor(186/(17*.57)))) end
 local extra=objective and (12+math.min(2,#titleLines)*20+math.min(4,#stepLines)*19)*s or 0
 if full then w,h=math.floor(W*.97*visual.full/100),math.floor(H*.95*visual.full/100); x,y=(W-w)/2,(H-h)/2; s=s*visual.full/100 else w,h=size,size+132*s+extra; x=(W-w-8*s)*visual.x/100; y=math.min(70*s*visual.y/10,math.max(0,H-h)) end
 imgui.SetNextWindowPos({x,y},ImGuiCond_Always); imgui.SetNextWindowSize({w,h},ImGuiCond_Always)
 local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoBackground,ImGuiWindowFlags_NoInputs)
 if imgui.Begin('##XIAtlas',nil,flags) then
  local d=imgui.GetWindowDrawList(); local bg=color(.025,.05,.075,visual.opacity/100); local teal=color(.37,.92,.80); local gold=color(.89,.78,.55); local fg=color(.93,.95,.94); local muted=color(.64,.74,.78); if visual.theme==2 then teal=color(.55,.75,1); gold=color(.75,.85,1) elseif visual.theme==3 then teal=color(.92,.68,.38); gold=color(1,.84,.55) elseif visual.theme==4 then teal=color(.78,.65,1); gold=color(.91,.82,1) end
  rect(d,x,y,w,h,bg,7); d:AddRect(point(x,y),point(x+w,y+h),gold,7,0,1.5*s)
  for j=0,7 do local v=j/7; rect(d,x+4*s,y+4*s+j*6*s,w-8*s,6*s,color(.095-.05*v,.18-.09*v,.22-.10*v),0) end
  rect(d,x+6*s,y+4*s,28*s,2*s,teal,1); rect(d,x+w-34*s,y+4*s,28*s,2*s,teal,1)
  if not full then
   local px,py=player(e); local dt=frameDT(); px,py=px or .5,py or .5
   local floorKey=tostring(e.ZoneId)..':'..tostring(e.FloorId); if cfg.miniFloor~=floorKey then cfg.miniFloor=floorKey; cfg.miniX, cfg.miniY=px,py end
   cfg.miniX=ease(cfg.miniX or px,px,dt,16); cfg.miniY=ease(cfg.miniY or py,py,dt,16)
   text(d,x+10*s,y+9*s,fit(zoneName(e),w-43*s,18*s),18*s,gold); text(d,x+w-26*s,y+9*s,'N',18*s,teal)
   drawMap(d,e,x+6*s,y+33*s,w-12*s,w-12*s,visual.zoom/10,cfg.miniX,cfg.miniY,true,rows)
   d:AddRect(point(x+5*s,y+32*s),point(x+w-5*s,y+w+22*s),gold,3,0,1.5*s)
   rect(d,x+5*s,y+w+26*s,w-10*s,101*s,color(.055,.115,.15),3)
   local grid,world=location(e)
   text(d,x+10*s,y+w+27*s,grid,25*s,gold); text(d,x+91*s,y+w+31*s,'X / Sq',17*s,teal)
   local info=16*s*visual.info/100
   local wx,wy=world:match('^(X [%-%d%.]+)%s+(Y [%-%d%.]+)$')
   local function infoLine(label,yy,col) local fs=math.min(info,(w-20*s)/math.max(1,#label*.65)); text(d,x+10*s,yy,label,fs,col) end
   infoLine(wx or world,y+w+53*s,fg)
   if wy then infoLine(wy,y+w+76*s,fg) end
   infoLine(vanaClock(),y+w+99*s,teal)
   if objective then
    local ty=y+w+130*s; rect(d,x+5*s,ty,w-10*s,1*s,gold)
    for i=1,math.min(2,#titleLines) do text(d,x+10*s,ty+(5+(i-1)*20)*s,fit(titleLines[i],w-20*s,17*s),17*s,gold) end
    for i=1,math.min(4,#stepLines) do local line=stepLines[i]; if i==4 and #stepLines>4 then line=line..'...' end; text(d,x+10*s,ty+(5+math.min(2,#titleLines)*20+(i-1)*19)*s,fit(line,w-20*s,17*s),17*s,fg) end
   end
  else
   local grid,world='--','Position unavailable'; if e then grid,world=location(e) end
   text(d,x+18*s,y+9*s,fit(e and zoneName(e) or 'Map unavailable',w-480*s,30*s),30*s,gold)
   text(d,x+w-445*s,y+6*s,grid,28*s,gold); text(d,x+w-340*s,y+8*s,world,19*s,fg)
   text(d,x+w-445*s,y+32*s,(preview and 'DESTINATION PREVIEW / OBJECTIVE' or 'YOU / PARTY / NPC / OBJECTIVE'),15*s,teal); text(d,x+w-145*s,y+32*s,'N  '..string.format('%.1fx',view.z),15*s,muted)
   rect(d,x+16*s,y+51*s,w-32*s,1.5*s,teal)
   local bodyY=y+62*s; local bodyH=h-132*s; local mw=w*.61; local rx=x+mw+15*s; local rw=w-mw-31*s
   rect(d,x+12*s,bodyY-3*s,mw-14*s,bodyH+6*s,cfg.focus=='map' and teal or gold,4)
   if e then drawMap(d,e,x+14*s,bodyY,mw-18*s,bodyH,view.z,view.x,view.y,false,rows) else text(d,x+20*s,bodyY+20*s,'Map unavailable. Wait after zoning.',22*s,muted) end
   rect(d,rx-7*s,bodyY-3*s,rw+14*s,bodyH+6*s,color(.055,.11,.15),5)
   rect(d,rx-7*s,bodyY-3*s,3*s,bodyH+6*s,cfg.focus=='list' and teal or gold)
   text(d,rx+5*s,bodyY+3*s,fit('OBJECTIVES / '..cfg.filter:upper(),rw-10*s,25*s),25*s,teal)
   text(d,rx+5*s,bodyY+35*s,fit(cfg.status or (#rows..' objectives  |  '..(cfg.focus=='list' and 'Objective mode' or 'Map mode')),rw-10*s,18*s),18*s,muted)
   local lh=53*s; local count=math.max(2,math.floor((bodyH-210*s)/lh)); local first=clamp(cfg.selected-math.floor(count/2),1,math.max(1,#rows-count+1))
   for i=first,math.min(#rows,first+count-1) do local r=rows[i]; local yy=bodyY+66*s+(i-first)*lh
    rect(d,rx,yy-2*s,rw,lh-4*s,i==cfg.selected and color(.14,.34,.37) or color(.075,.16,.20),4)
    if i==cfg.selected then rect(d,rx,yy-2*s,3*s,lh-4*s,gold) end
    local loc=r.mx and (r.accuracy=='grid' and 'Approx. grid' or 'On map') or (r.zone and r.zone>0 and e and r.zone~=e.ZoneId and ('Other zone: '..zoneName({ZoneId=r.zone})) or 'Unplaced / other floor')
    text(d,rx+9*s,yy,fit(i..'. '..r.title,rw-17*s,24*s),24*s,r.status=='active' and teal or gold)
    text(d,rx+9*s,yy+28*s,fit((r.npc~='' and r.npc..' | ' or '')..loc,rw-17*s,19*s),19*s,fg)
   end
   if #rows==0 then text(d,rx+5*s,bodyY+72*s,'No matching Journal objectives.',21*s,muted) end
   local r=cfg.destination or rows[cfg.selected]; if r then local yy=bodyY+66*s+count*lh+6*s; rect(d,rx,yy,rw,1,teal); text(d,rx+5*s,yy+8*s,cfg.destination and 'SELECTED QUEST DESTINATION' or ('CURRENT STEP  '..cfg.selected..' / '..#rows),19*s,gold); local description=r.step or r.title; if r.route and #r.route>0 then local names={}; for _,z in ipairs(r.route) do names[#names+1]=zoneName({ZoneId=z}) end; description='Next: '..names[1]..' | Route: '..table.concat(names,' > ')..' | '..description end; for i,line in ipairs(wrap(description,math.max(12,math.floor((rw-12*s)/(20*s*.57))))) do if yy+30*s+i*24*s>bodyY+bodyH then break end; text(d,rx+5*s,yy+9*s+i*24*s,line,20*s,fg) end end
   text(d,x+18*s,y+h-65*s,'Blue arrow: You   |   Party arrows   |   Teal: Active quest   |   Gold: Available / destination   |   ~ Approximate',16*s,muted)
   rect(d,x+16*s,y+h-44*s,w-32*s,1,teal)
   local controls='D-pad '..(cfg.focus=='list' and 'select/filter' or 'pan')..'  |  X switch focus  |  A '..(preview and #preview.floors>1 and 'next floor' or 'center/select')..'  |  LB/RB zoom  |  Y Journal  |  B back'; text(d,x+18*s,y+h-35*s,fit(controls,w-36*s,20*s),20*s,fg)
  end
 end; imgui.End()
end
local function destinationMap(r, floor)
 preview=nil; cfg.rowStamp=nil
 if not r or not r.zone or r.zone<=0 then return false end
 local floors=map.get_floors_for_zone(r.zone)
 if #floors==0 then return false end
 local f=floor or floors[1]
 if not floor and r.x and r.y and r.h then f=map.get_custom_floor_id(r.zone,r.x,r.y,r.h) or f end
 local e=map.get_map_for_floor(r.zone,f); if not e then return false end
 local ok,id,info=pcall(texture.load_map_texture,{entry=e,isCustom=e._isCustomMap==true})
 if not ok or not id or not info then return false end
 preview={entry=e,texture_id=id,map_texture=info,floors=floors}
 cfg.centerX,cfg.centerY=.5,.5; cfg.zoom=1; cfg.focus='map'
 local x,y=marker(e,r); if x then cfg.centerX,cfg.centerY=x,y; cfg.zoom=2 end
 cfg.status=(#floors>1 and 'Floor '..tostring(f)..' | A next floor' or 'Destination map')
 if not x then cfg.status='Destination map | exact point unavailable' elseif r.accuracy=='grid' then cfg.status='Approximate grid | '..r.grid end
 return true
end
local returnToken
local function returnToOrigin()
 local token=returnToken; returnToken=nil
 if token then AshitaCore:GetChatManager():QueueCommand(-1,'/aether mapreturn '..token) end
end
local function action(a)
 if cfg.focus=='list' and (a=='up' or a=='down' or a=='filter') then cfg.destination=nil end
 local e=entry()
 if a=='back' then preview=nil; cfg.destination=nil; cfg.visible=false; motion={}; focus.release('atlas'); returnToOrigin(); return end
 if a=='journal' then if returnToken then preview=nil; cfg.destination=nil; cfg.visible=false; focus.release('atlas'); returnToOrigin(); return end; preview=nil; local r=cfg.focus=='list' and cfg.drawRows[cfg.selected]; cfg.visible=false; focus.release('atlas'); local cmd=rootMenu() and '/aether journal' or '/journal'; if r and (r.kind=='quest' or r.kind=='mission') and tostring(r.id):match('^[%w_%-]+$') and (r.kind=='quest' or tostring(r.area):match('^[%w_%-]+$')) then cmd='/journal atlas-open '..r.kind..' '..r.id..(r.kind=='mission' and (' '..r.area) or '') end; AshitaCore:GetChatManager():QueueCommand(-1,cmd); return end
 if a=='focus' then cfg.status=nil; cfg.focus=cfg.focus=='map' and 'list' or 'map'; motion={}; return end
 if a=='filter' then cycleFilter(1); return end
 if a=='zoomout' or a=='zoomin' then cfg.zoom=clamp(cfg.zoom*(a=='zoomin' and visual.speed/100 or 100/visual.speed),1,6); return end
 if a=='ok' and preview and cfg.focus=='map' and cfg.destination and #preview.floors>1 then local n=1; for i,f in ipairs(preview.floors) do if f==preview.entry.FloorId then n=i end end; destinationMap(cfg.destination,preview.floors[n%#preview.floors+1]); return end
 if a=='ok' then local r=cfg.focus=='list' and cfg.drawRows[cfg.selected]; if r and r.mx then cfg.centerX,cfg.centerY=r.mx,r.my; cfg.zoom=math.max(2,cfg.zoom); cfg.focus='map' elseif cfg.focus=='list' and r then cfg.destination=r; if not destinationMap(r) then cfg.status='Destination map unavailable' end elseif e then local px,py=player(e); if px then cfg.centerX,cfg.centerY=px,py end end; return end
 if cfg.focus=='list' then if a=='up' or a=='down' then cfg.selected=(cfg.selected-1+(a=='up' and -1 or 1))%math.max(1,#cfg.drawRows)+1 elseif a=='left' or a=='right' then cycleFilter(a=='left' and -1 or 1) end
 else local delta=.065/cfg.zoom; if a=='left' then cfg.centerX=clamp(cfg.centerX-delta,0,1) elseif a=='right' then cfg.centerX=clamp(cfg.centerX+delta,0,1) elseif a=='up' then cfg.centerY=clamp(cfg.centerY-delta,0,1) elseif a=='down' then cfg.centerY=clamp(cfg.centerY+delta,0,1) end end
end
local function openMap(allowRoot)
 preview=nil; cfg.destination=nil
 if not fieldSafe(allowRoot) then return false end
  if not entry() then return false end
 if not focus.hold('atlas') then return false end; cfg.visible=true; journalOverlay=allowRoot==true; boussole.visible[1]=false; cfg.focus='map'; cfg.zoom=1; local e=entry(); local px,py=player(e); cfg.centerX,cfg.centerY=px or .5,py or .5; view.x,view.y,view.z=cfg.centerX,cfg.centerY,1; motion={}; request(); return true
end
local function button(kind,e)
 if e.injected then return end; local id,st=tonumber(e.button),tonumber(e.state); if not id or not st then return end
 local key=kind..':'..id; local a,pressed
 if kind=='x' then a=({[0]='up',[1]='down',[2]='left',[3]='right',[8]='zoomout',[9]='zoomin',[12]='ok',[13]='back',[14]='focus',[15]='journal'})[id]; pressed=st==1
 elseif id==32 then a=({[0]='up',[9000]='right',[18000]='down',[27000]='left'})[st]; pressed=a~=nil
 else a=({[48]='focus',[49]='ok',[50]='back',[51]='journal',[52]='zoomout',[53]='zoomin'})[id]; pressed=st==128 end
 if not pressed then motion[key]=nil; if cfg.captured[key] then e.blocked=true; cfg.captured[key]=nil end; cfg.down[key]=nil; return end
 if not cfg.visible then
  -- Controller shortcut: Square/X defaults on; all original field and trigger gates remain.
  if field and kind=='x' and id==14 and not e.blocked and not cfg.down[key] and fieldSafe() and xinputSafe(true) and openMap() then
   cfg.down[key]='fieldmap'; cfg.captured[key]=true; e.blocked=true
  end
  return
 end
 if focus.other('atlas') then return end
 if cfg.captured[key] and cfg.down[key]=='fieldmap' then e.blocked=true; return end
 e.blocked=true; cfg.captured[key]=true; if a and cfg.down[key]~=a then cfg.down[key]=a; motion[key]=nil; action(a); if (cfg.focus=='map' and (a=='left' or a=='right' or a=='up' or a=='down')) or a=='zoomin' or a=='zoomout' then motion[key]={a=a,wait=.20} end end
end
-- XI AETHER JOURNAL MAP
local journalTarget
function M.command(e)
 local a=e.command:args(); local cmd=(a[1] or ''):lower(); local sub=(a[2] or ''):lower()
 -- No blanket key hook: this catches slash commands delivered through Ashita, not internal native dispatch.
 if cmd=='/map' and #a==1 and redirect and not e.blocked then
  if not cfg.visible and not entry() then return false end
  if cfg.visible then cfg.visible=false; focus.release('atlas'); e.blocked=true; return true end
  if fieldSafe() and openMap() then e.blocked=true; return true end
  if not focus.other('atlas') then cfg.pending=os.time()+12; e.blocked=true; return true end
  return false
 end
 if cmd~='/atlas' then return false end; e.blocked=true
 if sub=='objective' then returnToken=nil
  journalTarget=nil
  local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-quest-focus.tsv','r')
  if f then
   local a=split(f:read('*l') or ''); f:close()
   if #a==10 and a[1]==identity() and math.abs(os.time()-(tonumber(a[2]) or 0))<20 then
    journalTarget={title=a[9],step=a[10],zone=tonumber(a[3]) or 0,x=tonumber(a[4]),y=tonumber(a[5]),h=tonumber(a[6]),accuracy=a[7],grid=a[8]}
   end
  end
  if not journalTarget then say('Select the objective again in Journal.'); return true end
  if not openMap(true) then cfg.pending=os.time()+12 end
 elseif sub=='journalfocus' then
  returnToken=tostring(a[3] or ''):match('^%d+%-%d+$'); journalTarget=nil
  local f=io.open(AshitaCore:GetInstallPath()..'config/addons/xi-aether-map.tsv','r')
  if f then local a=split(f:read('*l') or ''); f:close(); local name=identity(); if #a==15 and a[2]==name and math.abs(os.time()-(tonumber(a[1]) or 0))<20 then journalTarget={title=a[6],xih=a[3]=='hunt',step=a[8],zone=tonumber(a[10]),x=tonumber(a[11]),y=tonumber(a[12]),h=tonumber(a[13]),accuracy=a[14],grid=a[15]} end end
  if not openMap(true) then cfg.pending=os.time()+12 end
 elseif sub=='show' or sub=='' then returnToken=nil; if not openMap() then cfg.pending=os.time()+12; say('Map queued. Close chat/log to open.') end
 elseif sub=='hide' then cfg.pending=nil; cfg.visible=false; focus.release('atlas')
 elseif sub=='tracker' then
  local v=(a[3] or ''):lower()
  if v=='on' then trackerOn=true elseif v=='off' then trackerOn=false elseif v=='next' then
   local active={}; for _,r in ipairs(cfg.rows) do if r.status=='active' and r.step~='' then active[#active+1]=r end end
   if #active>0 then local n=1; for i,r in ipairs(active) do if rowkey(r)==trackerKey then n=i; break end end; trackerKey=rowkey(active[n%#active+1]) end
  else trackerOn=not trackerOn end; saveTracker(); say('Compact tracker: '..tostring(trackerOn))
 elseif sub=='mini' then cfg.mini=not cfg.mini; savePreferences()
 elseif sub=='refresh' then cfg.lastRequest=-100; request()
 elseif sub=='npc' then local v=(a[3] or ''):lower(); if v=='on' then showNPC=true elseif v=='off' then showNPC=false else showNPC=not showNPC end; npcCache.at=-100; say('Nearby NPC markers: '..tostring(showNPC))
 elseif sub=='field' then local v=(a[3] or ''):lower(); if v=='on' then field=true; savePreferences(); say('Experimental XInput field Square/X enabled and saved. DirectInput uses /map or a bound /atlas show.'); elseif v=='off' then field=false; savePreferences(); say('Field shortcut disabled.'); else say('Field shortcut: '..tostring(field)..' (/atlas field on|off)') end
 elseif sub=='redirect' then local v=(a[3] or ''):lower(); if v=='on' then redirect=true elseif v=='off' then redirect=false end; savePreferences(); say('Slash /map redirect: '..tostring(redirect))
 elseif sub=='on' then cfg.mini=true; redirect=true; savePreferences()
 elseif sub=='status' then say('Map ready='..tostring(entry()~=nil)..' field='..tostring(field)..' native menu='..tostring(nativeMenu())..' focus busy='..tostring(focus.other('atlas')))
 elseif sub=='off' then cfg.pending=nil; cfg.visible=false; cfg.mini=false; field=false; redirect=false; focus.release('atlas'); savePreferences()
 else say('/atlas show | hide | mini | refresh | field on/off | redirect on/off | on/off') end
 return true
end
function M.update()
 if not boussole or boussole.zoning or not GetPlayerEntity() then cfg.visible=false; cfg.pending=nil; returnToken=nil; focus.release('atlas'); return end
 if cfg.pending then if os.time()>cfg.pending then cfg.pending=nil; journalTarget=nil; returnToOrigin(); say('Map request expired. Close native menu/log and retry.') elseif fieldSafe(journalTarget~=nil) and openMap(journalTarget~=nil) then cfg.pending=nil end end
 if cfg.visible and ((nativeMenu()~='' and not (journalOverlay and rootMenu())) or not focus.hold('atlas')) then cfg.visible=false end
 if not cfg.visible then preview=nil; cfg.destination=nil; focus.release('atlas') end
 if cfg.visible and journalTarget then
  local r=journalTarget; journalTarget=nil; local e=entry(); local x,y
  if e then x,y=marker(e,r) end
  if not x and r.zone and r.zone>0 and (not e or r.zone~=e.ZoneId or #map.get_floors_for_zone(r.zone)>1) then if destinationMap(r) then e=entry(); x,y=marker(e,r) end end
  if x then cfg.centerX,cfg.centerY=x,y; cfg.zoom=2.5; cfg.status=r.accuracy=='grid' and ('Approximate grid | '..r.grid) or r.title
  else cfg.status=r.zone and r.zone>0 and ('Destination: '..zoneName({ZoneId=r.zone})..(r.grid and r.grid~='' and (' / '..r.grid) or '')) or 'Destination not verified'; cfg.focus=preview and 'map' or 'list' end
  cfg.destination=r; local _,z=identity(); r.route=routeTo(z,r.zone)
 end
 if cfg.visible then
  local dt=frameDT()
  for _,m in pairs(motion) do
   m.wait=m.wait-dt
   if m.wait<=0 then
    if m.a=='zoomin' or m.a=='zoomout' then cfg.zoom=clamp(cfg.zoom*math.exp((m.a=='zoomin' and 1 or -1)*dt*1.15),1,6)
    elseif cfg.focus=='map' then local d=.52*dt/cfg.zoom; if m.a=='left' then cfg.centerX=clamp(cfg.centerX-d,0,1) elseif m.a=='right' then cfg.centerX=clamp(cfg.centerX+d,0,1) elseif m.a=='up' then cfg.centerY=clamp(cfg.centerY-d,0,1) elseif m.a=='down' then cfg.centerY=clamp(cfg.centerY+d,0,1) end end
   end
  end
  view.x=ease(view.x,cfg.centerX,dt,14); view.y=ease(view.y,cfg.centerY,dt,14); view.z=ease(view.z,cfg.zoom,dt,14)
 else motion={} end
 local ok,err=pcall(draw); if ok and shortcuts and not cfg.visible and cfg.mini then pcall(function() if not shortcuts.visible(focus,'atlas') then return end; local key,muted=mapHint(); if key then shortcuts.draw(imgui,bit,'map',4,key,'Open map',muted or not entry()) end end) end; if not ok then cfg.visible=false; cfg.mini=false; if not cfg.error then cfg.error=true; say('Drawing disabled; original Boussole minimap restored: '..tostring(err)) end end
 return cfg.visible or (cfg.mini and entry()~=nil)
end
ashita.events.register('xinput_button','xi_atlas_x',function(e) button('x',e) end)
ashita.events.register('dinput_button','xi_atlas_d',function(e) button('d',e) end)
ashita.events.register('unload','xi_atlas_focus_release',function() focus.release('atlas') end)
return M
