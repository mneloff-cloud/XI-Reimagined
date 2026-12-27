-- XI Coliseum: cinematic overlay and original victory audio. No input hooks or packet injection.
addon.name='xicoliseum'; addon.author='Minzara & Asher'; addon.version='0.3.2'
addon.desc='The Crown of Vana\'diel: arena chapter and result presentation.'
require('common')
local imgui=require('imgui')
local DIR=addon.path:match('[\\/]$') and addon.path or addon.path..'/'
local C=assert(loadfile(DIR..'content.lua'))()
local ROOT=AshitaCore:GetInstallPath()
local sound=true;local overlay=true;local tracker=true
local clock=os.clock
local play=function() end
pcall(function()
 local ffi=require('ffi')
 pcall(ffi.cdef,[[unsigned long long __stdcall GetTickCount64(void);]])
 pcall(ffi.cdef,[[int __stdcall PlaySoundA(const char*,void*,unsigned long);]])
 local k=ffi.load('kernel32'); local mm=ffi.load('winmm')
 clock=function() return tonumber(k.GetTickCount64())/1000 end
 play=function() if sound then local f=io.open(DIR..'victory.wav','rb'); if f then f:close(); mm.PlaySoundA(DIR..'victory.wav',nil,0x20003) end end end
end)
local function split(s) local a={} for v in (s..'|'):gmatch('(.-)|') do a[#a+1]=v end return a end
local function read(id)
 local f=io.open(ROOT..'config/addons/xicoliseum/view-'..id..'.txt','rb')
 if not f then return end
 local h=split(f:read('*l') or '');local d={stamp=tonumber(h[4]) or 0}
 if h[1]~='XICVIEW1' or tonumber(h[2])~=id then f:close();return end
 for line in f:lines() do
  local a=split(line)
  if a[1]=='STATE' then d.s=a elseif a[1]=='NOTICE' then d.notice=a[2] elseif a[1]=='NEXT' then d.next=a
  elseif a[1]=='QUEUE' then d.travel=a elseif a[1]=='MATCH' then d.match=a elseif a[1]=='POSITION' then d.pos=a elseif a[1]=='FIELD' then d.field=a elseif a[1]=='RIVAL' then d.rivals=d.rivals or {};d.rivals[#d.rivals+1]=a elseif a[1]=='SCENE' then d.scene=a[2] elseif a[1]=='END' then d.ok=true end
 end
 f:close(); if d.ok and d.s and #d.s==19 and d.next then return d end
end
local last,owner,at,scene=nil,0,0,nil
local arrivalAt=0;local queue={};local seen={};local trackedZone=nil
local function cue(kind,title,small,note,duration)
 local v={kind=kind,title=title,small=small or '',note=note or '',duration=duration}
 if kind=='story' or kind=='intro' then print('[Coliseum] '..title..': '..(note or '')) end
 if scene and kind~='fight' then queue[#queue+1]=v;return end
 if kind=='fight' then queue={} end
 v.start=clock();scene=v
 if kind=='win' or kind=='crown' then pcall(play) end
end
local function tick()
 local mm=AshitaCore:GetMemoryManager()
 local id=tonumber(mm:GetParty():GetMemberServerId(0)) or 0
 if id==0 then return end -- transient zone loading is not a character switch
 if owner~=id then owner=id;last=nil;scene=nil;queue={};seen={};trackedZone=nil end
 local now=clock(); if now<at then return end;at=now+.75
 local d=read(id);if not d then return end
 local s=d.s;local m=d.match
 if last then
  if d.travel and tonumber(d.travel[2])>0 and (not last.travel or last.travel[4]~=d.travel[4]) then cue('story','THE CHALLENGE IS ACCEPTED','THE ROAD TO THE CROWN',d.notice,5) end
  local o=last.s
  if tonumber(s[9])>tonumber(o[9]) or (d.field and last.field and tonumber(d.field[2])>tonumber(last.field[2])) then
   local crown=tonumber(s[11])>tonumber(o[11]);queue={};scene=nil
   cue(crown and 'crown' or 'win',crown and 'CROWNED CHAMPION' or 'VICTORY',crown and "THE CROWN OF VANA'DIEL" or 'ROUND CLEARED','+'..(tonumber(s[8])-tonumber(o[8]))..' VICTOR MARKS',4)
   cue('story','AFTER THE BELL','THE NEXT CHAPTER',d.scene,10)
  elseif tonumber(s[10])>tonumber(o[10]) or (d.field and last.field and tonumber(d.field[3])>tonumber(last.field[3])) then queue={};scene=nil;cue('loss','DEFEAT','THE ROAD DOES NOT END HERE','Your story continues.',4);cue('story','AFTER THE BELL','A RIVAL REMEMBERS',d.scene,10)
  elseif s[2]~=o[2] then cue('story','THE BANNERS RISE','A NEW TOURNAMENT',d.scene,8)
  elseif s[16]~=o[16] and not m then cue('story','THE ROAD TO THE CROWN','A NEW CHAPTER',d.scene,8) end
 end
 if m then
  local key=(m[10] or (m[2]..':'..m[3]))..':'..m[4]..':'..(m[11] or '0')
  if not seen[key] and m[4]~='forming' then
   seen[key]=true
   if m[4]=='challenge' then cue('intro',m[7],C.chapter(tonumber(d.next[2]) or 1)[1]:upper(),d.notice or m[8],5)
   elseif m[4]=='intro' then queue={};scene=nil;cue('story',m[7],('WORDS BEFORE THE BELL  /  '..(m[11] or '1')..' OF 4'),d.notice or m[9],8)
   elseif m[4]=='fight' then cue('fight','BEGIN!','THE CROWN AWAITS','',2) end
  end
 end
 -- Explicitly tracked rival only: one scout request when entering their reported region.
 local zone=tonumber(mm:GetParty():GetMemberZone(0)) or 0
 if d.travel and tonumber(d.travel[2])==zone and zone>0 and not m and os.time()-(tonumber(d.travel[4]) or 0)<180 and now>=arrivalAt then
  arrivalAt=now+6;AshitaCore:GetChatManager():QueueCommand(1,'/say !coliseum arrive')
 end
 if zone>0 and zone~=trackedZone then
  trackedZone=zone
  if d.field and not m and (not d.travel or tonumber(d.travel[2])==0) then
   local tracked=tonumber(d.field[4])
   for _,r in ipairs(d.rivals or {}) do
    if tracked==tonumber(r[2]) and zone==tonumber(r[5]) and (tonumber(r[7]) or 0)<=math.max(0,os.time()-d.stamp) then
     AshitaCore:GetChatManager():QueueCommand(1,'/say !coliseum scout '..tracked);break
    end
   end
  end
 end
 last=d
end
local function render()
 if not scene or not overlay then return end
 local elapsed=clock()-scene.start
 if elapsed>=scene.duration then scene=table.remove(queue,1);if scene then scene.start=clock();if scene.kind=='win' or scene.kind=='crown' then pcall(play) end end;return end
 local io=imgui.GetIO();local w,h=io.DisplaySize[1],io.DisplaySize[2]
 if not w or w<100 or not h or h<100 then return end
 local s=math.min(w/1280,h/720);local cx=w*.5;local cy=h*(scene.kind=='fight' and .31 or .36)
 local a=math.min(1,elapsed*7,(scene.duration-elapsed)*3)
 local color=scene.kind=='loss' and {.90,.38,.36} or {.98,.76,.33}
 local function u(r,g,b,alpha) return imgui.GetColorU32({r,g,b,alpha*a}) end
 local d=imgui.GetForegroundDrawList and imgui.GetForegroundDrawList()
 local window=false
 if not d then
  local bit=require('bit')
  local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoFocusOnAppearing,ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_NoCollapse,ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoBackground)
  imgui.SetNextWindowPos({0,0},ImGuiCond_Always);imgui.SetNextWindowSize({w,h},ImGuiCond_Always)
  local shown=imgui.Begin('##xic_cinematic',nil,flags)
  if not shown then imgui.End();return end
  window=true;d=imgui.GetWindowDrawList()
 end
 local success,err=pcall(function()
 local function rect(x,y,ww,hh,c) d:AddRectFilled({x,y},{x+ww,y+hh},c) end
 if scene.kind=='story' or scene.kind=='intro' then
  local bar=h*.095
  rect(0,0,w,bar,u(.012,.008,.018,.88));rect(0,h-bar,w,bar,u(.012,.008,.018,.88))
 end
 local ww=math.min(w*.92,900*s);local hh=(scene.kind=='story' and 220 or (scene.kind=='fight' and 100 or 146))*s
 local x,y=cx-ww/2,cy-hh/2
 -- Layered gold frame, tapering bloom, and restrained drifting embers.
 rect(x,y,ww,hh,u(.035,.023,.055,.88))
 rect(x,y,ww,2*s,u(color[1],color[2],color[3],.9))
 rect(x,y+hh-2*s,ww,2*s,u(color[1],color[2],color[3],.9))
 for i=1,12 do
  local dx=(i*73+math.sin(i*1.7+elapsed)*30)*s%ww
  local dy=(i*31+elapsed*25)*s%math.max(hh,1)
  if d.AddCircleFilled then d:AddCircleFilled({x+dx,y+hh-dy},(1+i%3)*s,u(color[1],color[2],color[3],.20)) end
 end
 if scene.kind=='win' or scene.kind=='crown' then
  local burst=math.max(0,1-elapsed*1.5)
  if burst>0 then rect(0,0,w,h,u(.98,.79,.38,burst*.12)) end
 end
 local font=imgui.GetFont();local base=math.max(1,tonumber(imgui.GetFontSize()) or 16)
 local function centered(t,yy,sz,c)
  local z=sz*s
  local size=imgui.CalcTextSize(t)
  local width=(size[1] or #t*base*.55)*z/base
  if width>ww-24*s then z=z*(ww-24*s)/width;width=ww-24*s end
  local p={cx-width/2,yy}
  local ok=pcall(function() d:AddText(font,z,p,c,t) end)
  if not ok then d:AddText({cx-(size[1] or 0)/2,yy},c,t) end
 end
 centered(scene.small,y+13*s,20,u(.88,.82,.72,1))
 centered(scene.title,y+38*s,scene.kind=='crown' and 47 or 45,u(color[1],color[2],color[3],1))
 if scene.note~='' then
  if scene.kind=='story' then
   local line='';local yy=y+100*s
   for word in scene.note:gmatch('%S+') do
    if #line+#word>65 and line~='' then centered(line,yy,23,u(.96,.94,.88,1));yy=yy+28*s;line=word else line=line=='' and word or line..' '..word end
   end
   if line~='' then centered(line,yy,23,u(.96,.94,.88,1)) end
  else centered(scene.note,y+106*s,21,u(.96,.94,.88,1)) end
 end
 end)
 if window then imgui.End() end
 if not success then print('[Coliseum] '..scene.title..': '..scene.note);scene=nil;print('[Coliseum] Scene draw failed: '..tostring(err)) end
end
local function renderTracker()
 if not tracker or scene or not last or not GetPlayerEntity() then return end
 local m=last.match;local label,detail
 if m then
  label=m[7]..' | '..(({challenge='APPROACHING',holding='AWAITING DUEL',intro='PREPARING',fight='IN COMBAT'})[m[4]] or 'CHALLENGE')
  if last.pos then
   local p=GetPlayerEntity().Movement.LocalPosition
   local dx,dz=p.X-tonumber(last.pos[2]),p.Y-tonumber(last.pos[4])
   detail=string.format('Rival site  /  %.0f yalms',math.sqrt(dx*dx+dz*dz))
  end
 elseif last.field then
  for _,r in ipairs(last.rivals or {}) do if r[2]==last.field[4] then
   local wait=math.max(0,(tonumber(r[7]) or 0)-math.max(0,os.time()-last.stamp))
   label='TRACKED RIVAL / '..r[4];detail=r[6]..'  |  Rank '..r[3]..(wait>0 and ('  |  '..math.ceil(wait/60)..'m') or '  |  Ready')
  end end
 end
 if not label then return end
 local io=imgui.GetIO();local w,h=io.DisplaySize[1],io.DisplaySize[2]
 if not w or not h or w<300 then return end
 local d=imgui.GetForegroundDrawList and imgui.GetForegroundDrawList()
 if not d then return end
 local sc=math.min(w/1280,h/720);local width=math.min(w*.30,330*sc);local x=w-width-18*sc;local y=h*.22
 local function u(t) return imgui.GetColorU32(t) end
 d:AddRectFilled({x,y},{x+width,y+53*sc},u({.035,.025,.05,.78}))
 d:AddRectFilled({x,y},{x+3*sc,y+53*sc},u({.95,.71,.30,.95}))
 local font=imgui.GetFont()
 d:AddText(font,17*sc,{x+10*sc,y+6*sc},u({.98,.79,.40,1}),label)
 if detail then d:AddText(font,14*sc,{x+10*sc,y+29*sc},u({.90,.92,.96,1}),detail) end
end
local reported=false
ashita.events.register('d3d_present','xic_present',function() local ok,err=pcall(tick);if ok then ok,err=pcall(render) end;if ok then ok,err=pcall(renderTracker) end;if not ok and not reported then reported=true;print('[Coliseum] Presentation error: '..tostring(err)) end end)
ashita.events.register('command','xic_command',function(e)
 local args=e.command:args()
 if not args[1] or args[1]:lower()~='/coliseum' then return end
 e.blocked=true
 local op=(args[2] or ''):lower()
 if op=='sound' then sound=not sound;print('[Coliseum] Audio '..(sound and 'on' or 'off'))
 elseif op=='effects' then overlay=not overlay;print('[Coliseum] Cinematics '..(overlay and 'on' or 'off'))
 elseif op=='tracker' then tracker=not tracker;print('[Coliseum] Field tracker '..(tracker and 'on' or 'off'))
 elseif op=='test' then cue('crown','CROWNED CHAMPION',"THE CROWN OF VANA'DIEL",'Presentation preview only',6)
 else AshitaCore:GetChatManager():QueueCommand(1,'/aether coliseum') end
end)
