local C=DunningMinimalT133Bridge
if not C then return end
local A=C.api
local freeLast,freeText
function C.bags()
	local fn=A.resolve("bags")
	if not fn then return nil,"MISSING" end
	local free=0
	local check=rawget(_G,"issecretvalue")
	if type(check)~="function" then return end
	for bag=0,4 do
		local n,kind=fn(bag)
		if check(n)~=false or check(kind)~=false or type(n)~="number" or not (n>=0 and n<math.huge) then return end
		if kind==0 or kind==nil then free=free+n end
	end
	if freeLast~=free then freeText=C.t("빈칸 |Free ")..free;freeLast=free end
	return freeText
end


C.bagsReady=true
