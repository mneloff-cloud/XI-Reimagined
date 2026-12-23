-- Decode the real Ashita xinput_state pointer shape as well as packed-string
-- builds. Never write e.state; only clear the writable state_modified Gamepad.
return function(ffi)
    local z=string.rep(string.char(0),12)
    local function signed(v) return v>=32768 and v-65536 or v end
    return function(e)
        if not e or (e.size and tonumber(e.size)~=16) then return end
        local raw,modified=e.state,e.state_modified
        if type(raw)=='string' and #raw==16 then
            if type(modified)~='string' or #modified~=16 then return end
            local function u(i) return raw:byte(i)+raw:byte(i+1)*256 end
            return u(5),signed(u(9)),signed(u(11)),function()
                e.state_modified=modified:sub(1,4)..z
                return true
            end
        end
        if not ffi or tonumber(e.size)~=16 or not raw or not modified then return end
        local kt,buttons,x,y,m=pcall(function()
            local a=ffi.cast('XIEngagePad*',raw)
            local b=ffi.cast('XIEngagePad*',modified)
            if a==nil or b==nil or a==b then return end
            return tonumber(a[0].buttons),tonumber(a[0].lx),tonumber(a[0].ly),b
        end)
        if not kt or not buttons or not m then return end
        return buttons,x,y,function()
            -- Preserve the packet counter and the original raw input.
            m[0].buttons=0; m[0].lt=0; m[0].rt=0
            m[0].lx=0; m[0].ly=0; m[0].rx=0; m[0].ry=0
            return true
        end
    end
end
