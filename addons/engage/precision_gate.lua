-- Scoped process-local input lease. Independent Ashita Lua VMs share this
-- Win32 process environment value; no per-input filesystem reads or writes.
-- Each lease expires automatically. This module also supports compact mock adapters.
local M={}
local ok,ffi=pcall(require,'ffi')
if not ok then return M end
local success,k=pcall(function()
    pcall(ffi.cdef,[[
        unsigned long long __stdcall GetTickCount64(void);
        unsigned long __stdcall GetEnvironmentVariableA(const char*, char*, unsigned long);
        int __stdcall SetEnvironmentVariableA(const char*, const char*);
        typedef struct { uint32_t packet; uint16_t buttons; uint8_t lt; uint8_t rt; int16_t lx,ly,rx,ry; } XIAimPadState;
    ]])
    return ffi.load('kernel32')
end)
if not success then return M end
local key='XIENGAGE_PRECISION_LEASE'
local buf=ffi.new('char[80]')
local function now() return tonumber(k.GetTickCount64()) end
function M.get()
    local size=tonumber(k.GetEnvironmentVariableA(key,buf,80))
    if size<=0 or size>=80 then return end
    local mode,stamp=ffi.string(buf,size):match('^([AH])(%d+)$')
    local n=tonumber(stamp)
    local t=now()
    if n and n>=t and n-t<=600 then return mode end
end
function M.set(mode)
    if mode~='A' and mode~='H' then return M.clear() end
    k.SetEnvironmentVariableA(key,mode..string.format('%.0f',now()+450))
end
function M.clear() k.SetEnvironmentVariableA(key,nil) end
-- Request event may arrive before Engage's handler. Reserve R1 immediately
-- when armed, so a hotbar callback registered earlier cannot run its action.
function M.button(e)
    if not e or e.injected then return false end
    local lease=M.get()
    if not lease then return false end
    local id=tonumber(e.button)
    if id==9 then
        if tonumber(e.state)==1 then
            if lease=='A' then M.set('H') end
        else M.clear() end
        return true
    end
    return lease=='H'
end
-- XIUI reads the raw XInput state even when another addon has blocked it.
-- Feed its own handler a neutral state while the lease is held, to clear
-- existing trigger/combo state without ever writing the read-only buffer.
local neutral=ffi.new('XIAimPadState[1]')
function M.shadow(e)
    local lease=M.get()
    if not lease then return e end
    local down=false
    if e and e.state and tonumber(e.size)==16 then
        if type(e.state)=='string' then
            down=#e.state==16 and math.floor(e.state:byte(6)/2)%2==1
        else
            local yes,value=pcall(function()
                local q=ffi.cast('XIAimPadState*',e.state)
                return q~=nil and math.floor(tonumber(q[0].buttons)/512)%2==1
            end)
            down=yes and value
        end
    end
    if down and lease=='A' then M.set('H'); lease='H' end
    if lease~='H' then return e end
    -- XIUI's current implementation reads pointer-shaped e.state. Keep
    -- pointer and modified state separate; the latter belongs to the game.
    return {size=e.size,user=e.user,state=neutral,state_modified=e.state_modified}
end
return M
