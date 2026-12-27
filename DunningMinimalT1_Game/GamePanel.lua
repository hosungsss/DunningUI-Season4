local C=DunningMinimalT133Bridge
if not C then return end
local G,A,t=C.game,C.api,C.t
local panel,search,mode,notice,pageText,auto,review,apply
local rows,presets={},{}
local offset=0
local chosen,favorite,recentButton
local selected,minus,plus,restore
local advanced,preview,query,page=false,false,"",1
local confirm,release,tries=false,nil,0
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
local filter={}
function C.releaseRows(owner)
	if owner~=panel then return end
	for i=#filter,1,-1 do filter[i]=nil end
	for i=1,#presets do presets[i]=nil end
	selected=nil
	for i=1,size do rows[i]=nil end
	query=""
end
local click
local function focus(row)
	if C.host~=panel or not row or not row.def or history or A.combat() then return end
	selected=row
	local k=row.def.key
	local why,r=row.why,row.saved
	local function move(button,x,show)
		button:ClearAllPoints();button:SetPoint("TOPLEFT",panel,"TOPLEFT",x,-row.dy-1)
		button:SetShown(show)
	end
	move(minus,483,not why);move(plus,522,not why);move(restore,564,r~=nil)
	restore:SetText(r and (why and (release==k and t("확인|Confirm") or t("현재값 유지|Keep current")) or t("복원|Restore")) or "")
end
local function draw(msg)
	if not panel or C.host~=panel or A.combat() then return end
	for i=#filter,1,-1 do filter[i]=nil end
	local stars=prefs()
	for i,b in ipairs(presets) do C.accent(b,i+offset==chosen) end
	C.accent(mode,not advanced);C.accent(favorite,favOnly);C.accent(recentButton,history)
	C.accent(apply,true);C.accent(review,preview)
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
	pageText:SetText("DUNNING   /   "..t("게임 설정|Game settings").."   3.5     "..page.." / "..pages)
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
		row.def=d;row.star:SetShown(d~=nil)
		
		if d then
			local k=d.key
			local now,why,db,r=G.read(k)
			row.why,row.saved=why,r
			local p=G.draft[k]
			local val=entry and (value(d,entry.before).." > "..value(d,entry.after)) or why or (value(d,now)..(p and "  >  |cffffcc66"..value(d,p.to).."|r" or ""))
			row.star:SetText((stars[k] and "|cffffcc66*|r " or "* ")..C.color()..d.group.."|r   "..d.label.."    "..val)
		end
	end
	minus:Hide();plus:Hide();restore:Hide()
	focus(selected and selected.def and selected or rows[1])
	notice:SetText(t("던전 그림자 자동은 이번 접속에만 적용됩니다. 경량 모드에서 품질 1로 낮추고 종료 시 복원합니다.|Session opt-in lowers instance shadows to 1 in LIGHT. Restores on exit.").."\n\n"..t("프리셋은 미적용 목록을 교체합니다. 계정 공통 설정은 다른 캐릭터에도 반영될 수 있습니다.|Presets replace pending edits. Shared settings can affect other characters.").."\n\n|cff58f2cf"..(msg or (t("추천  |Suggested  ")..G.profiles[G.recommend()].label.."    /    "..C.autoStatus().."    "..t("변경은 확정 후 반영됩니다.|Review and confirm to save."))).."|r")
end
click=function(row,delta)
	if not row or not row.def or history then return end
	local k=row.def.key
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
		local choices=row.def.values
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
	if panel and panel:IsShown() then panel:Hide();C.release(panel);G.trim() end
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
local function build()
	local f=panel
	if not f then
	tries=tries+1
	if tries>3 then error("reload required") end
	local name="DunningGamePanel"..tries
	f=C.dialog(name,702,585)

	end
	C.mount(f,nil,702)
	local function protect(fn)
		return function()
			if A.combat() then return end
			if not pcall(fn) then G.close();print("DunningUI: /dmin check") end
		end
	end
	local function switch(b)
		history=b==recentButton and not history
		favOnly=b==favorite and not favOnly
		if b==mode then advanced=not advanced end
		preview=b==review and not preview
		page=1;reset()
		draw(history and t("최근 변경 12건|Last 12 changes") or favOnly and t("즐겨찾기|Favorites") or nil)
	end
	favorite=C.button(340,-10,150,t("즐겨찾기|Favorites"),switch)
	recentButton=C.button(496,-10,145,t("최근 변경|Recent"),switch)
	pageText=C.label(18,-18)
	C.button(656,-10,30,"X",G.close)
	C.label(18,-55,t("검색|Search"))
	search=C.input(78,-47,220,45)
	search:SetScript("OnEscapePressed",C.blur)
	search:SetScript("OnEnterPressed",function(e) C.blur(e);reset();draw() end)
	search:SetScript("OnTextChanged",protect(function()
		local s=search:GetText()
		if A.restricted(s) or type(s)~="string" then return end
		history=false;favOnly=false;query=normalized(s);preview=false;page=1;reset();draw()
	end))
	mode=C.button(309,-47,91,"",switch)
	C.button(405,-47,140,t("블리자드 설정|WoW settings"),native)
	C.button(550,-47,134,t("편집 모드|Edit Mode"),native).duKey=true
	local function prepare(b)
		local n=b==presets[1] and offset+1 or b==presets[2] and offset+2 or 0
		reset();history=false;favOnly=false;preview=true;page=1
		chosen=n
		local skipped=G.prepare(n)
		draw((n==0 and t("전체 원복|Restore all") or G.profiles[n].label)..t("   제외 항목 |   Skipped ")..skipped)
	end
	offset=0
	for i=1,2 do
		presets[i]=C.button(17+(i-1)*256,-87,250,G.profiles[i].label,prepare)
	end
	C.button(530,-87,154,"1 / 4   >",function(b)
		offset=(offset+2)%8
		b:SetText((1+offset/2).." / 4   >")
		for j,p in ipairs(presets) do p:SetText(G.profiles[offset+j].label);C.accent(p,offset+j==chosen) end
	end)
	local function adjust(button) click(selected,button==minus and -1 or button==plus and 1 or 0) end
	minus=C.button(483,-126,36,"-",adjust)
	plus=C.button(522,-126,36,"+",adjust)
	restore=C.button(564,-126,119,"",adjust)
	local function star(line)
		local r=line.duTip
		if not r.def then return end
			focus(r)
			local stars=prefs()
			stars[r.def.key]=not stars[r.def.key];reset();draw()
	end
	local function hover(line)
		local r=line.duTip
		if not r.def or A.combat() then return end
				focus(r)
				if not GameTooltip then return end
				local rec=G.profiles[G.recommend()]
				local v=rec.data[r.def.key]
				GameTooltip:SetOwner(line,"ANCHOR_RIGHT")
				GameTooltip:SetText(r.def.label)
				GameTooltip:AddLine(r.def.key)
				GameTooltip:AddLine(rec.label.."  "..(v and value(r.def,v) or t("현재값 유지|Keep current")))
				GameTooltip:Show()
	end
	local function leave() if GameTooltip then GameTooltip:Hide() end end
	for i=1,size do
		local r={dy=125+(i-1)*38}
		rows[i]=r
		local line=C.button(17,-r.dy-1,458,"",star)
		r.star=line;line.duTip=r
		line:EnableMouse(true);line:SetScript("OnEnter",hover);line:SetScript("OnLeave",leave)
	end
	local function turn(b) page=page+b.duKey;draw() end
	C.button(18,-396,74,"<",turn).duKey=-1
	
	C.button(99,-396,74,">",turn).duKey=1
	review=C.button(185,-396,123,"",switch)
	C.button(315,-396,142,t("전체 원복 검토|Review restore"),prepare)
	auto=C.button(465,-396,219,"",function()
		reset()
		if not G.arm() then draw(t("HUD·최적화와 그림자 원복 상태를 확인하세요.|Check HUD, optimization and shadow backup."));return end
		draw()
	end)
	notice=C.label(20,-439,"","GameFontHighlightSmall")
	if notice.SetWidth then notice:SetWidth(656) end
	if notice.SetJustifyV then notice:SetJustifyV("TOP") end
	C.button(18,-535,147,t("메뉴로|Back"),function() G.close();C.command("") end)
	C.button(177,-535,147,t("변경 취소|Discard"),function() reset();G.clear();preview=false;draw() end)
	C.label(337,-543,t("Enter로 새로고침|Enter to refresh"),"GameFontHighlightSmall")
	apply=C.button(495,-535,188,"",function()
		if not next(G.draft) then draw(t("변경할 항목이 없습니다.|No pending changes."));return end
		if not confirm then
			release=nil;confirm=true;history=false;favOnly=false;preview=true;page=1;draw(t("모든 페이지의 변경을 확인한 후 확정하세요.|Review all pages before confirming."));return
		end
		reset();preview=false;page=1
		local ok=G.manual()
		draw(ok and t("설정값을 확인했습니다. 일부 항목은 재접속이 필요합니다.|Verified. Some options may need a relog.") or t("적용 중단. 외부 변경, 자동 그림자 및 백업 상태를 확인하세요.|Stopped. Check conflicts, automatic shadows and backups."))
	end)
	f:SetScript("OnHide",function() G.clear();reset();search:ClearFocus();C.release(f);G.trim() end)
	panel=f
end
function G.search(s)
	if A.restricted(s) or type(s)~="string" then return end
	G.open()
	if panel and panel:IsShown() then search:SetText(s);query=normalized(s);preview=false;history=false;favOnly=false;page=1;reset();draw() end
end
function G.open()
	if A.combat() then return end
	if panel and panel:IsShown() then draw();return end
	local cfg=C.state()
	if cfg.safe or cfg.stock then print("DunningUI: stock / safe");return end
	C.close();C.closeDashboard();C.closeExport();C.cancelStudio()
	if not panel or C.host~=panel then build() end
	C.fit(panel,722,605)
	history=false;favOnly=false;advanced=cfg.advanced;preview=false;page=1;query="";reset();G.clear()
	search:SetText("");draw();panel:Show()
end

C.gameReady=not not (C.game.open and C.game.close and C.game.armed and C.game.stop and C.game.sync)
