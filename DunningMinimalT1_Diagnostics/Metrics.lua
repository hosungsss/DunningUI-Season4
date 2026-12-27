local C=DunningMinimalT133Bridge
if not C then return end
local A,L=C.api,{}
local registry,lookup,prior,baseline=unpack(A.inventory)
local paths
local call,resolve,restricted=A.call,A.resolve,A.restricted
function L.report()
	local tag=A.buildTag()
	print("Season 4 Alpha 3.4 Final",tag,tag=="120107/71586" and "TARGET" or "UNTESTED")
	for _,key in ipairs({"addons","fps","latency","clock","combat","secret","frame","locale","build"}) do
		local _,path=resolve(key)
		print(key,path)
	end
end

local owners={
	Game={"info","write","instance","challenge","groupSize","settings","showPanel"},
	Vendor={"junk","junkOK","repair","cost","canRepair","money","shift"},
	Coordinates={"map","position"},Windows={"cursor","after"},Gryphons={"hook"},Bags={"bags"},
	Display={"clock","fps","latency"},Menu={"frame","locale","loadUI","spec","specInfo","rest"},
	Core={"addons","secret","combat","build"},Diagnostics={"elapsed","mem","memUpdate","cpu","cpuUpdate","profiling"}
}
do
	local keys={}
	for key in pairs(registry) do keys[#keys+1]=key end
	table.sort(keys)
	local slots={}
	for i=1,#keys*3 do slots[i]=false end
	paths={unpack(slots)}
	
	for owner,list in pairs(owners) do
		for _,k in ipairs(list) do keys[k]=owner end
	end
	for i,k in ipairs(keys) do
		local code=baseline:sub(4+i,4+i)
		local p=registry[k]
		local n=3*i
		paths[n-2],paths[n-1]=k,keys[k]
		paths[n]=prior[k] or code=="0" and "MISSING" or code=="?" and "UNREADABLE" or type(p)=="string" and p or p[tonumber(code)]
	end
end
function L.impact(quiet,countOnly)
	local result=countOnly and 0 or {}
	for i=1,#paths,3 do
		local key,old=paths[i],paths[i+2]
		local _,path=resolve(key)
		if path=="UNREADABLE" or path=="MISSING" or path~=old then
			if countOnly then result=result+1 else
				local line=paths[i+1].." / "..key.." : "..old.." > "..path
				result[#result+1]=line
				if not quiet then print(line) end
			end
		end
	end
	return result
end
function L.num(n)
	if not restricted(n) and type(n)=="number" and n>=0 and n<10000000 then return n end
end
function L.active(id)
 if id=="Core" or C[id:lower().."Ready"] then return true end
 return A.loaded("DunningMinimalT1_"..id)
end
local function measure(key,unit)
	if not resolve(key) or not call(key.."Update") then return "N/A" end
	local total,count=0,0
 for _,id in ipairs({"Core","Options","Game","Studio","Utility","Diagnostics","Bags","Shared"}) do
  local active=L.active(id)
  if active==nil then return "N/A" end
  if active then
   local ok,n=call(key,id=="Core" and "DunningMinimalT1" or "DunningMinimalT1_"..id)
   if not ok or not L.num(n) then return "N/A" end
   total=total+n;count=count+1
  end
 end
 return string.format("%.1f %s (%d/8)",total,unit,count)
end
function L.perf()
	local ok,v=call("profiling","scriptProfile")
	local cpu="N/A"
	if ok and not restricted(v) and (v=="1" or v==1) then cpu=measure("cpu","ms") end
	return "RAM  "..measure("mem","KB").."     CPU  "..cpu
end

function L.now()
	local ok,n=call("elapsed")
	if ok and not restricted(n) and type(n)=="number" and n>=0 and n<math.huge then return n end
end
-- Inventory only. Do not invoke the inspected APIs or serialize their values.
function L.snapshot()
	local entries={}
	for _,paths in pairs(registry) do
		for _,path in ipairs(type(paths)=="string" and {paths} or paths) do
			local ok,fn=pcall(lookup,path)
			local state="unknown"
			if ok and not restricted(fn) then
				local kind=type(fn)
				state=kind=="function" and "fn" or kind=="nil" and "absent" or "other"
			end
			entries[#entries+1]=path.."="..state
		end
	end
	table.sort(entries)
	return "DM1;"..A.buildTag()..";"..table.concat(entries,";")
end

C.metrics=L

function C.counts(show)
	local out={}
	for _,k in ipairs(C.codes) do
		local v=DunningMinimalT1History[k]
		if type(v)~="number" then v=0 end
		if show then print(k,v) else out[#out+1]=k.."="..v end
	end
	return table.concat(out,",")
end

function C.runtimeStatus()
	local ticker,pending=C.clocks()
	local n=0
	for _ in pairs(pending) do n=n+1 end
	return "ticker="..(ticker and "1" or "0").." pending="..n.." optimize="..C.autoStatus().." "..C.scene()
end
