local C=DunningMinimalT133Bridge
if not C then return end
local A,L=C.api,{}
local binding,lookup,prior,baseline=unpack(A.inventory)
local groups
local call,resolve,restricted=A.call,A.resolve,A.restricted
function L.report()
	local tag=A.buildTag()
	print("Season 4 4.5.2",tag,A.policy(tag))
	for key in ("addons fps latency clock combat secret frame locale build"):gmatch("%S+") do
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
	for _,list in pairs(owners) do for _,key in ipairs(list) do keys[#keys+1]=key end end

 table.sort(keys)
	local ids={}
 for owner,list in pairs(owners) do
  for _,k in ipairs(list) do keys[k]=owner end
 end
 for i,k in ipairs(keys) do ids[i]=k..":"..keys[k] end
 groups=table.concat(ids," ")
end
function L.impact(quiet,countOnly)
	local result=countOnly and 0 or {}
 local i=0
 for key,group in groups:gmatch("(%a+):(%a+)") do
  i=i+1
  local code=baseline:sub(i+4,i+4)
  local first,second=binding(key)
  local old=prior[key] or code=="0" and "MISSING" or code=="?" and "UNREADABLE" or code=="2" and second or first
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
function L.cpuSample(values)
 local ok,v=call("profiling","scriptProfile")
 if ok and not restricted(v) and (v=="1" or v==1) then return A.measure("cpu",values) end
end
function L.perf()
 local cpu,c=L.cpuSample(L.cpu)
 local n,m,mask=A.measure("mem",L.ram);L.mask=mask
 L.total,L.loaded=n,m
 if not n then C.stale=true;C.beforeMask=nil;C.beforeRestart=nil end
 local b=C.bench;if b and n and m==8 and (not b.peak or n>b.peak) then b.peak=n end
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
  local paths={binding(k)}
		for _,path in ipairs(paths) do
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
	for k in C.codes:gmatch("%S+") do
		local v=rawget(DunningMinimalT1History,k)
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
