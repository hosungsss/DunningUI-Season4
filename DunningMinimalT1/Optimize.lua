local _,C=...
-- Only use sanitized values already sampled by the HUD.
local slow,high,low,skip=false,0,0,false
local enabled=true
function C.autoEnabled() return enabled end
local phase=0

function C.resetLoad()
	phase=0
	slow,high,low,skip=false,0,0,false
end

function C.autoStatus()
	if not enabled then return "OFF" end
	return (slow or C.memoryAlert) and "LIGHT" or "AUTO"
end
function C.initLoad()
	local p=DunningMinimalT1Prefs
	enabled=not (type(p)=="table" and p.version==1 and p.optimize==false)
end
function C.optimize(arg)
	if arg=="status" then print("DunningUI",C.autoStatus());return end
	if C.api.combat() then print(C.t("전투 종료 후 변경하세요.|Change after combat."));return end
	if arg=="" then enabled=not enabled
	elseif arg=="on" or arg=="off" then enabled=arg=="on"
	else print("/dmin optimize [on|off|status]");return end
	C.resetLoad()
	if not enabled then C.game.stop() end
	local p=DunningMinimalT1Prefs
	if type(p)=="table" and p.version==1 then p.optimize=enabled end
	if C.loadButton then C.loadButton() end
	print("DunningUI",C.autoStatus())
end
function C.sampleLoad(v,cfg)
	if not enabled then return false end
	local fps=tonumber(v.fps)
	local ms=tonumber(v.latency)
	if (cfg.fps and not fps) or (cfg.latency and not ms) or not (fps or ms) then
		C.resetLoad();return false
	end
	local scene=C.scene()
	if (fps and fps<35) or (ms and ms>=150) then
		low=0;if high<2 then high=high+1 end
		if high==2 then slow=true end
	elseif (not fps or fps>=45) and (not ms or ms<=110) then
		high=0
		if low<3 then low=low+1;if low==3 then slow=false end end
	else high=0;low=0 end
	local group=scene=="RAID" or scene=="KEY"
	local rate=1
	if slow or C.memoryAlert then rate=group and 3 or 2
	elseif C.fighting or group or scene=="REST" or scene=="PARTY" then rate=2 end
	phase=(phase+1)%rate;skip=phase~=0
	return skip
end
function C.deferMap() return skip end
