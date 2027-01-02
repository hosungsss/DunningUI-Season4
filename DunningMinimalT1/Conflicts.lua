local _,C=...
local A=C.api
local groups={
	party="Cell Grid2",boss="BigWigs DBM-Core",
	move="MoveAny BlizzMove MoveAnything ElvUI",
	gryphon="Bartender4 Dominos ElvUI GW2_UI NDui",
	vendor="Leatrix_Plus EnhanceQoL Scrap ElvUI Dejunk AutoVendor",
	url="Prat-3.0 WIM ElvUI",
	coords="MapCoords TomTom"
}
function C.overlap(key)
	if not groups[key] then return end
	for id in groups[key]:gmatch("%S+") do
		local on=A.loaded(id)
  if A.restricted(on) or on==nil then return "?" end
  if on~=false then return id end
	end
end
function C.conflict(key)
 if key=="repair" or key=="sell" then
  if not C.vendorBlock and not C.options("shared") then return "?" end
  return C.vendorBlock(key,C.vendorPeers()) end
	local db=C.profiles.db
	if key~="vendor" and db and type(db.prefer)=="table" and db.prefer[key]==true then return end
	return C.overlap(key)
end
A.groups=groups
