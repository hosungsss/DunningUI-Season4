local _,C=...
-- Only use sanitized values already sampled by the HUD.
local slow,high,low,skip=false,0,0,false
local enabled=true
function C.autoEnabled() return enabled end
local phase=0
local lastFPS,lastMS

function C.resetLoad(setting)
 if type(setting)=="boolean" then enabled=setting end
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
function C.sampleLoad(v,cfg)
	if not enabled then return false end
	if low==3 and C.fighting and (C.minFPS or not v.fps) and lastFPS==v.fps and lastMS==v.latency and not C.memoryAlert then phase=(phase+1)%2;skip=phase~=0;return skip end
 lastFPS,lastMS=v.fps,v.latency
 local fps,ms=tonumber(lastFPS),tonumber(lastMS)
	if C.fighting and fps and (not C.minFPS or fps<C.minFPS) then C.minFPS=fps end
 if (cfg.fps and not fps) or (cfg.latency and not ms) or not (fps or ms) then
		C.resetLoad();return false
	end

	if (fps and fps<35) or (ms and ms>=150) then
		low=0;if high<2 then high=high+1 end
		if high==2 and not slow then slow=true;C.trace("HUD","LIGHT") end
	elseif (not fps or fps>=45) and (not ms or ms<=110) then
		high=0
		if low<3 then low=low+1;if low==3 and slow then slow=false;C.trace("HUD","NORMAL") end end
	else high=0;low=0 end
	local scene=not C.fighting and C.scene()
 local heavy=not scene or scene=="RAID" or scene=="KEY"
 local rate=(slow or C.memoryAlert) and (heavy and 3 or 2) or (heavy or scene=="REST" or scene=="PARTY") and 2 or 1
	phase=(phase+1)%rate;skip=phase~=0
	return skip
end
function C.deferMap() return skip end
