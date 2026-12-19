addon.name='xijump'; addon.author='Minzara / XI:HQ jump engine by NaturalGhast'; addon.version='0.1.3'; addon.desc='Optional local Forever Offline jump';
require('common'); local ffi=require('ffi'); local bit=require('bit'); local img=require('imgui')
local base=AshitaCore:GetInstallPath(); local folder=base..'addons/xijump/upstream/'
local allowed={['modules.jump.init']=true,['modules.jump.probe']=true,['modules.jump.hop']=true,['lib.navfloor']=true,['lib.debug']=true,['lib.xifoworld']=true,['lib.safemode']=true}
local cache={}; local nativeRequire=require; local isolatedRequire
isolatedRequire=function(n)
 if not allowed[n] then if n=='modules.ui.zoning' then error('XI:HQ UI intentionally not installed') end; return nativeRequire(n) end
 if cache[n]~=nil then return cache[n] end
 local fn=assert(loadfile(folder..n:gsub('%.','/')..'.lua')); local env=setmetatable({require=isolatedRequire},{__index=_G}); setfenv(fn,env)
 local m=fn(); cache[n]=m; return m
end
local function say(s) print('[XI Jump] '..tostring(s)) end
local jump,world,probe; local enabled=false; local animation=true; local captured=false; local request=false; local zone,lastZone,zoneAt,lastZoneAtJump=0,0,os.clock(),0; local menuSig=0; local xlib; local ready=false; local lastReason='Not enabled'; local failed=false
local focus,shortcuts; pcall(function() focus=assert(loadfile(base..'addons/aether/xi_focus.lua'))(); shortcuts=assert(loadfile(base..'addons/aether/field_shortcuts.lua'))() end)
local function freshEngine()
 cache['modules.jump.init']=nil
 jump=isolatedRequire('modules.jump.init'); probe=isolatedRequire('modules.jump.probe'); jump.EMOTE=false; jump.enabled=true; jump.say=say; jump.RISE=0.39
 -- Never flatten motion data. Ask the native client to play its own animation once at takeoff.
 local oldUnsafe=jump.unsafe; jump.unsafe=function()
  if zone==0 or os.clock()-zoneAt<3 then return 'zone loading' end
  return oldUnsafe()
 end; probe.unsafe=jump.unsafe
end
local ok,err=pcall(function()
 world=isolatedRequire('lib.xifoworld'); assert(world.identity().kind=='loopback' and world.check(),'only local XI: Forever Offline is supported')
 freshEngine()
 ffi.cdef[[typedef struct { uint32_t packet; uint16_t buttons; uint8_t lt; uint8_t rt; int16_t lx,ly,rx,ry; } XIJumpPad; uint32_t __stdcall XInputGetState(uint32_t,XIJumpPad*);]]
 for _,name in ipairs({'xinput1_4','xinput1_3','xinput9_1_0'}) do local good,v=pcall(ffi.load,name); if good then xlib=v; break end end
end)
if not ok then failed=true; say('Unavailable: '..tostring(err)) else enabled=true; lastReason='Enabled; waiting for field readiness' end
local function pad(clear)
 if not xlib then return false end; local p=ffi.new('XIJumpPad[1]'); local count=0
 for i=0,3 do if xlib.XInputGetState(i,p)==0 then count=count+1; if clear and (p[0].lt>15 or p[0].rt>15 or bit.band(p[0].buttons,0x7FFF)~=0) then return false end end end
 return count==1
end
local function updateZone()
 local mm=AshitaCore:GetMemoryManager(); local z=tonumber(mm:GetParty():GetMemberZone(0)) or 0; local login=mm:GetPlayer():GetLoginStatus()
 if login~=2 or not GetPlayerEntity() then z=0 end
 if z~=lastZone then zoneAt=os.clock(); lastZone=z; zone=z; request=false; captured=false; lastZoneAtJump=0; freshEngine(); lastReason='Waiting for new zone to settle' end; zone=z
end
local function field(clear)
 if failed or not enabled or not focus or focus.other('xijump') or not pad(clear) or zone==0 or os.clock()-zoneAt<3 then return false end
 local mm=AshitaCore:GetMemoryManager(); local me=GetPlayerEntity(); if not me or (tonumber(me.Status)~=0 and tonumber(me.Status)~=1) or mm:GetPlayer():GetLoginStatus()~=2 then return false end
 local chat=AshitaCore:GetChatManager():IsInputOpen(); if chat==nil or chat==true or (tonumber(chat) or 0)~=0 then return false end
 local sub=mm:GetTarget():GetIsSubTargetActive(); if sub==nil or sub==true or (tonumber(sub) or 0)~=0 then return false end
 if menuSig<0x10000 then menuSig=tonumber(ashita.memory.find('FFXiMain.dll',0,'8B480C85C974??8B510885D274??3B05',16,0)) or 0 end
 if menuSig<0x10000 then return false end; local p=ashita.memory.read_uint32(menuSig); if not p or p<0x10000 or ashita.memory.read_uint32(p)~=0 then return false end
 return true
end
local function safeField(clear) local good,v=pcall(field,clear); return good and v end
local function disable(reason) enabled=false; request=false; ready=false; lastReason=tostring(reason); say(lastReason) end
local function update()
 if failed then return end
 updateZone()
 if not enabled and not jump.jumping() then return end
 if jump.jumping() then
  -- Discard the old jump closure without touching stale entity pointers. Keep the session opt-in.
  if zone==0 or zone~=lastZoneAtJump then freshEngine(); lastReason='Waiting for new zone to settle'; return end
  jump.frame(); return
 end
 if request then
  request=false
  if not safeField(false) then return end
  local why=jump.unsafe(); if why then lastReason=why; return end
  local fn,reason=probe.fallTest()
  -- Unsupported fall call only: let the engine use its existing map/arc landing.
  if not fn and reason~= ('FFXiMain+%06X is not the fall test call in this game build'):format(probe.FALL.call) then
   lastReason=tostring(reason or 'Collision routine unavailable'); say(lastReason); return
  end
  local started,r=jump.press(); lastReason=started and 'Jumping' or tostring(r); if started then
   lastZoneAtJump=zone
   -- Native motion request; FFXI can decline it while running or in combat. No motion-data patch.
   local me=GetPlayerEntity(); if animation and me and tonumber(me.Status)==0 then pcall(function() AshitaCore:GetChatManager():QueueCommand(1,'/jump motion') end) end
  else say(lastReason) end
 end
end
-- No memory movement starts in the controller callback. Start and advance on scene begin like upstream.
ashita.events.register('d3d_beginscene','xijump_scene',function() local good,why=pcall(update); if not good then failed=true; disable('Jump error; reload required: '..tostring(why)) end end)
ashita.events.register('xinput_button','xijump_y',function(e)
 if e.injected or tonumber(e.button)~=15 then return end
 if tonumber(e.state)~=1 then if captured then e.blocked=true; captured=false end; return end
 if captured then e.blocked=true; return end
 if e.blocked or not safeField(true) then return end
 e.blocked=true; captured=true; request=true
end)
ashita.events.register('d3d_present','xijump_hint',function()
 if shortcuts and shortcuts.visible(focus,'xijump') then pcall(shortcuts.draw,img,bit,'jump',3,'Y / Triangle','Jump',not safeField(false) or (jump and jump.jumping()) or false) end
end)
ashita.events.register('command','xijump_cmd',function(e)
 local a=e.command:args(); if (a[1] or ''):lower()~='/xijump' then return end; e.blocked=true
 local c=(a[2] or ''):lower()
 if c=='on' then if failed then say('Unavailable; check dependencies and reload.') else enabled=true; say('Enabled for this session. Test on flat outdoor ground first. Y/Triangle jumps.') end
 elseif c=='off' then enabled=false; request=false; say('Disabled. Any current jump will finish.')
 elseif c=='animation' then local mode=(a[3] or ''):lower(); if mode=='on' or mode=='off' then animation=mode=='on' end; say('Native jump motion='..tostring(animation))
 elseif c=='status' then say('Enabled='..tostring(enabled)..' | zone='..tostring(zone)..' | native motion='..tostring(animation)..' | '..lastReason)
 else say('/xijump on | off | animation on/off | status') end
end)
-- Enable only after the upstream local-world and dependency checks succeed.
if enabled then say('Enabled on your local Forever world. Y/Triangle jumps; /xijump off to disable.') end
