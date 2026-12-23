-- XI Anatomy / Precision Warfare: one no-input draw window, small target strip,
-- estimated model-relative reticles and lightweight original battlefield effects.
return function(C,short,rates,effects)
    local img,bit,FX=C.img,C.bit,C.fxModule
    local P,flags,explicit,anchor,lastOpacity
    local cos,sin,pi=math.cos,math.sin,math.pi
    local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
    local function make(opacity)
        local function c(r,g,b,a) return img.GetColorU32({r,g,b,(a or 1)*opacity}) end
        P={gold=c(1,.85,.50),white=c(.96,.96,.91),muted=c(.74,.80,.80),mint=c(.51,.88,.91,.88),amber=c(.97,.70,.34),
           red=c(.98,.39,.28),grey=c(.50,.53,.54),dark=c(.025,.041,.058,.82),track=c(.035,.061,.080,.83),
           shadow=c(.005,.009,.013,.95),edge=c(.56,.74,.77,.57),black=c(.012,.009,.008,.88),scorch=c(.03,.018,.012,.82),
           blood=c(.52,.045,.057,.78),ember=c(1,.48,.12,.9),ice=c(.57,.87,1,.86),frost=c(.62,.86,1,.46),
           ash=c(.23,.21,.17,.77),crush=c(.36,.22,.34,.82),light=c(1,.94,.69,.88),storm=c(.69,.56,1,.9),
           water=c(.30,.75,.96,.77),wind=c(.64,.95,.77,.85),earth=c(.78,.59,.31,.84),darkMagic=c(.40,.22,.59,.85),
           bone=c(.84,.80,.67,.87),sap=c(.64,.85,.38,.86)}
        lastOpacity=opacity
        flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,
            ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoBackground,
            ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_NoFocusOnAppearing)
    end
    local descriptions={[0]='BROKEN',[1]='PIERCED',[2]='SEVERED',[3]='CRUSHED',[4]='CRUSHED',[5]='SHATTERED',
        [6]='SCORCHED',[7]='FROZEN',[8]='RENT',[9]='FRACTURED',[10]='SHOCKED',[11]='ERODED',[12]='SEARED',[13]='WITHERED'}
    local statusText={[1]='Reinforced torso',[2]='Head injury',[3]='Accuracy loss',[4]='Weapon attacks weakened',[5]='Guard weakened',
        [6]='Movement disabled until recovery',[7]='Wing skills disabled',[8]='Tail skills disabled',[9]='Shell defense reduced',[10]='Claw attacks weakened',[11]='Magic weakened'}
    -- Coordinates are fractions of projected height/width. These deliberately
    -- do not claim animation/bone accuracy. Family presets reduce over-large
    -- anchors on small enemies seen in the TV footage.
    local nominal={[1]=2.0,[2]=1.45,[3]=1.45,[4]=1.65,[5]=2.7,[6]=1.30,[7]=1.75,[8]=1.45,[9]=1.1,[10]=1.85,[11]=2.5,[12]=1.65,[13]=1.45}
    local pos={[1]={0,.51,0},[2]={0,.08,-1},[3]={.19,.20,1},[4]={-.36,.43,-1},[5]={.36,.43,1},[6]={0,.88,-1},
        [7]={-.49,.39,-1},[8]={.44,.75,1},[9]={-.16,.52,-1},[10]={.45,.53,1},[11]={.15,.48,1}}
    local points,anchors,sides={},{},{[-1]={},[1]={}}
    return function(t,cur,state,i,hp,notice,burst,opts)
        if not img then return end
        local ds=img.GetIO().DisplaySize
        local scale=math.min(ds.x/1280,ds.y/720)
        if scale<=0 then return end
        local visual=opts.visual or {}
        local opacity=clamp(tonumber(visual.opacity) or .78,.2,1)
        local intensity=clamp(tonumber(visual.intensity) or .75,0,1)
        local size=1.5*clamp(tonumber(visual.scale) or 1,.7,1.35)
        local fullMode=opts.stick or visual.detail
        if not P or lastOpacity~=opacity then make(opacity) end
        local W,H=ds.x/scale,ds.y/scale
        local cx,foot,head
        if state and cur and opts.world and C.project and not opts.menu then
            local family=state.profile or 0
            local height=nominal[family] or (state.hp[4] and 2 or 1.35)
            local a,b,c=C.project(cur,ds.x,ds.y,height)
            if a then cx,foot,head=a/scale,b/scale,c/scale end
        end
        local good=cx and foot and head and cx>90 and cx<W-90 and head>65 and foot<H-28 and foot-head>12
        if good then
            if anchor and anchor.id==state.id and anchor.spawn==state.spawn then
                local motion=math.abs(anchor.x-cx)+math.abs(anchor.f-foot)+math.abs(anchor.h-head)
                local k=motion>95 and 1 or clamp(1-math.exp(-math.max(0,t-anchor.t)*29),.18,1)
                cx=anchor.x+(cx-anchor.x)*k;foot=anchor.f+(foot-anchor.f)*k;head=anchor.h+(head-anchor.h)*k
            end
            anchor={id=state.id,spawn=state.spawn,x=cx,f=foot,h=head,t=t}
        else anchor=nil;C.aimLayout=nil end
        -- Full-screen, no inputs. Exactly one window and one Begin/End pair.
        img.SetNextWindowPos({0,0},ImGuiCond_Always)
        img.SetNextWindowSize({ds.x,ds.y},ImGuiCond_Always)
        local opened=img.Begin('##XIA_PrecisionReticle',nil,flags)
        local ok,err=pcall(function()
            if not opened then return end
            local d=img.GetWindowDrawList();local font=img.GetFont()
            local function pt(x,y)return {x*scale,y*scale}end
            local function rect(x,y,w,h,col)
                if w>0 and h>0 then d:AddRectFilled(pt(x,y),pt(x+w,y+h),col,2*scale) end
            end
            local function line(x,y,a,b,col,width)
                if d.AddLine then d:AddLine(pt(x,y),pt(a,b),col,(width or 1)*scale)
                else rect(x,y,2,2,col);rect(a,b,2,2,col) end
            end
            local function dot(x,y,r,col)
                if d.AddCircleFilled then d:AddCircleFilled(pt(x,y),r*scale,col,10)
                else rect(x-r,y-r,2*r,2*r,col) end
            end
            local function ring(x,y,r,col,width)
                if d.AddCircle then d:AddCircle(pt(x,y),r*scale,col,20,(width or 1)*scale)
                else line(x-r,y,x+r,y,col);line(x,y-r,x,y+r,col) end
            end
            local function txt(x,y,s,z,col)
                if explicit==nil then
                    explicit=pcall(function()d:AddText(font,z*scale,pt(x,y),col,s)end)
                    if explicit then return end
                end
                if explicit then d:AddText(font,z*scale,pt(x,y),col,s) else d:AddText(pt(x,y),col,s) end
            end
            local function ink(x,y,s,z,col)txt(x+1,y+1,s,z,P.shadow);txt(x,y,s,z,col)end
            local D={rect=rect,line=line,dot=dot,ring=ring}
            local function integrity(k)
                if k==1 then return tonumber(cur and cur.HPPercent) or (state and state.hp[1]) or 100 end
                return state.hp[k] or 100
            end
            local function color(k,v)
                if v<=0 then return P.grey elseif k==i then return P.gold elseif v<=25 then return P.red
                elseif v<=60 then return P.amber end
                return P.mint
            end
            local function gauge(x,y,w,v,k)
                rect(x,y,w,3,P.track)
                if v>0 then rect(x,y,w*clamp(v/100,0,1),3,color(k,v)) end
            end
            -- Aether target bar is 380x64 at y=72, scaled up to 110%.
            -- 190x32 strip sits clear of its maximum bottom edge (149.6).
            -- A submenu can create a secondary bar; move the strip below both.
            local barW=clamp(tonumber(visual.headerW) or 190,170,280)
            local by=clamp(tonumber(visual.headerY) or 158,140,300)
            if opts.menu then by=math.max(by,232) end
            local bx=clamp((W-barW)/2+(tonumber(visual.headerX) or 0),8,W-barW-8)
            if state then
                local total,remaining=0,0
                for _,k in ipairs(state.list) do if k~=1 then total=total+1;if state.hp[k]>0 then remaining=remaining+1 end end end
                rect(bx,by,barW,32,P.dark)
                rect(bx,by,2,32,P.gold)
                line(bx+8,by+1,bx+barW-8,by+1,P.edge)
                txt(bx+8,by+4,short[i],math.min(16,(barW-50)/(math.max(5,#short[i])*.57)),P.white)
                ink(bx+barW-43,by+4,math.floor(hp+.5)..'%',14,color(i,hp))
                gauge(bx+8,by+21,barW-16,opts.anim or hp,i)
                local label
                if state.full then label='EXPOSED  /  +35% DMG'
                elseif opts.stick then label='PRECISION AIM'
                elseif i==1 then label=remaining..'/'..total..' PARTS  |  GUARDED'
                else label=hp<=0 and 'DESTROYED' or hp<=25 and 'CRITICAL' or hp<=60 and 'WOUNDED' or 'INTACT' end
                ink(bx+8,by+34,label,11,state.full and P.gold or opts.stick and P.gold or P.muted)
                if opts.pending and not opts.stick then rect(bx+barW-3,by,3,32,P.gold) end
            elseif notice~='' and t<burst then
                local w=math.min(420,math.max(190,#notice*8+20))
                rect((W-w)/2,by,w,30,P.dark);txt((W-w)/2+10,by+6,notice,16,P.gold)
            end
            if good then
                local span=clamp(foot-head,35,300)
                local body=span*(state.profile==6 and .46 or .35)
                local cx0,cy0=cx,head+span*.51
                local marker=clamp(span*.032,4,9)*size
                -- No giant magic circle in normal combat. Precision alone reveals
                -- the arcane ring; actual injury overlays never obscure labels.
                if opts.stick then
                    local R=math.max(34,span*.48)
                    ring(cx0,cy0,R,P.edge,1)
                    for j=0,11 do
                        local a=j*pi/6+t*.4
                        line(cx0+cos(a)*R,cy0+sin(a)*R,cx0+cos(a)*(R+4),cy0+sin(a)*(R+4),j%3==0 and P.gold or P.edge,1.1)
                    end
                end
                for k in pairs(points) do points[k]=nil end
                for k in pairs(anchors) do anchors[k]=nil end
                for _,side in ipairs({-1,1}) do for j=#sides[side],1,-1 do sides[side][j]=nil end end
                for _,k in ipairs(state.list) do
                    local v=pos[k]
                    if v then
                        local x,y=cx+v[1]*body*2,head+v[2]*span
                        points[k]={x-cx0,y-cy0}
                        anchors[k]={x=x,y=y,k=k}
                        if v[3]~=0 then sides[v[3]][#sides[v[3]]+1]=anchors[k] end
                    end
                end
                C.aimLayout={id=state.id,points=points}
                local effectOpts={fx=opts.fx,intensity=intensity}
                -- Draw injury presentation first, then clean reticles above it.
                for _,k in ipairs(state.list) do
                    local a=anchors[k]
                    if a then
                        local v=integrity(k);local style=state.styles[k] or 0
                        if FX then FX.part(D,P,t,a.x,a.y,marker*1.35,k,v,style,state.profile or 0,
                            state.hitAt and state.hitAt[k],state.breakAt and state.breakAt[k],effectOpts) end
                        ring(a.x,a.y,marker,v<=0 and P.grey or k==i and P.gold or P.edge,k==i and 1.5 or 1)
                        if v<=0 then
                            line(a.x-3,a.y-3,a.x+3,a.y+3,P.red,1.4);line(a.x-3,a.y+3,a.x+3,a.y-3,P.red,1.4)
                        elseif k==i then
                            for j=0,3 do
                                local q=j*pi/2+(opts.stick and t*1.7 or .4)
                                local r=marker+4
                                line(a.x+cos(q)*r,a.y+sin(q)*r,a.x+cos(q)*(r+5),a.y+sin(q)*(r+5),P.gold,1.8)
                            end
                            if opts.stick then ring(a.x,a.y,marker+7,P.gold,1) end
                        end
                    end
                end
                if FX and state.full and opts.fx~='off' then FX.total(D,P,t,cx0,cy0,span,opts.fullUntil,intensity) end
                if i==1 and anchors[1] then
                    local a=anchors[1]
                    if fullMode then ink(a.x-21,a.y+marker+4,'TORSO',13*size,P.gold) end
                end
                -- Keep labels on both sides, sorted top-to-bottom, using a narrow
                -- rail. Distant enemies retain readable TV text without long bars.
                local detailed=fullMode or visual.preset=='cinematic'
                local gap=41*size
                local width=clamp((detailed and 118 or 104)*size,80,240)
                for _,side in ipairs({-1,1}) do
                    local rows=sides[side]
                    table.sort(rows,function(a,b)return a.y<b.y end)
                    local start=math.min(math.max(by+52,head-5),H-62-#rows*gap)
                    local last=start-gap
                    for j,a in ipairs(rows) do
                        local k=a.k;local val=integrity(k);local col=color(k,val)
                        local y=math.max(last+gap,math.min(a.y-8,H-62-(#rows-j)*gap))
                        last=y
                        local x=clamp(cx+side*(body+20)-(side<0 and width or 0),10,W-width-10)
                        local edge=side<0 and x+width or x
                        local curve=side<0 and edge+8 or edge-8
                        if k==i or val==0 or detailed or span>=75 then
                            line(a.x,a.y,curve,y+8,k==i and P.gold or P.edge,k==i and 1.5 or .8)
                            line(curve,y+8,edge,y+8,k==i and P.gold or P.edge,1)
                            -- Selected label gets a thin shadowed backing; all other
                            -- labels are directly readable over the world.
                            if k==i then rect(x,y-2,width,(detailed and 31 or 26)*size,P.dark);rect(x,y-2,2,(detailed and 31 or 26)*size,P.gold) end
                            local fs=math.min(15*size,(width-9)/(math.max(5,#short[k])*.56))
                            ink(x+4,y,short[k],fs,val==0 and P.grey or k==i and P.gold or P.white)
                            gauge(x+4,y+16*size,width-8,val,k)
                            if detailed then
                                local text=val==0 and (descriptions[state.styles[k] or 0] or 'BROKEN') or math.floor(val)..'%'
                                ink(x+4,y+20*size,text,11*size,col)
                            else ink(x+4,y+20*size, val==0 and "BROKEN" or math.floor(val).."%",11*size,col) end
                            -- One bounded, short actor tag only when a new
                            -- authoritative squad hit reaches this snapshot.
                            local at=state.actorAt and state.actorAt[k];local hit=state.strikes and state.strikes[k]
                            if visual.squad~=false and hit and hit.name~='YOU' and at and t-at<.55 then
                                ink(x+4,y+(detailed and 29 or 20),hit.name,10*size,P.mint)
                            end
                        end
                    end
                end
                if opts.stick then
                    local desc=i==2 and (state.fatal and 'Fatal strike' or 'Accuracy loss') or (statusText[i] or effects[i])
                    if (state.injuryFlags or 0)%2==1 then
                        if i==4 or i==10 then desc='Protected foe: attack weakened'
                        elseif i==6 then desc='Protected foe: speed weakened' end
                    end
                    if i==1 and state.full then desc='Torso exposed' end
                    if i==2 then desc=desc..' / '..(1+(state.hp[6]==0 and 1 or 0)+(state.hp[3]==0 and 1 or 0))..'% precision' end
                    local text='D-PAD / R-STICK  AIM  /  RELEASE  CONFIRM'
                    local x=clamp(cx-145,10,W-300)
                    local y=clamp(foot+20,by+52,H-48)
                    rect(x,y,290,35,P.dark);ink(x+8,y+3,text,11,P.gold);ink(x+8,y+18,desc,12,P.white)
                end
            elseif state then
                -- Menu/offscreen fallback. Never guess locations on someone else.
                local cols=math.min(6,#state.list)
                local cw=100*size;local ox=(W-cols*cw)/2
                for j,k in ipairs(state.list) do
                    local x=ox+((j-1)%cols)*cw;local y=by+48+math.floor((j-1)/cols)*27
                    local val=integrity(k)
                    if k==i then rect(x+2,y,cw-4,23,P.dark) end
                    ink(x+5,y+1,short[k],math.min(14*size,(cw-10)/(math.max(#short[k],5)*.57)),color(k,val))
                    gauge(x+5,y+19,cw-10,val,k)
                    if val==0 then line(x+5,y+17,x+cw-5,y+17,P.red,1) end
                end
            end
            if opts.fullUntil and t<opts.fullUntil then
                local age=clamp(2.8-(opts.fullUntil-t),0,2.8)
                local cx,cy=W/2,H*.43
                local fade=clamp((2.8-age)/.65,0,1)
                local a=clamp(age/.09,0,1)*fade
                local function c(r,g,b,o) return img.GetColorU32({r,g,b,clamp(o*a,0,1)}) end
                local gold,white=c(1,.72,.22,1),c(1,.98,.85,1)
                local ox,oy=good and anchor.x or cx,good and (anchor.h+anchor.f)/2 or cy
                local blast=math.max(0,1-age/.38)
                rect(0,0,W,H,c(1,.81,.40,blast*.16))
                local radius=35+math.min(age,1.5)*math.min(W,H)*.66
                for j=1,3 do
                    ring(ox,oy,radius*(1-j*.13),c(1,.75,.28,.75*(1-math.min(age/1.8,1))),3-j*.6)
                end
                for j=1,56 do
                    local q=j*2.399963;local speed=90+(j*73%290)
                    local r=18+age*speed;local x=ox+cos(q)*r;local y=oy+sin(q)*r+age*age*22
                    local tail=math.max(3,24*(1-age/2.8))
                    line(x,y,x-cos(q)*tail,y-sin(q)*tail,c(1,.65+(j%3)*.12,.28,.85*fade),1+j%3)
                    if j%4==0 then dot(x,y,2,c(1,.95,.7,.8)) end
                end
                local z=math.min(112,W/7)*(1+.22*math.exp(-age*9))
                local function center(s,y,z,col)
                    local w=#s*z*.53
                    if explicit==false and img.CalcTextSize then local v=img.CalcTextSize(s);w=v.x/scale end
                    txt(cx-w/2+3,y+4,s,z,c(.01,.01,.02,.95));txt(cx-w/2,y,s,z,col)
                end
                -- Narrow translucent accents, not an opaque screen-wide banner.
                local w=math.min(W*.82,650)
                rect(cx-w/2,cy-75,w,150,c(.025,.018,.025,.36))
                line(cx-w/2,cy-75,cx+w/2,cy-75,gold,2)
                line(cx-w/2,cy+75,cx+w/2,cy+75,gold,2)
                center('T O T A L   B R E A K',cy-69,22,gold)
                center('BREAK',cy-z*.52,z,white)
                center('DEFENSE SHATTERED  /  TORSO EXPOSED',cy+50,20,gold)
            elseif state and notice~='' and t<burst then
                local full=notice:find('TOTAL BREAK',1,true)~=nil
                local w=clamp(#notice*7.8+24,215,410)
                local x=(W-w)/2
                local y=good and clamp(foot+45,by+62,H-78) or by+112
                if opts.stick and good then y=clamp(foot+59,by+62,H-78) end
                rect(x,y,w,27,P.dark);line(x+8,y+1,x+w-8,y+1,full and P.gold or P.edge,1)
                ink(x+10,y+5,notice,15,full and P.gold or P.red)
            elseif state and notice~='' then
                -- Transport/assignment feedback, below the compact header.
                local w=clamp(#notice*7+15,190,420)
                rect((W-w)/2,by+47,w,20,P.dark);ink((W-w)/2+6,by+49,notice,12,P.gold)
            end
        end)
        img.End()
        if not ok then error(err) end
    end
end
