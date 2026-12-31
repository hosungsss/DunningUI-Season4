local C=DunningMinimalT133Bridge
if not C then return end
local A,t=C.api,C.t
-- Keep independent of the editor so opening shortcuts never clears a draft.
local box,title,p,confirm,language
local rows
local U,pooled=C.ui
function C.quickClose(releasing)
 if box and not releasing then box:Hide() end
 if pooled then U.release(box);pooled=nil end
 confirm=nil
end
local function choose(b)
 if not box:IsShown() or not b:IsShown() or A.combat() then C.quickClose();return end
 local k=b.action
 if language then
  if b.lang then C.chooseLanguage(b.lang) end
  C.quickClose();return
 end
 if (k=="restart" or k=="stock") and confirm~=b then
  if confirm then confirm:SetText(confirm.caption) end
  confirm=b;b:SetText(t("다시 눌러 확인|Click again to confirm"));return
 end
 C.quickClose()
 if k=="lock" then p.lock=not p.lock
 elseif k=="hide"  then p.hidden=true;C.launch(false);print(t("아이콘 복원|Restore icon").." /dmin icon")
 elseif k~="close" then C.command(k) end
end
local function open(lang)
 if not box then
  box=A.frame("Frame",nil,UIParent)
  box:SetScript("OnHide",C.quickClose);box:SetPoint("CENTER");box:SetFrameStrata("DIALOG");box:EnableMouse(true)
 end
 C.quickClose(true)
 pooled=not C.host or (C.quickCanBorrow and C.quickCanBorrow())
 if pooled then
  U.mount(box)
  title=U.label(0,-12,"","GameFontNormal","TOP")
 else
  if not box.back then
   box.back=box:CreateTexture(nil,"BACKGROUND");box.back:SetAllPoints(box)
   box.back:SetColorTexture(.025,.05,.08,.98)
   box.title=box:CreateFontString(nil,"OVERLAY","GameFontNormal")
   box.title:SetPoint("TOP",0,-12)
  end
  title=box.title
 end
 if box.back then if pooled then box.back:Hide();box.title:Hide() else box.back:Show();box.title:Show() end end
 confirm=nil;language=lang
 if rows then for _,r in ipairs(rows) do
  r:Hide();r:ClearAllPoints();r.lang=nil;r.action=nil;r.caption=nil
 end end
 box:SetSize(lang and 360 or 244,lang and 300 or 508)
 title:SetText(lang and t("언어|Language").."   "..C.language().."   →   /reload" or "|cff58f2cfDunningUI|r   4.3.0")
 box:Show()
end
local function add(i,code,label)
 local r=rows and rows[i+1]
 if pooled then r=U.button(0,0,220,"",choose);r:ClearAllPoints()
 elseif not r then
  rows=rows or {}
  r=A.frame("Button",nil,box,"UIPanelButtonTemplate")
  r:SetScript("OnClick",choose);rows[i+1]=r
 end
 if r.duText then r.duText:SetWidth(language and 157 or 214) end
 if language then
  r:SetSize(163,29);r:SetPoint("TOPLEFT",14+i%2*169,-39-math.floor(i/2)*36)
  r.lang=code
  if code==C.language() then label="|cff58f2cf* "..label.."|r" end
 else
  r:SetSize(220,27);r:SetPoint("TOP",0,-34-i*29)
  r.action=code
  if code=="bug" then label=C.bugLabel
  elseif code=="lock" then label=p.lock and t("위치 잠금 해제|Unlock icon") or t("위치 잠금|Lock icon")
  else label=t(label) end
  r.caption=label
 end
 r:SetText(label);r:Show()
end
function C.quick(current)
 if box and box:IsShown() and not language then C.quickClose();return end
 p=current;open(false)
 local i=0
 for k,label in (",설정|Settings;studio,UI Studio;game,게임 설정|Game settings;lang,언어|Language;profiles,프로필|Profiles;diag,성능 및 진단|Performance & diagnostics;bug,;bench,RAM  8/8  /dmin bench;test,자체 검사|Self-test;export,진단 결과 복사|Export report;restart,모듈 재시작|Restart modules;stock,기본 UI 전환|Toggle stock UI;lock,;icon,아이콘 위치 초기화|Reset icon;hide,아이콘 숨기기|Hide icon;close,닫기|Close;"):gmatch("(%w*),([^;]*);") do
  add(i,k,label);i=i+1
 end
end
function C.languages()
 if A.combat() then return end
 open(true)
 local i=0
  for code,label in ("enUS English;koKR Korean (KR);deDE Deutsch;frFR French (FR);esES Spanish (ES);itIT Italiano;ptBR Portuguese (BR);ruRU Russian (RU);zhCN Chinese (CN);zhTW Chinese (TW);jaJP Japanese (JP);trTR Turkish (TR);"):gmatch("(%a+) ([^;]+);") do
   add(i,code,label);i=i+1
  end
  add(12,"auto",t("자동|Auto"));add(13,nil,t("닫기|Close"))
end
