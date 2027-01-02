local _, C=...
local label,timer,options,owner

local hidden=false
local rendered,lastFPS,lastMS,lastBags,lastColor
local cancelFailed=false
local function stop()
	C.resetLoad()
	if C.game.armed() then C.game.stop() end

	rendered,lastFPS,lastMS,lastBags,lastColor=nil,nil,nil,nil,nil
	if label then pcall(label.Hide,label) end
	if timer then
		local old=timer
		timer=nil
		if not pcall(old.Cancel,old) then cancelFailed=true;C.note("CANCEL") end
	end
end
local function draw(tick)
	local v,active=C.collect(options,tick)
	if not active then C.observe(false);stop();return false end
	local defer=tick and C.sampleLoad(v,options)
 -- Preserve recovery sampling and policy changes. Skip only unchanged visible output.
 local smart=C.smart()
 if tick and C.fighting and rendered and not hidden and not options.bags and not C.hybrid
  and v.fps and v.latency and lastFPS==v.fps and lastMS==v.latency
  and not smart and lastColor==C.color() then return true end
	local minimal=C.hybrid and C.hybrid.idle==true
 local combat=(minimal or smart) and (C.fighting or C.api.combat())
 local idle=minimal and not combat or false
 if hidden~=idle then hidden=idle;rendered=nil end
 local compact=smart and combat
 local fps=v.fps
 if compact and v.latency then fps=nil end
 local extra
	if not compact and options.bags and C.bags then
		if defer and lastBags then extra=lastBags else extra=C.collect(nil,tick) end
	end
	local color=C.color()
	local healthy=(not options.fps or v.fps~=nil) and (not options.latency or v.latency~=nil)
	-- Always show latency changes and transitions into or out of missing data.
	if rendered and lastMS==v.latency and lastBags==extra and lastColor==color and (lastFPS==fps or defer and lastFPS and fps) then return healthy end
	local value=""
	if fps then value=color..fps.."|r FPS" end
	if v.latency then value=value..(fps and "   ·   " or "")..v.latency.." ms" end
	if extra then value=value.."   ·   "..extra end
	local changed=value~=rendered
 if changed then
  if hidden or value=="" then label:Hide() else label:SetText(value);if not rendered or rendered=="" then label:Show() end end
		rendered=value
	end
	lastFPS,lastMS,lastBags,lastColor=fps,v.latency,extra,color
	if changed and tick and C.previewHUD then pcall(C.previewHUD) end
 return not tick or healthy
end
function C.hudView(recolor)
	if recolor and timer and rendered and lastFPS and lastColor~=C.color() then
		local s=C.color()..rendered:sub(#lastColor+1)
		label:SetText(s);rendered=s;lastColor=C.color()
	end
 if timer and rendered and rendered~="" then return rendered,lastMS or lastFPS,lastMS~=nil end
end
local function tick()
	if not timer then return end
	local ok,valid=C.run("HUD",draw,true)
	C.observe(ok and valid)
	if not ok then C.fail(owner) elseif owner.attempt then C.stable(owner,not not valid) end
end
C.register("Display",function(cfg,m)
	if not cfg.hud then stop();return end
	if cancelFailed then error("reload required") end
	C.resetLoad()
	owner,options=m,cfg
	if not label then label=UIParent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall") end
	local anchor=cfg.right and "BOTTOMRIGHT" or "BOTTOMLEFT"
	C.bind("hud",label,UIParent,anchor,options.right and -18 or 18,12)
	if draw(false) and not timer then

		timer=C.shared("Display",tick)
	end
end,stop)
