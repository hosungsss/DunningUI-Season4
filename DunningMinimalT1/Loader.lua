local _,C=...
local A=C.api
local function noop() end
C.dismiss=noop
C.closeExport=noop
function C.restoreCaps() return true end
C.restoreWindows=C.restoreCaps
C.close=noop;C.closeDashboard=noop;C.cancelStudio=noop
C.game={stop=noop,close=noop,armed=noop}
-- BEGIN UNPACKED STAGING
local function stageModule()
-- Compiled into each optional package. No registration is published
-- until LoadAddOn has returned successfully and the ready flag is set.
do
 local bridge=DunningMinimalT133Bridge
 if not bridge then return end
 local staged=getmetatable(bridge).__index
 local C=getmetatable(staged).__index
 local A=C.api
 local packages=A.packages
 local callbacks,events,faults,blocked,modules=unpack(C.registration)
 local function register(name,a,b) modules[#modules+1]={name,a,b} end
 local function listen(name,event,fn)
	local list=callbacks[event]
	if not list and not pcall(events.RegisterEvent,events,event) then
		if name=="Vendor" then faults[name]=true;blocked[name]=true end
		print("Minimal: unavailable event",name,event)
		return
	end
	if list then
  for i=1,#list,2 do if list[i]==name and list[i+1]==fn then return end end
		if list[3]==nil then list={list[1],list[2],name,fn};callbacks[event]=list
		else list[#list+1]=name;list[#list+1]=fn end
		return
	end
	for _,other in pairs(callbacks) do
		if not other[3] and other[1]==name and other[2]==fn then callbacks[event]=other;return end
	end
	callbacks[event]={name,fn}
end
 local pending,seen={},{}
	local function queue(fn)
		return function(name,a,b)
			assert(type(name)=="string" and type(b)=="function")
			if fn==register then
				assert(type(a)=="function" and not seen[name] and not C.registered(name))
				seen[name]=true
			else assert(type(a)=="string") end
			pending[#pending+1]={fn,name,a,b}
		end
	end
	staged.register=queue(register);staged.listen=queue(listen)

 if not C.vendorBlock then
  local C=bridge
-- Overrides apply only to the exact set acknowledged by the player.
function C.vendorPeers()
 local peers
 for id in A.groups.vendor:gmatch("%S+") do
  local on=A.loaded(id,true)
  if on==nil then return "?" end
  if on then peers=peers and peers.."+"..id or id end
 end
 return peers
end
function C.vendorBlock(key,peers)
 local db=C.profiles.db
 if peers and peers~="?" and db and db.prefer[key]==peers then return nil end
 return peers
end
 end
 staged.finishLoad=function(kind,shared,config)
  staged.finishLoad=nil
  staged.register=nil;staged.listen=nil
		for k,entry in pairs(staged) do C[k]=entry end
		setmetatable(bridge,shared)
		C.installing=true
		for _,rec in ipairs(pending) do rec[1](unpack(rec,2)) end
		C.installing=nil
		if kind=="shared" then setmetatable(C.profiles,nil);for k,v in pairs(C.profileLib) do C.profiles[k]=v end;C.profileLib=nil
		elseif kind=="diagnostics" then setmetatable(A,{__index=C.metrics});A.inventory=nil end
		C.trace(kind,"LOADED")
		if kind=="options" then C.renderMenu(config) end
		for id in pairs(packages) do if not C[id.."Ready"] then return true end end
		-- All private module registrations have finished. Dispatch remains active.
		C.registration,C.layout=nil,nil
		function C.options(id)
			id=id or "options"
			return packages[id]~=nil and C[id.."Ready"]==true and not A.combat()
		end
		return true
 end
end
end
-- END UNPACKED STAGING
local loading,config
local shared={__index=C,__newindex=C}
local packages={}
A.packages=packages
A.ids={"Core","Shared","Options","Game","Studio","Utility","Bags","Diagnostics"}
for i=2,#A.ids do local id=A.ids[i];packages[id:lower()]="DunningMinimalT1_"..id end
function A.policy(tag)
 if tag=="120107/71586" then return "TARGET" end
 if type(tag)=="string" and tag:match("^120107/[1-9]%d*$") then return "PATCH" end
 if tag=="120200/71601" then return "PTR" end
 return "UNTESTED"
end
function A.measure(key,values)
 local read=A.resolve(key);if not read then return end
 local ok,v=A.call(key.."Update")
 if not ok or A.restricted(v) or (v~=nil and v~=true) then return end
 local sum,count,mask=0,0,0
 for i,id in ipairs(A.ids) do
  local kind=id:lower()
  local pkg=packages[kind] or "DunningMinimalT1"
  local active=i==1 or C[kind.."Ready"]
  if not active then
   active=A.loaded(pkg,true)
   if active==nil then return end
  end
  local n
  if active then
   ok,n=pcall(read,pkg)
   if not ok or A.restricted(n) or type(n)~="number" or not (n>=0 and n<10000000) then return end
   sum=sum+n;count=count+1;mask=mask+2^(i-1)
  end
  if values then values[i]=n end
 end
 return sum,count,mask
end
function C.options(kind)
	kind=kind or "options"
	local flag=kind.."Ready"
	if loading or A.combat() then return false end
	if C[flag] then return true end
	if DunningMinimalT133Bridge~=nil then return false end
	if not packages[kind] then return false end
	if kind~="utility" and kind~="bags" and kind~="shared" and not C.sharedReady and not C.options("shared") then return false end
	-- Stage callbacks and exports until the package confirms complete initialization.
	local staged=setmetatable({},{__index=C})
	local bridge=setmetatable({},{__index=staged,__newindex=staged})
	loading=true
	DunningMinimalT133Bridge=bridge
 stageModule()
	local invoked,ok,v=pcall(A.call,"loadUI",packages[kind])
	DunningMinimalT133Bridge=nil;loading=false
	if invoked and ok and not A.restricted(v) and v and rawget(staged,flag)==true and rawget(staged,"finishLoad") then
		return staged.finishLoad(kind,shared,config)
	end
	C.trace(kind,"LOAD FAILED")
	print(C.t("설정 모듈 확인|Check addon").." "..packages[kind].." /reload")
	return false
end
C.register("Menu",function(cfg)
	config=cfg
	if C.optionsReady then C.renderMenu(cfg) end
end,function() C.close() end)
