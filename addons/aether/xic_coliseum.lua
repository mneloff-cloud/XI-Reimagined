-- XI Coliseum / Aether controller panel. Uses Aether's own input and renderer.
return function(ctx)
local root=AshitaCore:GetInstallPath()
local C=assert(loadfile(root..'addons/xicoliseum/content.lua'))()
local X={tab=1,index=1,size=1,seats=8,confirm=nil,data=nil,last=0,scroll=1,notice='Contacting the registrar...'}
local tabs={'Play','Bracket','Rivals','Travel','Rewards','Story','Record'}
local gold={.97,.77,.37,1}; local bronze={.52,.30,.13,1};local ivory={.98,.94,.85,1};local dim={.70,.72,.76,1}; local teal={.36,.91,.83,1};local crimson={.79,.25,.26,1}
local function party() return AshitaCore:GetMemoryManager():GetParty() end
local function sid() return tonumber(party():GetMemberServerId(0)) or 0 end
local function split(s) local a={} for x in (s..'|'):gmatch('(.-)|') do a[#a+1]=x end return a end
local function team(n) return tonumber(n)==-1 and '—' or C.team(tonumber(n)) end
local function phase(d) return ({[0]='UNREGISTERED',[1]='ACTIVE',[2]='CHAMPION',[3]='ELIMINATED',[4]='RETIRED'})[d and tonumber(d.state[3]) or 0] or '?' end
local function isActive(d) return d and tonumber(d.state[3])==1 end
local function live(d) return d and tonumber(d.state[19])==1 end
local function read()
 local me=sid();if me<1 then return nil end
 local f=io.open(root..'config/addons/xicoliseum/view-'..me..'.txt','rb');if not f then return end
 local d={pairs={},results={},history={},rivals={}}
 local h=split(f:read('*l') or '')
 if h[1]~='XICVIEW1' or tonumber(h[2])~=me then f:close();return end
 d.stamp=tonumber(h[4]) or 0
 local complete=false
 for line in f:lines() do
  local a=split(line);local k=a[1]
  if k=='STATE' then d.state=a elseif k=='NEXT' then d.next=a elseif k=='PROFILE' then d.profile=a
  elseif k=='NOTICE' then d.notice=a[2] elseif k=='SCENE' then d.scene=a[2]
  elseif k=='PAIR' then d.pairs[#d.pairs+1]=a elseif k=='RESULT' then d.results[#d.results+1]=a
  elseif k=='HISTORY' then d.history[#d.history+1]=a[2] elseif k=='RIVAL' then d.rivals[#d.rivals+1]=a
  elseif k=='QUEUE' then d.travel=a elseif k=='ROSTER' then d.roster=a[2] elseif k=='MATCH' then d.match=a elseif k=='POSITION' then d.pos=a elseif k=='FIELD' then d.field=a elseif k=='END' then complete=true end
 end
 f:close()
 if complete and d.state and #d.state==19 and d.next and d.profile then return d end
end
local function send(q)
 if X.wait and ctx.now()<X.wait then X.notice='Awaiting the previous registry request.';return false end
 X.wait=ctx.now()+3.2;X.notice='Contacting the registrar...';ctx.send('/say !coliseum '..q);return true
end
function X.open(origin)
 X.origin=origin;X.tab=1;X.index=1;X.scroll=1;X.confirm=nil;X.wait=nil;X.data=nil;X.me=sid();X.last=0
 send('status')
end
function X.tick()
 local me=sid();if me==0 then return end;if X.me~=me then X.data=nil;X.me=me;X.wait=nil end
 local t=ctx.now();if t<X.last then return end;X.last=t+1.0
 local d=read(); if d then X.data=d; if not X.wait or t>=X.wait then X.notice=(os.time()-d.stamp>60) and 'Cached record. Refresh to verify the live registry.' or d.notice;X.wait=nil end elseif X.wait and t>=X.wait then X.wait=nil;X.notice='Registry unavailable. Enable matching server mod and refresh.' end
end
local function map(B,d,name,zone,position)
 local f=io.open(root..'config/addons/xi-aether-map.tsv','wb')
 if not f then X.notice='Map handoff unavailable.';return end
 local v={'coliseum','active','regional','The Crown of Vana\'diel','rendezvous',name,'',zone,'','','','zone',''}
 if position then v[9]=position[2];v[10]=position[4];v[11]=position[3];v[12]='npc' end
 f:write(os.time(),'\t',party():GetMemberName(0),'\t',table.concat(v,'\t'),'\n');f:close()
 if B.openObjectiveMap then B:openObjectiveMap() else B:close();ctx.external('/atlas journalfocus') end
end
local function rows(B)
 local d=X.data;local a={}
 local function row(l,detail,fn) a[#a+1]={l,detail,fn} end
 local function confirm(label,q,close) X.confirm={label,q,close};X.index=1;X.scroll=1 end
 if X.confirm then
  row('Cancel','Return without changing anything',function() X.confirm=nil end)
  row('Confirm: '..X.confirm[1],'Server verifies the request',function()
   local q=X.confirm;X.confirm=nil
   if send(q[2]) and q[3] then B:close() end
  end)
  return a
 end
 if not d then row('Refresh registry','Read career and current bracket',function() send('status') end);return a end
 if X.tab==1 then
  if live(d) then
   if d.match and d.match[4]=='holding' then row('Fight rival','Begin the confrontation and battle',function() send('fight');B:close() end) end
   if d.match then row('Rival location',d.match[7]..' / Current field encounter',function() map(B,d,d.match[7],d.match[5],d.pos) end) end
   row('Suspend encounter','No defeat; preserve your record',function() confirm('Suspend','suspend',true) end)
  elseif isActive(d) then
   row('Fight Now','Queue and travel directly to the battlefield',function() confirm('Fight Now','queue',true) end)
   row('Accept challenge','Fight '..d.next[3]..' in '..d.next[6],function() confirm('Accept challenge','fight',true) end)
   row('Scout rival','Spawn visible rival company without starting combat',function() if send('scout') then B:close() end end)
   row('Regional rendezvous','Optional +5 Marks at '..d.next[6],function() send('visit') end)
   row('City audience','Visit a capital to hear the next chapter',function() if send('audience') then B:close() end end)
   row('Retire tournament','Keep earned Marks and career records',function() confirm('Retire','retire confirm') end)
  else
   row('Party format',X.size..' vs '..X.size..'  / Select to cycle',function() local f={[1]=2,[2]=3,[3]=6,[6]=1};X.size=f[X.size] end)
   row('Bracket size',X.seats..' contenders / Select to cycle',function() X.seats=X.seats==32 and 8 or X.seats*2 end)
   row('Register for the Crown','Current job level 10–75 / no entry fee',function() confirm('Register','register '..X.size..' '..X.seats..' 0') end)
  end
  if d.travel and tonumber(d.travel[3])>0 then row('Return','Return to your original location',function() confirm('Return','return',true) end) end
  if d.travel and tonumber(d.travel[2])>0 then row('Cancel queue','Cancel pending travel challenge',function() send('suspend') end) end
  row('Refresh registry','Get latest server information',function() send('status') end)
 elseif X.tab==2 then
  row('Refresh bracket','Results are resolved on the server',function() send('status') end)
  for _,r in ipairs(d.pairs) do if tonumber(r[3])>=0 then row(team(r[2])..'  vs  '..team(r[3]),'Awaiting outcome',function() end) end end
  for i=#d.results,1,-1 do local r=d.results[i];row('Round '..r[2]..' / '..team(r[5])..' advances',team(r[3])..' vs '..team(r[4]),function() end) end
 elseif X.tab==3 then
  if isActive(d) then
   row(d.next[3],d.profile[2]..' / '..d.profile[3],function() end)
   row('Motivation',d.profile[4],function() end)
   row('Fighting roster',d.roster or 'Native hostile adventurer company',function() end)
  end
  for _,r in ipairs(d.rivals) do
   local remaining=math.max(0,(tonumber(r[7]) or 0)-math.max(0,os.time()-d.stamp))
   local title=(d.field and d.field[4]==r[2] and 'TRACKED / ' or '')..(r[4] or team(r[2]))..' / '..(r[8] or '')
   row(title,'Rank '..r[3]..' / '..(r[6] or 'Unknown')..(remaining>0 and (' / Training '..math.ceil(remaining/60)..'m') or ' / Available'),function() send('track '..r[2]) end)
   row('Map: '..(r[4] or team(r[2])),r[6] or '',function() map(B,d,r[4] or team(r[2]),r[5],nil) end)
   if not live(d) and remaining==0 then
    row('Scout '..(r[4] or team(r[2])),'Find this rival in the field / solo rematch',function() if send('scout '..r[2]) then B:close() end end)
    row('Queue rematch '..(r[4] or team(r[2])),'Travel directly to this rival',function() confirm('Queue rematch','queue '..r[2],true) end)
    row('Rematch '..(r[4] or team(r[2])),'Solo encounter / does not change bracket',function() confirm('Rematch','rematch '..r[2],true) end)
   end
  end
  if #a==0 then row('No rival history','Fight matches to meet returning competitors.',function() end) end
 elseif X.tab==4 then
  row(d.next[6],d.next[7]..' / next official battle',function() map(B,d,'Challenge at '..d.next[6],d.next[5],nil) end)
  if live(d) and d.match then row('Live rival position',d.match[7],function() map(B,d,d.match[7],d.match[5],d.pos) end) end
  row('City chapter','Capital audiences / no forced city combat',function() if send('audience') then B:close() end end)
  row('Travel check','Arrive in the region for this round.',function() send('visit') end)
 elseif X.tab==5 then
  for i,r in ipairs(C.rewards) do local ix=i;local need=i>=14 and 15 or i>=5 and 6 or 2;local marks=tonumber(d.state[8]) or 0;local wins=tonumber(d.state[9]) or 0;local crown=((i>=8 and i<=9) or i>=16) and (tonumber(d.state[11]) or 0)<1;local hint=marks<r[3] and ('Marks '..marks..' / '..r[3]) or wins<need and ('Win '..(need-wins)..' more matches') or crown and 'Win a tournament crown' or 'Check level and inventory';row(r[4]..' / '..r[3]..' Marks',hint..' / Lv '..r[2]..' / '..r[5]..' / '..r[6],function() confirm('Claim '..r[4],'buy '..ix) end) end
 elseif X.tab==6 then
  row('Current chapter',d.scene,function() end)
  for i=#d.history,math.max(1,#d.history-15),-1 do row('Chronicle',d.history[i],function() end) end
 else
  row('Victories / Defeats',d.state[9]..' / '..d.state[10],function() end)
  if d.field then row('Field victories / defeats',d.field[2]..' / '..d.field[3],function() end) end
  row('Crowns earned',d.state[11],function() end)
  row('Reputation',d.state[12],function() end)
  row('Highest cleared division',C.divisions[tonumber(d.state[13])] or 'None',function() end)
  row('Refresh','Read persistent tournament record',function() send('status') end)
 end
 return a
end
function X.input(action,B,view)
 if action=='back' or action=='open' then
  if X.confirm then X.confirm=nil;X.index=1;X.scroll=1
  elseif X.origin then view(X.origin);X.origin=nil
  else B:close() end
  return true
 end
 if action=='left' or action=='right' then
  if not X.confirm then X.tab=((X.tab-1+(action=='left' and -1 or 1))%#tabs)+1;X.index=1;X.scroll=1 end
  return true
 end
 local a=rows(B);if #a==0 then return true end
 if action=='up' then X.index=((X.index-2)%#a)+1 elseif action=='down' then X.index=(X.index%#a)+1
 elseif action=='ok' then X.index=math.max(1,math.min(#a,X.index));a[X.index][3]() end
 return true
end
function X.draw(g,B)
 X.tick()
 local rect,text,fit,corner,diamond=g.rect,g.text,g.fit,g.corner,g.diamond
 local w,h=g.width,g.hh;local d=X.data;local x=18;local span=w-36
 local function drawText(xx,yy,s,ww,sz,m,col)
  s=tostring(s or ''); local n=fit(s,ww,sz,m)
  if #s*n*.58>ww then local max=math.max(7,math.floor(ww/(n*.58))-3);s=s:sub(1,max)..'...' end
  text(xx,yy,s,n,col or ivory)
 end
 local function lines(s,max)
  local a={};local row=''
  for word in tostring(s or ''):gmatch('%S+') do if #row+#word+1>max and row~='' then a[#a+1]=row;row=word else row=row=='' and word or row..' '..word end end
  if row~='' then a[#a+1]=row end;return a
 end
 rect(0,0,w,h,{.026,.025,.04,1});rect(9,9,w-18,h-18,{.07,.055,.08,.98},6)
 rect(10,10,w-20,3,gold);rect(10,h-13,w-20,3,bronze)
 corner(x,18,1,1,22,gold);corner(w-x,18,-1,1,22,gold)
 diamond(x+21,43,15,bronze,gold)
 drawText(x+49,20,'COLISEUM',span-60,34,21,gold)
 drawText(x+49,56,"THE CROWN OF VANA'DIEL",span-60,18,13,dim)
 if d then
  drawText(x,86,phase(d)..'  /  '..(C.divisions[C.div(tonumber(d.state[4]) or 0)] or 'Open')..'  /  '..d.state[8]..' MARKS',span,26,18,teal)
 else drawText(x,86,'ADVENTURER TOURNAMENT REGISTRY',span,20,14,dim) end
 local tw=span/#tabs
 for i,t in ipairs(tabs) do local xx=x+(i-1)*tw
  rect(xx,116,tw-2,29,i==X.tab and {.38,.23,.12,1} or {.105,.085,.125,1},3)
  if i==X.tab then rect(xx,143,tw-2,2,gold) end
  drawText(xx+4,121,t,tw-8,22,15,i==X.tab and gold or dim)
 end
 local top=154
 if d and X.tab==1 then
  rect(x,top,span,96,{.12,.083,.11,1},4);rect(x,top,3,96,gold)
  drawText(x+12,top+7,isActive(d) and ('ROUND '..d.state[7]..'  /  '..d.next[3]) or ('THE '..(C.divisions[C.div(tonumber(d.state[4]) or 0)] or 'OPEN')..' CROWN'),span-22,26,17,gold)
  drawText(x+12,top+36,isActive(d) and ('FIELD  /  '..d.next[6]) or 'Choose your format. Write your legend.',span-22,20,13,ivory)
  local l=lines(d.scene,math.max(15,math.floor((span-22)/9)))
  for i=1,math.min(2,#l) do drawText(x+12,top+59+(i-1)*16,l[i],span-22,20,16,ivory) end
  top=top+103
 elseif d and (X.tab==6 or X.tab==3) then
  local narrative=X.tab==6 and d.scene or d.profile[4]
  local l=lines(narrative,math.max(15,math.floor((span-22)/9)))
  local tall=math.min(3,#l)*20+32
  rect(x,top,span,tall,{.12,.083,.11,1},4);rect(x,top,3,tall,gold)
  drawText(x+12,top+5,X.tab==6 and 'THE STORY SO FAR' or 'WORDS BEFORE THE BELL',span-24,17,12,gold)
  for i=1,math.min(3,#l) do drawText(x+12,top+27+(i-1)*20,l[i],span-22,22,17,ivory) end
  top=top+tall+7
 elseif d and X.tab==2 then
  local n=math.min(2,#d.pairs)
  if n>0 then
   local cw=(span-8)/2
   for i=1,n do local r=d.pairs[i];local yy=top+(i-1)*32
    rect(x,yy,cw-9,27,tonumber(r[2])==0 and {.30,.20,.11,1} or {.11,.12,.17,1},3)
    rect(x+cw+8,yy,cw-9,27,tonumber(r[3])==0 and {.30,.20,.11,1} or {.11,.12,.17,1},3)
    drawText(x+5,yy+4,team(r[2]),cw-18,17,11,ivory);drawText(x+cw+13,yy+4,team(r[3]),cw-18,17,11,ivory)
    drawText(x+cw-12,yy+5,'VS',28,15,10,gold)
   end
   top=top+n*32+4
  end
 end
 local a=rows(B);X.index=math.max(1,math.min(math.max(#a,1),X.index))
 local footer=h-76;local rh=math.min(84,math.max(65,math.floor((footer-top)/3)));local visible=math.max(1,math.floor((footer-top)/rh))
 if X.index<X.scroll then X.scroll=X.index elseif X.index>=X.scroll+visible then X.scroll=X.index-visible+1 end
 X.scroll=math.max(1,math.min(X.scroll,math.max(1,#a-visible+1)))
 for i=X.scroll,math.min(#a,X.scroll+visible-1) do
  local r=a[i];local yy=top+(i-X.scroll)*rh;local sel=i==X.index
  rect(x,yy,span,rh-4,sel and {.23,.16,.11,1} or {.085,.085,.13,1},4)
  if sel then rect(x,yy,4,rh-4,gold) end
  drawText(x+11,yy+4,r[1],span-22,29,20,sel and gold or ivory)
  drawText(x+11,yy+34,r[2],span-22,23,17,dim)
 end
 rect(x,footer,span,1,bronze)
 drawText(x,footer+5,X.notice or '',span,23,17,teal)
 drawText(x,footer+29,'Left/Right: Tabs   Up/Down: Browse   A: Select   B: Back',span,22,16,ivory)
end
return X
end
