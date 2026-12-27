-- Only named transient Blizzard panels. Never reparent or replace Blizzard scripts.
local C=DunningMinimalT133Bridge
if not C then return end

local A=C.api
local names="CharacterFrame PlayerSpellsFrame ProfessionsFrame ProfessionsCustomerOrdersFrame QuestFrame GossipFrame MerchantFrame BankFrame AuctionHouseFrame MailFrame AchievementFrame CollectionsJournal FriendsFrame CommunitiesFrame TradeFrame DressUpFrame InspectFrame PVEFrame EncounterJournal TabardFrame GuildBankFrame ClassTrainerFrame"
local handles,original={},{}
local cfg,active,conflict
local function valid(v)
 return not A.restricted(v) and type(v)=="number" and v==v and math.abs(v)<math.huge
end
local function usable(f)
 return not A.combat() and not A.restricted(f) and f and not (f.IsForbidden and f:IsForbidden()) and not (f.IsProtected and f:IsProtected())
  and f.GetCenter and f.GetEffectiveScale and f.GetNumPoints and f.SetPoint and f.ClearAllPoints
end
local function stop()
 if active then local old=active;active=nil;pcall(old.SetScript,old,"OnUpdate",nil) end
end
local function guard(fn,...)
 local ok,e=pcall(fn,...)
 if not ok then stop();C.note("Windows") end
end
local function anchors(f)
 local n=f:GetNumPoints()
 if not valid(n) or n<0 or n>64 or n%1~=0 then return end
 local pts={}
 for i=1,n do
  local a,b,c,d,e=f:GetPoint(i)
  if not valid(d) or not valid(e) or A.restricted(a) or A.restricted(b) or A.restricted(c) then return end
  pts[i]={a,b,c,d,e}
 end
 return pts
end
local function reset(name)
 local h=handles[name]
 local pts=original[name]
 if h and pts and usable(h.panel) then
  local f=h.panel
  local backup=anchors(f)
  if not backup then return end
  local function set(points)
   f:ClearAllPoints()
   for _,point in ipairs(points) do f:SetPoint(unpack(point,1,5)) end
  end
  if not pcall(set,pts) then
   if #backup>0 then pcall(set,backup) end
   C.note("Windows");return
  end
  original[name]=nil
 end
end
local function dimension(n) return valid(n) and n>0 and n<=100000 end
local function geometry(f)
 local scale=f:GetEffectiveScale()
 local u=UIParent:GetEffectiveScale()
 local w,h=f:GetWidth(),f:GetHeight()
 local a,b=UIParent:GetWidth(),UIParent:GetHeight()
 if not (dimension(scale) and dimension(u) and dimension(w) and dimension(h) and dimension(a) and dimension(b)) then return end
 if scale<.001 or u<.001 then return end
 return scale,a*u,b*u,w*scale,h*scale
end
local function place(grip,x,y)
 local f=grip.panel
 if grip.retired or conflict or cfg.off or not usable(f) or not f:IsShown() then return end
 local sc,w,h,fw,fh=geometry(f)
 if not sc or not valid(x) or not valid(y) then return end
 local name=grip.key
 if not original[name] then
  local pts=anchors(f)
  if not pts or not pts[1] then return end
  original[name]=pts
 end
 local dx=math.max(0,(w-fw)/2)
 x=math.max(-dx,math.min(dx,x))
 local dy=(h-fh)/2
 y=math.max(-dy,math.min(dy,y))
 if dy<0 then y=dy end
 f:ClearAllPoints()
 local ok,err=pcall(f.SetPoint,f,"CENTER",UIParent,"CENTER",x/sc,y/sc)
 if not ok then reset(name);error(err) end
 if active==grip then
  local pos=type(cfg.pos[name])=="table" and cfg.pos[name] or {}
  pos.x=x/w;pos.y=y/h;cfg.pos[name]=pos
 end
end
local function restore(g)
 if g.retired or not usable(g.panel) or conflict or cfg.off or not g.panel:IsShown() then return end
 local p=cfg.pos[g.key]
 if not p then return end
 if type(p)~="table" or not valid(p.x) or not valid(p.y) or math.abs(p.x)>.5 or math.abs(p.y)>1 then cfg.pos[g.key]=nil;return end
 local sc,w,h=geometry(g.panel)
 if sc then place(g,p.x*w,p.y*h) end
end
local function cursor()
 local ok,x,y=A.call("cursor")
 if ok and valid(x) and valid(y) then return x,y end
end
local function begin(g)
 local f=g.panel
 if g.retired or cfg.off or cfg.lock or conflict or not usable(f) then return end
 local sc,w,h=geometry(f)
 if not sc then return end
 local x,y=f:GetCenter()
 local mx,my=cursor()
 if not valid(x) or not valid(y) or not valid(mx) or not valid(my) then return end
 stop();active=g
 local lastX,lastY
 local function update()
  if active~=g then return end
  if A.combat() or conflict or cfg.off or not f:IsShown() then stop();return end
  local a,b=cursor()
  if a and (lastX~=a or lastY~=b) then lastX,lastY=a,b;place(g,x*sc-w/2+a-mx,y*sc-h/2+b-my) end
 end
 g:SetScript("OnUpdate",function() guard(update) end)
end
local function start(self) guard(begin,self) end

local function released(g,key)
 if key~="RightButton" or g.retired or cfg.off or conflict or cfg.lock or A.combat() then return end
 local ok,v=A.call("shift")
 if ok and not A.restricted(v) and v==true then stop();cfg.pos[g.key]=nil;guard(reset,g.key) end
end
local function attach(name,f)
 if not usable(f) or not f.HookScript then return end
 local g=A.frame("Button",nil,f)
 g.panel=f;g.key=name
 g:SetSize(64,14);g:SetPoint("TOP",f,"TOP",0,-3)
 local line=g:CreateTexture(nil,"OVERLAY")
 line:SetSize(44,3);line:SetPoint("CENTER");line:SetColorTexture(1,.78,.38,.85)
 g:RegisterForDrag("LeftButton")
 g:SetScript("OnDragStart",start)
 g:SetScript("OnDragStop",stop)
 g:SetScript("OnHide",function(self) if active==self then stop() end end)
 g:SetScript("OnMouseUp",released)
 local function later()
  if not active and not g.retired and not conflict and not cfg.off then guard(restore,g) end
 end
 f:HookScript("OnShow",function()
  if g.retired or conflict or cfg.off or not cfg.pos[name] then return end
  if not A.call("after",0,later) then later() end
 end)
 handles[name]=g
end
local function updateGrip(name,g,f)
 if g.panel~=f or not usable(f) then
  if active==g then stop() end
  return
 end
 g:SetShown(not conflict and not cfg.off and not cfg.lock)
 if conflict or cfg.off then guard(reset,name)
 elseif f:IsShown() and not active then guard(restore,g) end
end
local function scan()
 if A.combat() then return end
 
 conflict=C.conflict("move")
 for name in names:gmatch("%S+") do
  local f=_G[name]
  local old=handles[name]
  if old and old.panel~=f then
   if active==old then stop() end
   old.retired=true
   pcall(old.Hide,old)
   guard(reset,name)
   handles[name]=nil;original[name]=nil
  end
  if not handles[name] and f and not conflict and not cfg.off then guard(attach,name,f) end
  local g=handles[name]
  if g then guard(updateGrip,name,g,f) end
 end
end

local function apply(options)
	if not options or not options.move then
		stop();if cfg then cfg.off=true;scan() end;return
	end
	if not cfg then
		if type(DunningMinimalT1Positions)~="table" then DunningMinimalT1Positions={} end
		cfg={pos=DunningMinimalT1Positions}
	end
	cfg.off=false;scan()
end
C.register("Windows",apply,apply)
C.listen("Windows","PLAYER_REGEN_DISABLED",stop)
local function rescan() if cfg and (not cfg.off or next(original)) then scan() end end
for _,event in ipairs({"ADDON_LOADED","PLAYER_REGEN_ENABLED","DISPLAY_SIZE_CHANGED","UI_SCALE_CHANGED"}) do
	C.listen("Windows",event,rescan)
end
function C.resetWindows()
	stop()
	DunningMinimalT1Positions={}
	if cfg then
		cfg.pos=DunningMinimalT1Positions
		for name in pairs(handles) do guard(reset,name) end
	end
end

function C.restoreWindows()
	if cfg and cfg.off and not A.combat() then
		for name in pairs(handles) do guard(reset,name) end
	end
	return next(original)==nil
end
