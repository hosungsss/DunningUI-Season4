local _,C=...
local A=C.api
local P={}
C.profiles=P
local function init()
	if DunningProfiles24T1==nil then DunningProfiles24T1={version=1,profiles={}} end
	if DunningLocal24T1==nil then DunningLocal24T1={version=1,profiles={},bindings={},prefer={}} end
	local a,b=DunningProfiles24T1,DunningLocal24T1
	if type(a)=="table" and a.version==1 and type(a.profiles)=="table" then
		P.account=a.profiles
		if type(a.ids)~="table" then a.ids={} end
		if type(a.seq)~="number" or a.seq<0 or a.seq>=9007199254740990 then a.seq=0 end
		for name in pairs(P.account) do
			local n=a.ids[name]
			if type(n)=="number" and n>0 and n<9007199254740990 then a.seq=math.max(a.seq,n) else a.ids[name]=nil end
		end
		for name in pairs(P.account) do
			if not a.ids[name] then a.seq=a.seq+1;a.ids[name]=a.seq end
		end
	end
	if type(b)=="table" and b.version==1 and type(b.profiles)=="table" and type(b.bindings)=="table" and type(b.prefer)=="table" then
		P.db=b
		for _,link in pairs(b.bindings) do
			if P.account and type(link)=="table" and link.shared==true and not link.uid and type(link.name)=="string" then link.uid=a.ids[link.name] end
		end
	end
end
setmetatable(P,{__index=function(_,key)
	if key=="action" or key=="capture" or key=="store" or key=="apply" then
		if C.options("shared") then return rawget(P,key) end
		return function() return false end
	end
end})
local pending
local function switch(event,unit)
	if event=="PLAYER_SPECIALIZATION_CHANGED" and (A.restricted(unit) or unit~="player") then return end
	if event=="PLAYER_REGEN_ENABLED" and not pending then return end
	if not P.db or not next(P.db.bindings) then pending=nil;return end
	if A.combat() then pending=true;return end
	pending=nil
	if C.options("shared") then C.switchSpec() else pending=true end
end
C.initProfiles=init
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_SPECIALIZATION_CHANGED","PLAYER_REGEN_ENABLED"}) do
	C.listen("Profiles",event,switch)
end
