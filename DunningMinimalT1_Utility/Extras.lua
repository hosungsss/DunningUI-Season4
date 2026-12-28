local C=DunningMinimalT133Bridge
if not C then return end
local A=C.api
local function safe()
 return not A.combat() and A.capability("delete")=="READY"
end
-- Only populate the edit box. Never activate a confirmation button.
local enabled,installed,button,current
function C.deleteStatus()
 if not enabled then return "OFF" end
 if A.loaded("ItemDestroyerButton")~=false then return "CONFLICT" end
 return installed and installed==StaticPopup_Show and "HOOKED" or "UNAVAILABLE"
end
local function hide()
 current=nil
 if button then button:Hide() end
end
local function field(p)
 if not enabled or not safe() or A.loaded("ItemDestroyerButton")~=false or A.restricted(p) or not p then return end
 if A.restricted(p.which) or p.which~="DELETE_GOOD_ITEM" or not p:IsShown() then return end
 local e=p.GetEditBox and p:GetEditBox() or p.EditBox or p.editBox
 if not A.restricted(e) and e and e:IsShown() and e.SetText and not A.restricted(DELETE_ITEM_CONFIRM_STRING) and type(DELETE_ITEM_CONFIRM_STRING)=="string" and #DELETE_ITEM_CONFIRM_STRING>0 then return e end
end
local function fill()
 local e=field(current)
 if e then e:SetText(DELETE_ITEM_CONFIRM_STRING) end
end
local function show()
 local p=type(StaticPopup_FindVisible)=="function" and StaticPopup_FindVisible("DELETE_GOOD_ITEM")
 if not p then
  for i=1,6 do
   local candidate=_G["StaticPopup"..i]
   if field(candidate) then p=candidate;break end
  end
 end
 local e=field(p)
 if not e then hide();return end
 if not button then
  button=CreateFrame("Button",nil,UIParent,"UIPanelButtonTemplate")
  button:SetSize(112,24);button:SetFrameStrata("TOOLTIP")
  button:SetScript("OnUpdate",function()
   if not current or not current:IsShown() or A.restricted(current.which) or current.which~="DELETE_GOOD_ITEM" then hide() end
  end)
  button:SetScript("OnClick",function() if not pcall(fill) then C.note("ERROR") end;hide() end)
 end
 current=p
 button:SetText(DELETE_ITEM_CONFIRM_STRING)
 button:ClearAllPoints();button:SetPoint("TOP",p,"BOTTOM",0,-3)
 button:Show()
end
local function popup(which)
 if enabled and not A.restricted(which) and which=="DELETE_GOOD_ITEM" and safe() then
  if not pcall(show) then hide();C.note("ERROR") end
 end
end
local function setDelete(v)
 enabled=v and v.destroy
 if not enabled then hide();return end
 if installed~=StaticPopup_Show then installed=nil end
 if not installed and safe() and type(StaticPopup_Show)=="function" then
  if pcall(hooksecurefunc,"StaticPopup_Show",popup) then installed=StaticPopup_Show end
 end
end
function C.refreshDelete() if enabled then setDelete({destroy=true}) end end
C.register("DeleteText",setDelete,function() setDelete(nil) end)
C.listen("DeleteText","PLAYER_REGEN_DISABLED",hide)
C.listen("DeleteText","PLAYER_REGEN_ENABLED",function() if enabled then setDelete({destroy=true}) end end)
