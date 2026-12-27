local _,C=...
local A,t=C.api,C.t
local b,p,off
local function place()
 local a=p.angle
 local w,h=Minimap:GetWidth()/2,Minimap:GetHeight()/2
 local x,y=math.cos(a),math.sin(a)
 local k=GetMinimapShape and GetMinimapShape()=="SQUARE" and math.max(math.abs(x),math.abs(y)) or 1
 b:ClearAllPoints()
 b:SetPoint("CENTER",Minimap,"CENTER",x*(w/k+3),y*(h/k+3))
end
local function stop()
 b:SetScript("OnUpdate",nil)
end
local function drag()
 if A.combat() or p.lock then stop();return end
 local x,y=GetCursorPosition()
 local u,v=Minimap:GetCenter()
 local s=Minimap:GetEffectiveScale()
 if not u or not v or not s or s<=0 then return end
 x,y=x/s-u,y/s-v
 if x*x+y*y<4 then return end
 p.angle=math.atan2 and math.atan2(y,x) or math.atan(y/(x==0 and .001 or x))+(x<0 and math.pi or 0)
 place()
end
local function tick()
 if not pcall(drag) then stop();C.note("ERROR") end
end
local function tip()
 local g=GameTooltip
 if not g or A.combat() then return end
 g:SetOwner(b,"ANCHOR_LEFT")
 g:SetText("DunningUI   |cff58f2cf3.4 Final|r")
 g:AddLine((A.read("fps") or "-").." FPS    "..(A.read("latency") or "-").." ms")
 if C.metrics then g:AddLine(C.metrics.perf()) end
 local h=DunningMinimalT1History or {}
 g:AddLine("ERROR "..(h.ERROR or 0).."    ISOLATED "..(h.ISOLATED or 0))
 g:AddLine(t("좌클릭 설정 • 우클릭 빠른 메뉴|Left settings • Right shortcuts"))
 g:AddLine(t("Shift 편집 • Ctrl 진단|Shift Studio • Ctrl diagnostics"))
 g:AddLine(t("아즈샤라 호드 더닝|Dunning · Azshara Horde"))
 g:Show()
end
local function leave()
 if GameTooltip and GameTooltip:IsOwned(b) then GameTooltip:Hide() end
end
local function click(_,key)
 if A.combat() then print(t("전투 종료 후 사용하세요.|Available after combat."));return end
 leave()
 if key=="RightButton" then
  if C.options() and C.quick then C.quick(p) else C.command("") end
 else
  if C.quickClose then C.quickClose() end
  C.command(IsShiftKeyDown() and "studio" or IsControlKeyDown() and "diag" or "")
 end
end
local function update(stock)
 off=stock
 if not Minimap or A.combat() then return end
 if not p then
  local old=DunningLauncherT1
  if type(old)~="table" then old={} end
  p={angle=type(old.angle)=="number" and math.abs(old.angle)<10 and old.angle or -2.35,lock=old.lock==true,hidden=old.hidden==true}
  DunningLauncherT1=p
 end
 if off or p.hidden then
  if b then stop();b:Hide() end
  if C.quickClose then C.quickClose() end
  return
 end
 if not b then
  local f=A.frame("Button",nil,Minimap)
  f:Hide()
  f:SetSize(30,30)
  f:SetFrameStrata("MEDIUM")
  f:SetNormalTexture("Interface\\AddOns\\DunningMinimalT1\\Icon.tga")
  f:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
  f:RegisterForClicks("LeftButtonUp","RightButtonUp")
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart",function() if not p.lock and not A.combat() then leave();b:SetScript("OnUpdate",tick) end end)
  f:SetScript("OnDragStop",stop)
  f:SetScript("OnHide",function() stop();leave() end)
  f:SetScript("OnEnter",function() pcall(tip) end)
  f:SetScript("OnLeave",leave)
  f:SetScript("OnClick",function(...) if not pcall(click,...) then C.note("ERROR");print("/dmin") end end)
  b=f
 end
 place();b:Show()
end
function C.launch(stock,reset)
 if reset and not A.combat() then p=nil;DunningLauncherT1=nil;stock=off end
 if not pcall(update,stock) then C.note("ERROR");print("DunningUI: /dmin") end
end
