local C=DunningMinimalT133Bridge
if not C then return end
local U=C.ui
local A,t=C.api,C.t
local palette=U.palette
local window,selection
function C.dismiss() if window then window:Hide() end end

function C.showSetup()
	if A.combat() then return end
	U.leaveEditors()
	if not window or C.host~=window then
	local f=window
	if not f then
  f=U.dialog("DunningWelcome",460,252)

	end
	U.mount(f)
	
	U.label(0,-21,"DUNNING UI   /   SEASON 4     4.3.0",nil,"TOP")
	U.label(0,-53,t("테마를 선택하세요. 기존 기능 설정은 유지됩니다.|Choose a theme. Feature settings stay unchanged."),nil,"TOP")
	
	local selected=U.label(0,-120,"",nil,"TOP")
	local function selectTheme(id)
  if type(id)=="table" or type(id)=="userdata" then
   id=id.duKey
   if not id then C.setTheme(selection);C.dismiss();C.command("");return end
  end
		selection=id;selected:SetText(palette[id][8]..palette[id][9].."|r   /dmin")
	end
	for i,id in ipairs({"heritage","modern","minimal"}) do
		U.button(18+(i-1)*143,-79,138,palette[id][9],selectTheme).duKey=id
	end
	U.label(0,-153,t("자동 판매와 수리는 /dmin 메뉴에서 직접 설정하세요.|Configure sales and repairs manually in /dmin."),nil,"TOP")
	U.button(18,-194,206,t("건너뛰기|Skip"),C.dismiss)
	U.button(234,-194,206,t("적용 후 설정 열기|Apply and open settings"),selectTheme)
	f.selectTheme=selectTheme
	f:SetScript("OnHide",function() U.release(f);C.finishWelcome() end)
	window=f
 end
	U.fit(window,480,270)
	window.selectTheme(C.themeName():lower());window:Show()
end
