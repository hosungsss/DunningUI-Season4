local C=DunningMinimalT133Bridge
if not C then return end
local A=C.api
local restoreGeneration=0
function C.cancelVerify() restoreGeneration=restoreGeneration+1 end
function C.verifyRestore()
	restoreGeneration=restoreGeneration+1
	local id=restoreGeneration
	local count=0
	local function verify()
		if id~=restoreGeneration or A.combat() then return end
		local cfg=C.state()
		if not (cfg.stock or cfg.safe) then return end
		local ok1,one=pcall(C.restoreCaps)
		local ok2,two=pcall(C.restoreWindows)
		local ok3,three=pcall(C.restoreLook)
  if ok1 and one and ok2 and two and ok3 and three and C.clockStopped() then return end
		count=count+1
		if count<=3 then
			local ok,value=A.call("after",count,verify)
			if ok and not A.restricted(value) and value~=false then return end
		end
		print(C.t("일부 원복 미완료 · /reload 권장|Restore incomplete · /reload recommended"))
	end
	verify()
end
C.listen("Runtime","PLAYER_REGEN_ENABLED",function()
	local cfg=C.state()
	if cfg.stock or cfg.safe then C.verifyRestore() end
end)

C.utilityReady=type(C.restoreCaps)=="function" and type(C.lastURL)=="function" and type(C.resetWindows)=="function"
