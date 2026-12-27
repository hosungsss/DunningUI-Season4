local C=DunningMinimalT133Bridge
if not C then return end
local A,t=C.api,C.t
local box,confirm,lock,p,picker
function C.quickClose()
 if box then box:Hide() end
 if picker then picker:Hide() end
end
function C.quick(current)
 p=current
 if picker then picker:Hide() end
 if box and box:IsShown() then box:Hide();return end
 if not box then
  local f=A.frame("Frame",nil,UIParent)
  f:SetSize(244,450);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");f:EnableMouse(true)
  local bg=f:CreateTexture(nil,"BACKGROUND")
  bg:SetAllPoints(f);bg:SetColorTexture(.025,.05,.08,.98)
  local title=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
  title:SetPoint("TOP",0,-12);title:SetText("|cff58f2cfDunningUI|r   3.5")
  local function cancel()
   if confirm then confirm:SetText(confirm.caption);confirm=nil end
  end
  f:SetScript("OnHide",cancel)
  local function choose(self)
   if A.combat() then f:Hide();return end
   local k=self.action
   if (k=="restart" or k=="stock") and confirm~=self then
    cancel();confirm=self;self:SetText(t("다시 눌러 확인|Click again to confirm"));return
   end
   f:Hide()
   if k=="lock" then p.lock=not p.lock
   elseif k=="hide" then p.hidden=true;C.launch(false);print(t("아이콘 복원|Restore icon").." /dmin icon")
   elseif k~="close" then C.command(k) end
  end
  local i=0
  local function row(k,label)
   local r=A.frame("Button",nil,f,"UIPanelButtonTemplate")
   r:SetSize(220,27);r:SetPoint("TOP",0,-34-i*29);i=i+1
   r.action=k;r.caption=t(label);r:SetText(r.caption);r:SetScript("OnClick",choose)
   return r
  end
  row("","설정|Settings");row("studio","UI Studio");row("game","게임 설정|Game settings")
  row("lang","언어|Language");row("profiles","프로필|Profiles");row("diag","성능 및 진단|Performance & diagnostics")
  row("test","자체 검사|Self-test");row("export","진단 결과 복사|Export report")
  row("restart","모듈 재시작|Restart modules");row("stock","기본 UI 전환|Toggle stock UI")
  lock=row("lock","");row("icon","아이콘 위치 초기화|Reset icon")
  row("hide","아이콘 숨기기|Hide icon");row("close","닫기|Close")
  box=f
 end
 lock:SetText(p.lock and t("위치 잠금 해제|Unlock icon") or t("위치 잠금|Lock icon"))
 box:Show()
end

function C.languages()
 if A.combat() then return end
 C.quickClose()
 if not picker then
  local f=A.frame("Frame",nil,UIParent)
  f:SetSize(360,300);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");f:EnableMouse(true)
  local bg=f:CreateTexture(nil,"BACKGROUND")
  bg:SetAllPoints(f);bg:SetColorTexture(.025,.05,.08,.99)
  local title=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
  title:SetPoint("TOP",0,-12);title:SetText(t("언어|Language").."   "..C.language().."   →   /reload")
  local function pick(self)
   if self.lang then C.chooseLanguage(self.lang) end
   f:Hide()
  end
  local function add(i,code,label)
   local r=A.frame("Button",nil,f,"UIPanelButtonTemplate")
   r:SetSize(163,29);r:SetPoint("TOPLEFT",14+i%2*169,-39-math.floor(i/2)*36)
   r.lang=code;r:SetText(code==C.language() and "|cff58f2cf* "..label.."|r" or label);r:SetScript("OnClick",pick)
  end
  local i=0
  for code,label in ("enUS English;koKR Korean (KR);deDE Deutsch;frFR Français;esES Español;itIT Italiano;ptBR Português;ruRU Russian (RU);zhCN Chinese (CN);zhTW Chinese (TW);jaJP Japanese (JP);trTR Türkçe;"):gmatch("(%a+) ([^;]+);") do
   add(i,code,label);i=i+1
  end
  add(12,"auto",t("자동|Auto"));add(13,nil,t("닫기|Close"))
  picker=f
 end
 picker:Show()
end
