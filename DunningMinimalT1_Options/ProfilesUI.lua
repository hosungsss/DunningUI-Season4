local C=DunningMinimalT133Bridge
if not C then return end
local A,t,P=C.api,C.t,C.profiles
local panel,name,data,scope,note,listing,shared,compat
local rows={}
local function frame(id,title,h,old)
	local f=old or C.dialog(id,570,h)
	if not old then f:SetScript("OnHide",function(self) C.release(self);rows={} end) end
	C.mount(f,nil,570)
	C.label(18,-(18),title)
	C.button(513,-(10),38,"X",C.closeProfiles)
	C.button(19,-(h-44),115,t("메뉴|Menu"),function() C.command("") end)
	return f
end
local function input(y)
	local a=C.input(186,-y,355)
	if y==53 then a:SetScript("OnEscapePressed",C.blur);a:SetScript("OnEnterPressed",C.blur) end
	return a
end
local picks,page,status={},1
local function selectName(b)
 name:SetText(b.duKey);data:SetText("");name:ClearFocus();data:ClearFocus()
 note:SetText(t("적용 또는 연결+적용을 선택하세요.|Choose Apply or Link + apply."))
end
local function draw()
	local names={}
	for n in pairs(P.store(shared) or {}) do
		if type(n)=="string" and not n:find("[|%c]") and #n<=48 then names[#names+1]=n end
	end
	table.sort(names)
	scope:SetText(shared and t("계정 공통|Account") or t("캐릭터|Character"))
	local pages=math.max(1,math.ceil(#names/4))
 page=math.min(pages,math.max(1,page))
 listing:SetText(page.." / "..pages)
 for i,b in ipairs(picks) do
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
 local op=button.duKey
 local n,v=name:GetText(),data:GetText()
 if A.restricted(n) or A.restricted(v) then return end
 local store=P.store(shared)
 local function warn(s) note:SetText("|cffffbd69"..t(s).."|r") end
 if not P.db or not store then return warn("저장소를 확인하세요.|Storage unavailable.") end
 if not store[n] then n=n:match("^%s*(.-)%s*$") end
 if op=="link" or op=="unbind" then
  local id=P.spec()
  if not id then return warn("전문화를 선택한 뒤 다시 시도하세요.|Select a specialization first.") end
  if op=="unbind" and not P.db.bindings[id] then return warn("연결된 프로필이 없습니다.|No profile linked.") end
 end
 if op~="backup" and op~="unbind" then
  if n=="" then return warn("프로필을 선택하거나 이름을 입력하세요.|Select or enter a name.") end
  if op=="save" or op=="import" then
   if store[n] then return warn("이미 저장된 이름입니다. 목록에서 선택하세요.|Name exists. Select it below.") end
  elseif not store[n] then return warn("이 범위에 없습니다. 저장하거나 범위를 바꾸세요.|Save first or change scope.") end
 end
 local result=P.action(op,n,shared,v)
 if not result then
  if op=="delete" then return warn("두 번째 칸에도 같은 이름을 입력하세요.|Repeat the name in field two.") end
  if op=="backup" then return warn("복구할 설정이 없습니다.|No usable backup.") end
  if op=="apply" or op=="link" then return warn("적용 실패. 기본 UI·안전 모드 및 저장값 확인|Check stock mode, safe mode or data.") end
  return warn("이름 중복, 코드 형식 또는 32개 제한 확인|Check duplicate, code or 32-profile limit.")
 end
 if type(result)=="string" then data:SetText(result);data:SetFocus();data:HighlightText()
 elseif op~="backup" and op~="unbind" then
  name:SetText(op=="delete" and "" or (op=="copy" or op=="rename") and v or n)
  data:SetText("");name:ClearFocus()
 end
 note:SetText(op=="link" and t("연결하고 적용했습니다.|Linked and applied.") or op=="unbind" and t("현재 전문화 연결 해제 완료|Current specialization unlinked.") or t("완료|Done"))
 draw()
end
local function build()
	panel=frame("DunningProfilePanel",t("개인 프로필    /    이름 · 새 이름 또는 코드|Personal profiles    /    Name · New name or code"),420,panel)
	scope=C.button(18,-(53),148,"",function() shared=not shared;page=1;name:SetText("");data:SetText("");note:SetText("");draw() end)
	name=input(53);data=input(91)
	
	
	
	local i=0
	for op,label in ("save,새로 저장|Save new;apply,적용|Apply;copy,복사|Copy;rename,이름 변경|Rename;backup,직전 복구|Restore last;export,내보내기|Export;import,가져오기|Import;link,연결+적용|Link + apply;unbind,연결 해제|Unbind;delete,삭제|Delete;"):gmatch("(%w+),([^;]+);") do
		C.button(18+i%5*107,-(134+math.floor(i/5)*34),104,t(label),perform).duKey=op
		i=i+1
	end
	C.label(20,-(212),t("HUD·표시·창 이동·테마 저장. 자동 판매·수리·채팅·게임 설정 제외.|Saves HUD, display, window toggle and theme. No vendor, chat or game changes.").."\n\n"..t("삭제하려면 아래 칸에도 같은 이름을 입력하세요.|To delete, repeat the name in the second field."))
	status=C.label(20,-260,"")
 if status.SetWidth then status:SetWidth(526);status:SetHeight(24) end
 for i=1,4 do picks[i]=C.button(18+(i-1)%2*222,-290-math.floor((i-1)/2)*32,218,"",selectName) end
 C.button(466,-290,40,"<",function() page=page-1;draw() end)
 C.button(510,-290,40,">",function() page=page+1;draw() end)
 listing=C.label(480,-328,"")
 note=C.label(154,-380,"")
 if note.SetWidth then note:SetWidth(396);note:SetHeight(32) end
end
C.listen("ProfilesUI","PLAYER_SPECIALIZATION_CHANGED",function(_,unit)
 if panel and C.host==panel and not A.restricted(unit) and unit=="player" and not A.combat() then draw() end
end)
local function paintCompat()
	for _,r in ipairs(rows) do
		local who=C.overlap(r.key)
		r.btn:SetText(r.label.."   /   "..(who or "-").."    "..(P.db and P.db.prefer[r.key] and "DunningUI" or t("자동 양보|Auto yield")))
	end
end
local function buildCompat()
	compat=frame("DunningCompatPanel",t("애드온 호환성|Compatibility"),400,compat)
	for i,row in ipairs({{"move",t("창 이동|Windows")},{"gryphon",t("행동바|Action bar")},{"vendor",t("판매·수리|Vendor")},{"url",t("채팅 URL|Chat URL")},{"coords",t("좌표|Coordinates")}}) do
		local y=53+(i-1)*39
		local k=row[1]
		local r={key=k,label=row[2]}
		r.btn=C.button(20,-(y),529,"",function()
			if k~="vendor" and P.db then
				P.db.prefer[k]=not P.db.prefer[k];C.refreshOptional();paintCompat()
			end
		end)
		if k=="vendor" and r.btn.Disable then r.btn:Disable() end
		rows[i]=r
	end
	C.label(20,-(261),t("판매·수리는 항상 양보합니다. 외부 애드온을 직접 끄지 않습니다.|Vendor always yields. Other addons are never disabled."))
	C.label(20,-(288),t("Details! / Plater 표시 중복은 직접 점검하세요.|Review overlaps with Details! / Plater manually."))
	local report={}
	for i,id in ipairs({"Details","Plater","Cell","BigWigs","DBM-Core","Grid2"}) do
		report[i]=(i==3 and "\n\n" or "")..id.."  "..(A.loaded(id)==true and "ON" or "-")
	end
	C.label(20,-313,table.concat(report,"    "))
end
function C.closeProfiles()
	if panel then panel:Hide() end
	if compat then compat:Hide() end
end
function C.profileUI(msg)
	C.close();C.closeDashboard();C.closeExport();C.cancelStudio();C.game.close();C.closeProfiles()
	local f
	if msg=="profiles" then
		if not panel or C.host~=panel then build() end
		f=panel;draw()
	else
		if not compat or C.host~=compat then buildCompat() end
		f=compat;paintCompat()
	end
	C.fit(f,590,440)
	f:Show()
end
C.listen("ProfilesUI","PLAYER_REGEN_DISABLED",C.closeProfiles)
