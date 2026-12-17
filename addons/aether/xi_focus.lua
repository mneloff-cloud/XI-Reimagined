local M={}
local pid='local'; local tick=os.time
pcall(function() local f=require('ffi'); f.cdef[[uint32_t __stdcall GetCurrentProcessId(void); unsigned long long __stdcall GetTickCount64(void);]]; local k=f.load('kernel32'); pid=tostring(tonumber(k.GetCurrentProcessId())); tick=function() return tonumber(k.GetTickCount64())/1000 end end)
local path=AshitaCore:GetInstallPath()..'config/addons/xi-focus-'..pid..'.txt'
local last={}
local function owner()
 local f=io.open(path,'r'); if not f then return nil end
 local name,t=f:read('*l','*l'); f:close(); t=tonumber(t); local n=tick(); if t and n>=t and n-t<3 then return name end
end
function M.other(name) local o=owner(); return o~=nil and o~=name end
function M.hold(name)
 if M.other(name) then return false end
 local n=tick(); if owner()==name and last[name] and n-last[name]<.7 then return true end
 local f=io.open(path,'w'); if not f then return true end; f:write(name,'\n',tostring(n),'\n'); f:close(); last[name]=n; return true
end
function M.release(name) if owner()==name then os.remove(path) end; last[name]=nil end
return M
