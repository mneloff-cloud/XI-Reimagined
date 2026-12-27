-- XI Journey 0.2.1 | UI 0.2.8 | Aether owns all bindings and focus.
return function(ctx)
 local X={}
 local root=AshitaCore:GetInstallPath():gsub('[/\\]+$','')..'/'
 local serial=math.floor(os.time()%100000)*1000
 local party=function() return AshitaCore:GetMemoryManager():GetParty() end
 local function sid() return tonumber(party():GetMemberServerId(0)) or 0 end
 local tabs={'Rewards','Story','Abyssea','Camps & hunts','Upgrade','Equipment','Legends'}
 local groups={story={1,6,7},rewards={1,6,7},fields={4},aby={3},forge={5,6,7}}
 local titles={story='ADVENTURE REWARDS',rewards='ADVENTURE REWARDS',fields='REGIONAL CAMPS & HUNTS',aby='ABYSSEA ADVENTURES',forge='FORGE & EQUIPMENT'}
 local help={ [1]='Play the story normally. Claim earned rewards here.',[2]='Continue original missions through their NPCs. This is a guide.',[3]='Original quests and optional boss fights. Read the entry requirements.',[4]='Make camp in your area, then start a local hunt.',[5]='Equip gear, choose a style, then bind up to four pieces.',[6]='Spend earned seals on equipment for your current job.',[7]='Finish story milestones at Lv 75. Select a weapon to claim.' }
 local function send(op)
  if X.wait then return end
  if X.me==0 then X.notice='Character not ready. Press A to retry.';return end
  serial=(serial+1)%999999999
  X.token=serial
  X.wait=ctx.now()+15;X.notice='Checking your adventure progress...';X.reason='No response file';X.last=0
  if not op:find(' ') then op=op..' 0' end
  local ok,err=pcall(ctx.send,'/say !journey '..op..' '..string.format('%d',X.token))
  if not ok then X.wait=nil;X.notice='Unable to send request. Press A to retry.';if ctx.log then ctx.log(tostring(err)) end end
 end
 function X.open(origin,group)
  X.origin=origin;X.group=group or 'rewards';X.sections=groups[X.group] or groups.story;X.section=1;X.me=sid();X.data={};X.tab=X.sections[1];X.index=1;X.last=0;X.wait=nil;X.stale=false;X.confirm=nil;X.progress=''
  send('status')
 end
 local function poll()
  if not X.wait or ctx.now()<X.last then return end
  X.last=ctx.now()+.2
  if ctx.now()>X.wait then X.wait=nil;X.stale=true;X.notice=X.reason..'. Press A to retry.';return end
  local f=io.open(root..'config/addons/xijourney/'..X.me..'.txt','rb')
  if not f then return end
  X.reason='Waiting for current server reply'
  local id,token,msg,stats=(f:read('*l') or ''):match('^XIJ1|(%d+)|(%d+)|([^|]*)|(.+)$')
  if tonumber(id)==X.me and tonumber(token)==X.token then
   X.reason='Incomplete server reply'
   local nextData={}
   for line in f:lines() do
    if line=='END' then X.wait=nil;X.stale=false;X.notice=msg;X.progress=stats;X.data=nextData;X.index=math.max(1,math.min(X.index,#(nextData[X.tab] or {})));break end
    local tab,a,b,c,d=line:match('^(%d)|([^|]*)|([^|]*)|([^|]*)|([^|]*)$')
    if tab then tab=({1,4,5,6,7,2,3})[tonumber(tab)];nextData[tab]=nextData[tab] or {};table.insert(nextData[tab],{a,b,c,d}) end
   end
  end
  f:close()
 end
 function X.input(action,B,view)
  if action=='back' or action=='open' then
   if X.confirm then X.confirm=nil else view(X.origin or 'journalhome') end
  elseif X.me==sid() then
   local a=X.data[X.tab] or {}
   if action=='left' or action=='right' then
    X.section=(X.section-1+(action=='right' and 1 or -1))%#X.sections+1;X.tab=X.sections[X.section];X.index=1;X.confirm=nil
   elseif action=='up' or action=='down' then
    X.index=(X.index-1+(action=='down' and 1 or -1))%math.max(#a,1)+1;X.confirm=nil
   elseif action=='ok' then
    if X.wait then return true end
    if X.stale then send('status');return true end
    local row=a[X.index]
    if not row then send('status');return true end
    local op=row[3];local key=op:match('^%w+'); if key=='status' then send('status');return true end
    if key=='map' then
     local zone=tonumber(op:match('%d+'))
     local x,y,z=row[4]:match('([^,]+),([^,]+),([^,]+)')
     local f=x and y and z and zone and B.openObjectiveMap and io.open(root..'config/addons/xi-aether-map.tsv','wb')
     if f and x and zone and B.openObjectiveMap then
      local v={'journey','active','regional','Expanded Vanadiel','rendezvous','Field marker','',zone,x,z,y,'npc',''}
      f:write(os.time(),'\t',party():GetMemberName(0),'\t',table.concat(v,'\t'),'\n');f:close()
      B:openObjectiveMap()
     else
      if f then f:close() end
      X.notice='Atlas handoff unavailable.'
     end
     return true
    end
    if ({camp=true,aby=true,go=true,claim=true,clear=true,hunt=true,fight=true,bind=true,stop=true,['return']=true})[key] and X.confirm~=op then
     X.confirm=op
    else
     X.confirm=nil;send(op)
     if ({aby=true,read=true,page=true,fight=true,hunt=true,go=true,['return']=true})[key] then B:close() end
    end
   end
  end
  return true
 end
 local gold={1,.81,.48,1};local aqua={.39,.91,.87,1};local white={.94,.96,1,1};local dim={.62,.74,.84,1}
 function X.draw(g,B)
  if X.me~=sid() then B:close();return end
  poll()
  local w,h=g.width,g.hh
  local function t(x,y,v,n,col,width)
   v=tostring(v or '')
   local size=g.fit(v,width,n,math.min(n,17))
   local limit=math.floor(width/(size*.58))
   if #v>limit then v=v:sub(1,limit-3)..'...' end
   g.text(x,y,v,size,col)
  end
  g.rect(0,0,w,h,{.025,.054,.095,1});g.rect(12,10,w-24,2,gold)
  t(24,18,titles[X.group] or 'ADVENTURE',30,gold,w-48)
  t(24,51,X.progress:gsub('NATIVE STORY%s*',''):gsub('FORGE','Forge rank:'):gsub('SEALS','Seals:'),21,aqua,w-48)
  local tw=(w-36)/#X.sections
  for i,section in ipairs(X.sections) do
   local label=tabs[section]
   local x=18+(i-1)*tw
   if section==X.tab then g.rect(x,83,tw-4,38,{.11,.29,.38,1});g.rect(x,120,tw-4,3,aqua) end
   t(x+9,89,label,23,section==X.tab and white or dim,tw-12)
  end
  local a=X.data[X.tab] or {}
  X.index=math.max(1,math.min(X.index,#a))
  t(24,131,help[X.tab] or "",21,aqua,w-48)
  local available=math.max(58,h-270)
  local height=math.max(58,math.min(84,math.floor(available/4)))
  local count=math.max(1,math.floor(available/height))
  if #a==0 then t(30,180,X.wait and "Loading adventure data..." or "No current data. Press A to refresh.",24,white,w-60) end
  local start=math.max(1,math.min(#a>count and X.index-math.floor(count/2) or 1,#a-count+1))
  for i=start,math.min(#a,start+count-1) do
   local y=165+(i-start)*height;local r=a[i]
   if i==X.index then g.rect(18,y,w-36,height-3,{.09,.22,.32,1});g.rect(18,y,6,height-3,gold) end
   local name=r[1]; if X.tab==5 then local slot,id=name:match('^(.-)%s+/%s+(%d+)$'); if id then local ok,item=pcall(function() return AshitaCore:GetResourceManager():GetItemById(tonumber(id)) end); if ok and item then local good,n=pcall(function() return item.Name[1] end); if good and type(n)=='string' and n~='' then name=slot..' / '..n end end end end
   t(36,y+5,name,25,i==X.index and gold or white,w-62)
   t(36,y+height*.51,r[2]:gsub("Saved ID %d+", ""):gsub("Bind equipped item", "Bind for rank bonuses"),21,i==X.index and white or dim,w-72)
  end
  g.rect(18,h-96,w-36,2,aqua)
  local selected=a[X.index]
  local action=selected and selected[3]:match('^%w+') or 'status'
  local verbs={bind='Bind gear',claim='Claim reward',map='Show on map',camp='Make camp',hunt='Start hunt',fight='Start battle',clear='Remove bonuses',role='Change upgrade style',mode='Change difficulty',status='Refresh',sync='Refresh rewards'}
  local verb=verbs[action] or 'Choose'
  if X.confirm then g.rect(18,h-92,w-36,35,{.28,.17,.07,1}) end
  t(24,h-88,X.confirm and ('A: Confirm '..verb..'   B: Cancel') or X.notice,22,X.confirm and gold or aqua,w-48)
  t(24,h-49,'A: '..verb..'   B: Back',22,white,w-145)
  t(24,h-24,(#X.sections>1 and 'Left/Right: Tabs   ' or '')..'Up/Down: Select',19,dim,w-145)
  t(w-106,h-32,('%d / %d'):format(#a==0 and 0 or X.index,#a),20,gold,90)
 end
 return X
end
