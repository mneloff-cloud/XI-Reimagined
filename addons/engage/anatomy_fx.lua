-- Deterministic, bounded procedural effects: no particle allocation, no texture
-- loading in combat. Style IDs match Forever's xi.damageType, profile IDs from
-- xi_anatomy. Colors are supplied by the HUD. All positions are projected estimates.
local M={}
local sin,cos,pi=math.sin,math.cos,math.pi
local function clamp(x,a,b)return math.max(a,math.min(b,x))end
local function nonFlesh(profile)
    return profile==6 or profile==7 or profile==8 or profile==9 or profile==10 or profile==11 or profile==12
end
local function tint(P,style,profile)
    if style==6 then return P.ember
    elseif style==7 then return P.ice
    elseif style==8 then return P.wind
    elseif style==9 then return P.earth
    elseif style==10 then return P.storm
    elseif style==11 then return P.water
    elseif style==12 then return P.light
    elseif style==13 then return P.darkMagic end
    if profile==6 or profile==10 or profile==11 then return P.bone
    elseif profile==7 then return P.ember
    elseif profile==8 or profile==12 then return P.darkMagic
    elseif profile==9 then return P.sap
    elseif style==3 or style==4 then return P.crush end
    return P.blood
end
function M.part(D,P,t,x,y,r,part,hp,style,profile,hitAt,breakAt,opts)
    if not opts or opts.fx=='off' or opts.intensity<=0 or part==1 then return end
    local intensity=opts.intensity
    local broken=hp<=0
    local severity=clamp((100-hp)/100,0,1)
    local col=tint(P,style,profile)
    local organic=not nonFlesh(profile)
    local dripping=organic and opts.fx=='full' and (style==1 or style==2 or style==0)
    local radius=r*(.45+severity*.8)
    if severity>=.25 then
        -- Wound/scorch stays on the damaged region, gradually becoming stronger.
        if style==6 then
            D.dot(x,y,radius,P.scorch)
            D.dot(x-radius*.35,y+radius*.28,radius*.50,P.ash)
        elseif part==3 and broken then
            D.rect(x-r*1.0,y-r*.32,r*2,r*.64,P.black)
            D.dot(x-r*.48,y,r*.25,P.black);D.dot(x+r*.48,y,r*.25,P.black)
        elseif style==7 then
            D.dot(x,y,radius*.8,P.frost)
            D.line(x-radius*.75,y+radius*.6,x+radius*.75,y-radius*.6,col,1.3)
        elseif style==3 or style==4 then
            D.dot(x,y,radius*1.25,P.crush)
            D.dot(x-radius*.45,y+radius*.22,radius*.72,P.crush)
            D.dot(x+radius*.35,y-radius*.3,radius*.55,P.ash)
            if severity>.65 then D.dot(x+radius*.3,y-radius*.2,radius*.42,P.ash) end
        elseif organic and opts.fx=='full' and style<6 then
            D.line(x-radius*.85,y-radius*.65,x+radius*.85,y+radius*.75,col,2.2+severity*2.5)
            D.dot(x,y,radius*.42,P.blood)
            if severity>.5 then D.line(x-radius*.3,y+radius*.6,x+radius*.3,y-radius*.7,col,1.2) end
        else
            D.dot(x,y,radius*.62,style>=6 and col or P.ash)
            if severity>.5 then D.line(x-radius*.55,y-radius*.55,x+radius*.65,y+radius*.6,col,1.3) end
        end
    end
    -- Residual particles are seeded by part and a fixed phase; bounded to 1–4.
    if severity>=.5 and (broken or style>=6 or dripping) then
        local n=math.max(1,math.floor(1+3*intensity*severity))
        for j=1,n do
            local phase=(t*(style==6 and .9 or .75)+part*.117+j*.263)%1
            local dx=sin(part*2+j*2.4)*radius*(.45+phase*.55)
            local rise=(style>=6 and style~=11 or profile==7 or profile==8) and -1 or 1
            local px,py=x+dx,y+rise*(radius*.3+phase*radius*2.5)
            if dripping then D.line(px,py,px,py+3+phase*3,P.blood,1.5)
            elseif style==6 then D.line(px,py,px+1,py-3,P.ember,1.3)
            elseif style==7 then D.line(px-2,py,px+2,py,col,1);D.line(px,py-2,px,py+2,col,1)
            elseif style==10 then D.line(px-3,py,px+1,py-4,col,1.4);D.line(px+1,py-4,px+4,py+1,col,1.4)
            elseif style==8 then D.line(px-4,py+2,px+4,py-2,col,1)
            elseif style==9 or profile==10 or profile==11 or profile==6 then D.rect(px,py,2,2,col)
            elseif style==11 then D.line(px,py,px+1,py+4,col,1.2)
            else D.dot(px,py,1.1,col) end
        end
    end
    if hitAt and t-hitAt<.18 and t>=hitAt and not broken then
        local a=(t-hitAt)/.18;local q=r*(.5+a)
        for j=1,math.max(2,math.floor(4*intensity)) do
            local angle=j*pi/2+part
            D.line(x+cos(angle)*q,y+sin(angle)*q,x+cos(angle)*(q+5*(1-a)),y+sin(angle)*(q+5*(1-a)),col,1.5)
        end
    end
    if breakAt and t>=breakAt and t-breakAt<.78 then
        local age=(t-breakAt)/.78
        local q=r*(.6+age*2.8)
        D.ring(x,y,q,age<.4 and P.gold or col,age<.3 and 1.6 or 1)
        local count=math.max(3,math.floor(8*intensity))
        for j=1,count do
            local a=j*2*pi/count+part*.37
            local px,py=x+cos(a)*q,y+sin(a)*q+age*age*r*.65
            if style==2 or style==8 then D.line(px-3,py+3,px+4,py-4,col,1.4)
            elseif style==7 or style==9 or profile==6 or profile==10 or profile==11 then D.rect(px-1,py-1,3,3,col)
            elseif style==10 then D.line(px-3,py-1,px+2,py+3,col,1.4)
            else D.dot(px,py,math.max(.7,2.4*(1-age)),col) end
        end
    end
end
function M.total(D,P,t,x,y,span,untilAt,intensity)
    if not untilAt or t>=untilAt or intensity<=0 then return end
    local age=clamp(1-(untilAt-t)/2.8,0,1)
    local r=(span*.31+20)*(1+age*.85)
    D.ring(x,y,r,P.gold,2)
    D.ring(x,y,r*.82,P.light,1)
    for j=1,math.max(6,math.floor(14*intensity)) do
        local a=j*pi/7+age*1.2
        D.line(x+cos(a)*r,y+sin(a)*r,x+cos(a)*(r+8*(1-age)),y+sin(a)*(r+8*(1-age)),P.gold,2)
    end
end
return M
