local C=DunningMinimalT133Bridge
if not C then return end
local U=C.ui
local G,A,t=C.game,C.api,C.t
local panel,search,mode,notice,pageText,auto,review,apply
local rows,presets
local offset=0
local chosen,favorite,recentButton
local selected,minus,plus,restore
local advanced,preview,query,page=false,false,"",1
local confirm,release=false,nil
local size=7
local favOnly,history=false,false
local function prefs()
	local db=C.profiles.db
	if not db then return {} end
	if type(db.stars)~="table" then db.stars={} end
	return db.stars
end
local function value(d,v)
	if v==nil then return "-" end
	if #d.values==2 then return v==1 and "ON" or "OFF" end
	if d.key:find("Volume") then return string.format("%.0f%%",100*v) end
	return string.format("%g",v)
end
local function normalized(s) return s:match("^%s*(.-)%s*$"):lower() end
local function reset()
	confirm=false;release=nil;chosen=nil
end
local filter
function C.releaseRows(owner)
	if owner~=panel or not rows then return end
	rows,presets,filter,selected,U.showTip=nil,nil,nil,nil,nil
	query=""
end
local click
-- Row slots: y, button, setting, blocked reason, saved value.
local function focus(row)
	if C.host~=panel or not row or not row[3] or history or A.combat() then return end
	selected=row
	local k=row[3].key
	local why,r=row[4],row[5]
	for i=1,3 do
  local button=i==1 and minus or i==2 and plus or restore
  button:ClearAllPoints()
  button:SetPoint("TOPLEFT",panel,"TOPLEFT",i==1 and 483 or i==2 and 522 or 564,-row[1]-1)
  button:SetShown((i<3 and not why) or (i==3 and r~=nil))
 end
 restore:SetText(r and (why and (release==k and t("확인|Confirm") or t("현재값 유지|Keep current")) or t("복원|Restore")) or "")
end
local function draw(msg)
	if not rows or not panel or C.host~=panel or A.combat() then return end
	for i=#filter,1,-1 do filter[i]=nil end
	local stars=prefs()
	for i,b in ipairs(presets) do U.accent(b,i+offset==chosen) end
	U.accent(mode,not advanced);U.accent(favorite,favOnly);U.accent(recentButton,history)
	U.accent(apply,true);U.accent(review,preview)
	local recent=C.profiles.db and C.profiles.db.recent
	if history and type(recent)=="table" then
		for j=1,math.min(#recent,12) do
			local event=recent[j]
			if type(event)=="table" and G.by[event.key] and type(event.before)=="number" and type(event.after)=="number" then filter[#filter+1]=event end
		end
	end
	if not history then for _,d in ipairs(G.list) do
		if (preview and G.draft[d.key]) or (not preview and (not favOnly or stars[d.key]) and (advanced or d.basic or query~="" or favOnly) and G.find(d,query)) then
			filter[#filter+1]=d
		end
	end
	end
	local pages=math.max(1,math.ceil(#filter/size))
	page=math.min(math.max(1,page),pages)
	pageText:SetText("DUNNING   /   "..t("게임 설정|Game settings").."   4.4.2     "..page.." / "..pages)
	mode:SetText(advanced and t("고급|Advanced") or t("기본|Basic"))
	auto:SetText(t("던전 그림자 자동 |Instance shadows ")..(G.armed() and "ON" or "OFF"))
	review:SetText(preview and t("전체 보기|Show all") or t("변경 보기|Review"))
	local count=0
	for _ in pairs(G.draft) do count=count+1 end
	apply:SetText((confirm and t("확정|Confirm") or t("적용|Apply")).." ("..count..")")
	for i,row in ipairs(rows) do
		local d=filter[(page-1)*size+i]
		local entry=history and d
		if entry then d=G.by[entry.key] end
		row[3],row[4],row[5]=d,nil,nil;row[2]:SetShown(d~=nil)

		if d then
			local k=d.key
			local now,why,db,r=G.read(k)
			row[4],row[5]=why,r
			local p=G.draft[k]
			local val=entry and (value(d,entry.before).." > "..value(d,entry.after)) or why or (value(d,now)..(p and "  >  |cffffcc66"..value(d,p.to).."|r" or ""))
			row[2]:SetText((stars[k] and "|cffffcc66*|r " or "* ")..C.color()..d.group.."|r   "..d.label.."    "..val)
		end
	end
	minus:Hide();plus:Hide();restore:Hide()
	focus(selected and selected[3] and selected or rows[1])
	notice:SetText(t("던전 그림자 자동은 이번 접속에만 적용됩니다. 경량 모드에서 품질 1로 낮추고 종료 시 복원합니다.|Session opt-in lowers instance shadows to 1 in LIGHT. Restores on exit.").."\n\n"..t("프리셋은 미적용 목록을 교체합니다. 계정 공통 설정은 다른 캐릭터에도 반영될 수 있습니다.|Presets replace pending edits. Shared settings can affect other characters.").."\n\n|cff58f2cf"..(msg or (t("추천  |Suggested  ")..G.profiles[G.recommend()].label.."    /    "..C.autoStatus().."    "..t("변경은 확정 후 반영됩니다.|Review and confirm to save."))).."|r")
end
click=function(row,delta)
	if not row or not row[3] or history then return end
	local k=row[3].key
	local now,why,_,r=G.read(k)
	if delta==0 and why and r then
		if release==k then G.release(k);reset();draw();return end
		reset();release=k;draw(t("다시 누르면 기존 백업을 버리고 외부 변경을 유지합니다.|Click again to discard this backup and keep the external change."));return
	end
	reset()
	if why then draw(why);return end
	if delta==0 then G.stage(k,nil,true)
	else
		local v=G.draft[k] and G.draft[k].to or now
		local choices=row[3].values
		if delta>0 then
			for _,n in ipairs(choices) do if n>v+.00001 then G.stage(k,n);break end end
		else
			for i=#choices,1,-1 do if choices[i]<v-.00001 then G.stage(k,choices[i]);break end end
		end
	end
	draw()
end
function G.close()
	G.clear()
	reset()
	if panel and panel:IsShown() then panel:Hide();U.release(panel);if rows then G.trim() end end
end
local function native(button)
	local edit=button.duKey
	if next(G.draft) then draw(t("먼저 변경을 적용하거나 취소하세요.|Apply or discard changes first."));return end
	G.close()
	local ok,result
	if edit then
		if not A.restricted(EditModeManagerFrame) and EditModeManagerFrame then ok,result=A.call("showPanel",EditModeManagerFrame) end
	else ok,result=A.call("settings") end
	if not ok or A.restricted(result) or result==false then print(t("ESC 메뉴에서 열어 주세요.|Open from the Escape menu.")) end
end

function G.search(s)
	if A.restricted(s) or type(s)~="string" then return end
	G.open()
	if panel and panel:IsShown() then search:SetText(s);query=normalized(s);preview=false;history=false;favOnly=false;page=1;reset();draw() end
end
function G.open()
	if A.combat() then return end
	if panel and panel:IsShown() then draw();return end
	local inactive,_,side,advancedSetting=C.state(true)
	if inactive then print("DunningUI: stock / safe");return end
	U.leaveEditors()
	if not panel or C.host~=panel then do
	local f=panel
	if not f then
  f=U.dialog("DunningGamePanel",702,585)

	end
	U.mount(f)
 rows,presets,filter={},{},{}
	local function switch(b)
  if b.duTip then
		local r=b.duTip
		if not r[3] then return end
			focus(r)
			local stars=prefs()
			stars[r[3].key]=not stars[r[3].key];reset();draw()
	 return end
  if b.duKey=="preset" then
		local n=b==presets[1] and offset+1 or b==presets[2] and offset+2 or 0
		reset();history=false;favOnly=false;preview=true;page=1
		chosen=n
		local skipped=G.prepare(n)
		draw((n==0 and t("전체 원복|Restore all") or G.profiles[n].label)..t("   제외 항목 |   Skipped ")..skipped)
	 return end
  if b==auto then
   reset()
		if not G.arm() then draw(t("HUD·최적화와 그림자 원복 상태를 확인하세요.|Check HUD, optimization and shadow backup."));return end
		draw()
   return
  end
  if b.duKey=="next" then
   offset=(offset+2)%8
		b:SetText((1+offset/2).." / 4   >")
		for j,p in ipairs(presets) do p:SetText(G.profiles[offset+j].label);U.accent(p,offset+j==chosen) end
   return
  end
  if b.duKey=="back" then
   G.close();C.command("")
   return
  end
  if b.duKey=="discard" then
   reset();G.clear();preview=false;draw()
   return
  end
  if b==apply then
   if not next(G.draft) then draw(t("변경할 항목이 없습니다.|No pending changes."));return end
		if not confirm then
			release=nil;confirm=true;history=false;favOnly=false;preview=true;page=1;draw(t("모든 페이지의 변경을 확인한 후 확정하세요.|Review all pages before confirming."));return
		end
		reset();preview=false;page=1
		local ok=G.manual()
		draw(ok and t("설정값을 확인했습니다. 일부 항목은 재접속이 필요합니다.|Verified. Some options may need a relog.") or t("적용 중단. 외부 변경, 자동 그림자 및 백업 상태를 확인하세요.|Stopped. Check conflicts, automatic shadows and backups."))
   return
  end
  if b==minus or b==plus or b==restore then return click(selected,b==minus and -1 or b==plus and 1 or 0) end
  if type(b.duKey)=="number" then page=page+b.duKey;draw();return end
		history=b==recentButton and not history
		favOnly=b==favorite and not favOnly
		if b==mode then advanced=not advanced end
		preview=b==review and not preview
		page=1;reset()
		draw(history and t("최근 변경 12건|Last 12 changes") or favOnly and t("즐겨찾기|Favorites") or nil)
	end
	favorite=U.button(340,-10,150,t("즐겨찾기|Favorites"),switch)
	recentButton=U.button(496,-10,145,t("최근 변경|Recent"),switch)
	pageText=U.label(18,-18)
	U.button(656,-10,30,"X",G.close)
	U.label(18,-55,t("검색|Search"))
	search=U.input(78,-47,220,45)
	search:SetScript("OnEscapePressed",U.blur)
	search:SetScript("OnEnterPressed",function(e) U.blur(e);reset();draw() end)
	local function onSearch()
		local s=search:GetText()
		if A.restricted(s) or type(s)~="string" then return end
		history=false;favOnly=false;query=normalized(s);preview=false;page=1;reset();draw()
	end
 search:SetScript("OnTextChanged",function()
  if not A.combat() and not pcall(onSearch) then G.close();print("DunningUI: /dmin check") end
 end)
 mode=U.button(309,-47,91,"",switch)
	U.button(405,-47,140,t("블리자드 설정|WoW settings"),native)
	U.button(550,-47,134,t("편집 모드|Edit Mode"),native).duKey=true
	offset=0
	for i=1,2 do
		presets[i]=U.button(17+(i-1)*256,-87,250,G.profiles[i].label,switch)
  presets[i].duKey="preset"
	end
	U.button(530,-87,154,"1 / 4   >",switch).duKey="next"

	minus=U.button(483,-126,36,"-",switch)
	plus=U.button(522,-126,36,"+",switch)
	restore=U.button(564,-126,119,"",switch)
	local function hover(line)
		local r=line.duTip
		if not r[3] or A.combat() then return end
				focus(r)
				if not GameTooltip then return end
				local rec=G.profiles[G.recommend()]
				local v=rec.data[r[3].key]
				GameTooltip:SetOwner(line,"ANCHOR_RIGHT")
				GameTooltip:SetText(r[3].label)
				GameTooltip:AddLine(r[3].key)
				GameTooltip:AddLine(rec.label.."  "..(v and value(r[3],v) or t("현재값 유지|Keep current")))
				GameTooltip:Show()
	end
	local function leave() if GameTooltip then GameTooltip:Hide() end end
	for i=1,size do
		local r={125+(i-1)*38,false,false,false,false}
		rows[i]=r
		local line=U.button(17,-r[1]-1,458,"",switch)
		r[2]=line;line.duTip=r
		line:EnableMouse(true);U.showTip=hover
  if not line.duFace then line:SetScript("OnEnter",hover);line:SetScript("OnLeave",leave) end
	end

	U.button(18,-396,74,"<",switch).duKey=-1

	U.button(99,-396,74,">",switch).duKey=1
	review=U.button(185,-396,123,"",switch)
	U.button(315,-396,142,t("전체 원복 검토|Review restore"),switch).duKey="preset"
	auto=U.button(465,-396,219,"",switch)
	notice=U.label(20,-439,"","GameFontHighlightSmall")
	if notice.SetWidth then notice:SetWidth(656) end
	if notice.SetJustifyV then notice:SetJustifyV("TOP") end
	U.button(18,-535,147,t("메뉴로|Back"),switch).duKey="back"
	U.button(177,-535,147,t("변경 취소|Discard"),switch).duKey="discard"
	U.label(337,-543,t("Enter로 새로고침|Enter to refresh"),"GameFontHighlightSmall")
	apply=U.button(495,-535,188,"",switch)
	f:SetScript("OnHide",function() G.clear();reset();search:ClearFocus();U.release(f);G.trim() end)
	panel=f
end end
	U.fit(panel,722,605)
	history=false;favOnly=false;advanced=advancedSetting;preview=false;page=1;query="";reset();G.clear()
	search:SetText("");draw();panel:Show()
end

C.gameReady=not not (C.game.open and C.game.close and C.game.armed and C.game.stop and C.game.sync)

C.listen("Game","PLAYER_REGEN_DISABLED",G.close)
