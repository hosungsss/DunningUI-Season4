local C=DunningMinimalT133Bridge
if not C then return end
local A,t=C.api,C.t
local palette=C.palette
local window,selection
function C.dismiss() if window then window:Hide() end end

local attempts=0
local function build()
	local f=window
	if not f then
		if attempts>=3 then error("setup reload required") end
		attempts=attempts+1
		local id=attempts==1 and "DunningWelcome" or "DunningWelcome"..attempts
		f=C.dialog(id,460,252)

	end
	C.mount(f,nil,460)
	
	C.label(0,-21,"DUNNING UI   /   SEASON 4     3.4",nil,"TOP")
	C.label(0,-53,t("테마를 선택하세요. 기존 기능 설정은 유지됩니다.|Choose a theme. Feature settings stay unchanged."),nil,"TOP")
	
	local selected=C.label(0,-120,"",nil,"TOP")
	local function selectTheme(id)
		selection=id;selected:SetText(palette[id][8]..palette[id][9].."|r   /dmin")
	end
	for i,id in ipairs({"heritage","modern","minimal"}) do
		C.button(18+(i-1)*143,-79,138,palette[id][9],function() selectTheme(id) end)
	end
	C.label(0,-153,t("자동 판매와 수리는 /dmin 메뉴에서 직접 설정하세요.|Configure sales and repairs manually in /dmin."),nil,"TOP")
	C.button(18,-194,206,t("건너뛰기|Skip"),C.dismiss)
	C.button(234,-194,206,t("적용 후 설정 열기|Apply and open settings"),function()
		C.setTheme(selection);C.dismiss();C.command("")
	end)
	f.selectTheme=selectTheme
	f:SetScript("OnHide",function() C.release(f);C.finishWelcome() end)
	window=f
end
function C.showSetup()
	if A.combat() then return end
	C.close();C.closeDashboard();C.closeExport();C.cancelStudio()
	if not window or C.host~=window then build() end
	C.fit(window,480,270)
	window.selectTheme(C.themeName():lower());window:Show()
end
