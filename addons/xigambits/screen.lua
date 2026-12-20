-- Original TV-oriented composition: fixed safe area, large labels, no mouse controls.
local M={}
local C={bg={.025,.043,.062,.98},panel={.061,.091,.126,1},row={.095,.14,.19,1},sel={.13,.29,.34,1},stroke={.26,.42,.48,1},
    accent={.55,.93,.84,1},gold={.95,.80,.50,1},text={.96,.97,.95,1},dim={.71,.79,.85,1},warn={1,.68,.45,1},disabled={.47,.54,.62,1}}
local labels={members='1. Choose an ally',builds='2. Choose a build',preview='3. Use this build',rules='View all rules',rule='Rule details',confirmSave='Save copy only',working='Setting up your ally',done='Build status',useFailed='Setup stopped',differentCopy='Different saved version',recallConfirm='Activate now?',
    result='Saved ruleset',confirmAssign='Assign ruleset',confirmApply='Activate ruleset',controls='Controller setup',issues='Import issues',uncertain='Check server state'}
local wrapCache,wrapCount={},0
local textSignature
local function wrapped(text,max)
    local key=tostring(max)..':'..tostring(text or '')
    if wrapCache[key] then return wrapCache[key] end
    local out,line={},''
    for word in tostring(text or ''):gmatch('%S+') do
        while #word>max do
            if #line>0 then out[#out+1]=line; line='' end
            out[#out+1]=word:sub(1,max); word=word:sub(max+1)
        end
        if #line+#word+(#line>0 and 1 or 0)>max then out[#out+1]=line; line=word
        else line=line..(#line>0 and ' ' or '')..word end
    end
    if line~='' then out[#out+1]=line end
    if wrapCount>=128 then wrapCache={}; wrapCount=0 end
    wrapCache[key]=out; wrapCount=wrapCount+1
    return out
end
function M.draw(img,bit,S,rows,swap)
    local size=img.GetIO().DisplaySize
    local sw,sh=tonumber(size.x),tonumber(size.y)
    if not sw or not sh or sw<640 or sh<420 then error('Display too small for controller library') end
    local s=math.min(sw/1280,sh/720)
    local ox,oy=(sw-1280*s)/2,(sh-720*s)/2
    local function p(x,y) return {ox+x*s,oy+y*s} end
    local function u(color) return img.GetColorU32(color) end
    local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,ImGuiWindowFlags_NoSavedSettings,
        ImGuiWindowFlags_NoFocusOnAppearing,ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_NoCollapse,ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoBackground)
    img.SetNextWindowPos({0,0},ImGuiCond_Always); img.SetNextWindowSize({sw,sh},ImGuiCond_Always)
    local began=img.Begin('##xi_gambit_library',nil,flags)
    local ok,err=pcall(function()
        if not began then return end
        local d=img.GetWindowDrawList()
        if img.GetForegroundDrawList then local yes,front=pcall(img.GetForegroundDrawList); if yes and front then d=front end end
        local font=img.GetFont()
        local function fill(x,y,w,h,c,r) d:AddRectFilled(p(x,y),p(x+w,y+h),u(c),(r or 0)*s) end
        local function border(x,y,w,h,c,r) d:AddRect(p(x,y),p(x+w,y+h),u(c),(r or 0)*s,0,1.4*s) end
        if textSignature==nil then textSignature=pcall(function() d:AddText(font,18*s,p(0,0),0,' ') end) end
        local explicit=textSignature
        local function txt(x,y,t,z,color,max)
            t=tostring(t or ''):gsub('[%c]',' ')
            if max and #t>max then t=t:sub(1,math.max(1,max-3))..'...' end
            if explicit then d:AddText(font,z*s,p(x,y),u(color or C.text),t)
            else d:AddText(p(x,y),u(color or C.text),t) end
        end
        local function paragraph(x,y,t,z,color,chars,lines)
            local parts=wrapped(t,chars)
            for i,line in ipairs(parts) do if i>lines then break end; txt(x,y+(i-1)*(z+5),i==lines and #parts>lines and line..'...' or line,z,color) end
        end
        -- A dark card with safe TV margins; avoid completely masking gameplay.
        fill(26,24,1228,672,C.bg,12); border(26,24,1228,672,C.stroke,12)
        fill(48,45,5,62,C.gold,2)
        txt(69,40,'GAMBIT LIBRARY',38,C.text)
        txt(70,81,S.closeAsk and 'Leave this operation?' or labels[S.page] or 'Gambits',26,C.accent)
        if S.mate and S.page~='members' then txt(827,48,S.mate.name,30,C.gold,23); txt(829,83,S.mate.job..'  Lv. '..S.mate.level,23,C.dim) end
        fill(48,120,1184,1,C.stroke)
        local listX,listY,listW,listH=48,136,630,420
        fill(listX,listY,listW,listH,C.panel,8)
        local detailX,detailY,detailW=694,136,538
        fill(detailX,detailY,detailW,420,C.panel,8)
        local n=#rows
        if n>0 then S.index=math.max(1,math.min(n,S.index)) else S.index=1 end
        local first=math.max(1,math.min(S.index-4,math.max(1,n-4)))
        -- Five rows, each independently separated and highlighted.
        txt(64,148,n>0 and ('SELECT   '..S.index..' / '..n) or 'PLEASE WAIT',21,C.dim)
        if n==0 then
            if S.page=='working' then
                paragraph(74,200,'Setting up '..S.mate.name..'...',33,C.accent,27,2)
                paragraph(74,295,'Please wait. No more buttons needed.',29,C.text,29,3)
                paragraph(74,402,'Large new builds take longer. Existing builds are reused.',25,C.dim,35,3)
            else paragraph(70,197,S.notice~='' and S.notice or 'Loading options...',28,C.text,32,4) end
        end
        for j=0,4 do
            local i=first+j; local r=rows[i]
            if r then
                local y=180+j*72
                local selected=i==S.index
                fill(60,y,606,65,selected and C.sel or C.row,5)
                if selected then fill(60,y,5,65,C.accent,2); border(60,y,606,65,C.accent,5) end
                txt(76,y+4,r.title,29,r.disabled and C.disabled or C.text,35)
                txt(76,y+37,r.sub,22,r.disabled and C.disabled or C.dim,45)
            end
        end
        if n>5 then
            fill(670,180,3,353,C.stroke,1)
            fill(670,180+((first-1)/n)*353,3,math.max(12,353*5/n),C.accent,1)
        end
        local dx=detailX+18; local r=rows[S.index]
        if S.closeAsk then
            txt(dx,150,'Please keep waiting',28,C.gold)
            paragraph(dx,196,'Setup continues while this message is open. You can go back to the progress screen.',26,C.text,32,5)
            paragraph(dx,370,'Stop only if needed. Some changes may already be saved.',24,C.warn,35,5)
        elseif S.page=='members' then
            txt(dx,151,'Who needs gambits?',30,C.gold)
            paragraph(dx,206,'Choose one of your allies.',28,C.text,30,3)
            paragraph(dx,317,'Next, pick a build. We will handle the setup for you.',26,C.dim,32,6)
        elseif S.page=='builds' then
            txt(dx,150,'Builds for '..S.mate.job,30,C.gold)
            local b=r and r.preview
            if b and b.name then
                paragraph(dx,198,b.name,29,C.text,28,2)
                txt(dx,278,#b.preview..' rules',25,C.accent)
                paragraph(dx,326,b.error or 'Select this build to see the setup screen.',26,b.error and C.warn or C.text,32,5)
            else
                paragraph(dx,195,S.loading and 'Reading your library. Please wait.' or (S.mate.chosen>0 and 'Check current gambits to see what is already assigned, without saving another copy.' or 'No build selected. To add one, put a build file in the imports folder and choose Refresh builds.'),25,C.text,33,7)
            end
            if S.loading then txt(dx,506,'Reading share codes...',20,C.accent)
            elseif S.libraryNotice then paragraph(dx,470,S.libraryNotice,18,C.warn,43,3) end
        elseif S.page=='preview' then
            txt(dx,150,'Ready to use?',30,C.gold)
            paragraph(dx,199,S.build.name,29,C.text,28,2)
            txt(dx,278,#S.build.preview..' rules',25,C.accent)
            paragraph(dx,322,S.build.error or ('Use this build sets up '..S.mate.name..'. If the same build exists, it is reused.'),25,S.build.error and C.warn or C.text,33,4)
            paragraph(dx,455,'Old builds stay saved. No automatic recall.',23,C.dim,36,3)
        elseif S.page=='differentCopy' then
            txt(dx,150,'Keep or create?',30,C.gold)
            paragraph(dx,200,S.build.name,28,C.text,29,2)
            paragraph(dx,296,'There is already a build with this name. Create a new copy only if you want both versions.',25,C.text,34,6)
        elseif S.page=='recallConfirm' then
            txt(dx,150,'Optional activation',29,C.gold)
            paragraph(dx,205,'This may briefly dismiss and call the selected ally. It sends one activation request, never repeated.',25,C.text,33,6)
            paragraph(dx,415,'You can skip this and let the ally take its build next time you call it.',23,C.dim,36,4)
        elseif S.page=='working' or S.page=='done' or S.page=='useFailed' then
            local states={active='ACTIVE!',partial='ACTIVE - RULES SKIPPED',nextCall='ASSIGNED - NEXT CALL',fallback='ASSIGNED - NOT ACTIVE',blocked='ASSIGNED - OTHER ADDON',unconfirmed='ASSIGNED - CHECK LATER'}
            local heading=S.page=='done' and (states[S.status] or 'ASSIGNED') or S.page=='useFailed' and 'Check your squad' or 'Setup progress'
            txt(dx,150,heading,28,(S.page=='useFailed' or (S.page=='done' and not S.applied)) and C.gold or C.accent,32)
            paragraph(dx,195,S.build and S.build.name or '',26,C.text,31,2)
            local stages={{S.saved~=nil,'Saved build'},{S.assigned,'Set ally build'},{S.applied,'Activate build'}}
            local names={'save','assign','apply'}
            for i,v in ipairs(stages) do
                local y=273+(i-1)*75
                local step=S.page=='working' and S.stage==names[i]
                fill(dx,y,498,66,step and C.sel or C.row,5)
                txt(dx+12,y+7,v[2],25,C.text,29)
                local tag=v[1] and (i==3 and S.skipped and S.skipped>0 and ('Active / '..S.skipped..' skipped') or 'Complete') or step and 'Working...' or (S.page=='useFailed' or S.page=='done') and 'Not confirmed' or 'Waiting'
                if i==3 and S.page=='done' and S.status=='nextCall' then tag='Ready when called' end
                if i==3 and S.page=='done' and (S.status=='fallback' or S.status=='blocked') then tag='Not active' end
                if i==1 and step and S.saveTotal then tag='Copying part '..S.savePart..' of '..S.saveTotal end
                txt(dx+12,y+36,tag,22,v[1] and C.accent or step and C.gold or C.dim,36)
            end
        elseif S.page=='rules' or S.page=='rule' then
            local b=S.build
            local pview=S.page=='rule' and b.preview[S.rule] or r and r.preview
            txt(dx,150,S.page=='rule' and ('Rule '..S.rule..' of '..#b.preview) or b.name,24,C.gold,35)
            if pview and pview.detail then
                local action=pview.title..(pview.on and '' or ' (off)')
                paragraph(dx,190,action,23,C.accent,36,2)
                local y=250
                for _,line in ipairs(pview.detail) do
                    for _,part in ipairs(wrapped(line,45)) do
                        if y<=512 then txt(dx,y,part,19,C.text); y=y+23 end
                    end
                end
                if y>512 then txt(dx,526,'Long detail: see original editor for full data.',17,C.warn,47) end
            else
                paragraph(dx,198,b.error or 'These rules are checked in order. You can go back to use this build.',25,b.error and C.warn or C.text,33,7)
            end
        elseif S.page=='confirmSave' then
            txt(dx,150,'New ruleset',27,C.gold)
            paragraph(dx,196,S.build.name..' / '..S.build.job,25,C.text,34,2)
            paragraph(dx,268,'This makes a copy with a new server number. No assignment or equipment setting is changed.',23,C.dim,37,7)
        elseif S.page=='result' then
            txt(dx,150,S.saved and ('Saved copy #'..S.saved.num) or (S:busy() and 'Saving new copy' or 'Save not completed'),26,C.gold)
            paragraph(dx,196,S.build and S.build.name or '',25,C.text,34,2)
            local a=S.saved~=nil; local states={{a,'Saved to Forever'},{S.assigned,'Assigned to member'},{S.applied,'Active on member'}}
            for i,v in ipairs(states) do
                fill(dx,270+(i-1)*61,498,49,C.row,5)
                txt(dx+12,281+(i-1)*61,v[1] and 'DONE' or 'WAIT',20,v[1] and C.accent or C.dim)
                txt(dx+95,280+(i-1)*61,v[2],23,C.text)
            end
        elseif S.page=='confirmAssign' or S.page=='confirmApply' then
            txt(dx,150,'Confirm action',25,C.gold)
            paragraph(dx,195,S.page=='confirmAssign' and ('Choose saved ruleset #'..S.saved.num..' for '..S.mate.name..'. Their previous ruleset stays saved.') or ('Activate the assigned rules for '..S.mate.name..'. They may briefly recall.'),24,C.text,35,7)
        elseif S.page=='controls' then
            txt(dx,150,'Controller only',25,C.gold)
            paragraph(dx,195,'D-pad up/down: select. Left/right: page. Use Confirm to open and Back to return. Close this menu to restore all field shortcuts.',23,C.text,37,8)
        elseif S.page=='issues' then
            txt(dx,150,'File validation',25,C.gold)
            paragraph(dx,195,r and r.sub or 'No errors.',23,C.warn,38,8)
        elseif S.page=='uncertain' then
            txt(dx,150,'Verification needed',25,C.warn)
            paragraph(dx,195,'No write will be repeated automatically. Check the original Gambits window or squad member before importing again.',23,C.text,37,8)
        end
        fill(48,573,1184,65,C.row,6)
        local notice=S.notice
        if S.loading and S.page=='builds' then notice='Reading builds... '..#S.builds..' loaded.' end
        paragraph(63,580,notice,25,(S.unknown or S.page=='useFailed') and C.warn or C.text,83,2)
        local confirm=swap and 'B / Circle' or 'A / Cross'
        local cancel=swap and 'A / Cross' or 'B / Circle'
        txt(54,651,'D-pad: Select / Page',25,C.dim)
        txt(450,651,confirm..': Select',25,C.accent)
        txt(850,651,cancel..': Back',25,C.dim)
    end)
    img.End()
    if not ok then error(err) end
end
return M
