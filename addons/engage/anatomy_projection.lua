-- Point projection using the same D3D8 coordinate convention as XI Echo.
-- The client exposes entity roots, not animated limb bones. These are estimated anchors.
return function(C)
    local ok,ffi=pcall(require,'ffi')
    local ready,d3d=pcall(require,'d3d8')
    if not ok or not ready then return function() end end
    local sample,at,nextDraw=nil,0,0
    local function transform(x,y,z,w,m)
        return x*m._11+y*m._21+z*m._31+w*m._41,
            x*m._12+y*m._22+z*m._32+w*m._42,
            x*m._13+y*m._23+z*m._33+w*m._43,
            x*m._14+y*m._24+z*m._34+w*m._44
    end
    local function capture()
        local good,v,p=pcall(function()
            local dev=d3d.get_device()
            if not dev then return end
            local a,v=dev:GetTransform(ffi.C.D3DTS_VIEW)
            local b,p=dev:GetTransform(ffi.C.D3DTS_PROJECTION)
            if a~=0 or b~=0 or not v or not p or math.abs(p._44)>.0001 or math.abs(p._34)<.5 then return end
            -- Copy actual values to detach from wrapper-owned memory.
            local function copy(m)
                local out={}
                for i=1,4 do for j=1,4 do local k='_'..i..j;out[k]=tonumber(m[k]) end end
                return out
            end
            return copy(v),copy(p)
        end)
        if good and v and p then sample={v,p};at=C.now();return true end
    end
    ashita.events.register('d3d_beginscene','engage_anatomy_camera',function()
        if C.battle() then capture() end
    end)
    ashita.events.register('d3d_endscene','engage_anatomy_camera_end',function()
        if C.battle() then capture() end
    end)
    -- Some configurations leave an orthographic transform at Present and Begin.
    -- At most one attempted matrix read per 65ms from the draw stream.
    ashita.events.register('d3d_dip','engage_anatomy_camera_fallback',function()
        local t=C.now()
        if t<nextDraw then return end
        nextDraw=t+.065
        if C.battle() and t-at>.10 then capture() end
    end)
    return function(ent,sw,sh,height)
        if not ent or not ent.TargetIndex then return end
        if C.now()-at>.035 then capture() end
        if not sample or C.now()-at>.32 then return end
        local success,x,y,top=pcall(function()
            local em=AshitaCore:GetMemoryManager():GetEntity()
            local i=tonumber(ent.TargetIndex)
            if not i or i<=0 or tonumber(em:GetServerId(i))~=C.id(ent) then return end
            local wx,wy,wz=em:GetLocalPositionX(i),em:GetLocalPositionZ(i),em:GetLocalPositionY(i)
            local function point(h)
                local a,b,c,d=transform(wx,wy-h,wz,1,sample[1])
                a,b,c,d=transform(a,b,c,d,sample[2])
                if d<=.001 then return end
                a,b,c=a/d,b/d,c/d
                if a~=a or b~=b or math.abs(a)>1.1 or math.abs(b)>1.1 or c<0 or c>1 then return end
                return (a+1)*sw/2,(1-b)*sh/2
            end
            local bx,by=point(0)
            local tx,ty=point(height or 2)
            if not bx or not tx or by-ty<6 then return end
            return (bx+tx)/2,by,ty
        end)
        if success then return x,y,top end
    end
end
