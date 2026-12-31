local _,C=...
local A=C.api
local isolated={}
local log,cursor,repeats={},0,1
function C.trace(name,reason)
	local msg=name.." / "..reason
	if log[cursor]==msg then repeats=math.min(999999,repeats+1);return end
	if repeats>1 then log[cursor]=log[cursor].." x"..repeats end
	repeats=1;cursor=cursor%12+1;log[cursor]=msg
end
function C.latest() return repeats>1 and log[cursor].." x"..repeats or log[cursor] or "-" end
function C.log()
	for i=1,#log do print(i,i==1 and C.latest() or log[(cursor-i)%12+1]) end
end
local protect,scene=false,"FIELD"
local function instance()
	local ok,inside,kind=A.call("instance")
	if ok and not A.restricted(inside) and inside==true and not A.restricted(kind) then
		if kind=="raid" then return 6,"RAID"
		elseif kind=="arena" or kind=="pvp" then return 7,"PVP"
		elseif kind=="party" then
			local found,v=A.call("challenge")
			if found and not A.restricted(v) and v==true then return 5,"KEY" end
			return 3,"PARTY"
		end
	end
end
C.instance=instance
local function context()
 if C.fighting then return end
	local _,area=instance()
	if not area then
		local ok,v=A.call("rest")
		area=ok and not A.restricted(v) and v==true and "REST" or "FIELD"
	end
	scene=area
end
function C.scene() return scene end
function C.isolate(m)
	m.attempt,m.good,m.waiting=nil,nil,nil
	if isolated[m[1]] then return end
	C.incident(m[1],"ISOLATED");isolated[m[1]]=true;C.trace(m[1],"ISOLATED");C.note("ISOLATED")
	if isolated.Display and isolated.Coordinates then protect=true end
end
function C.clearIsolation(name)
	isolated[name]=nil;protect=isolated.Display and isolated.Coordinates
end
function C.protect()
	if not protect or A.combat() then return end
	protect=false
	local cfg=C.state()
	if not cfg.safe and not cfg.stock then
		C.note("SAFETY");C.change("safe")
		print(C.t("두 표시 모듈 격리. 안전 모드 /dmin diag|Both displays isolated. Safe mode /dmin diag"))
	end
end
function C.coreState(k)
	if isolated[k] then return "ISOLATED" end
	local _,m=C.registered(k)
	return C.retryState(k) or (m and m.suspended and k=="Coordinates" and C.conflict("coords") and "YIELD") or (m and m.attempt and "VERIFY" or nil)
end
for _,event in ipairs({"PLAYER_LOGIN","ZONE_CHANGED_NEW_AREA","PLAYER_ENTERING_WORLD","CHALLENGE_MODE_START","CHALLENGE_MODE_COMPLETED","PLAYER_REGEN_ENABLED","PLAYER_UPDATE_RESTING"}) do
	C.listen("Context",event,context)
end
