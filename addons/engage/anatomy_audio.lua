-- Original cues. MCI playback is independent of PlaySound's single shared channel.
return function(ffi,base,report)
    if not ffi then return function() end end
    pcall(ffi.cdef,[[int __stdcall PlaySoundA(const char*, void*, unsigned long);]])
    pcall(ffi.cdef,[[unsigned long __stdcall mciSendStringA(const char*, char*, unsigned int, void*);]])
    local ok,win=pcall(ffi.load,'winmm')
    if not ok then return function() end end
    local paths={aim=base..'sounds/precision.wav',break_=base..'sounds/break.wav',total=base..'sounds/total_break.wav'}
    local warned=false
    return function(kind)
        local name=kind=='break' and paths.break_ or paths[kind]
        if not name then return end
        name=name:gsub('/','\\')
        if kind=='total' then
            local good,result=pcall(function()
                win.mciSendStringA('close xi_anatomy_total',nil,0,nil)
                local e=win.mciSendStringA('open "'..name..'" type waveaudio alias xi_anatomy_total',nil,0,nil)
                if e~=0 then return false end
                e=win.mciSendStringA('play xi_anatomy_total from 0',nil,0,nil)
                return e==0
            end)
            if good and result then return end
        end
        local good,result=pcall(win.PlaySoundA,name,nil,0x00020003)
        if (not good or result==0) and not warned then
            warned=true;if report then report('Anatomy audio playback failed; check sound files and Windows audio.') end
        end
    end
end
