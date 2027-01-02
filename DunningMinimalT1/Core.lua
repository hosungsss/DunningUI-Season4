local _, C = ...
local t,A=C.t,C.api
local defaults={"hud","fps","latency","right","advanced","safe","stock","sell","repair","gryphon","move","coords","url","bags","destroy"}

local modules, faults, blocked={},{},{}
local db, draft, previous, locked, pendingOpen
local queued
local events=A.frame("Frame")
if not events or not events.RegisterEvent or not events.SetScript then
	C.register=function() end
	C.listen=function() end
	print("Minimal: no event frame")
	return
end
-- Private record: [1] module ID, [2] apply, [3] stop; failure fields allocated on demand.
function C.registered(name)
	for _,m in ipairs(modules) do if m[1]==name then return true,m end end
end
function C.register(name,apply,stop)
	assert((not db or C.installing) and type(apply)=="function" and type(stop)=="function")
	assert(not C.registered(name))
	modules[#modules+1]={name,apply,stop}
end
local function clean(src,result)
 result=result or {}
 if type(src)~="table" then src=false end
 local version=src and src.version
 result.version=3
 for i,k in ipairs(defaults) do
  if src and (version==3 or i<=6) and not (version==1 and k=="safe") and type(src[k])=="boolean" then
   result[k]=src[k]
  else result[k]=i<=3 end
 end
 if not result.fps and not result.latency then result.hud=false end
	return result
end

function C.fail(m)
	if faults[m[1]] then return end
	faults[m[1]]=true
	C.note(m[1]);C.incident(m[1],"ERROR")
	C.trace(m[1],"FAULT")
	if not pcall(m[3]) then blocked[m[1]]=true;C.trace(m[1],"STOP");C.isolate(m)
	elseif not pcall(C.schedule,m,C.state,faults) then C.isolate(m) end
	print("DunningUI",m[1],t("모듈 중지 · /dmin status|paused · /dmin status"))
end
-- Check eligibility in place. Only copy settings for a changed, stable snapshot.
local streak=0
function C.observe(ok,inactive)
 if not inactive then
  if not ok then streak=0;return end
  if streak>=3 then return end
  if streak<2 then streak=streak+1;return end
 end
 if not db or db.safe or db.stock or next(faults) or (inactive and db.hud) then return end
 for _,m in ipairs(modules) do if m.attempt and not m.suspended then return end end
 if not inactive then streak=3 end
 C.remember(db,clean)
end
local function refresh()
	local failed=false
 local off=db.stock or db.safe
 C.launch(off)
	if not (off or C.utilityReady) and (C.hybrid or db.destroy or db.coords or db.url or db.sell or db.repair or db.move or db.gryphon) then
		failed=not C.options("utility")
	end
	if db.bags and not (off or C.bagsReady) and not C.options("bags") then failed=true end
	C.observe(false)
	local view=clean(db) -- private settings snapshot
	for _,m in ipairs(modules) do
		if m.attempt and not faults[m[1]] and (m[1]=="Display" and not db.hud or m[1]=="Coordinates" and not db.coords) then m.attempt=nil end
		if (off and m[1]~="Menu") or (not db.hud and m[1]=="Display") then
			pcall(m[3])
		elseif not faults[m[1]] then
			local ok,ready=pcall(A.ready,m[1],db)
			if not ok or not ready or not C.run(m[1],m[2],view,m) then
				C.fail(m);failed=true
			end
		end
	end
	if not db.hud and not next(faults) then C.observe(false,true) end
	return not failed
end
function C.rebind()
	if not db or db.safe or db.stock or A.combat() then return end
	local _,m=C.registered("Display")
	if m and not faults.Display and db.hud and not C.run("Display",m[2],clean(db),m) then C.fail(m) end
end
local function commit(nextDB)
	if A.combat() then
		if not draft then print(t("전투 종료 후 반영합니다.|Changes queued until combat ends.")) end
		draft=nextDB
		return
	end
	C.cancelStudio()
	local off=nextDB.stock or nextDB.safe
 if off or not nextDB.hud then C.game.stop() end
	if off then C.cancelRecovery(faults);for _,m in ipairs(modules) do m.attempt,m.good=nil,nil end end
	if off or not nextDB.url then pcall(C.closeExport) end
	if nextDB.stock then queued=nil end
	previous=clean(db)
	db=clean(nextDB)
	if not C.futureDB then DunningMinimalT1DB=db end
	draft=nil
	local ok=refresh()
	if db.stock or db.safe then C.verifyRestore() end
	if not ok and not off then
		db=clean(previous)
		for k in ("sell repair destroy url move gryphon"):gmatch("%a+") do if not nextDB[k] then db[k]=false end end
		if not C.futureDB then DunningMinimalT1DB=db end
		C.note("ROLLBACK")
		refresh()
		print(t("설정 복원 · /dmin health|Settings restored · /dmin health"))
	end
end
function C.refreshOptional()
	if db and not draft and not A.combat() then refresh() end
end
function C.applyProfile(cfg)
	if not db or draft or db.safe or db.stock or A.combat() then return false end
	local target=clean(cfg)
	for k in ("sell repair destroy url safe stock"):gmatch("%a+") do target[k]=db[k] end
	commit(target)
	for k,v in pairs(target) do if db[k]~=v then return false end end
	return true
end
-- One membership pass for both direct calls and slash commands.
-- Restrict rollback to privileges retained by both snapshots.
local function restrictRestore(target,current)
 for k in ("sell repair destroy url"):gmatch("%a+") do target[k]=target[k] and current[k] end
end
function C.change(key,route)
 if key~="reset" and key~="undo" then
  local i=1
  while defaults[i] and defaults[i]~=key do i=i+1 end
  if not defaults[i] then
   if route and C.options("shared") then C.route(key) end
   return
  end
 end
	local nextDB
	if C.futureDB and (key=="sell" or key=="repair" or key=="destroy") then return end
 if key=="reset" then nextDB=clean(nil)

	elseif key=="undo" then
		if draft then draft=nil;return end
		if not previous then return end
		nextDB=clean(previous)
		restrictRestore(nextDB,db)
	else
		nextDB=clean(draft or db)
  nextDB[key]=not nextDB[key]
  if key=="stock" and nextDB.stock and draft then restrictRestore(nextDB,db) end
		if key=="hud" and nextDB.hud and not (nextDB.fps or nextDB.latency) then
			nextDB.fps=true;nextDB.latency=true
		elseif (key=="fps" or key=="latency") and nextDB[key] then nextDB.hud=true end
	end
	commit(nextDB)
end
local function restart()
	A.scan()
 if db.safe or db.stock then print("Minimal: /dmin safe");return end
	for _,m in ipairs(modules) do
		if m[1]=="Display" or faults[m[1]] then
			m.attempt,m.good,m.since=nil,nil,nil
			if pcall(m[3]) and not blocked[m[1]] then faults[m[1]]=nil;C.clearIsolation(m[1]) else C.fail(m) end
		end
	end
	C.cancelRecovery()
	C.beforeRestart,C.beforeMask=nil,nil
 if C.watch and not C.stale then C.beforeRestart=C.watch.last;C.beforeMask=C.watch.mask end
 C.note("RESTART");C.retry();refresh()
end
function C.state(mode)
 -- true returns flags only. A table is private scratch space for a read-only view.
 if mode==true and db then return db.stock or db.safe,db.hud,db.right,db.advanced end
	return clean(db,type(mode)=="table" and mode or nil),faults
end
local function command(msg)
	if msg~=nil and (A.restricted(msg) or type(msg)~="string") then return end
	msg=(msg or ""):lower():match("^%s*(.-)%s*$")
	if msg=="original" or msg=="hybrid" then
  if A.combat() then print(t("전투 종료 후 사용하세요.|Wait until combat ends."));return end
  if msg=="original" then
   if C.hybrid and C.options("utility") and C.applyLook then C.applyLook() end
   if C.clearDesignPreview then C.clearDesignPreview() end
  elseif C.options() then C.openStyles() end
  return
 end
 if msg=="ptr on" or msg=="ptr off" then
  local blocked=A.combat() or C.futureDB
  if blocked and msg=="ptr on" then return end
  A.ptr=msg=="ptr on" and A.policy(A.buildTag())=="PTR" and A.mode(nil,true)=="PATCH"
  if C.vendorReopen then C.vendorReopen() end
  if not blocked then refresh() end
  print("DunningUI PTR",A.ptr and "ON" or "OFF");return
 end
 if msg=="caps" then print(A.summary());if C.vendorStatus then print(C.vendorStatus()) end;return end
 if msg=="vendor" then print(C.vendorStatus and C.vendorStatus() or "Vendor OFF");return end
 if msg=="lang" then if C.options() then C.languages() end;return end
 if msg:match("^lang ") then
  if C.options("shared") then C.chooseLanguage(msg:sub(6)) end;return
 end
 if msg=="combat off" then
  if C.capture then C.capture("cancel") end
  return
 end
 if msg=="bug" or msg=="github" or msg=="combat" or msg=="combat report" then
  if not A.combat() and C.options("diagnostics") then C.tools(msg) end
  return
 end
 if msg=="bench reset" then C.bench,C.beforeMask,C.beforeRestart=nil,nil,nil;if C.watch then C.watch.mask,C.watch.window=nil,nil end;print("RAM reset");return end
 if msg=="bench" or msg=="bench detail" or msg=="bench compare" then
  if not A.combat() then
   if C.benchmark then C.benchmark()
   else
    local n,count=A.measure("mem")
    if n and C.options("shared") then C.benchmark(n,count) else print("RAM N/A") end
   end
  end
  return
 end
 if msg=="icon" then C.launch(nil,true);return end
	if msg=="api" then msg="report" elseif msg=="verify" or msg=="test" then msg="check" elseif msg=="bug history" then msg="log" elseif msg=="memory" then msg="diag" end
	if msg=="log" or msg=="recovery" then C.log();return end
	local combat=A.combat()
	if C.closeProfiles and msg~="profiles" and msg~="compat" then C.closeProfiles() end
	if msg~="check" and msg~="report" and msg~="health" and msg~="game" then C.game.close() end
	if msg=="optimize" or msg:match("^optimize ") then if C.options("shared") then C.ui.changeLoad(msg:sub(10)) end;return end
	if not combat and msg~="setup" then C.dismiss() end
	if msg=="theme" or msg:match("^theme ") then if C.options("shared") then C.setTheme(msg:match("^theme (.+)$")) end;return end
	if msg:match("^pos%s") then if not combat and C.inputPosition then C.inputPosition(msg) end;return end
	if msg~="studio" and msg~="check" and not msg:match("^layout ") then C.cancelStudio() end
	if msg=="restart" then
		if combat then queued="restart";print("Minimal: pending") else restart() end
	elseif msg=="links" or msg=="conflicts" or msg=="positions" then
		if C.options("utility") then C.featureCommand(msg) end
	elseif msg=="restore" or msg=="restore older" then
		local snapshot=C.snapshot(msg=="restore older") or C.snapshot(true)
		if snapshot then
			local restored=clean(snapshot)
			local current=draft or db
			restrictRestore(restored,current)
			commit(restored)
		else print("Minimal: no snapshot") end
	elseif msg=="retry" then
		if combat then
			queued=queued or "retry"
			print(C.t("전투 후 재시도|Retry queued"))
		else C.retry();refresh() end
	elseif msg=="status" or msg=="health" or msg=="modules" then
		print("DunningUI Season 4 4.5.2",(draft or queued) and "pending" or "ready")
		C.metric(nil,db)
  if C.vendorStatus then print(C.vendorStatus(),"DELETE_TEXT="..C.deleteStatus()) end
		for _,m in ipairs(modules) do print(m[1],(db.safe or db.stock) and m[1]~="Menu" and "SAFE" or C.coreState(m[1]) or faults[m[1]] and "ERROR" or "OK") end
	elseif msg=="" then
		if combat then pendingOpen=true;print(t("전투 후 설정 열기|Opening after combat"))
		else
			C.closeExport();pcall(C.closeDashboard)
			if C.options() and not faults.Menu and not pcall(C.open) then
			local _,m=C.registered("Menu");if m then C.fail(m) end
			end
		end
	else C.change(msg,not combat) end
end
local function guarded(msg)
	if not pcall(command,msg) then print("DunningUI: command failed /dmin health") end
	if C.needsProtection and db and not C.fighting then pcall(C.protect) end
end
C.command=guarded
local function start()
	if db or locked or not A.bootstrap() then return end
	if A.loaded("DunningMinimal")~=false then locked=true;print("DunningUI Final: disable DunningMinimal and /reload");return end
	local a,b=A.loaded("DunningUI"),A.loaded("DunningUI4")
	if a==nil or b==nil then locked=true;print("DunningUI: addon check unavailable");return end
	if a or b then
		locked=true;print(t("기존 더닝UI 활성화로 Minimal 중지|Minimal paused · another DunningUI is active"));return
	end
	if type(DunningMinimalT1DB)=="table" and DunningMinimalT1DB.version==4 then
  C.futureDB=true;print("DunningUI: DB 4 preserved, session defaults only. /dmin caps")
 elseif type(DunningMinimalT1DB)=="table" and DunningMinimalT1DB.version~=nil and DunningMinimalT1DB.version~=1 and DunningMinimalT1DB.version~=2 and DunningMinimalT1DB.version~=3 then
		locked=true;print("DunningUI Minimal: unsupported settings version");return
	end
	C.initLanguage();C.initLanguage=nil;A.locale=nil;C.register=nil;C.listen=nil
	if not C.historyInit() then locked=true;print("Minimal: unsupported history");return end
	C.initPrefs(DunningMinimalT1DB==nil)
	C.initLoad()
	if not pcall(C.initProfiles) then C.trace("Profiles","INIT") end
	C.initProfiles=nil
	local source=DunningMinimalT1DB
 if C.futureDB then source=nil end
 db=C.restore(source,defaults,clean)
	if not C.futureDB then DunningMinimalT1DB=db end
	SLASH_DUNNINGMINIMAL1="/dmin"
	SlashCmdList.DUNNINGMINIMAL=guarded
	print("DunningUI 4.5.2  /dmin test  /dmin export")

	local tag=A.buildTag()

	if A.mode(tag)=="READ_ONLY" then

		C.note("BUILD")

		print(C.t("미검증 빌드. 게임 설정 쓰기 중지 /dmin check|Unverified build. Game writes off /dmin check"))

	end

	for i=1,2 do local db;if i==1 then db=DunningGameAccountT1 else db=DunningGameCharacterT1 end
		if type(db)=="table" and db.version==1 and type(db.graphicsShadowQuality)=="table" and db.graphicsShadowQuality.temp then
			print("DunningUI: /dmin game (shadow backup)")
		end
	end
	refresh()
	local ok,n=A.call("mem","DunningMinimalT1")
	if ok and not A.restricted(n) and type(n)=="number" and n>0 and n<1000000 then C.loginKB=math.floor(n+.5) end
	if faults.Display then print(t("정보 표시 중단 · /dmin diag|HUD paused · /dmin diag")) end
	print(t("더닝UI · 설정 /dmin|DunningUI · Settings /dmin"))
end
local callbacks={}
C.registration={callbacks,events,faults,blocked,modules}
function C.listen(name,event,fn)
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
local function dispatch(event,...)
	local list=callbacks[event]
 if not db or not list then return end
	for i=1,#list,2 do
		local name=list[i]
		if not faults[name] and (name~="Vendor" or C.merchantActive or event=="MERCHANT_SHOW") and not C.run(name,list[i+1],event,...) then
			local _,m=C.registered(name);if m then C.fail(m) end
		end
	end
end
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","PLAYER_LOGOUT"}) do
	if not pcall(events.RegisterEvent,events,event) then
		locked=true
		print("Minimal: event unavailable",event)
	end
end
local function handle(_,event,...)
 if C.probe then
  C.probe.events=C.probe.events+1
  if event=="PLAYER_REGEN_DISABLED" then pcall(C.capture,"start")
  elseif event=="PLAYER_REGEN_ENABLED" then pcall(C.capture,"end")
  elseif event=="PLAYER_LOGOUT" then pcall(C.capture,"cancel") end
 end
	-- All current ADDON_LOADED listeners rescan on PLAYER_REGEN_ENABLED.
 if C.fighting and event=="ADDON_LOADED" then return end
 if not db and start and not locked and event=="PLAYER_ENTERING_WORLD" and A.bootstrap() then event="PLAYER_LOGIN" end
 if event~="PLAYER_LOGIN" and event~="PLAYER_LOGOUT" and event~="PLAYER_REGEN_ENABLED" and event~="PLAYER_REGEN_DISABLED" then return dispatch(event,...) end
	if event=="PLAYER_LOGIN" and not A.bootstrap() then
		print("Season 4 4.5.2: waiting for combat and secret guards.")
		return
	end
	if event=="PLAYER_LOGOUT" then
  pcall(C.endWatch)
		C.cancelRecovery();C.cancelStudio()
		if db then for _,m in ipairs(modules) do pcall(m[3]) end end
	elseif event=="PLAYER_REGEN_DISABLED" then
		if not C.fighting then C.encounters=(C.encounters or 0)+1 end
  C.fighting=true
		if C.quickClose then C.quickClose() end
		if db then pcall(C.dismiss);C.cancelStudio();pcall(C.close);pcall(C.closeDashboard);pcall(C.closeExport) end
	elseif not A.combat() then
		C.fighting=false
		if start then
			start()
			if db then
				-- Session-only bootstrap helpers own migration code; never run twice.
				start=nil
    pcall(C.startWatch);C.startWatch=nil
				C.historyInit,C.restore,C.initLoad,C.initPrefs,A.baseline=nil,nil,nil,nil,nil
			end
		end
		if db then
			local action=queued
			queued=nil
			if action=="retry" then C.retry() end
			if draft then commit(draft) elseif action=="retry" then refresh() end
			if action=="restart" and not (db.safe or db.stock) then restart() end
		end
		if db then C.resumeRecovery() end
		if db and pendingOpen then pendingOpen=nil;guarded("") end
	end
	dispatch(event,...)
end
local function stamp()
 local ok,n=A.call("elapsed")
 if ok and not A.restricted(n) and type(n)=="number" and n>=0 and n<math.huge then return n end
end
if not pcall(events.SetScript,events,"OnEvent",function(...)
 local begin=stamp and select(2,...)=="PLAYER_LOGIN" and stamp()
	if not pcall(handle,...) then print("DunningUI: event failed /dmin health") end
	if C.needsProtection and db and not C.fighting then pcall(C.protect) end
 if begin then
  local finish=stamp()
  if finish and finish>=begin then C.loginMs=finish-begin end
 end
 if db then stamp=nil end
end) then locked=true end
