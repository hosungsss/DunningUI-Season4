local _,C=...
-- The first six schema entries belong to versions 1 and 2.
local store
local codes="MISSING ERROR INVALID RESTRICTED Display Menu ROLLBACK REPAIR MIGRATE RESTART CANCEL Vendor Coordinates Windows Gryphons Links Bags RECOVERED ISOLATED LAYOUT BLOCKED SAFETY REBIND BUILD"
local function count(n)
	if type(n)=="number" and n>=0 and n<=999999 then return math.floor(n) end
	return 0
end
function C.historyInit()
	local old=DunningMinimalT1History
	if type(old)~="table" then old={} end
	if old.version~=nil and old.version~=1 then return false end
	store={version=1,good=old.good,older=old.older}
	if type(old.ram431)=="table" then
  local a={}
  for i=1,10 do
   local v=old.ram431[i]
   if type(v)=="string" and #v<=90 and v:match("^%d+/%d+%.%d/%d+%.%d/%d+/%d+/%d+$") then a[#a+1]=v end
  end
  store.ram431=a
 end
 C.api.baseline(old.paths,store)
	for k in codes:gmatch("%S+") do
		local n=count(old[k]);if n>0 then store[k]=n end
	end
	setmetatable(store,{__index=function(_,key)
		for k in codes:gmatch("%S+") do if key==k then return 0 end end
	end})
	DunningMinimalT1History=store
	return true
end
function C.note(k)
	if store then store[k]=math.min(999999,count(store[k])+1) end
end
C.codes=codes
local function valid(src,defaults)
	if type(src)~="table" or (src.version~=1 and src.version~=2 and src.version~=3) then return false end
	for i,k in ipairs(defaults) do
		-- v4.0.0 wrote the first fourteen fields. New fields default to off.
		if (src.version==3 or i<=6) and not (src.version==1 and k=="safe")
			and not (i>14 and src[k]==nil) and type(src[k])~="boolean" then return false end
	end
	return not src.hud or src.fps or src.latency
end
local schema
function C.restore(src,defaults,clean)
	schema=defaults
	if type(src)=="table" and (src.version==1 or src.version==2) and valid(src,defaults) then C.note("MIGRATE") end
	if not valid(store.good,defaults) or store.good.stock==true or store.good.safe==true then store.good=nil else store.good=clean(store.good) end
	if valid(store.older,defaults) and not store.older.safe and not store.older.stock then
		store.older=clean(store.older)
		if not store.good then store.good=store.older;store.older=nil end
	else store.older=nil end
	if src~=nil and not valid(src,defaults) then
		C.note("REPAIR")
		if store.good then
			C.note("ROLLBACK")
			local recovered=clean(store.good)
			if type(src)=="table" and src.version==3 then
				for _,k in ipairs({"right","advanced","bags","safe","stock"}) do
					if type(src[k])=="boolean" then recovered[k]=src[k] end
				end
			end
			recovered.destroy=false;recovered.sell=false;recovered.repair=false;recovered.url=false
			return recovered
		end
		local repaired=clean(src)
		repaired.destroy=false;repaired.sell=false;repaired.repair=false;repaired.url=false
		return repaired
	end
	return clean(src)
end
function C.snapshot(older)
	local v=store and store.good
	if older and store then v=store.older end
	if valid(v,schema) and not v.safe and not v.stock then return v end
end
local function save(cfg)
	if C.futureDB or not cfg then return end
	local old=C.snapshot()
	if old then
		local changed=false
		for _,k in ipairs(schema) do if old[k]~=cfg[k] then changed=true;break end end
		if not changed then return end
		store.older=old
	end
	store.good=cfg
end
local streak=0
function C.observe(ok,inactive)
 if inactive then
  local cfg=C.verified()
  if cfg and not cfg.hud then save(cfg) end
  return
 end
	if not ok then streak=0;return end
	if streak>=3 then return end
	streak=streak+1
	if streak==3 then local cfg=C.verified();if cfg then save(cfg) else streak=2 end end
end
