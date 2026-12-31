-- Bike VR Controls v2.0 - UEVR Nightly
-- Independent XInput left-stick steering (LX) and head tuck (LY).
-- Remove the old steering and RiderLean Lua scripts before using this.
local vr, cb = uevr.params.vr, uevr.sdk.callbacks
local FILE="BikeVRControls.json"
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<math.huge end
local function num(v,d,a,b) return finite(v) and clamp(v,a,b) or d end
local function report(s) print("[BikeVRControls] "..s) end
local defaults={
    steer={left=15,right=15,dead=1,smooth=60,curve=1,limit=100,invert=false,grip=false,height_mode=false},
    tuck={down=20,up=10,dead=2,smooth=80,curve=1,limit=100,invert=false},
    keys={steer_toggle=117,steer_cal=118,tuck_toggle=119,tuck_cal=120},
    slot=0,direct_keys=false
}
local function copy(t) local c={} for k,v in pairs(t) do c[k]=type(v)=="table" and copy(v) or v end return c end
local cfg=copy(defaults)
local function feature()
    return {armed=false,ready=false,neutral=nil,output=0,target=0,status="Waiting for tracking",message="Calibrate first",misses=0}
end
local S,T=feature(),feature()
local function note(f,s) f.message=s; report(s) end
local function reset_cal(f)
    f.neutral,f.fx,f.fz=nil,nil,nil
    f.output,f.target=0,0
end
local function disarm(f)
    f.armed,f.output,f.target=false,0,0
end
local function ready(f)
    return f.ready and f.neutral~=nil
end
local function toggle(f,name)
    f.armed=not f.armed
    f.output,f.target=0,0
    if not f.armed then note(f,name.." OFF")
    elseif not ready(f) then note(f,name.." armed - waiting for tracking/calibration")
    else note(f,name.." ON") end
end
local function pause(f,reason)
    f.ready=false
    f.output,f.target=0,0
    f.status=reason
    f.misses=f.misses+1
    -- Keep the user's enable preference and calibration. Never use invalid/stale samples.
end
local function status(f)
    if not f.armed then return "OFF (normal stick)" end
    if not f.ready then return "ARMED - tracking paused (normal stick)" end
    if f.neutral==nil then return "ARMED - calibrate centre" end
    return "ON"
end
local function smooth(f,c,dt,target)
    f.target=target
    if not f.armed or not ready(f) then f.output=0; return end
    local alpha=c.smooth==0 and 1 or 1-math.exp(-clamp(finite(dt) and dt or .016,0,.1)/(c.smooth/1000))
    f.output=clamp(f.output+(target-f.output)*alpha,-c.limit/100,c.limit/100)
    if math.abs(target-f.output)<.001 then f.output=target end
end
local function response(d,negative,positive,c)
    local a=math.abs(d)
    if a<=c.dead then return 0 end
    local range=d<0 and negative or positive
    local n=clamp((a-c.dead)/math.max(.5,range-c.dead),0,1)
    return (d<0 and -1 or 1)*n^c.curve*c.limit/100
end
local lp,rp,hp=UEVR_Vector3f.new(),UEVR_Vector3f.new(),UEVR_Vector3f.new()
local lq,rq,hq=UEVR_Quaternionf.new(),UEVR_Quaternionf.new(),UEVR_Quaternionf.new()
local function index_valid(i)
    return finite(i) and i>=0 and i<4294967295 and i==math.floor(i)
end
local function pose(fn,i,p,q)
    -- Position alone drives both features. Quaternion is not required/validated.
    p.x,p.y,p.z=0,0,0
    q.x,q.y,q.z,q.w=0,0,0,0
    fn(i,p,q)
    if not (finite(p.x) and finite(p.y) and finite(p.z)) then return false end
    if math.abs(p.x)>100 or math.abs(p.y)>100 or math.abs(p.z)>100 then return false end
    return p.x*p.x+p.y*p.y+p.z*p.z>0.00000001
end
local function read_steer()
    local li,ri=vr.get_left_controller_index(),vr.get_right_controller_index()
    S.ids=tostring(li).." / "..tostring(ri)
    if not index_valid(li) or not index_valid(ri) or li==ri then return false,"Controller indices unavailable" end
    local grip=cfg.steer.grip and type(vr.get_grip_pose)=="function"
    local fn=grip and vr.get_grip_pose or vr.get_pose
    local p1=pose(fn,li,lp,lq)
    local p2=pose(fn,ri,rp,rq)
    if not p1 or not p2 then
        return false,(grip and "Grip" or "Standard").." pose unavailable: "..(not p1 and "left " or "")..(not p2 and "right" or "")
    end
    S.pose=grip and "Grip" or "Standard"
    S.dx,S.dz=rp.x-lp.x,rp.z-lp.z
    S.width=math.sqrt(S.dx*S.dx+S.dz*S.dz)
    S.dy=(lp.y-rp.y)*100
    S.height_l,S.height_r=lp.y*100,rp.y*100
    -- A coincident pair likely signals missing tracking. No per-frame minimum
    -- horizontal separation or quaternion check; legitimate close grips work.
    local dy=lp.y-rp.y
    if S.dx*S.dx+dy*dy+S.dz*S.dz<.000001 then return false,"Controller positions overlap" end
    return true,S.pose.." controller poses OK"
end
local function read_tuck()
    local i=vr.get_hmd_index()
    if not index_valid(i) then return false,"Headset index unavailable" end
    if not pose(vr.get_pose,i,hp,hq) then return false,"Headset position unavailable" end
    T.height=hp.y*100
    return true,"Headset pose OK"
end
local function calibrate_steer()
    if not S.ready then note(S,"Cannot calibrate - "..S.status); return end
    if cfg.steer.height_mode then
        S.neutral=S.dy
    else
        if S.width<.15 then note(S,"Hold grips at least 15 cm apart to calibrate"); return end
        -- Right vector rotated 90 degrees in the X/Z plane: calibrated forward.
        S.fx,S.fz=S.dz/S.width,-S.dx/S.width
        S.neutral=0
    end
    S.output,S.target,S.delta=0,0,0
    note(S,"Steering centre calibrated")
end
local function calibrate_tuck()
    if not T.ready then note(T,"Cannot calibrate - "..T.status); return end
    T.neutral,T.output,T.target,T.delta=T.height,0,0,0
    note(T,string.format("Tuck neutral calibrated: %.1f cm",T.height))
end
local function steer_delta()
    if S.neutral==nil then return 0 end
    local d=cfg.steer.height_mode and (S.dy-S.neutral) or -(S.dx*S.fx+S.dz*S.fz)*100
    return d*(cfg.steer.invert and -1 or 1)
end
local runtime_status="Waiting for VR"
local function tick_feature(f,reader,updater,dt)
    local ok,valid,why=pcall(reader)
    if not ok or not valid then pause(f,ok and why or tostring(valid)); return end
    f.ready,f.status=true,why
    local done,err=pcall(updater,dt)
    if not done then pause(f,"Calculation error: "..tostring(err)) end
end
local ticks=0
cb.on_pre_engine_tick(function(engine,dt)
    ticks=ticks+1
    local ok,active=pcall(vr.is_runtime_ready)
    if not ok or not active then
        runtime_status="VR runtime not ready"
        pause(S,runtime_status); pause(T,runtime_status); return
    end
    -- is_hmd_active is diagnostic only: some runtimes temporarily return false
    -- even while reporting usable tracked poses.
    local h_ok,h_active=pcall(function() return vr.is_hmd_active() end)
    runtime_status="VR ready | HMD active: "..(h_ok and tostring(h_active) or "unknown")
    tick_feature(S,read_steer,function(d)
        S.delta=steer_delta()
        smooth(S,cfg.steer,d,S.neutral~=nil and response(S.delta,cfg.steer.left,cfg.steer.right,cfg.steer) or 0)
    end,dt)
    tick_feature(T,read_tuck,function(d)
        T.delta=T.neutral~=nil and T.neutral-T.height or 0
        -- Preserve the original RiderLean mapping: tuck +Y, upright -Y.
        local target=response(T.delta,cfg.tuck.up,cfg.tuck.down,cfg.tuck)
        if cfg.tuck.invert then target=-target end
        smooth(T,cfg.tuck,d,target)
    end,dt)
end)
local function axis(v) v=clamp(v,-1,1); return v<0 and math.ceil(v*32768-.5) or math.floor(v*32767+.5) end
local polls=0
local pollslots={0,0,0,0}
local rawx,rawy=0,0
cb.on_xinput_get_state(function(retval,i,state)
    if not finite(i) or i<0 or i>3 or state==nil then return end
    pollslots[i+1]=pollslots[i+1]+1
    if i~=cfg.slot then return end
    polls=polls+1
    rawx,rawy=state.Gamepad.sThumbLX,state.Gamepad.sThumbLY
    if S.armed and ready(S) then state.Gamepad.sThumbLX=axis(S.output) end
    if T.armed and ready(T) then state.Gamepad.sThumbLY=axis(T.output) end
end)
-- One keyboard poller, shared rising-edge detection and unique bindings.
local keyids={"steer_toggle","steer_cal","tuck_toggle","tuck_cal"}
local keylabels={steer_toggle="Steering toggle",steer_cal="Steering calibrate",tuck_toggle="Tuck toggle",tuck_cal="Tuck calibrate"}
local actions={steer_toggle=function() toggle(S,"Steering") end,steer_cal=calibrate_steer,
    tuck_toggle=function() toggle(T,"Tuck") end,tuck_cal=calibrate_tuck}
local function validkey(k)
    return finite(k) and k==math.floor(k) and ((k>=48 and k<=57) or (k>=65 and k<=90) or (k>=112 and k<=123))
end
local function keyname(k)
    if k==27 then return "Escape" end
    if k>=112 and k<=123 then return "F"..(k-111) end
    return string.char(k)
end
local function imgui_key(k)
    if k==27 then return 526 end
    if k>=112 and k<=123 then return 572+k-112 end
    if k>=65 and k<=90 then return 546+k-65 end
    return 536+k-48
end
local allkeys={27}
for k=112,123 do allkeys[#allkeys+1]=k end
for k=65,90 do allkeys[#allkeys+1]=k end
for k=48,57 do allkeys[#allkeys+1]=k end
local held,binding,lastkey,keycount={},nil,"None",0
local key_status,key_message="Waiting for keyboard",""
local keyframes,uidraws=0,0
local function key_down(k)
    local named=imgui_key(k)
    local idx=named
    if not cfg.direct_keys and type(imgui.get_key_index)=="function" then
        local ok,mapped=pcall(imgui.get_key_index,named)
        if ok and finite(mapped) and mapped>=0 then idx=mapped end
    end
    local ok,down=pcall(imgui.is_key_down,idx)
    if not ok and idx~=named then ok,down=pcall(imgui.is_key_down,named) end
    if not ok then error(tostring(down)) end
    return not not down
end
local function poll_keyboard()
    local pressed={}
    for _,k in ipairs(allkeys) do
        local down=key_down(k)
        if down and not held[k] then pressed[#pressed+1]=k end
        held[k]=down
    end
    for _,k in ipairs(pressed) do
        lastkey,keycount=keyname(k),keycount+1
        if binding then
            if k==27 then binding=nil;key_message="Binding cancelled"
            else
                local conflict=false
                for _,id in ipairs(keyids) do if id~=binding and cfg.keys[id]==k then conflict=true end end
                if conflict then key_message="Already assigned; choose another key"
                elseif validkey(k) then cfg.keys[binding]=k;binding=nil;key_message="Key set - save settings" end
            end
            return
        end
        for _,id in ipairs(keyids) do
            if cfg.keys[id]==k then key_message=keylabels[id].." pressed"; actions[id]() end
        end
    end
end
local function safe_poll()
    local ok,err=pcall(poll_keyboard)
    key_status=ok and "Keyboard polling active" or "Keyboard error: "..tostring(err)
end
cb.on_frame(function() keyframes=keyframes+1; safe_poll() end)
-- Restore preferences, not enable flags or room-relative calibration.
local function get_json(name)
    local ok,t=pcall(function() return json.load_file(name) end)
    return ok and type(t)=="table" and t or nil
end
local function read_cfg(t)
    local a,b=t.steer or {},t.tuck or {}
    if type(a)~="table" then a={} end
    if type(b)~="table" then b={} end
    local s,h=copy(defaults.steer),copy(defaults.tuck)
    s.dead=num(a.dead,s.dead,0,10)
    s.left=num(a.left,s.left,s.dead+.5,100)
    s.right=num(a.right,s.right,s.dead+.5,100)
    h.dead=num(b.dead,h.dead,0,5)
    h.down=num(b.down,h.down,h.dead+.5,100)
    h.up=num(b.up,h.up,h.dead+.5,100)
    for _,pair in ipairs({{s,a},{h,b}}) do
        local c,x=pair[1],pair[2]
        c.smooth=math.floor(num(x.smooth or x.smoothing,c.smooth,0,300))
        c.curve=num(x.curve,c.curve,.4,3)
        c.limit=math.floor(num(x.limit,c.limit,10,100))
        c.invert=x.invert==true
    end
    s.grip=a.grip==true
    s.height_mode=a.height_mode==true
    cfg.steer,cfg.tuck=s,h
    cfg.slot=math.floor(num(t.slot,0,0,3))
    cfg.direct_keys=t.direct_keys==true
    local keys=type(t.keys)=="table" and t.keys or {}
    local used={}
    for _,id in ipairs(keyids) do
        local k=keys[id]
        if not validkey(k) or used[k] then k=defaults.keys[id] end
        if used[k] then for _,candidate in ipairs(allkeys) do if validkey(candidate) and not used[candidate] then k=candidate; break end end end
        cfg.keys[id]=k; used[k]=true
    end
    disarm(S); disarm(T); reset_cal(S); reset_cal(T)
    S.ready,T.ready=false,false
    binding=nil
end
local settings_status="Default settings"
local function save()
    local ok,result=pcall(function() return json.dump_file(FILE,cfg) end)
    settings_status=ok and result and "Settings saved" or "Save failed"
    report(settings_status)
end
local function load()
    local t=get_json(FILE)
    if not t then settings_status="No combined saved settings";return end
    read_cfg(t)
    settings_status="Settings loaded - recalibrate both features"
end
local function import_old()
    local a=get_json("BikeHandlebarSteering.json") or get_json("BikeMotionSteering.json")
    local b=get_json("RiderLean.json")
    if not a and not b then settings_status="No prior settings found";return end
    local s=copy(a or {})
    -- Prefer known-working standard pose and push/pull steering on migration.
    s.grip=false
    s.height_mode=false
    read_cfg({steer=s,tuck=b or {},slot=s.slot,keys={
        steer_toggle=s.toggle,steer_cal=s.cal,tuck_toggle=b and b.hotkey,tuck_cal=b and b.calkey}})
    settings_status="Previous settings imported (standard pose); calibrate and save"
end
if get_json(FILE) then load() else import_old() end
local function btn(label) return imgui.button(label.."##BikeVR") end
local function slider(label,c,k,lo,hi,fmt,integer)
    local fn=integer and imgui.slider_int or imgui.slider_float
    local changed,v=fn(label.."##BikeVR",c[k],lo,hi,fmt)
    if changed and finite(v) then c[k]=clamp(v,lo,hi) end
end
local function checkbox(label,c,k)
    local changed,v=imgui.checkbox(label.."##BikeVR",c[k])
    if changed then c[k]=v end
    return changed
end
local function meter(f)
    imgui.text(string.format("Target %+.0f%% | Output %+.0f%% | Axis %d",f.target*100,f.output*100,axis(f.output)))
    if type(imgui.progress_bar)=="function" then imgui.progress_bar((f.output+1)/2,{220,18},string.format("%+.0f%%",f.output*100)) end
end
local function capture_steer(sign)
    if not ready(S) then note(S,"Calibrate steering first");return end
    local d=steer_delta()*sign
    if d<cfg.steer.dead+.5 then note(S,"Move farther in the requested direction");return end
    cfg.steer[sign<0 and "left" or "right"]=math.min(100,d)
    note(S,"Full steering captured")
end
local function capture_tuck(sign)
    if not ready(T) then note(T,"Calibrate tuck first");return end
    local d=(T.neutral-T.height)*sign
    if d<cfg.tuck.dead+.5 then note(T,"Move head farther in requested direction");return end
    cfg.tuck[sign>0 and "down" or "up"]=math.min(100,d)
    note(T,"Full tuck/upright captured")
end
cb.on_draw_ui(function()
    uidraws=uidraws+1
    safe_poll() -- fallback when render-frame keyboard handling is not firing
    imgui.text("BIKE VR CONTROLS v2.0")
    imgui.text(runtime_status.." | Engine ticks: "..ticks)
    imgui.text("Steering: "..status(S).." | Tuck: "..status(T))
    local oldslot=cfg.slot
    slider("XInput slot",cfg,"slot",0,3,"%d",true)
    if oldslot~=cfg.slot then polls=0; S.output,T.output=0,0 end
    imgui.text(string.format("XInput polls: 0=%d  1=%d  2=%d  3=%d",pollslots[1],pollslots[2],pollslots[3],pollslots[4]))
    imgui.text(string.format("Selected polls: %d | Original X/Y: %s / %s",polls,tostring(rawx),tostring(rawy)))
    imgui.separator()
    imgui.text("MOTION STEERING (X axis)")
    imgui.text(status(S).." | "..S.status)
    imgui.text("Controller IDs: "..(S.ids or "-").." | Invalid samples: "..S.misses)
    if S.ready then imgui.text(string.format("Grip spacing %.1f cm | L/R height %.1f / %.1f cm | Delta %+.1f cm",S.width*100,S.height_l,S.height_r,S.delta or 0)) end
    meter(S)
    if btn(S.armed and "Turn steering OFF" or "Turn steering ON") then toggle(S,"Steering") end
    if btn("Calibrate steering centre") then calibrate_steer() end
    if checkbox("Height steering mode (original)",cfg.steer,"height_mode") then reset_cal(S);note(S,"Mode changed - calibrate steering centre") end
    if checkbox("Use grip pose (optional)",cfg.steer,"grip") then reset_cal(S);S.ready=false;note(S,"Pose source changed - calibrate steering centre") end
    imgui.text(cfg.steer.height_mode and "Lower left hand = left" or "Left hand back = left; height ignored")
    if btn("Capture full left steering") then capture_steer(-1) end
    if btn("Capture full right steering") then capture_steer(1) end
    local s=cfg.steer
    slider("Left full distance (cm)",s,"left",s.dead+.5,100,"%.1f",false)
    slider("Right full distance (cm)",s,"right",s.dead+.5,100,"%.1f",false)
    slider("Steering deadzone (cm)",s,"dead",0,math.min(10,s.left-.5,s.right-.5),"%.1f",false)
    slider("Steering smoothing (ms)",s,"smooth",0,300,"%d",true)
    slider("Steering response curve",s,"curve",.4,3,"%.2f",false)
    slider("Steering maximum (%)",s,"limit",10,100,"%d",true)
    checkbox("Invert steering",s,"invert")
    if btn("Reset steering response") then for _,k in ipairs({"left","right","dead","smooth","curve","limit","invert"}) do s[k]=defaults.steer[k] end end
    imgui.text(S.message)
    imgui.separator()
    imgui.text("RIDER TUCK (Y axis)")
    imgui.text(status(T).." | "..T.status.." | Invalid samples: "..T.misses)
    imgui.text(T.ready and string.format("Head height %.1f cm | Neutral %s",T.height,T.neutral and string.format("%.1f cm",T.neutral) or "not set") or "Headset tracking unavailable")
    meter(T)
    if btn(T.armed and "Turn tuck OFF" or "Turn tuck ON") then toggle(T,"Tuck") end
    if btn("Calibrate tuck neutral") then calibrate_tuck() end
    if btn("Capture full tuck") then capture_tuck(1) end
    if btn("Capture full upright") then capture_tuck(-1) end
    local h=cfg.tuck
    slider("Full tuck distance (cm)",h,"down",h.dead+.5,100,"%.1f",false)
    slider("Full upright distance (cm)",h,"up",h.dead+.5,100,"%.1f",false)
    slider("Tuck deadzone (cm)",h,"dead",0,math.min(5,h.down-.5,h.up-.5),"%.1f",false)
    slider("Tuck smoothing (ms)",h,"smooth",0,300,"%d",true)
    slider("Tuck response curve",h,"curve",.4,3,"%.2f",false)
    slider("Tuck maximum (%)",h,"limit",10,100,"%d",true)
    checkbox("Invert tuck",h,"invert")
    if btn("Reset tuck response") then cfg.tuck=copy(defaults.tuck) end
    imgui.text(T.message)
    imgui.separator()
    imgui.text("HOTKEYS")
    for _,id in ipairs(keyids) do
        imgui.text(keylabels[id]..": "..keyname(cfg.keys[id]))
        if btn("Bind "..keylabels[id]) then binding=id;key_message="Press a letter, number or F1-F12" end
    end
    if binding then
        imgui.text("Binding "..keylabels[binding].." - Escape cancels")
        if btn("Cancel binding") then binding=nil end
    end
    if checkbox("Direct ImGui keys (alternative keyboard mode)",cfg,"direct_keys") then held={} end
    if btn("Reset hotkeys (F6-F9)") then cfg.keys=copy(defaults.keys);binding=nil end
    imgui.text(key_status.." | Last key: "..lastkey.." | Presses: "..keycount)
    imgui.text(string.format("Render keyboard frames: %d | UI draws: %d",keyframes,uidraws))
    imgui.text(key_message)
    imgui.separator()
    if btn("Save all settings") then save() end
    if btn("Load all settings") then load() end
    if btn("Import previous steering / RiderLean settings") then import_old() end
    imgui.text(settings_status)
end)
report("v2.0 loaded")
