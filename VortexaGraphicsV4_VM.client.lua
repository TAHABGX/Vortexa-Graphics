-- VORTEXA GRAPHICS 4.0.0 | Selective VM Edition | Roblox Studio LocalScript
-- Install in StarterPlayer > StarterPlayerScripts. No external code execution.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local Http = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
assert(RunService:IsClient(), "Vortexa must run as a LocalScript")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local terrain = workspace.Terrain
local NAME, VERSION = "VortexaGraphicsV4", "4.0.0"
local CFG = {StartEnabled=true, StartPreset=4, Transition=.22, PhotoAllowed=true, PhotoRadius=100, EnvironmentInterval=.5}
-- Stop older sessions first, so their restore occurs before our snapshots.
for _,name in ipairs({"VortexaGraphicsV2","VortexaGraphicsV3",NAME}) do
    local old=pg:FindFirstChild(name)
    if old then
        local ev=old:FindFirstChild("Shutdown")
        if ev and ev:IsA("BindableEvent") then ev:Fire(); task.wait() end
        if old.Parent then old:Destroy() end
    end
end
-- PURE_BEGIN (also used by offline tests)
local ORDER={"Potato","Low","Medium","High","Ultra","Cinematic"}
local KEYS={"shadows","bloom","rays","depth","reflections","color","atmosphere"}
local MAX={1,1,.25,.4,1,.25,.6}
local FILTERS={"Natural","Golden Hour","Cyberpunk","Dark Realism","Anime","Hollywood","Cold Winter","Monochrome"}
-- brightness, contrast, saturation, tint RGB; intentionally subtle at default strength.
local GRADES={
 {0,.01,.025,255,252,247},
 {.015,.045,.08,255,225,183},
 {-.025,.12,.12,212,195,255},
 {-.075,.15,-.23,203,217,235},
 {.035,.025,.22,255,233,248},
 {-.015,.12,-.07,227,244,255},
 {.01,.06,-.12,201,224,255},
 {0,.10,-1,255,255,255},
}
local THEMES={"Purple","Blue","Red","Minimal Dark"}
local TARGETS={30,60,90,120}
local function copy(a) local b={}; for i,v in ipairs(a) do b[i]=v end; return b end
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<math.huge end
local function member(a,v) for i,x in ipairs(a) do if x==v then return i end end end
local _pb={{{61036,1036,36},{79053,1053,403},{61070,2070,70},{79087,2087,87},{61104,3104,104},{79121,3121,121},{61138,4138,138},{79155,4155,155},{61172,5172,172},{79189,5189,189},{61206,6206,206},{79223,6223,223},{61240,7240,240},{79257,7257,257}},{{61055,1055,1055},{79072,1072,422},{61089,2089,89},{79106,2106,186},{61123,3123,123},{79140,3140,165},{61157,4157,157},{79174,4174,214},{61191,5191,191},{79208,5208,358},{61225,6225,225},{79242,6242,257},{61259,7259,259},{79276,7276,356}},{{61074,1074,1074},{79091,1091,541},{61108,2108,1108},{79125,2125,245},{61142,3142,142},{79159,3159,204},{61176,4176,176},{79193,4193,273},{61210,5210,1210},{79227,5227,627},{61244,6244,1244},{79261,6261,286},{61278,7278,1278},{79295,7295,445}},{{61093,1093,1093},{79110,1110,560},{61127,2127,1127},{79144,2144,364},{61161,3161,1161},{79178,3178,223},{61195,4195,195},{79212,4212,292},{61229,5229,1229},{79246,5246,946},{61263,6263,1263},{79280,6280,325},{61297,7297,1297},{79314,7314,534}},{{61112,1112,1112},{79129,1129,579},{61146,2146,1146},{79163,2163,483},{61180,3180,1180},{79197,3197,272},{61214,4214,1214},{79231,4231,311},{61248,5248,1248},{79265,5265,1165},{61282,6282,1282},{79299,6299,364},{61316,7316,1316},{79333,7333,603}},{{61131,1131,1131},{79148,1148,648},{61165,2165,1165},{79182,2182,602},{61199,3199,1199},{79216,3216,316},{61233,4233,1233},{79250,4250,410},{61267,5267,1267},{79284,5284,1284},{61301,6301,1301},{79318,6318,408},{61335,7335,1335},{79352,7352,672}}}
local function preset(i)
    local f,v={},{}
    for pc,q in ipairs(_pb[i]) do
        local salt=i*19+pc*17
        local opcode,slot,value=(q[1]-salt)/1000,(q[2]-salt)/1000,(q[3]-salt)/1000
        if opcode==61 then f[slot]=value==1 elseif opcode==79 then v[slot]=value else error("Invalid preset VM instruction") end
    end
    return f,v
end
local _bc={{71180,9223,266,309,352},{71317,10360,1403,446,489},{71454,11497,3540,583,626},{71591,12634,12677,720,763},{71728,13771,8814,857,900},{71865,14908,1751,994,1037},{72002,16045,2058,1131,1174},{84139,17182,3225,9268,1311},{92276,18319,17362,14405,1448},{24413,18456,13499,1542,1585},{98550,4593,10636,10679,9722},{48687,17730,6773,15816,1859},{92824,18867,2910,17953,1996},{24961,19004,20047,2090,2133},{61098,8141,8184,12227,2270},{21235,9278,11321,2364,2407},{69372,28415,2458,2501,2544},{49509,18552,7595,17638,2681},{39646,19689,18732,3775,2818},{25783,19826,26869,2912,2955},{61920,9963,10006,13049,3092},{22057,9100,12143,3186,3229},{70194,29237,3280,3323,3366},{22331,9374,12417,3460,3503},{22468,10511,12554,3597,3640},{40605,20648,14691,9734,3777},{26742,20785,35828,3871,3914},{94879,20922,13965,7008,4051},{27016,21059,36102,4145,4188},{87153,7196,7239,14282,4325},{101290,7333,13376,13419,6462},{41427,21470,16513,11556,4599},{27564,21607,42650,4693,4736},{95701,21744,7787,8830,4873},{27838,21881,42924,4967,5010},{63975,8018,8061,15104,5147},{102112,8155,14198,14241,7284},{18249,11292,11335,16378,5421},{18386,12429,12472,17515,5558},{102523,8566,11609,12652,13695}}
local function adaptiveStep(...)
    local r={...}; local pc=1
    for _=1,128 do
        local q=_bc[pc]; if not q then error("Invalid VM instruction") end
        local function d(i) return (q[i]-pc*137-i*43)/1000 end
        local o,a,b=d(1),d(2),d(3)
        if o==71 then r[a]=b
        elseif o==19 then r[a]=r[b]
        elseif o==83 then r[a]=r[b]-r[d(4)]
        elseif o==47 then r[a]=r[b]*r[d(4)]
        elseif o==91 then r[a]=r[b]<r[d(4)]
        elseif o==37 then r[a]=r[b]<=r[d(4)]
        elseif o==59 then r[a]=r[b]+r[d(4)]
        elseif o==23 then if not r[a] then pc=b-1 end
        elseif o==67 then pc=a-1
        elseif o==13 then r[a]=math.min(r[b],r[d(4)])
        elseif o==97 then return r[a],r[b],r[d(4)],r[d(5)]
        else error("Unknown VM opcode") end
        pc=pc+1
    end
    error("VM step budget exceeded")
end
local function smooth(a,b,x) local t=clamp((x-a)/(b-a),0,1); return t*t*(3-2*t) end
local function daylight(hour) return smooth(5,8,hour)*(1-smooth(17,20,hour)) end
local function validate(d)
    if type(d)~="table" or d.schema~=1 or not finite(d.index) or d.index%1~=0 or not ORDER[d.index] then return nil,"schema/index" end
    if type(d.flags)~="table" or type(d.values)~="table" or #d.flags~=7 or #d.values~=7 then return nil,"effects" end
    for i=1,7 do if type(d.flags[i])~="boolean" or not finite(d.values[i]) or d.values[i]<0 or d.values[i]>MAX[i] then return nil,"effect "..i end end
    if not member(FILTERS,d.filter) or not finite(d.strength) or d.strength<0 or d.strength>1 then return nil,"filter" end
    if not member(THEMES,d.theme) or (d.lang~="TR" and d.lang~="EN") or not member(TARGETS,d.target) then return nil,"preferences" end
    for _,k in ipairs({"dynamic","indoor","respect"}) do if type(d[k])~="boolean" then return nil,k end end
    local ranges={waterTransparency={0,1},waveSize={0,1},waveSpeed={0,100},haze={0,5},glare={0,3},brightness={-.25,.25},saturation={-1,1},warmth={-1,1}}
    for k,r in pairs(ranges) do if not finite(d[k]) or d[k]<r[1] or d[k]>r[2] then return nil,k end end
    return d
end
local function versionParts(v)
    if type(v)~="string" or #v>24 then return nil end
    local a,b,c=v:match("^(%d+)%.(%d+)%.(%d+)$"); if a then return {tonumber(a),tonumber(b),tonumber(c)} end
end
local function newer(a,b)
    a,b=versionParts(a),versionParts(b); if not a or not b then return false end
    for i=1,3 do if a[i]~=b[i] then return a[i]>b[i] end end; return false
end
-- PURE_END
local S={index=CFG.StartPreset,ceiling=CFG.StartPreset,enabled=CFG.StartEnabled,compare=false,custom=false,
 adaptive=false,target=60,showFPS=true,dynamic=true,indoor=true,respect=true,filter="Natural",strength=.7,
 waterTransparency=.3,waveSize=.12,waveSpeed=10,haze=.6,glare=.2,brightness=0,saturation=0,warmth=0,
 lang="EN",theme="Purple",fov=70,focus=65,autoFocus=false,roll=0,speed=16,bars=false,photo=false,hidden=false,
 key="RightShift",cleanCapture=false,down=0,up=0,last=os.clock()}
S.flags,S.values=preset(S.index)
local closed=false
local conns,uiConns={},{}
local owned,tracked,animations={},{},{}
local indoorState,insideVotes=false,0
local currentFPS,frameMS,history=0,0,{}
local minFPS,maxFPS,sumFPS,sampleCount=math.huge,0,0,0
local beforeFPS,afterFPS=nil,nil
local savedCustom
local refresh,apply,build,stopPhoto,syncLoops,cleanup
local function connect(signal,fn,ui)
    local c=signal:Connect(fn); table.insert(ui and uiConns or conns,c); return c
end
local function disconnectAll(list) for _,c in ipairs(list) do c:Disconnect() end; table.clear(list) end
local function read(o,k) return pcall(function() return o[k] end) end
local function write(o,k,v) return pcall(function() o[k]=v end) end
local function same(a,b)
    if type(a)=="number" and type(b)=="number" then return math.abs(a-b)<.0001 end
    return a==b
end
-- Borrowed properties: restore only if still equal to our last write. A foreign change
-- becomes the new baseline on the next intentional write. No foreign instances destroyed.
local function borrow(o,k,v)
    local ok,cur=read(o,k); if not ok then return end
    tracked[o]=tracked[o] or {}; local t=tracked[o][k]
    if not t then t={base=cur,last=cur}; tracked[o][k]=t
    elseif not same(cur,t.last) then
        t.base=cur; t.last=cur
        if same(t.goal,v) then return end
    end
    if same(t.goal,v) and not same(cur,v) then return end
    t.goal=v
    if not same(cur,v) then
        if not write(o,k,v) then return end
        local ok2,actual=read(o,k); if ok2 then t.last=actual end
    else t.last=cur end
end
local function restore(o,k)
    local props=tracked[o]; local t=props and props[k]; if not t then return end
    local ok,cur=read(o,k); if ok and same(cur,t.last) then write(o,k,t.base) end
    props[k]=nil; if not next(props) then tracked[o]=nil end
end
local function restoreList(o,keys) for _,k in ipairs(keys) do restore(o,k) end end
local function restoreAllBorrowed()
    local work={}; for o,props in pairs(tracked) do for k in pairs(props) do work[#work+1]={o,k} end end
    for _,p in ipairs(work) do restore(p[1],p[2]) end
end
local function drop(class)
    local o=owned[class]; if not o then return end
    if animations[o] then animations[o].t:Cancel(); animations[o]=nil end
    owned[class]=nil; o:Destroy()
end
local function ownValues(o,props)
    local old=animations[o]; local changed=false
    for k,v in pairs(props) do if not old or not same(old.goal[k],v) then changed=true; break end end
    if not changed then return end
    if old then old.t:Cancel() end
    local t=TweenService:Create(o,TweenInfo.new(CFG.Transition,Enum.EasingStyle.Quad),props)
    animations[o]={t=t,goal=props}; t:Play()
end
local function foreign(class)
    local result={}
    for _,parent in ipairs({Lighting,workspace.CurrentCamera}) do
        for _,o in ipairs(parent:GetChildren()) do if o:IsA(class) and o~=owned[class] then result[#result+1]=o end end
    end
    return result
end
local suppressed={}
local conflicts={}
local function effect(class,on,props)
    local others=foreign(class); local active=false
    -- Restore only this class's previous suppression first when policy changes/off.
    if not on or S.respect then
        for o,c in pairs(suppressed) do if c==class then restore(o,"Enabled"); suppressed[o]=nil end end
    end
    if not on then drop(class); conflicts[class]=nil; return end
    for _,o in ipairs(others) do
        if S.respect then if o.Enabled then active=true end
        else borrow(o,"Enabled",false); suppressed[o]=class; if o.Enabled then active=true end end
    end
    if active then conflicts[class]=true; drop(class); return end
    conflicts[class]=nil
    local o=owned[class]
    if o and not o.Parent then drop(class); o=nil end
    if not o then
        o=Instance.new(class); o.Name=NAME.."_"..class
        for k,v in pairs(props) do o[k]=v end
        o.Parent=Lighting; owned[class]=o
    else ownValues(o,props) end
end
local borrowedAtmos
local function atmosphere(on,props)
    local a
    for _,o in ipairs(Lighting:GetChildren()) do if o:IsA("Atmosphere") and o~=owned.Atmosphere then a=o; break end end
    if not a then a=owned.Atmosphere end
    if borrowedAtmos and (not on or borrowedAtmos~=a) then restoreList(borrowedAtmos,{"Density","Haze","Glare"}); borrowedAtmos=nil end
    if not on then drop("Atmosphere"); return end
    if a and a~=owned.Atmosphere then
        drop("Atmosphere"); borrowedAtmos=a; for k,v in pairs(props) do borrow(a,k,v) end
    else
        local o=owned.Atmosphere
        if o and not o.Parent then drop("Atmosphere"); o=nil end
        if not o then o=Instance.new("Atmosphere"); o.Name=NAME.."_Atmosphere"; for k,v in pairs(props) do o[k]=v end; o.Parent=Lighting; owned.Atmosphere=o
        else ownValues(o,props) end
    end
end
local WATER_KEYS={"WaterReflectance","WaterTransparency","WaterWaveSize","WaterWaveSpeed"}
local function clearVisuals()
    local classes={}; for k in pairs(owned) do classes[#classes+1]=k end; for _,k in ipairs(classes) do drop(k) end
    restoreAllBorrowed(); borrowedAtmos=nil; table.clear(suppressed); table.clear(conflicts)
end
local function rayParams()
    local p=RaycastParams.new(); p.FilterType=Enum.RaycastFilterType.Exclude; p.IgnoreWater=true
    p.FilterDescendantsInstances=player.Character and {player.Character} or {}; return p
end
local function detectIndoor(cam)
    local pos=cam.CFrame.Position; local p=rayParams(); local count=0
    for _,offset in ipairs({Vector3.zero,Vector3.new(3,0,0),Vector3.new(-3,0,0)}) do
        local hit=workspace:Raycast(pos+offset,Vector3.new(0,30,0),p)
        if hit and (not hit.Instance:IsA("BasePart") or hit.Instance.Transparency<.95) then count=count+1 end
    end
    return count>=2
end
local autoDistance=65
apply=function()
    if closed then return end
    if not S.enabled or S.compare then clearVisuals(); return end
    local f,v=S.flags,S.values
    local day=S.dynamic and daylight(Lighting.ClockTime) or 1
    local indoors=S.indoor and indoorState
    local outdoor=indoors and .25 or 1
    borrow(Lighting,"GlobalShadows",f[1]); if f[1] then borrow(Lighting,"ShadowSoftness",v[1]) else restore(Lighting,"ShadowSoftness") end
    -- Small exposure offset relative to the game's own baseline, never ClockTime.
    if S.dynamic and S.index>2 then
        local t=tracked[Lighting] and tracked[Lighting].ExposureCompensation
        local cur=Lighting.ExposureCompensation
        local baseline=t and same(cur,t.last) and t.base or cur
        local delta=(day*.12-.04)*(indoors and .5 or 1)
        borrow(Lighting,"ExposureCompensation",clamp(baseline+delta,-5,5))
    else restore(Lighting,"ExposureCompensation") end
    if f[5] then
        borrow(Lighting,"EnvironmentSpecularScale",v[5]); borrow(Lighting,"EnvironmentDiffuseScale",.35+.35*v[5])
        borrow(terrain,"WaterReflectance",v[5]*.65); borrow(terrain,"WaterTransparency",S.waterTransparency)
        borrow(terrain,"WaterWaveSize",S.waveSize); borrow(terrain,"WaterWaveSpeed",S.waveSpeed)
    else restoreList(Lighting,{"EnvironmentSpecularScale","EnvironmentDiffuseScale"}); restoreList(terrain,WATER_KEYS) end
    effect("BloomEffect",f[2],{Intensity=v[2]*(.72+.28*day)*(indoors and .75 or 1),Size=24,Threshold=1.1})
    effect("SunRaysEffect",f[3],{Intensity=v[3]*day*outdoor,Spread=.8})
    local distance=(S.photo and S.autoFocus) and autoDistance or S.focus
    effect("DepthOfFieldEffect",f[4],{FarIntensity=v[4],NearIntensity=S.photo and v[4]*.35 or 0,FocusDistance=distance,InFocusRadius=math.max(8,distance*.75)})
    local g=GRADES[member(FILTERS,S.filter) or 1]; local w=S.strength
    local tint=Color3.new(1,1,1):Lerp(Color3.fromRGB(g[4],g[5],g[6]),w)
    local warm=S.warmth; local tone=Color3.new(1,1,1):Lerp(warm>=0 and Color3.fromRGB(255,229,195) or Color3.fromRGB(202,227,255),math.abs(warm))
    tint=Color3.new(tint.R*tone.R,tint.G*tone.G,tint.B*tone.B)
    if S.dynamic then tint=tint:Lerp(Color3.fromRGB(212,225,255),(1-day)*.12) end
    effect("ColorCorrectionEffect",f[6],{Brightness=clamp(g[1]*w+S.brightness,-1,1),Contrast=clamp(v[6]+g[2]*w,-1,1),Saturation=clamp(g[3]*w+S.saturation,-1,1),TintColor=tint})
    atmosphere(f[7],{Density=v[7]*(indoors and .55 or 1),Haze=S.haze*outdoor,Glare=f[3] and S.glare*day*outdoor or 0})
end
local pending=false
local function queueApply()
    if pending then return end; pending=true
    task.delay(.06,function() pending=false; if not closed then apply() end end)
end
local function resetAdaptive() S.down,S.up,S.last=0,0,os.clock() end
local function markCustom() S.custom=true; S.adaptive=false; resetAdaptive() end
local function choose(i)
    S.index,S.ceiling=i,i; S.flags,S.values=preset(i); S.custom=false; S.enabled=true; S.compare=false; S.adaptive=false
    resetAdaptive(); apply(); refresh(); syncLoops()
end
local function snapshot()
    return {schema=1,index=S.index,flags=copy(S.flags),values=copy(S.values),filter=S.filter,strength=S.strength,theme=S.theme,lang=S.lang,target=S.target,
      dynamic=S.dynamic,indoor=S.indoor,respect=S.respect,waterTransparency=S.waterTransparency,waveSize=S.waveSize,waveSpeed=S.waveSpeed,haze=S.haze,glare=S.glare,brightness=S.brightness,saturation=S.saturation,warmth=S.warmth}
end
local function loadSnapshot(d)
    local valid,err=validate(d); if not valid then return false,err end
    local allowed=snapshot()
    for k,v in pairs(d) do if k~="schema" and allowed[k]~=nil then S[k]=type(v)=="table" and copy(v) or v end end
    S.ceiling=S.index; S.enabled=true; S.compare=false; markCustom(); apply(); build(); syncLoops(); return true
end
-- Photo camera: opt-in, bounded, collision-aware, no character or world edits.
local photoCam,camSaved,photoOrigin,camPos,camYaw,camPitch
local held,pressed={},{}
local look=false
local photoConn
local actionName=NAME.."_PhotoKeys"
local keymap={W="forward",S="back",A="left",D="right",E="up",Q="down",Left="yawL",Right="yawR",Up="pitchU",Down="pitchD"}
local function down(k) return held[k] or pressed[k] end
local function photoAction(_,state,input)
    local k=keymap[input.KeyCode.Name]; if not k then return Enum.ContextActionResult.Pass end
    if UIS:GetFocusedTextBox() then pressed[k]=nil; return Enum.ContextActionResult.Pass end
    pressed[k]=state==Enum.UserInputState.Begin or (state==Enum.UserInputState.Change and pressed[k]) or nil
    return Enum.ContextActionResult.Sink
end
stopPhoto=function()
    if not S.photo then return end
    S.photo=false; look=false; table.clear(held); table.clear(pressed)
    CAS:UnbindAction(actionName)
    if photoConn then photoConn:Disconnect(); photoConn=nil end
    if photoCam and camSaved and photoCam.Parent then
        -- Do not overwrite a replacement camera or a camera controller that took over.
        if photoCam.CameraType==Enum.CameraType.Scriptable then
            photoCam.CFrame=camSaved.cf; photoCam.Focus=camSaved.focus; photoCam.FieldOfView=camSaved.fov
            if camSaved.subject and camSaved.subject.Parent then photoCam.CameraSubject=camSaved.subject end
            photoCam.CameraType=camSaved.kind
        end
    end
    photoCam,camSaved=nil,nil; S.hidden=false; S.cleanCapture=false; autoDistance=S.focus
    if not closed then apply(); refresh(); syncLoops() end
end
local function startPhoto()
    if S.photo or not CFG.PhotoAllowed then return end
    local cam=workspace.CurrentCamera; if not cam or cam.CameraType==Enum.CameraType.Scriptable then return end
    photoCam=cam; camSaved={cf=cam.CFrame,focus=cam.Focus,fov=cam.FieldOfView,kind=cam.CameraType,subject=cam.CameraSubject}
    photoOrigin=cam.CFrame.Position; camPos=photoOrigin
    local p,y=cam.CFrame:ToOrientation(); camYaw,camPitch=y,p
    S.photo=true; cam.CameraType=Enum.CameraType.Scriptable
    local keys={}; for k in pairs(keymap) do keys[#keys+1]=Enum.KeyCode[k] end
    CAS:BindActionAtPriority(actionName,photoAction,false,Enum.ContextActionPriority.High.Value+10,table.unpack(keys))
    photoConn=RunService.PreRender:Connect(function(dt)
        if not S.photo or closed then return end
        if workspace.CurrentCamera~=cam or cam.CameraType~=Enum.CameraType.Scriptable then stopPhoto(); return end
        dt=math.min(dt,.1)
        local yaw=(down("yawL") and 1 or 0)-(down("yawR") and 1 or 0)
        local pitch=(down("pitchU") and 1 or 0)-(down("pitchD") and 1 or 0)
        camYaw=camYaw+yaw*dt*1.5; camPitch=clamp(camPitch+pitch*dt*1.5,-1.48,1.48)
        local rot=CFrame.fromOrientation(camPitch,camYaw,math.rad(S.roll))
        local v=Vector3.new((down("right") and 1 or 0)-(down("left") and 1 or 0),(down("up") and 1 or 0)-(down("down") and 1 or 0),(down("back") and 1 or 0)-(down("forward") and 1 or 0))
        if v.Magnitude>0 then
            local delta=rot:VectorToWorldSpace(v.Unit)*S.speed*dt
            local hit=workspace:Raycast(camPos,delta,rayParams()); if hit then delta=delta.Unit*math.max(0,hit.Distance-.5) end
            local nextPos=camPos+delta; local offset=nextPos-photoOrigin
            if offset.Magnitude>CFG.PhotoRadius then nextPos=photoOrigin+offset.Unit*CFG.PhotoRadius end
            camPos=nextPos
        end
        local target=CFrame.new(camPos)*rot
        cam.CFrame=cam.CFrame:Lerp(target,1-math.exp(-14*dt)); cam.Focus=cam.CFrame*CFrame.new(0,0,-(S.autoFocus and autoDistance or S.focus))
        cam.FieldOfView=S.fov
    end)
    apply(); refresh(); syncLoops()
end
-- Interface: safe-area ScreenGui, responsive sidebar and scrolling pages.
local function make(class,parent,props)
    local o=Instance.new(class); for k,v in pairs(props or {}) do o[k]=v end; o.Parent=parent; return o
end
local function round(o,r) make("UICorner",o,{CornerRadius=UDim.new(0,r or 9)}) end
local palette={Purple=Color3.fromRGB(133,91,235),Blue=Color3.fromRGB(55,126,225),Red=Color3.fromRGB(207,70,88),["Minimal Dark"]=Color3.fromRGB(104,112,126)}
local C={bg=Color3.fromRGB(17,18,25),side=Color3.fromRGB(23,24,34),surface=Color3.fromRGB(34,36,48),text=Color3.fromRGB(242,243,250),muted=Color3.fromRGB(171,175,192),good=Color3.fromRGB(69,177,126)}
local function tr(en,turkish) return S.lang=="TR" and turkish or en end
local function label(parent,text,size,props)
    local p={BackgroundTransparency=1,Text=text,TextSize=size or 14,Font=Enum.Font.GothamMedium,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,Size=UDim2.new(1,0,0,30)}
    for k,v in pairs(props or {}) do p[k]=v end; return make("TextLabel",parent,p)
end
local function button(parent,text,props)
    local p={Text=text,TextSize=13,Font=Enum.Font.GothamMedium,TextColor3=C.text,TextWrapped=true,BackgroundColor3=C.surface,BorderSizePixel=0,Size=UDim2.new(1,0,0,39),AutoButtonColor=true}
    for k,v in pairs(props or {}) do p[k]=v end; local b=make("TextButton",parent,p); round(b); return b
end
local gui=make("ScreenGui",pg,{Name=NAME,ResetOnSpawn=false,DisplayOrder=50,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local shutdown=make("BindableEvent",gui,{Name="Shutdown"})
local launch=button(gui,"GRAPHICS",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-10,0,8),Size=UDim2.fromOffset(108,38)})
local hud=label(gui,"-- FPS",13,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-10,0,52),Size=UDim2.fromOffset(108,25),TextXAlignment=Enum.TextXAlignment.Center,BackgroundTransparency=.2,BackgroundColor3=C.bg}); round(hud)
local bar1=make("Frame",gui,{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Size=UDim2.fromScale(1,.105),Visible=false,ZIndex=1})
local bar2=make("Frame",gui,{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.fromScale(1,.105),Visible=false,ZIndex=1})
launch.ZIndex=5; hud.ZIndex=5
local panel=make("CanvasGroup",gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(700,500),BackgroundColor3=C.bg,BorderSizePixel=0,ZIndex=4}); round(panel,14)
local photoPad=make("Frame",gui,{BackgroundTransparency=1,Size=UDim2.fromOffset(216,126),Position=UDim2.new(0,12,1,-142),Visible=false,ZIndex=5})
local padLayout=make("UIGridLayout",photoPad,{CellSize=UDim2.fromOffset(50,38),CellPadding=UDim2.fromOffset(4,4),SortOrder=Enum.SortOrder.LayoutOrder})
for i,entry in ipairs({{"↶","yawL"},{"↑","forward"},{"↷","yawR"},{"+Y","up"},{"←","left"},{"↓","back"},{"→","right"},{"-Y","down"},{"Look ↑","pitchU"},{"Look ↓","pitchD"}}) do
    local b=button(photoPad,entry[1],{LayoutOrder=i,ZIndex=6})
    connect(b.InputBegan,function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then held[entry[2]]=input end end)
    connect(b.InputEnded,function(input) if held[entry[2]]==input then held[entry[2]]=nil end end)
end
local pages={"Dashboard","Graphics","Filters","Camera","Performance","Settings","About"}
local pageTR={"Panel","Grafikler","Filtreler","Kamera","Performans","Ayarlar","Hakkında"}
local effectEN={"Dynamic Shadows","Bloom","Sun Rays","Depth of Field","Reflections & Water","Color Correction","Atmosphere"}
local effectTR={"Dinamik gölgeler","Işık parlaması","Güneş ışınları","Alan derinliği","Yansıma ve su","Renk düzenleme","Atmosfer"}
local activePage=1
local shown=true
local motion
local drag
local updater={}
local perfText,graphBars,versionText,configBox,feedback
local function stopDrag() if drag then if drag.scroll and drag.scroll.Parent then drag.scroll.ScrollingEnabled=true end; drag=nil end end
local function toggle(show)
    if closed then return end
    stopDrag(); if show then table.clear(held); look=false; S.cleanCapture=false end; shown=show; S.hidden=not show
    if motion then motion:Cancel() end; panel.Visible=true
    motion=TweenService:Create(panel,TweenInfo.new(.18,Enum.EasingStyle.Quad),{GroupTransparency=show and 0 or 1})
    motion.Completed:Once(function(state) if state==Enum.PlaybackState.Completed and not shown and not closed then panel.Visible=false end end); motion:Play(); refresh(); syncLoops()
end
local function resize()
    local cam=workspace.CurrentCamera; if not cam then return end
    local v=cam.ViewportSize; if v.X<1 or v.Y<1 then return end
    panel.Size=UDim2.fromOffset(math.max(1,math.min(760,v.X-16)),math.max(1,math.min(540,v.Y-75)))
end
local function textState(b,name,val)
    b.Text=name..": "..(val and tr("ON","AÇIK") or tr("OFF","KAPALI")); b.BackgroundColor3=val and palette[S.theme] or C.surface
end
local function updateVersion()
    if not versionText or not versionText.Parent then return end
    local latest=RS:GetAttribute("VortexaLatestVersion"); local state=RS:GetAttribute("VortexaVersionStatus")
    if state=="OK" and versionParts(latest) then versionText.Text=(newer(latest,VERSION) and tr("Update available: ","Güncelleme var: ") or tr("Published: ","Yayındaki: "))..latest.." / "..VERSION
    else versionText.Text=tr("Version check: ","Sürüm kontrolü: ")..(state or tr("offline / optional server script","çevrimdışı / isteğe bağlı sunucu scripti")) end
end
local function updatePerformance()
    hud.Text=currentFPS>0 and string.format("%.0f FPS",currentFPS) or "-- FPS"
    if not perfText or not perfText.Parent then return end
    local avg=sampleCount>0 and sumFPS/sampleCount or 0
    perfText.Text=string.format("FPS %.0f   |   %.1f ms\nMIN %.0f   AVG %.0f   MAX %.0f\n%s: %s / %s\n%s: %s   %s: %s",currentFPS,frameMS,sampleCount>0 and minFPS or 0,avg,maxFPS,tr("Quality","Kalite"),S.custom and "Custom" or ORDER[S.index],ORDER[S.ceiling],"Before",beforeFPS and string.format("%.0f",beforeFPS) or "--","After",afterFPS and string.format("%.0f",afterFPS) or "--")
    if graphBars then
        local cap=math.max(60,S.target,maxFPS)
        for i,b in ipairs(graphBars) do local j=#history-#graphBars+i; local n=history[j] or 0; b.Size=UDim2.new(1/#graphBars,-2,n/cap,0); b.BackgroundColor3=n>=S.target*.8 and C.good or palette[S.theme] end
    end
end
refresh=function()
    if closed then return end
    launch.Visible=not S.cleanCapture; launch.Text=shown and tr("HIDE","GİZLE") or tr("GRAPHICS","GRAFİK"); launch.BackgroundColor3=palette[S.theme]
    hud.Visible=S.showFPS and not S.cleanCapture and not (S.photo and S.hidden); bar1.Visible=S.bars and S.photo; bar2.Visible=bar1.Visible
    photoPad.Visible=S.photo and UIS.TouchEnabled and S.hidden and not S.cleanCapture
    for _,fn in ipairs(updater) do fn() end
    updateVersion(); updatePerformance()
end
local function edit(fn) fn(); markCustom(); queueApply(); refresh(); syncLoops() end
local function action(fn) fn(); refresh(); syncLoops() end
build=function()
    if closed then return end
    stopDrag(); disconnectAll(uiConns); table.clear(updater); panel:ClearAllChildren(); round(panel,14)
    perfText,graphBars,versionText,configBox,feedback=nil,nil,nil,nil,nil
    local accent=palette[S.theme]
    local header=make("Frame",panel,{BackgroundColor3=C.side,BorderSizePixel=0,Size=UDim2.new(1,0,0,58)})
    label(header,"VORTEXA  /  GRAPHICS",18,{Position=UDim2.fromOffset(14,5),Size=UDim2.new(1,-105,0,25)})
    label(header,"4.0.0  •  CINEMATIC REVOLUTION",10,{TextColor3=accent,Position=UDim2.fromOffset(14,30),Size=UDim2.new(1,-105,0,20)})
    local mini=button(header,"–",{Position=UDim2.new(1,-86,0,12),Size=UDim2.fromOffset(32,32),TextSize=20})
    local exit=button(header,"×",{Position=UDim2.new(1,-46,0,12),Size=UDim2.fromOffset(32,32),TextSize=20})
    connect(mini.Activated,function() toggle(false) end,true); connect(exit.Activated,function() cleanup(true) end,true)
    local side=make("ScrollingFrame",panel,{Position=UDim2.fromOffset(0,58),Size=UDim2.new(.27,0,1,-58),BackgroundColor3=C.side,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y})
    make("UIPadding",side,{PaddingTop=UDim.new(0,8),PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6),PaddingBottom=UDim.new(0,8)})
    make("UIListLayout",side,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
    for i,p in ipairs(pages) do
        local b=button(side,tr(p,pageTR[i]),{LayoutOrder=i,BackgroundColor3=i==activePage and accent or C.surface,TextSize=12})
        connect(b.Activated,function() activePage=i; build(); syncLoops() end,true)
    end
    local scroll=make("ScrollingFrame",panel,{Position=UDim2.new(.27,0,0,58),Size=UDim2.new(.73,0,1,-58),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y})
    make("UIPadding",scroll,{PaddingTop=UDim.new(0,10),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)})
    make("UIListLayout",scroll,{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
    local order=0
    local function nextOrder() order=order+1; return order end
    local function heading(a,b) return label(scroll,tr(a,b),18,{LayoutOrder=nextOrder(),Size=UDim2.new(1,0,0,32)}) end
    local function note(a,b,h) return label(scroll,tr(a,b),12,{LayoutOrder=nextOrder(),TextColor3=C.muted,Size=UDim2.new(1,0,0,h or 45)}) end
    local function btn(a,b,fn)
        local o=button(scroll,tr(a,b),{LayoutOrder=nextOrder()}); connect(o.Activated,fn,true); return o
    end
    local function toggleRow(a,b,get,set,custom)
        local o=btn(a,b,function() if custom then edit(function() set(not get()) end) else action(function() set(not get()); apply() end) end end)
        updater[#updater+1]=function() textState(o,tr(a,b),get()) end; return o
    end
    local function slider(a,b,lo,hi,step,get,set,custom,fmt)
        local row=make("Frame",scroll,{BackgroundColor3=C.surface,BorderSizePixel=0,Size=UDim2.new(1,0,0,68),LayoutOrder=nextOrder()}); round(row)
        local title=label(row,"",12,{Position=UDim2.fromOffset(8,3),Size=UDim2.new(1,-16,0,24)})
        local track=make("Frame",row,{BackgroundColor3=C.bg,BorderSizePixel=0,Active=true,Position=UDim2.fromOffset(39,35),Size=UDim2.new(1,-78,0,21)}); round(track,6)
        local fill=make("Frame",track,{BackgroundColor3=accent,BorderSizePixel=0,Size=UDim2.fromScale(0,1)}); round(fill,6)
        local minus=button(row,"−",{Position=UDim2.fromOffset(3,31),Size=UDim2.fromOffset(31,30)})
        local plus=button(row,"+",{Position=UDim2.new(1,-34,0,31),Size=UDim2.fromOffset(31,30)})
        local function change(v)
            v=clamp(lo+math.floor((v-lo)/step+.5)*step,lo,hi)
            if custom then edit(function() set(v) end) else set(v); queueApply(); refresh() end
        end
        local function at(x) if track.AbsoluteSize.X>0 then change(lo+(hi-lo)*clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)) end end
        connect(minus.Activated,function() change(get()-step) end,true); connect(plus.Activated,function() change(get()+step) end,true)
        connect(track.InputBegan,function(input)
            if drag then return end
            if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
                drag={input=input,mouse=input.UserInputType==Enum.UserInputType.MouseButton1,at=at,scroll=scroll}; scroll.ScrollingEnabled=false; at(input.Position.X)
            end
        end,true)
        updater[#updater+1]=function() title.Text=tr(a,b)..": "..string.format(fmt or "%.2f",get()); fill.Size=UDim2.fromScale(clamp((get()-lo)/(hi-lo),0,1),1) end
    end
    local function field(k) return function() return S[k] end,function(v) S[k]=v end end
    local function fieldToggle(a,b,k,custom) local g,s=field(k); toggleRow(a,b,g,s,custom) end
    local function fieldSlider(a,b,k,lo,hi,step,custom,fmt) local g,s=field(k); slider(a,b,lo,hi,step,g,s,custom,fmt) end
    if activePage==1 then
        heading("Overview","Genel Bakış")
        local status=note("","",64); updater[#updater+1]=function() status.Text=(not S.enabled or S.compare) and tr("Original graphics","Orijinal grafikler") or (tr("Active: ","Aktif: ")..(S.custom and "Custom" or ORDER[S.index]).." / "..S.filter.."\n"..(indoorState and tr("Indoor estimate","İç mekân tahmini") or tr("Outdoor estimate","Dış mekân tahmini"))) end
        toggleRow("Shaders","Shader sistemi",function() return S.enabled end,function(v) S.enabled=v; S.compare=false; resetAdaptive() end)
        local compare=btn("Before / After","Önce / Sonra",function() if not S.enabled then S.enabled=true; S.compare=false else S.compare=not S.compare end; resetAdaptive(); apply(); refresh(); syncLoops() end)
        updater[#updater+1]=function() compare.Text=S.compare and tr("Show AFTER","SONRA görünümü") or tr("Show BEFORE","ÖNCE görünümü") end
        btn("Cinematic Mode","Sinematik mod",function() choose(6); S.showFPS=false; toggle(false); syncLoops() end)
        btn("Restore original graphics","Orijinal grafikleri geri yükle",function() stopPhoto(); S.enabled=false; S.compare=false; S.adaptive=false; clearVisuals(); refresh(); syncLoops() end)
        local conflict=note("","",68); updater[#updater+1]=function() local n=0; for _ in pairs(conflicts) do n=n+1 end; conflict.Text=tr("Existing active effect classes preserved: ","Korunan mevcut efekt türleri: ")..n.."\n"..tr("Change compatibility in Settings.","Uyumluluğu Ayarlar bölümünden değiştir.") end
    elseif activePage==2 then
        heading("Graphics presets","Grafik profilleri")
        for i,p in ipairs(ORDER) do local b=btn(p,p,function() choose(i) end); updater[#updater+1]=function() b.BackgroundColor3=not S.custom and i==S.index and accent or C.surface end end
        heading("Effects & intensity","Efektler ve yoğunluk")
        for i,name in ipairs(effectEN) do
            toggleRow(name,effectTR[i],function() return S.flags[i] end,function(v) S.flags[i]=v end,true)
            slider(i==1 and "Softness" or i==7 and "Density" or "Intensity",i==1 and "Yumuşaklık" or i==7 and "Yoğunluk" or "Güç",0,MAX[i],MAX[i]/50,function() return S.values[i] end,function(v) S.values[i]=v end,true)
        end
        heading("Environment","Çevre")
        fieldToggle("Dynamic day/night","Dinamik gündüz/gece","dynamic",true); fieldToggle("Indoor detection","İç mekân algılama","indoor",true)
        fieldSlider("Water transparency","Su şeffaflığı","waterTransparency",0,1,.02,true)
        fieldSlider("Wave size","Dalga boyutu","waveSize",0,1,.02,true)
        fieldSlider("Wave speed","Dalga hızı","waveSpeed",0,100,2,true,"%.0f")
        fieldSlider("Atmosphere haze","Atmosfer sisi","haze",0,5,.1,true)
        fieldSlider("Atmosphere glare","Atmosfer parlaması","glare",0,3,.05,true)
        note("Water / atmosphere controls require their effects to be enabled.","Su ve atmosfer ayarları için ilgili efektler açık olmalıdır.")
    elseif activePage==3 then
        heading("Cinematic filters","Sinematik filtreler")
        for _,f in ipairs(FILTERS) do local b=btn(f,f,function() S.filter=f; S.flags[6]=true; S.enabled=true; S.compare=false; markCustom(); apply(); refresh(); syncLoops() end); updater[#updater+1]=function() b.BackgroundColor3=S.filter==f and accent or C.surface end end
        fieldSlider("Filter strength","Filtre gücü","strength",0,1,.02,true)
        fieldSlider("Brightness","Parlaklık","brightness",-.25,.25,.01,true)
        fieldSlider("Saturation","Doygunluk","saturation",-1,1,.04,true)
        fieldSlider("Temperature tint","Sıcaklık tonu","warmth",-1,1,.04,true)
        note("Color filters use ColorCorrectionEffect, not custom GPU shaders.","Filtreler ColorCorrectionEffect kullanır; özel GPU shader değildir.")
    elseif activePage==4 then
        heading("Photo & camera","Fotoğraf ve kamera")
        local pb=btn("Enter Photo Mode","Fotoğraf moduna gir",function() if S.photo then stopPhoto() else startPhoto() end end)
        updater[#updater+1]=function() pb.Text=S.photo and tr("Exit Photo Mode","Fotoğraf modundan çık") or tr("Enter Photo Mode","Fotoğraf moduna gir"); pb.BackgroundColor3=S.photo and accent or C.surface end
        note("WASD / Q E move; arrow keys or right mouse drag rotate. Mobile: hide menu for touch controls. Camera changes apply only in Photo Mode.","WASD / Q E hareket; ok tuşları veya sağ fare sürükleme dönüş. Mobil: dokunmatik kontroller için menüyü gizle. Kamera ayarları fotoğraf modunda uygulanır.",94)
        fieldSlider("Field of view","Görüş açısı","fov",30,100,1,false,"%.0f")
        fieldSlider("Camera speed","Kamera hızı","speed",2,40,1,false,"%.0f")
        fieldSlider("Camera roll","Kamera eğimi","roll",-30,30,1,false,"%.0f")
        fieldSlider("Manual focus (studs)","Manuel odak (stud)","focus",5,300,5,false,"%.0f")
        fieldToggle("Auto focus","Otomatik odak","autoFocus",false); fieldToggle("Cinematic bars","Sinematik şeritler","bars",false)
        btn("Hide Vortexa interface","Vortexa arayüzünü gizle",function() toggle(false) end)
        btn("Clean capture (keyboard)","Temiz çekim (klavye)",function()
            if UIS.KeyboardEnabled and S.photo then S.cleanCapture=true; toggle(false) end
        end)
        note("Clean capture hides launcher and FPS; press "..S.key.." to return.","Temiz çekim düğmeyi ve FPS'yi gizler; geri dönmek için "..S.key.." tuşuna bas.",48)
        note("Use Roblox's capture or your device screenshot/recording tool. No automatic file saving. The launch button remains visible outside clean capture.","Roblox yakalama veya cihaz ekran görüntüsü/kayıt aracını kullan. Otomatik dosya kaydı yoktur. Temiz çekim dışında açma düğmesi görünür kalır.",70)
    elseif activePage==5 then
        heading("Performance engine","Performans motoru")
        perfText=label(scroll,"",14,{Size=UDim2.new(1,0,0,98),LayoutOrder=nextOrder()})
        local g=make("Frame",scroll,{BackgroundColor3=C.side,BorderSizePixel=0,Size=UDim2.new(1,0,0,90),LayoutOrder=nextOrder()}); round(g); graphBars={}
        for i=1,30 do graphBars[i]=make("Frame",g,{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale((i-1)/30,1),Size=UDim2.new(1/30,-2,0,0),BorderSizePixel=0,BackgroundColor3=accent}) end
        fieldToggle("FPS HUD","FPS göstergesi","showFPS",false)
        toggleRow("Adaptive graphics","Adaptif grafik",function() return S.adaptive end,function(v) S.adaptive=v; if v then S.ceiling=S.index; S.flags,S.values=preset(S.index); S.custom=false; S.enabled=true; S.compare=false end; resetAdaptive() end)
        local target=btn("FPS target","FPS hedefi",function() S.target=TARGETS[(member(TARGETS,S.target) or 1)%#TARGETS+1]; resetAdaptive(); refresh() end)
        updater[#updater+1]=function() target.Text=tr("FPS target: ","FPS hedefi: ")..S.target end
        btn("Reset statistics","İstatistikleri sıfırla",function() minFPS,maxFPS,sumFPS,sampleCount=math.huge,0,0,0; beforeFPS,afterFPS=nil,nil; table.clear(history); refresh() end)
        note("Targets guide adaptive quality only; not an FPS unlocker. Before/After are latest one-second samples, not controlled benchmarks.","Hedefler yalnızca adaptif kalite içindir; FPS kilidi açmaz. Önce/Sonra son bir saniyelik ölçümlerdir, kontrollü benchmark değildir.",76)
    elseif activePage==6 then
        heading("Personalization","Kişiselleştirme")
        btn("Language: "..S.lang,"Dil: "..S.lang,function() S.lang=S.lang=="EN" and "TR" or "EN"; build() end)
        for _,theme in ipairs(THEMES) do local b=btn(theme,theme,function() S.theme=theme; build() end); b.BackgroundColor3=S.theme==theme and accent or C.surface end
        btn("Menu key: "..S.key,"Menü tuşu: "..S.key,function() S.key=S.key=="RightShift" and "F8" or S.key=="F8" and "F10" or "RightShift"; build() end)
        fieldToggle("Respect existing effects","Mevcut efektleri koru","respect",false)
        note("ON: active game post-effects take priority. OFF: temporarily disables same-class effects, restores on shutdown. Existing Atmosphere is adjusted and restored.","AÇIK: oyunun aktif post-efektleri önceliklidir. KAPALI: aynı tür efektler geçici kapatılır ve geri yüklenir. Mevcut Atmosphere ayarlanıp geri yüklenir.",86)
        heading("Custom preset","Özel profil")
        btn("Save session preset","Oturum profilini kaydet",function() savedCustom=snapshot(); if feedback then feedback.Text=tr("Saved in this session.","Bu oturumda kaydedildi.") end end)
        btn("Load session preset","Oturum profilini yükle",function() if savedCustom then loadSnapshot(savedCustom); feedback.Text=tr("Loaded.","Yüklendi.") else feedback.Text=tr("No saved preset.","Kayıt yok.") end end)
        configBox=make("TextBox",scroll,{LayoutOrder=nextOrder(),Size=UDim2.new(1,0,0,100),BackgroundColor3=C.surface,BorderSizePixel=0,TextColor3=C.text,Font=Enum.Font.Code,TextSize=12,MultiLine=true,TextWrapped=true,ClearTextOnFocus=false,Text="",PlaceholderText=tr("Preset JSON / paste here","Profil JSON / buraya yapıştır")}); round(configBox)
        btn("Export preset to text","Profili metne aktar",function() configBox.Text=Http:JSONEncode(snapshot()); feedback.Text=tr("Select and copy the text.","Metni seçip kopyala.") end)
        btn("Import preset from text","Metinden profil al",function()
            if #configBox.Text>8192 then feedback.Text=tr("Preset too large.","Profil çok büyük."); return end
            local ok,data=pcall(function() return Http:JSONDecode(configBox.Text) end)
            if not ok then feedback.Text=tr("Invalid JSON.","Geçersiz JSON."); return end
            local good,err=loadSnapshot(data); feedback.Text=good and tr("Imported.","İçe aktarıldı.") or (tr("Invalid preset: ","Geçersiz profil: ")..tostring(err))
        end)
        feedback=note("Session only. Export JSON to keep a preset.","Yalnızca oturumluk. Profili saklamak için JSON dışa aktar.",50)
    else
        heading("Vortexa Graphics 4.0.0","Vortexa Graphics 4.0.0")
        note("Experience Roblox. Redefined.\nDeveloped by Vortexa","Experience Roblox. Redefined.\nGeliştirici: Vortexa",64)
        versionText=note("","",62); btn("Refresh version status","Sürüm durumunu yenile",updateVersion)
        note("github.com/TAHABGX/Vortexa-Graphics","github.com/TAHABGX/Vortexa-Graphics",45)
        note("Native Roblox effects. No ray tracing, GPU shader injection or external code execution.","Yerleşik Roblox efektleri. Ray tracing, GPU shader enjeksiyonu veya harici kod çalıştırma yoktur.",70)
    end
    refresh()
end
-- Scheduler: only render-frame counter while requested; environment at 2 Hz.
local meter,environment,viewportConn
local frames,elapsed=0,0
local envElapsed=0
local lastPhase=nil
syncLoops=function()
    if closed then return end
    local needMeter=S.showFPS or S.adaptive or (shown and activePage==5)
    if needMeter and not meter then
        frames,elapsed=0,0; lastPhase=nil
        meter=RunService.PreRender:Connect(function(dt)
            if dt<=0 then return end
            local phase=S.enabled and not S.compare
            if lastPhase~=phase then frames,elapsed=0,0; lastPhase=phase end
            frames=frames+1; elapsed=elapsed+dt
            if elapsed<1 then return end
            local fps=frames/elapsed; local valid=elapsed<=2.5; frames,elapsed=0,0
            if not valid then resetAdaptive(); return end
            currentFPS=fps; frameMS=1000/fps; minFPS=math.min(minFPS,fps); maxFPS=math.max(maxFPS,fps); sumFPS=sumFPS+fps; sampleCount=sampleCount+1
            history[#history+1]=fps; if #history>30 then table.remove(history,1) end
            if phase then afterFPS=fps else beforeFPS=fps end
            if S.adaptive and phase and not S.custom and not S.photo then
                local nextIndex,d,u,t=adaptiveStep(fps,os.clock(),S.index,S.ceiling,S.target,S.down,S.up,S.last)
                S.down,S.up,S.last=d,u,t
                if nextIndex~=S.index then S.index=nextIndex; S.flags,S.values=preset(nextIndex); apply(); refresh() end
            end
            updatePerformance()
        end)
    elseif not needMeter and meter then meter:Disconnect(); meter=nil end
    local needEnv=(S.enabled and not S.compare) or (S.photo and S.autoFocus)
    if needEnv and not environment then
        envElapsed=0
        environment=RunService.Heartbeat:Connect(function(dt)
            envElapsed=envElapsed+dt; if envElapsed<CFG.EnvironmentInterval then return end; envElapsed=0
            local cam=workspace.CurrentCamera
            if cam and S.indoor and S.enabled and not S.compare then
                local inside=detectIndoor(cam)
                if inside==indoorState then insideVotes=0 else insideVotes=insideVotes+1; if insideVotes>=2 then indoorState=inside; insideVotes=0 end end
            else indoorState=false; insideVotes=0 end
            if S.photo and S.autoFocus and cam then
                local hit=workspace:Raycast(cam.CFrame.Position,cam.CFrame.LookVector*300,rayParams())
                autoDistance=clamp(hit and hit.Distance or 300,5,300)
            end
            apply()
            if shown then refresh() end
        end)
    elseif not needEnv and environment then environment:Disconnect(); environment=nil end
end
cleanup=function(destroy)
    if closed then return end
    closed=true; stopDrag(); stopPhoto(); clearVisuals()
    if meter then meter:Disconnect(); meter=nil end
    if environment then environment:Disconnect(); environment=nil end
    if viewportConn then viewportConn:Disconnect(); viewportConn=nil end
    if motion then motion:Cancel() end
    disconnectAll(uiConns); disconnectAll(conns)
    if destroy then gui:Destroy() end
end
local function cameraChanged()
    stopPhoto(); clearVisuals(); if viewportConn then viewportConn:Disconnect(); viewportConn=nil end
    local camera=workspace.CurrentCamera
    if camera then viewportConn=camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
    resize(); apply(); refresh()
end
connect(workspace:GetPropertyChangedSignal("CurrentCamera"),cameraChanged)
connect(player.CharacterAdded,function() stopPhoto(); indoorState=false; insideVotes=0; task.defer(function() if not closed then apply(); refresh() end end) end)
connect(shutdown.Event,function() cleanup(true) end)
connect(gui.Destroying,function() cleanup(false) end)
connect(script.Destroying,function() cleanup(true) end)
connect(launch.Activated,function() toggle(not shown); syncLoops() end)
connect(UIS.InputBegan,function(input,processed)
    if processed or UIS:GetFocusedTextBox() then return end
    if input.KeyCode.Name==S.key then toggle(not shown); syncLoops() end
    if S.photo and input.UserInputType==Enum.UserInputType.MouseButton2 and not shown then look=true end
end)
connect(UIS.InputChanged,function(input)
    if drag and ((drag.mouse and input.UserInputType==Enum.UserInputType.MouseMovement) or (not drag.mouse and input==drag.input)) then drag.at(input.Position.X) end
    if S.photo and look and input.UserInputType==Enum.UserInputType.MouseMovement then camYaw=camYaw-input.Delta.X*.003; camPitch=clamp(camPitch-input.Delta.Y*.003,-1.48,1.48) end
end)
connect(UIS.InputEnded,function(input)
    if drag and ((drag.mouse and input.UserInputType==Enum.UserInputType.MouseButton1) or input==drag.input) then stopDrag(); apply() end
    if input.UserInputType==Enum.UserInputType.MouseButton2 then look=false end
    for k,v in pairs(held) do if v==input then held[k]=nil end end
    local k=keymap[input.KeyCode.Name]; if k then pressed[k]=nil end
end)
connect(UIS.WindowFocusReleased,function() stopDrag(); look=false; table.clear(held); table.clear(pressed) end)
connect(RS:GetAttributeChangedSignal("VortexaLatestVersion"),updateVersion)
connect(RS:GetAttributeChangedSignal("VortexaVersionStatus"),updateVersion)
build(); cameraChanged(); syncLoops()
