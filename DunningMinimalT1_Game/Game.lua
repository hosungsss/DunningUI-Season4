local C=DunningMinimalT133Bridge
if not C then return end
local A,t=C.api,C.t
local G={draft={}}
C.game=G
local toggle={0,1}
local fields={key=1,label=2,group=3,values=4,basic=5}
local row={__index=function(self,k) return rawget(self,fields[k]) end}
local function item(key,ko,en,group,values,basic)
	local d=setmetatable({key,t(ko,en),group,values or toggle,basic,t(en,ko)},row)
	G.list[#G.list+1]=d;G.by[key]=d
end
local volume={0,.1,.2,.3,.4,.5,.6,.7,.8,.9,1}
local function catalog(self,k)
	if k~="by" and k~="list" and k~="profiles" then return end
	self.list,self.by,self.profiles={},{},{}
local function profile(label,spec)
	local data={}
	for k,v in spec:gmatch("([%w_]+)=(%d+)") do data[k]=tonumber(v) end
	G.profiles[#G.profiles+1]={label=label,data=data}
end
profile(t("초보자|Beginner"),"autoLootDefault=1 showTutorials=1 lockActionBars=1 countdownForCooldowns=1")
profile(t("미니멀|Minimal"),"showTutorials=0 nameplateShowFriends=0 nameplateShowAll=0")
profile(t("균형|Balanced"),"graphicsShadowQuality=3 graphicsViewDistance=6 maxFPSBk=30")
profile(t("성능|Performance"),"graphicsShadowQuality=1 graphicsViewDistance=4 maxFPSBk=15")
profile(t("쐐기돌|Mythic+"),"nameplateShowEnemies=1 nameplateShowAll=1 countdownForCooldowns=1 showTargetOfTarget=1")
profile(t("공격대|Raid"),"nameplateShowFriends=0 countdownForCooldowns=1 graphicsShadowQuality=1")
profile("PvP","nameplateShowEnemies=1 nameplateShowFriends=1 showTargetOfTarget=1")
profile(t("감상|Cinematic"),"graphicsViewDistance=9 graphicsShadowQuality=5 Sound_EnableMusic=1 nameplateShowAll=0")


	local groups={t("조작|Play"),t("화면|UI"),t("소리|Audio"),t("그래픽|Video"),t("채팅|Chat"),t("전투|Combat")}
	local choices={nil,volume,{1,1.5,2,2.6},{0,1,2,4},{30,60,90,120,144,165,240},{15,30,45,60},{1,2,3,4,5,6},{1,2,3,4,5,6,7,8,9,10}}
	for key,ko,en,g,v,b in ([=[
autoLootDefault|자동 전리품 획득|Auto loot|1|1|1
autoSelfCast|자신에게 자동 시전|Auto self cast|1|1|1
enableMouseoverCast|마우스오버 시전|Mouseover cast|1|1|0
interactOnLeftClick|왼쪽 클릭 상호작용|Left click interact|1|1|0
cameraDistanceMaxZoomFactor|카메라 최대 거리|Camera zoom|1|3|1
cameraSmoothStyle|카메라 추적 방식|Camera following|1|4|0
lockActionBars|행동 단축바 잠금|Lock action bars|2|1|1
countdownForCooldowns|재사용 대기시간 숫자|Cooldown numbers|2|1|1
showTargetOfTarget|대상의 대상|Target of target|2|1|1
nameplateShowEnemies|적 이름표|Enemy nameplates|2|1|1
nameplateShowFriends|아군 이름표|Friendly nameplates|2|1|0
nameplateShowAll|이름표 항상 표시|Always show plates|2|1|0
showTutorials|도움말 표시|Tutorials|2|1|0
Sound_MasterVolume|전체 음량|Master volume|3|2|1
Sound_MusicVolume|음악 음량|Music volume|3|2|1
Sound_SFXVolume|효과음 음량|Effects volume|3|2|1
Sound_AmbienceVolume|환경음 음량|Ambient volume|3|2|0
Sound_EnableMusic|음악 사용|Music enabled|3|1|0
Sound_EnableSoundWhenGameIsInBG|백그라운드 소리|Background audio|3|1|0
maxFPS|최대 FPS|Max FPS|4|5|1
maxFPSBk|백그라운드 FPS|Background FPS|4|6|0
graphicsShadowQuality|그림자 품질|Shadow quality|4|7|0
graphicsViewDistance|시야 거리|View distance|4|8|0
chatBubbles|말풍선|Chat bubbles|5|1|0
chatBubblesParty|파티 말풍선|Party bubbles|5|1|0
chatClassColorOverride|직업 색상 재정의|Class color override|5|1|0
showLootSpam|전리품 상세 표시|Detailed loot|5|1|0
chatMouseScroll|마우스 휠 스크롤|Mouse scroll|5|1|0
enableFloatingCombatText|전투 메시지|Combat text|6|1|0
floatingCombatTextCombatDamage|피해량 표시|Damage numbers|6|1|0
floatingCombatTextCombatHealing|치유량 표시|Healing numbers|6|1|0
showVKeyCastbar|이름표 시전바|Plate cast bars|6|1|0
showVKeyCastbarOnlyOnTarget|대상 시전바만|Target cast only|6|1|0
autoDismount|자동 탈것 내리기|Automatic dismount|1|1|0
autoClearAFK|자동 자리 비움 해제|Clear AFK|1|1|0
enableMouseSpeed|마우스 감도 설정|Mouse speed control|1|1|0
cameraWaterCollision|수면 카메라 충돌|Water collision|1|1|0
cameraBobbing|카메라 흔들림|Camera bobbing|1|1|0
Sound_EnableSFX|효과음 사용|Sound effects|3|1|0
Sound_EnableAmbience|환경음 사용|Ambient sound|3|1|0
Sound_EnableReverb|잔향 효과|Reverb|3|1|0
useMaxFPS|최대 FPS 제한 사용|Limit FPS|4|1|0
useMaxFPSBk|백그라운드 제한 사용|Limit background FPS|4|1|0
colorblindMode|색각 보조 표시|Colorblind labels|2|1|0
displayFreeBagSlots|가방 빈칸 표시|Free bag slots|2|1|0
]=]):gmatch("([^|\n]+)|([^|]+)|([^|]+)|(%d)|(%d)|(%d)") do
		item(key,ko,en,groups[tonumber(g)],choices[tonumber(v)],b=="1")
	end
	setmetatable(self,nil)
	return self[k]
end
local lazy={__index=catalog}
setmetatable(G,lazy)
local function valid(v)
	return type(v)=="number" and v>=0 and v<=100000
end
local function same(a,b) return valid(a) and valid(b) and math.abs(a-b)<.00001 end
local function sane(k,v)
	if not valid(v) then return false end
	local d=G.by[k]
	if #d.values==2 then return v==0 or v==1 end
	if d.values==volume then return v<=1 end
	if k=="cameraDistanceMaxZoomFactor" then return v<=4 end
	if k=="maxFPS" or k=="maxFPSBk" then return v<=1000 and v%1==0 end
	return v<=10 and v%1==0
end
local function storage(char)
	if char then
		if DunningGameCharacterT1==nil then DunningGameCharacterT1={version=1} end
		return DunningGameCharacterT1
	end
	if DunningGameAccountT1==nil then DunningGameAccountT1={version=1} end
	return DunningGameAccountT1
end
local na=t("사용 불가|Unavailable")
local conflict=t("외부 변경|Changed externally")
function G.read(k)
	if not G.by[k] or A.combat() then return nil,na end
	local tag=A.buildTag()
	if tag~="120107/71586" then return nil,na end
	local ok,v,_,_,char,locked,secure,ro=A.call("info",k)
	if not ok or A.restricted(v) or A.restricted(char) or A.restricted(locked) or A.restricted(secure) or A.restricted(ro)
	  or type(char)~="boolean" or locked~=false or ro~=false or type(secure)~="boolean"
	  or not A.resolve("write") or (type(v)~="string" and type(v)~="number") then return nil,na end
	v=tonumber(v)
	if not sane(k,v) then return nil,na end
	local db=storage(char)
	if type(db)~="table" or db.version~=1 then return nil,na end
	local r=db[k]
	if r~=nil then
		if type(r)~="table" or not sane(k,r.before) or not sane(k,r.last) then return nil,na end
		if not same(v,r.last) then return v,conflict,db,r end
	end
	return v,nil,db,r
end
local function allowed(k,v)
	for _,n in ipairs(G.by[k].values) do if v==n then return true end end
end
function G.stage(k,value,restore)
	local now,why,db,r=G.read(k)
	if why then return false end
	if restore then if not r then return false end;value=r.before
	elseif not allowed(k,value) then return false end
	local old=G.draft[k]
	if old and (old.db~=db or not same(old.from,now)) then return false end
	if same(now,value) then G.draft[k]=nil
	else G.draft[k]={from=now,to=value,db=db,restore=restore} end
	return true
end
function G.clear() for k in pairs(G.draft) do G.draft[k]=nil end end
function G.prepare(i)
	G.clear()
	local p=G.profiles[i]
	local skipped=0
	if p then
		for k,v in pairs(p.data) do if not G.stage(k,v) then skipped=skipped+1 end end
		return skipped
	end
	if i~=0 then return 0 end
	for _,d in ipairs(G.list) do
		local k=d.key
		if ((type(DunningGameAccountT1)=="table" and DunningGameAccountT1[k]~=nil) or (type(DunningGameCharacterT1)=="table" and DunningGameCharacterT1[k]~=nil)) then
			local _,why,_,r=G.read(k)
			if why then skipped=skipped+1
			elseif r and not G.stage(k,nil,true) then skipped=skipped+1 end
		end
	end
	return skipped
end
local function matches(k,p)
	local now,why,db,r=G.read(k)
	if why or db~=p.db or not same(now,p.from) then return false end
	if p.restore then return r and same(p.to,r.before) end
	return allowed(k,p.to)
end
-- Write-ahead journal. Preserve a recoverable entry even if the API throws after changing a value.
local function write(k,p,temporary)
	if not matches(k,p) or A.combat() then return false end
	local db=p.db
	local old=db[k]
	local before=old and old.before or p.from
	db[k]={before=before,last=p.to,temp=temporary}
	local ok,result=A.call("write",k,tostring(p.to))
	local now,why=G.read(k)
	if same(now,p.from) then db[k]=old;return false end
	if why or not same(now,p.to) then return false end
	if same(now,before) then db[k]=nil end
	return ok and not A.restricted(result) and result==true
end
local function run(plan,temporary)
	if A.combat() then return false end
	local done={}
	for k,p in pairs(plan) do if not matches(k,p) then return false end end
	for _,d in ipairs(G.list) do
		local k=d.key
		local p=plan[k]
		if p then
			local old=p.db[k]
			local ok=write(k,p,temporary)
			if ok or (p.db[k]~=old and same(G.read(k),p.to)) then done[#done+1]={k,p,old} end
			if not ok then
				for j=#done,1,-1 do
					local key,q,prior=done[j][1],done[j][2],done[j][3]
					local now,why,db=G.read(key)
					if not why and db==q.db and same(now,q.to) and not A.combat() then
						db[key]={before=prior and prior.before or q.from,last=q.from}
						A.call("write",key,tostring(q.from))
						if same(G.read(key),q.from) then db[key]=prior
						else db[key]={before=prior and prior.before or q.from,last=q.to} end
					end
				end
				return false
			end
		end
	end
	local db=C.profiles.db
	if db and not temporary then
		if type(db.recent)~="table" or #db.recent>12 then db.recent={} end
		for _,entry in ipairs(done) do
			local slot=db.recent[12]
			db.recent[12]=nil
			if type(slot)~="table" then slot={} end
			slot.key,slot.before,slot.after=entry[1],entry[2].from,entry[2].to
			table.insert(db.recent,1,slot)
		end
	end
	return true
end
function G.apply()
	local cfg=C.state()
	if cfg.safe or cfg.stock or A.combat() or not next(G.draft) then return false end
	local ok=run(G.draft)
	G.clear()
	return ok
end
function G.release(k)
	local _,why,db=G.read(k)
	if why==conflict then db[k]=nil;G.draft[k]=nil;return true end
end
function G.find(d,s)
	if s=="" then return true end
	s=s:lower()
	for i=1,3 do if d[i]:lower():find(s,1,true) then return true end end
	return d[6]:lower():find(s,1,true)
end


-- Session consent applies to one setting only. Never touch a manual override.
local key="graphicsShadowQuality"
local active,armed,busy,baseline
function G.trim()
	if armed or active or busy or next(G.draft) or not rawget(G,"list") then return end
	G.by,G.list,G.profiles=nil,nil,nil
	setmetatable(G,lazy)
end
local function recover()
	if not active then return true end
	if A.combat() then return false end
	local now,why,db,r=G.read(key)
	if not why and r and r==active and r.temp then
		if not run({[key]={from=now,to=r.before,restore=true,db=db}}) then return false end
	elseif r==active and why then return false
	elseif not now then return false end
	active=nil
	return true
end
local instance=C.instance
function G.recommend()
	local n=instance()
	if C.autoStatus()=="LIGHT" then n=4 end
	local ok,v=A.call("groupSize")
	if not n and ok and not A.restricted(v) and type(v)=="number" and v>=10 then n=6 end
	return n or 3
end
local function sync()
	if busy or not (active or armed) or A.combat() then return end
	local n=instance()
	if not armed or C.autoStatus()~="LIGHT" or not (n==3 or n==5 or n==6) then
		if not recover() then
			armed=false;active=nil
			print(t("그림자 복원 확인 필요 /dmin game|Check shadow restore /dmin game"))
		end
		return
	end
	if active then
		local _,why,_,r=G.read(key)
		if why or r~=active then
			active=nil;armed=false
			print(t("그림자 자동 조절 중단. 외부 변경 또는 API 상태 확인 /dmin game|Shadow automation stopped. Check /dmin game"))
		end
		return
	end
	if G.draft[key] then return end
	local now,why,db,r=G.read(key)
	if why or r or not same(now,baseline) then armed=false;return end
	if now>1 then
		if run({[key]={from=now,to=1,db=db}},true) then active=db[key]
		else armed=false;print("DunningUI: /dmin game") end
	end
end
function G.sync()
	if busy or not (armed or active) then return end
	local ok=pcall(sync)
	if not ok then armed=false;print("DunningUI: /dmin game") end
end
function G.arm()
	if A.combat() then return false end
	if armed then armed=false;G.sync();return true end
	local cfg=C.state()
	local value,why,_,r=G.read(key)
	if cfg.safe or cfg.stock or not cfg.hud or not C.autoEnabled() or why or r or G.draft[key] then return false end
	baseline=value;armed=true;G.sync();return armed
end
function G.armed() return armed end
function G.stop()
	armed=false;G.sync()
end
function G.manual()
	if G.draft[key] and armed then
		if active then return false end
		armed=false
	end
	busy=true
	local ok,result=pcall(G.apply)
	busy=false
	if not ok then G.clear() end
	return ok and result
end
for _,e in ipairs({"PLAYER_REGEN_ENABLED","PLAYER_ENTERING_WORLD","ZONE_CHANGED_NEW_AREA","CHALLENGE_MODE_START","CHALLENGE_MODE_COMPLETED"}) do
	C.listen("Game",e,G.sync)
end
C.listen("Game","PLAYER_REGEN_DISABLED",function() G.close() end)
C.listen("Game","PLAYER_LOGOUT",G.stop)

