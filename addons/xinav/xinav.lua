addon.name='xinav'; addon.author='Minzara and Asher'; addon.version='0.1.0'; addon.desc='Read-only native menu navigation diagnostics';
require('common'); local ffi=require('ffi'); local bit=require('bit')
local root=AshitaCore:GetInstallPath(); local path=root..'logs/xinav-native-menu.log'; local active=false; local pending=nil; local count=0; local sig=0; local last=0
local function say(s) print('[XI Nav] '..s) end
-- FFXI is a 32-bit Windows process. Only inspect committed readable regions; do not write memory.
local good=pcall(function() ffi.cdef[[typedef struct { void* base; void* allocation; uint32_t allocProtect; size_t size; uint32_t state; uint32_t protect; uint32_t kind; } XINavMbi; size_t __stdcall XINavVirtualQuery(const void*, XINavMbi*, size_t) __asm__("VirtualQuery");]] end)
local k=good and ffi.load('kernel32') or nil
local function readable(a,n)
 if not k or not a or a<0x10000 or n<1 or n>256 or ffi.sizeof('void*')~=4 then return false end
 local m=ffi.new('XINavMbi[1]'); if k.XINavVirtualQuery(ffi.cast('const void*',a),m,ffi.sizeof(m[0]))==0 then return false end
 local r=m[0]; local b=tonumber(ffi.cast('uintptr_t',r.base)); local p=tonumber(r.protect)
 return r.state==0x1000 and bit.band(p,0x100)==0 and ({[2]=true,[4]=true,[8]=true,[0x20]=true,[0x40]=true,[0x80]=true})[bit.band(p,0xff)] and a>=b and a+n<=b+tonumber(r.size)
end
local function u32(a) if readable(a,4) then return ashita.memory.read_uint32(a) end end
local function menu()
 local mm=AshitaCore:GetMemoryManager(); if mm:GetPlayer():GetLoginStatus()~=2 or not GetPlayerEntity() then return end
 if sig<0x10000 then sig=tonumber(ashita.memory.find('FFXiMain.dll',0,'8B480C85C974??8B510885D274??3B05',16,0)) or 0 end
 local pp=u32(sig); local obj=u32(pp); if not obj or obj==0 then return end
 local h=u32(obj+4); if not h or not readable(h+0x46,16) then return end
 local name=ashita.memory.read_string(h+0x46,16):gsub('%z',''):match('^%s*(.-)%s*$'); if name=='' or not name:match('^[%w%s_%-]+$') then return end
 return name,obj,h
end
local allow={inventor=true,bank=true,equip=true,inspect=true,magic=true,ability=true,abimenu=true,abiselec=true,mgcmenu=true,magselec=true,menuwind=true,socialme=true,shop=true,configwi=true,joblevel=true,btlskill=true,mgcskill=true,trdskill=true,persona=true,statcom2=true}
local function snap()
 local name,obj,h=menu(); if not name then return end
 local id=name:lower():match('(%S+)%s*$'); local s={name=name,obj=obj,h=h}
 if allow[id] then
  -- Only bounded known menu objects. No nested pointer scans or game state mutation.
  if readable(obj,128) then s.o=ffi.string(ffi.cast('const char*',obj),128) end
  if readable(h,128) then s.hd=ffi.string(ffi.cast('const char*',h),128) end
 end
 return s
end
local function append(s) local f=io.open(path,'a'); if f then f:write(s,'\n'); f:close() end end
local function diffs(a,b)
 if not a or not b then return 'unavailable' end
 local d={}; for i=1,math.min(#a,#b) do local x,y=a:byte(i),b:byte(i); if x~=y and x<128 and y<128 then d[#d+1]=('%02X:%d>%d'):format(i-1,x,y) end end
 return #d==0 and 'none' or table.concat(d,' ')
end
local function small(a) if not a then return 'unavailable' end; local d={}; for i=1,#a-3,4 do local x,y,z,w=a:byte(i,i+3); if x>0 and x<=160 and y==0 and z==0 and w==0 then d[#d+1]=('%02X=%d'):format(i-1,x) end end; return table.concat(d,' ') end
local function press(dir)
 if not active or count>=100 or os.clock()-last<.20 or pending then return end
 local s=snap(); if not s then return end; last=os.clock(); pending={before=s,dir=dir,at=last+.15}
end
ashita.events.register('xinput_button','xinav_read_only_button',function(e) if e.injected or e.blocked or tonumber(e.state)~=1 then return end; local dir=({[0]='UP',[1]='DOWN',[2]='LEFT',[3]='RIGHT'})[tonumber(e.button)]; if dir then pcall(press,dir) end end)
ashita.events.register('d3d_present','xinav_read_only_frame',function()
 if not pending or os.clock()<pending.at then return end; local p=pending; pending=nil
 local ok,s=pcall(snap); if not ok or not s then return end; count=count+1
 local a=p.before; append(('%03d %s %s -> %s'):format(count,p.dir,a.name,s.name))
 if a.obj==s.obj and a.h==s.h then append(' object changes: '..diffs(a.o,s.o)); append(' header changes: '..diffs(a.hd,s.hd)); append(' small object fields: '..small(s.o)); append(' small header fields: '..small(s.hd)) else append(' menu object changed; no field comparison') end
 if count>=100 then active=false; say('100 samples collected. Trace stopped.') end
end)
ashita.events.register('command','xinav_command',function(e)
 local a=e.command:args(); if (a[1] or ''):lower()~='/xinav' then return end; e.blocked=true; local cmd=(a[2] or ''):lower()
 if cmd=='on' then local f=io.open(path,'w'); if not f then say('Cannot create log: '..path); return end; f:write('XI Nav 0.1.0 read-only trace\n'); f:close(); count=0; pending=nil; active=true; say('Tracing D-pad navigation. No controls changed.')
 elseif cmd=='off' then active=false; pending=nil; say('Saved '..count..' samples to '..path)
 else say('/xinav on | off | status. Active='..tostring(active)..'; samples='..count..'; log='..path) end
end)
say('Native menu diagnostic loaded. /xinav on to record D-pad navigation; no input is intercepted.')
