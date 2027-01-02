local C=DunningMinimalT133Bridge
if not C then return end
local U=C.ui
local A,t,P=C.api,C.t,C.profiles
local panel,name,data,scope,note,listing,shared
local rows,status
-- One host with mutually exclusive content and no retained input references.
local function release(f)
 U.release(f)
 f.duView,rows,name,data,scope,note,listing,status=nil
end
local function frame(view,title,h)
 if not panel then
  panel=U.dialog("DunningProfilePanel",570,h)
  panel:SetScript("OnHide",release)
 end
 local f=panel
 f:SetSize(570,h)
 f.duView=view
 U.mount(f);rows={}
	U.label(18,-(18),title)
	U.button(513,-(10),38,"X",C.closeProfiles)
	U.button(19,-(h-44),115,t("메뉴|Menu"),function() C.command("") end)
	return f
end
local page=1
local function draw()
	local names={}
	for n in pairs(P.store(shared) or {}) do
		if type(n)=="string" and not n:find("[|%c]") and #n<=48 then names[#names+1]=n end
	end
	table.sort(names)
	scope:SetText(shared and t("계정 공통|Account") or t("캐릭터|Character"))
	local pages=math.max(1,math.ceil(#names/4))
 page=math.min(pages,math.max(1,page))
 listing:SetText(page.." / "..pages.."   >")
 for i,b in ipairs(rows) do
  local n=names[(page-1)*4+i]
  b.duKey=n;b:SetText(n or "");b:SetShown(n~=nil)
 end
 local id,title=P.spec()
 local link=id and P.db and P.db.bindings[id]
 local text=t("미연결|Not linked")
 if type(link)=="table" and type(link.name)=="string" and not link.name:find("[|%c]") then
  text=(link.shared and t("계정|Account") or t("캐릭터|Character")).." / "..link.name
 end
 status:SetText(id and (title.."   →   "..text) or t("현재 전문화를 확인할 수 없습니다.|Current specialization unavailable."))
end
local function perform(button)
 for _,pick in ipairs(rows) do if pick==button then
 name:SetText(button.duKey);data:SetText("");name:ClearFocus();data:ClearFocus()
 note:SetText(t("적용 또는 연결+적용을 선택하세요.|Choose Apply or Link + apply."))
 return end end
 if button==scope then shared=not shared;page=1;name:SetText("");data:SetText("");note:SetText("");draw();return end
 if type(button.duKey)=="number" then page=page+button.duKey;draw();return end
 local op=button.duKey
 local n,v=name:GetText(),data:GetText()
 if A.restricted(n) or A.restricted(v) or type(n)~="string" or type(v)~="string" then return end
 local store=P.store(shared)
 local function warn(s) note:SetText("|cffffbd69"..s.."|r") end
 if not P.db or not store then return warn(t("저장소를 확인하세요.|Storage unavailable.")) end
 if op~="delete" and not store[n] then n=n:match("^%s*(.-)%s*$") end
 if op=="link" or op=="unbind" then
  local id=P.spec()
  if not id then return warn(t("전문화를 선택한 뒤 다시 시도하세요.|Select a specialization first.")) end
  if op=="unbind" and not P.db.bindings[id] then return warn(t("연결된 프로필이 없습니다.|No profile linked.")) end
 end
 if op~="backup" and op~="unbind" then
  if n=="" then return warn(t("프로필을 선택하거나 이름을 입력하세요.|Select or enter a name.")) end
  if op=="save" or op=="import" then
   if store[n] then return warn(t("이미 저장된 이름입니다. 목록에서 선택하세요.|Name exists. Select it below.")) end
  elseif not store[n] then return warn(t("이 범위에 없습니다. 저장하거나 범위를 바꾸세요.|Save first or change scope.")) end
 end
 local result=P.action(op,n,shared,v)
 if not result then
  if op=="delete" then return warn(t("두 번째 칸에도 같은 이름을 입력하세요.|Repeat the name in field two.")) end
  if op=="backup" then return warn(t("복구할 설정이 없습니다.|No usable backup.")) end
  if op=="apply" or op=="link" then return warn(t("적용 실패. 기본 UI·안전 모드 및 저장값 확인|Check stock mode, safe mode or data.")) end
  return warn(t("이름 중복, 코드 형식 또는 32개 제한 확인|Check duplicate, code or 32-profile limit."))
 end
 if type(result)=="string" then data:SetText(result);data:SetFocus();data:HighlightText()
 elseif op~="backup" and op~="unbind" then
  name:SetText(op=="delete" and "" or (op=="copy" or op=="rename") and v or n)
  data:SetText("");name:ClearFocus()
 end
 note:SetText(op=="link" and t("연결하고 적용했습니다.|Linked and applied.") or op=="unbind" and t("현재 전문화 연결 해제 완료|Current specialization unlinked.") or t("완료|Done"))
 draw()
end

C.listen("ProfilesUI","PLAYER_SPECIALIZATION_CHANGED",function(_,unit)
 if panel and panel.duView=="profiles" and C.host==panel and not A.restricted(unit) and unit=="player" and not A.combat() then draw() end
end)
local function paintCompat()
	for _,r in ipairs(rows) do
		local vendor=r.action=="repair" or r.action=="sell"
  local who
  if vendor then who=C.vendorPeers() else who=C.overlap(r.action) end
  local own=P.db and P.db.prefer[r.action]
  if vendor then own=not C.vendorBlock(r.action,who) end
		r:SetText(r.caption.."   /   "..(who or "-").."    "..(own and "DunningUI" or t("자동 양보|Auto yield")))
	end
end

function C.closeProfiles()
	if panel and panel.duView then panel:Hide();if panel.duView then release(panel) end end
end
function C.profileUI(msg)
	U.leaveEditors();C.game.close();C.closeProfiles()
	local f
	if msg=="profiles" then
		do
	f=frame("profiles",t("개인 프로필    /    이름 · 새 이름 또는 코드|Personal profiles    /    Name · New name or code"),420)
	scope=U.button(18,-(53),148,"",perform)
	name=U.input(186,-53,355);data=U.input(186,-91,355)
 name:SetScript("OnEscapePressed",U.blur);name:SetScript("OnEnterPressed",U.blur)

	local i=0
	for op,label in ("save,새로 저장|Save new;apply,적용|Apply;copy,복사|Copy;rename,이름 변경|Rename;backup,직전 복구|Restore last;export,내보내기|Export;import,가져오기|Import;link,연결+적용|Link + apply;unbind,연결 해제|Unbind;delete,삭제|Delete;"):gmatch("(%w+),([^;]+);") do
		U.button(18+i%5*107,-(134+math.floor(i/5)*34),104,t(label),perform).duKey=op
		i=i+1
	end
	U.label(20,-(212),t("HUD·표시·창 이동·테마 저장. 자동 판매·수리·채팅·게임 설정 제외.|Saves HUD, display, window toggle and theme. No vendor, chat or game changes.").."\n\n"..t("삭제하려면 아래 칸에도 같은 이름을 입력하세요.|To delete, repeat the name in the second field."))
	status=U.label(20,-260,"")
 if status.SetWidth then status:SetWidth(526);status:SetHeight(24) end
 for i=1,4 do rows[i]=U.button(18+(i-1)%2*222,-290-math.floor((i-1)/2)*32,218,"",perform) end
 U.button(466,-290,84,"<",perform).duKey=-1
 listing=U.button(466,-324,84,">",perform);listing.duKey=1
 note=U.label(154,-380,"")
 if note.SetWidth then note:SetWidth(396);note:SetHeight(32) end
end
  draw()
	else
		do
	f=frame("compat",t("애드온 호환성|Compatibility"),400)
	local function toggle(b)
   local k=b.action
   if (k=="repair" or k=="sell") and P.db then
    local peers=C.vendorPeers()
    if peers and peers~="?" then
     if P.db.prefer[k]==peers then P.db.prefer[k]=nil else P.db.prefer[k]=peers end
     if C.vendorReopen then C.vendorReopen() end
    end
    paintCompat()
   elseif P.db then
				P.db.prefer[k]=not P.db.prefer[k];C.refreshOptional();paintCompat()
			end
  end
  for k,label in ("move,창 이동|Windows;gryphon,행동바|Action bar;repair,자동 수리|Auto repair;sell,잡템 판매|Sell junk;url,채팅 URL|Chat URL;coords,좌표|Coordinates;"):gmatch("(%a+),([^;]+);") do
   local b=U.button(20,-50-#rows*33,529,"",toggle)
   b.action,b.caption=k,t(label)
   rows[#rows+1]=b
  end
  U.label(20,-(261),t("외부 자동 기능을 먼저 끈 뒤 해당 행을 눌러 더닝UI 선택|Disable the other automation first, then select DunningUI."))
	U.label(20,-(288),t("상점을 다시 열어 적용합니다. ? = 확인 불가, 실행 보류|Reopen vendor to apply. ? means unknown, paused."))
	local report={}
	for i,id in ipairs({"Details","Plater","Cell","BigWigs","DBM-Core","Grid2"}) do
		report[i]=(i==3 and "\n\n" or "")..id.."  "..(A.loaded(id)==true and "ON" or "-")
	end
	U.label(20,-313,table.concat(report,"    "))
end
  paintCompat()
	end
	U.fit(f,590,440)
	f:Show()
end
C.listen("ProfilesUI","PLAYER_REGEN_DISABLED",C.closeProfiles)
