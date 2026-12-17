-- Shared visual-only field shortcut rows. No control handling or saved settings.
local M={}
-- Display eligibility is deliberately separate from input eligibility. No writes or input hooks.
local sig=0
function M.visible(focus,owner)
 local ok,yes=pcall(function()
  if focus and focus.other(owner) then return false end
  local mm=AshitaCore:GetMemoryManager(); local me=GetPlayerEntity()
  if not me or mm:GetPlayer():GetLoginStatus()~=2 or (tonumber(mm:GetParty():GetMemberZone(0)) or 0)==0 then return false end
  local status=tonumber(me.Status); if status~=0 and status~=1 and status~=5 then return false end
  if sig<0x10000 then sig=tonumber(ashita.memory.find('FFXiMain.dll',0,'8B480C85C974??8B510885D274??3B05',16,0)) or 0 end
  if sig<0x10000 then return false end
  local pp=ashita.memory.read_uint32(sig); if not pp or pp<0x10000 then return false end
  local obj=ashita.memory.read_uint32(pp); if obj==0 then return true end
  if status~=1 or not obj or obj<0x10000 then return false end
  local h=ashita.memory.read_uint32(obj+4); if not h or h<0x10000 then return false end
  local menu=ashita.memory.read_string(h+0x46,16); return type(menu)=='string' and menu:gsub('%z',''):lower():match('(%S+)%s*$')=='playermo'
 end); return ok and yes
end
function M.draw(img,bit,id,slot,key,label,muted)
 local ds=img.GetIO().DisplaySize; local s=math.min(ds.x/1280,ds.y/720); if s<=0 then return end
 local w,h=228*s,32*s
 local me=GetPlayerEntity(); local battle=me and tonumber(me.Status)==1
 local row=slot-1
 -- Keep clear of top-center target bars, lower-left native commands and bottom notices.
 local left=18*s
 local top=battle and 160*s or ds.y-202*s
 local x,y=left,top+row*36*s
 local function c(r,g,b,a) return img.GetColorU32({r,g,b,a or 1}) end
 local function pt(a,b) return {x+a*s,y+b*s} end
 local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoBackground,ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_NoFocusOnAppearing)
 img.SetNextWindowPos({x,y},ImGuiCond_Always); img.SetNextWindowSize({w,h},ImGuiCond_Always)
 img.PushStyleVar(ImGuiStyleVar_WindowPadding,{0,0}); img.PushStyleVar(ImGuiStyleVar_WindowBorderSize,0)
 local opened=img.Begin('##XIFieldShortcut_'..id,nil,flags)
 local ok,err=pcall(function()
  if not opened then return end
  local d=img.GetWindowDrawList(); local gold=c(.80,.70,.47); local teal=c(.55,.98,.86); local fg=c(.98,.98,.95); local dim=c(.84,.88,.89)
  d:AddRectFilled(pt(0,0),pt(228,32),c(.025,.045,.065,.97),5*s)
  d:AddRect(pt(.5,.5),pt(227.5,31.5),gold,5*s,0,s)
  d:AddRectFilled(pt(4,4),pt(81,28),muted and c(.15,.21,.24) or c(.10,.29,.32),3*s)
  local function txt(xx,yy,str,size,col)
   local px=pt(xx,yy); local shadow=pt(xx+1,yy+1)
   if not pcall(function() d:AddText(img.GetFont(),size*s,shadow,c(0,0,0,.9),str); d:AddText(img.GetFont(),size*s,px,col,str) end) then d:AddText(px,col,str) end
  end
  local keys={['A / Cross']='A/Cross', ['LB / L1']='LB / L1', ['Y / Triangle']='Y/Tri', ['X / Square']='X/Sq'}
  local labels={['Squad commands']='Squads',['Open map']='Map'}
  key=keys[key] or key; label=labels[label] or label
  txt(9,6,key,math.min(20,70/(math.max(1,#key)*.60)),muted and dim or teal)
  txt(89,6,label,math.min(20,131/(math.max(1,#label)*.60)),muted and dim or fg)
 end)
 img.End(); img.PopStyleVar(2)
 if not ok then error(err) end
end
return M
