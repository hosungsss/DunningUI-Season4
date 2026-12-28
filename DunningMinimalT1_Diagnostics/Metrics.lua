local C=DunningMinimalT133Bridge
if not C then return end
local A,L=C.api,{}
local registry,lookup,prior,baseline,dual=unpack(A.inventory)
local paths,groups
local call,resolve,restricted=A.call,A.resolve,A.restricted
function L.report()
	local tag=A.buildTag()
	print("Season 4 4.1.0",tag,A.policy(tag))
	for _,key in ipairs({"addons","fps","latency","clock","combat","secret","frame","locale","build"}) do
		local _,path=resolve(key)
		print(key,path)
	end
end

local owners={
	Game={"info","write","instance","challenge","groupSize","settings","showPanel"},
	Vendor={"junkCount","junk","junkOK","repair","cost","canRepair","money","shift"},
	Coordinates={"map","position"},Windows={"cursor","after"},Gryphons={"hook"},Bags={"bags"},
	Display={"clock","fps","latency"},Menu={"frame","locale","loadUI","spec","specInfo","rest"},
	Core={"addons","secret","combat","build"},Diagnostics={"elapsed","mem","memUpdate","cpu","cpuUpdate","profiling"}
}
do
	local keys={}
	for key in pairs(registry) do keys[#keys+1]=key end
	for key in pairs(dual) do keys[#keys+1]=key end
 table.sort(keys)
	local slots={}
 for i=1,#keys do slots[i]=false end
 paths={unpack(slots)}
 local ids={}
 for owner,list in pairs(owners) do
  for _,k in ipairs(list) do keys[k]=owner end
 end
 for i,k in ipairs(keys) do
		local code=baseline:sub(4+i,4+i)
		local p=registry[k] or dual[k]
		local n=i
		ids[i]=k..":"..keys[k]
		paths[n]=prior[k] or code=="0" and "MISSING" or code=="?" and "UNREADABLE" or type(p)=="string" and p or p[tonumber(code)]
	end
 groups=table.concat(ids," ")
end
function L.impact(quiet,countOnly)
	local result=countOnly and 0 or {}
 local i=0
 for key,group in groups:gmatch("(%a+):(%a+)") do
  i=i+1
  local old=paths[i]
  local _,path=resolve(key)
		if path=="UNREADABLE" or path=="MISSING" or path~=old then
			if countOnly then result=result+1 else
				local line=group.." / "..key.." : "..old.." > "..path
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
L.ram,L.cpu={},{}
function L.perf()
 local ok,v=call("profiling","scriptProfile")
 local cpu,c
 if ok and not restricted(v) and (v=="1" or v==1) then cpu,c=A.measure("cpu",L.cpu) end
 local n,m=A.measure("mem",L.ram)
 L.total,L.loaded=n,m
 return "RAM  "..(n and string.format("%.1f KB (%d/8)",n,m) or "N/A").."     CPU  "..(cpu and string.format("%.1f ms (%d/8)",cpu,c) or "N/A")
end
function L.now()
	local ok,n=call("elapsed")
	if ok and not restricted(n) and type(n)=="number" and n>=0 and n<math.huge then return n end
end
-- Inventory only. Do not invoke the inspected APIs or serialize their values.
function L.snapshot()
	local entries={}
	for k in groups:gmatch("(%a+):%a+") do
  local paths=registry[k] or dual[k]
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
