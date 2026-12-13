-- VORTEXA GRAPHICS 3.0.0 | Client graphics & UI | Selective VM Edition
-- Place in StarterPlayer > StarterPlayerScripts as a LocalScript.
-- No external code execution or UI libraries. Settings are session-local.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
assert(RunService:IsClient(), "Vortexa Graphics requires a client LocalScript")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local terrain = workspace.Terrain
local VERSION, NAME = "3.0.0", "VortexaGraphicsV3"
local CFG = {StartEnabled = true, StartPreset = 3, TweenTime = 0.22, SampleSeconds = 1, DownSamples = 3, UpSamples = 12, Cooldown = 8, TargetFPS = 60}
for _, name in ipairs({"VortexaGraphicsV2", NAME}) do
    local old = playerGui:FindFirstChild(name)
    if old then
        local stop = old:FindFirstChild("Shutdown")
        if stop and stop:IsA("BindableEvent") then stop:Fire(); task.wait() end
        if old.Parent then old:Destroy() end
    end
end

-- Preset values: softness, bloom, rays, depth, reflection, contrast, density.
-- Explicit flags allow a zero-strength effect to remain enabled without ambiguity.
local ORDER = {"Low", "Medium", "High", "Ultra", "Cinematic"}
local NAMES = {"Dynamic Shadows", "Bloom", "Sun Rays", "Depth of Field", "Reflections & Water", "Color Correction", "Atmosphere"}
local MAX = {1, 1, 0.25, 0.40, 1, 0.25, 0.60}
-- Graphics-only VM: preset data and adaptive quality decisions.
-- No external loaders, anti-debugging or engine hooks.
local function _vgExec(_p, _r)
    local _i=1
    while true do
        local _q=_p[_i]; _i=_i+1
        local _o,_a,_b,_c=_q[1],_q[2],_q[3],_q[4]
        if _o==161 then _r[_a]=_b
        elseif _o==156 then _r[_a]=_r[_b]+_r[_c]
        elseif _o==160 then _r[_a]=_r[_b]-_r[_c]
        elseif _o==123 then _r[_a]=_r[_b]*_r[_c]
        elseif _o==69 then _r[_a]=_r[_b]/_r[_c]
        elseif _o==140 then _r[_a]=_r[_b]<_r[_c]
        elseif _o==67 then _r[_a]=_r[_b]>=_r[_c]
        elseif _o==227 then _r[_a]=math.min(_r[_b],_r[_c])
        elseif _o==28 then if not _r[_a] then _i=_b end
        elseif _o==115 then _i=_a
        elseif _o==120 then
            if _a==0 then return _r end
            return _r[_a],_r[_b],_r[_c],_r[8]
        else error("Vortexa: invalid graphics instruction") end
    end
end
local _vgProfiles={{{161,15,1000,0},{161,1,0,0},{161,8,450,0},{69,8,8,15},{161,2,0,0},{161,9,120,0},{69,9,9,15},{161,3,0,0},{161,10,45,0},{69,10,10,15},{161,4,0,0},{161,11,80,0},{69,11,11,15},{161,5,0,0},{161,12,150,0},{69,12,12,15},{161,6,0,0},{161,13,25,0},{69,13,13,15},{161,7,0,0},{161,14,100,0},{69,14,14,15},{120,0,0,0}},{{161,15,1000,0},{161,1,1,0},{161,8,450,0},{69,8,8,15},{161,2,1,0},{161,9,120,0},{69,9,9,15},{161,3,0,0},{161,10,45,0},{69,10,10,15},{161,4,0,0},{161,11,80,0},{69,11,11,15},{161,5,1,0},{161,12,400,0},{69,12,12,15},{161,6,1,0},{161,13,25,0},{69,13,13,15},{161,7,1,0},{161,14,150,0},{69,14,14,15},{120,0,0,0}},{{161,15,1000,0},{161,1,1,0},{161,8,450,0},{69,8,8,15},{161,2,1,0},{161,9,220,0},{69,9,9,15},{161,3,1,0},{161,10,45,0},{69,10,10,15},{161,4,0,0},{161,11,80,0},{69,11,11,15},{161,5,1,0},{161,12,700,0},{69,12,12,15},{161,6,1,0},{161,13,45,0},{69,13,13,15},{161,7,1,0},{161,14,220,0},{69,14,14,15},{120,0,0,0}},{{161,15,1000,0},{161,1,1,0},{161,8,450,0},{69,8,8,15},{161,2,1,0},{161,9,320,0},{69,9,9,15},{161,3,1,0},{161,10,75,0},{69,10,10,15},{161,4,1,0},{161,11,80,0},{69,11,11,15},{161,5,1,0},{161,12,900,0},{69,12,12,15},{161,6,1,0},{161,13,65,0},{69,13,13,15},{161,7,1,0},{161,14,270,0},{69,14,14,15},{120,0,0,0}},{{161,15,1000,0},{161,1,1,0},{161,8,500,0},{69,8,8,15},{161,2,1,0},{161,9,420,0},{69,9,9,15},{161,3,1,0},{161,10,100,0},{69,10,10,15},{161,4,1,0},{161,11,160,0},{69,11,11,15},{161,5,1,0},{161,12,1000,0},{69,12,12,15},{161,6,1,0},{161,13,90,0},{69,13,13,15},{161,7,1,0},{161,14,320,0},{69,14,14,15},{120,0,0,0}}}
local _vgAdaptive={{161,9,CFG.Cooldown,0},{161,10,0,0},{161,11,1,0},{161,12,CFG.DownSamples,0},{161,13,CFG.UpSamples,0},{161,14,0.78,0},{161,15,0.95,0},{160,16,2,8},{140,17,16,9},{28,17,12,0},{120,3,10,10},{123,16,5,14},{140,17,1,16},{28,17,18,0},{156,6,6,11},{161,7,0,0},{115,26,0,0},{123,16,5,15},{67,17,1,16},{28,17,24,0},{156,7,7,11},{161,6,0,0},{115,26,0,0},{161,6,0,0},{161,7,0,0},{67,17,6,12},{28,17,32,0},{140,17,11,3},{28,17,32,0},{160,3,3,11},{115,38,0,0},{67,17,7,13},{28,17,40,0},{140,17,3,4},{28,17,40,0},{156,3,3,11},{115,38,0,0},{156,8,2,10},{120,3,10,10},{227,6,6,12},{227,7,7,13},{120,3,6,7}}
local BASE,VALUES={},{}
for _j=1,5 do
    local _r=_vgExec(_vgProfiles[_j],{})
    local _f,_v={},{}
    for _k=1,7 do _f[_k]=_r[_k]~=0; _v[_k]=_r[_k+7] end
    BASE[_j],VALUES[_j]=_f,_v
end
local function copyArray(a) local b = {}; for i,v in ipairs(a) do b[i] = v end; return b end
local activeIndex, ceiling = CFG.StartPreset, CFG.StartPreset
local flags, values = copyArray(BASE[activeIndex]), copyArray(VALUES[activeIndex])
local enabled, comparing, adaptive, showFPS = CFG.StartEnabled, false, false, true
local custom, savedCustom = false, nil
local targetFPS = CFG.TargetFPS
local downCount, upCount, lastChange = 0, 0, -math.huge
local closed = false
local connections, original, owned, goals, tweens = {}, {}, {}, {}, {}
local atmosphere
local function listen(signal, fn)
    local c = signal:Connect(fn); table.insert(connections,c); return c
end
local function cancel(obj, prop)
    local t = tweens[obj] and tweens[obj][prop]
    if t then t:Cancel(); tweens[obj][prop] = nil end
end
local function set(obj, prop, value, save)
    if goals[obj] and goals[obj][prop] == value then return end
    cancel(obj,prop)
    local ok, err = pcall(function()
        if save then
            original[obj] = original[obj] or {}
            if original[obj][prop] == nil then original[obj][prop] = obj[prop] end
        end
        if CFG.TweenTime > 0 and (type(value)=="number" or typeof(value)=="Color3") then
            local t = TweenService:Create(obj,TweenInfo.new(CFG.TweenTime,Enum.EasingStyle.Quad),{[prop]=value})
            tweens[obj] = tweens[obj] or {}; tweens[obj][prop]=t; t:Play()
        else obj[prop] = value end
        goals[obj] = goals[obj] or {}; goals[obj][prop]=value
    end)
    if not ok then warn("[Vortexa] "..prop..": "..tostring(err)) end
end
local function restore(obj, props)
    for _,prop in ipairs(props) do
        cancel(obj,prop)
        if goals[obj] then goals[obj][prop]=nil end
        local saved=original[obj]
        if saved and saved[prop] ~= nil then
            local ok,err=pcall(function() obj[prop]=saved[prop] end)
            if not ok then warn("[Vortexa restore] "..tostring(err)) end
            saved[prop]=nil
        end
    end
    if original[obj] and next(original[obj])==nil then original[obj]=nil end
    if goals[obj] and next(goals[obj])==nil then goals[obj]=nil end
    if tweens[obj] and next(tweens[obj])==nil then tweens[obj]=nil end
end
local function drop(class)
    local obj=owned[class]; if not obj then return end
    for _,t in pairs(tweens[obj] or {}) do t:Cancel() end
    tweens[obj],goals[obj],original[obj],owned[class]=nil,nil,nil,nil
    obj:Destroy()
end
local function effect(class,on,props)
    if not on then drop(class); return end
    local obj=owned[class]
    if obj and not obj.Parent then drop(class); obj=nil end
    if not obj then
        obj=Instance.new(class); obj.Name=NAME.."_"..class
        for k,v in pairs(props) do obj[k]=v end
        obj.Parent=Lighting; owned[class]=obj
    else for k,v in pairs(props) do set(obj,k,v,false) end end
end
local function restoreAll()
    local objects={}; for obj in pairs(original) do table.insert(objects,obj) end
    for _,obj in ipairs(objects) do
        local props={}; for k in pairs(original[obj]) do table.insert(props,k) end
        restore(obj,props)
    end
    local classes={}; for k in pairs(owned) do table.insert(classes,k) end
    for _,k in ipairs(classes) do drop(k) end
    table.clear(original); table.clear(goals); table.clear(tweens); atmosphere=nil
end
local function apply()
    if closed then return end
    if not enabled or comparing then restoreAll(); return end
    set(Lighting,"GlobalShadows",flags[1],true)
    if flags[1] then set(Lighting,"ShadowSoftness",values[1],true) else restore(Lighting,{"ShadowSoftness"}) end
    if flags[5] then
        local s=values[5]
        set(Lighting,"EnvironmentSpecularScale",s,true)
        set(Lighting,"EnvironmentDiffuseScale",0.65,true)
        set(terrain,"WaterReflectance",s*0.65,true)
        set(terrain,"WaterTransparency",0.30,true)
        set(terrain,"WaterWaveSize",0.12,true)
        set(terrain,"WaterWaveSpeed",10,true)
    else
        restore(Lighting,{"EnvironmentSpecularScale","EnvironmentDiffuseScale"})
        restore(terrain,{"WaterReflectance","WaterTransparency","WaterWaveSize","WaterWaveSpeed"})
    end
    effect("BloomEffect",flags[2],{Intensity=values[2],Size=24,Threshold=1.1})
    effect("SunRaysEffect",flags[3],{Intensity=values[3],Spread=0.8})
    effect("DepthOfFieldEffect",flags[4],{FarIntensity=values[4],NearIntensity=0,FocusDistance=65,InFocusRadius=55})
    effect("ColorCorrectionEffect",flags[6],{Brightness=0,Contrast=values[6],Saturation=0.035,TintColor=Color3.fromRGB(255,249,241)})
    if flags[7] then
        if atmosphere and not atmosphere.Parent then
            if atmosphere==owned.Atmosphere then drop("Atmosphere") else restore(atmosphere,{"Density","Haze","Glare"}) end
            atmosphere=nil
        end
        if not atmosphere then
            atmosphere=Lighting:FindFirstChildOfClass("Atmosphere")
            if not atmosphere then
                atmosphere=Instance.new("Atmosphere"); atmosphere.Name=NAME.."_Atmosphere"
                atmosphere.Parent=Lighting; owned.Atmosphere=atmosphere
            end
        end
        local save=atmosphere~=owned.Atmosphere
        set(atmosphere,"Density",values[7],save); set(atmosphere,"Haze",values[7]*2,save)
        set(atmosphere,"Glare",flags[3] and values[3]*2 or 0,save)
    elseif atmosphere then
        if atmosphere==owned.Atmosphere then drop("Atmosphere") else restore(atmosphere,{"Density","Haze","Glare"}) end
        atmosphere=nil
    end
end
local function loadPreset(i)
    activeIndex=i; flags=copyArray(BASE[i]); values=copyArray(VALUES[i]); custom=false
end
local function resetSamples() downCount,upCount=0,0; lastChange=os.clock() end
-- Pure adaptive decision: cooldown, hysteresis, floor and user-selected ceiling.
local function adaptiveStep(fps, now, index, limit, target, down, up, changed)
    return _vgExec(_vgAdaptive,{fps,now,index,limit,target,down,up,changed})
end

-- Interface, built entirely with Roblox UI instances.
local C={bg=Color3.fromRGB(17,18,26),surface=Color3.fromRGB(29,30,43),accent=Color3.fromRGB(119,83,232),text=Color3.fromRGB(244,242,255),muted=Color3.fromRGB(166,168,193),green=Color3.fromRGB(42,137,101),line=Color3.fromRGB(65,58,97)}
local function make(class,parent,props)
    local o=Instance.new(class); for k,v in pairs(props or {}) do o[k]=v end; o.Parent=parent; return o
end
local function corner(o,r) make("UICorner",o,{CornerRadius=UDim.new(0,r or 9)}) end
local function label(parent,text,size,props)
    local p={BackgroundTransparency=1,Text=text,TextSize=size,Font=Enum.Font.GothamMedium,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Size=UDim2.new(1,0,0,24)}
    for k,v in pairs(props or {}) do p[k]=v end; return make("TextLabel",parent,p)
end
local function button(parent,text,props)
    local p={Text=text,TextSize=13,Font=Enum.Font.GothamMedium,TextColor3=C.text,BackgroundColor3=C.surface,BorderSizePixel=0,AutoButtonColor=true,Size=UDim2.new(1,0,0,38)}
    for k,v in pairs(props or {}) do p[k]=v end; local o=make("TextButton",parent,p); corner(o); return o
end
local gui=make("ScreenGui",playerGui,{Name=NAME,ResetOnSpawn=false,DisplayOrder=50,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local shutdown=make("BindableEvent",gui,{Name="Shutdown"})
local launcher=button(gui,"GRAPHICS",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-12,0,12),Size=UDim2.fromOffset(114,38),BackgroundColor3=C.accent})
local fpsHUD=label(gui,"-- FPS",13,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-12,0,56),Size=UDim2.fromOffset(114,28),BackgroundTransparency=0.12,BackgroundColor3=C.bg,TextXAlignment=Enum.TextXAlignment.Center}); corner(fpsHUD)
local panel=make("CanvasGroup",gui,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(0.94,0.90),BackgroundColor3=C.bg,BorderSizePixel=0,GroupTransparency=0})
corner(panel,15); make("UISizeConstraint",panel,{MaxSize=Vector2.new(510,620)}); make("UIStroke",panel,{Color=C.line,Thickness=1})
local header=make("Frame",panel,{Position=UDim2.fromOffset(12,10),Size=UDim2.new(1,-24,0,55),BackgroundTransparency=1})
label(header,"VORTEXA GRAPHICS",18,{Size=UDim2.new(1,-78,0,27),Font=Enum.Font.GothamBold,TextScaled=true})
label(header,"GRAPHICS ENGINE / V3.0.0",10,{Position=UDim2.fromOffset(0,28),Size=UDim2.new(1,-78,0,20),TextColor3=C.muted})
local minimize=button(header,"-",{Position=UDim2.new(1,-72,0,2),Size=UDim2.fromOffset(32,32),TextSize=20})
local exit=button(header,"X",{Position=UDim2.new(1,-34,0,2),Size=UDim2.fromOffset(32,32)})
local nav=make("Frame",panel,{Position=UDim2.fromOffset(12,68),Size=UDim2.new(1,-24,0,36),BackgroundTransparency=1})
make("UIGridLayout",nav,{CellSize=UDim2.new(0.25,-4,1,0),CellPadding=UDim2.fromOffset(5,0),FillDirectionMaxCells=4,SortOrder=Enum.SortOrder.LayoutOrder})
local pages,tabs={},{}
for i,name in ipairs({"Graphics","Effects","Performance","About"}) do
    tabs[name]=button(nav,name,{LayoutOrder=i,TextSize=11})
    local s=make("ScrollingFrame",panel,{Position=UDim2.fromOffset(12,113),Size=UDim2.new(1,-24,1,-127),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=3,ScrollBarImageColor3=C.accent,Visible=false})
    make("UIPadding",s,{PaddingRight=UDim.new(0,6),PaddingBottom=UDim.new(0,8)})
    make("UIListLayout",s,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
    pages[name]={view=s,index=0}
end
local function add(page,obj) local p=pages[page]; p.index=p.index+1; obj.LayoutOrder=p.index; return obj end
local function pbutton(page,text,props) return add(page,button(pages[page].view,text,props)) end
local function plabel(page,text,height) return add(page,label(pages[page].view,text,12,{TextWrapped=true,TextColor3=C.muted,Size=UDim2.new(1,0,0,height or 28)})) end
local endDrag
local function tab(name) if endDrag then endDrag() end; for k,p in pairs(pages) do p.view.Visible=k==name; tabs[k].BackgroundColor3=k==name and C.accent or C.surface end end
for n,b in pairs(tabs) do listen(b.Activated,function() tab(n) end) end
tab("Graphics")
local master=pbutton("Graphics","Shaders")
local status=plabel("Graphics","",32)
plabel("Graphics","QUALITY PRESETS / choose your maximum quality",30)
local grid=add("Graphics",make("Frame",pages.Graphics.view,{Size=UDim2.new(1,0,0,82),BackgroundTransparency=1}))
make("UIGridLayout",grid,{CellSize=UDim2.new(1/3,-5,0,37),CellPadding=UDim2.fromOffset(5,5),FillDirectionMaxCells=3,SortOrder=Enum.SortOrder.LayoutOrder})
local presetButtons={}; for i,n in ipairs(ORDER) do presetButtons[i]=button(grid,n,{LayoutOrder=i}) end
local cinema=pbutton("Graphics","Cinematic Mode / Hide Menu")
local compare=pbutton("Graphics","Before / After")
local save=pbutton("Graphics","Save Custom Preset")
local load=pbutton("Graphics","Load Custom Preset")
local reset=pbutton("Graphics","Restore Original Graphics")
plabel("Graphics","Custom presets are stored for this play session. Right Shift opens the menu.",44)
local featureButtons, sliderLabels, sliderFills={}, {}, {}
local drag=nil
local pending=false
local function queueApply()
    if pending or closed then return end
    pending=true; task.delay(0.075,function() pending=false; if not closed then apply() end end)
end
local function markCustom()
    custom=true; adaptive=false; resetSamples()
end
local refresh, syncMeter
for i,name in ipairs(NAMES) do
    local row=add("Effects",make("Frame",pages.Effects.view,{Size=UDim2.new(1,0,0,88),BackgroundColor3=C.surface,BorderSizePixel=0})); corner(row)
    label(row,name,13,{Position=UDim2.fromOffset(10,4),Size=UDim2.new(1,-84,0,27)})
    featureButtons[i]=button(row,"ON",{Position=UDim2.new(1,-65,0,6),Size=UDim2.fromOffset(55,26),TextSize=11,BackgroundColor3=C.bg})
    sliderLabels[i]=label(row,"",11,{Position=UDim2.fromOffset(10,31),Size=UDim2.new(1,-20,0,18),TextColor3=C.muted})
    local track=make("TextButton",row,{Text="",AutoButtonColor=false,BackgroundColor3=C.bg,BorderSizePixel=0,Position=UDim2.fromOffset(40,55),Size=UDim2.new(1,-80,0,25)}); corner(track,5)
    local fill=make("Frame",track,{BackgroundColor3=C.accent,BorderSizePixel=0,Size=UDim2.fromScale(0,1)}); corner(fill,5); sliderFills[i]=fill
    local minus=button(row,"-",{Position=UDim2.fromOffset(7,55),Size=UDim2.fromOffset(28,25),TextSize=16})
    local plus=button(row,"+",{Position=UDim2.new(1,-35,0,55),Size=UDim2.fromOffset(28,25),TextSize=16})
    local function change(v)
        values[i]=math.clamp(math.floor(v*200+0.5)/200,0,MAX[i]); markCustom(); refresh(); queueApply()
    end
    local function at(x)
        if track.AbsoluteSize.X>0 then change(math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)*MAX[i]) end
    end
    listen(minus.Activated,function() change(values[i]-math.max(0.01,MAX[i]/20)) end)
    listen(plus.Activated,function() change(values[i]+math.max(0.01,MAX[i]/20)) end)
    listen(track.InputBegan,function(input)
        if drag then return end
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            drag={input=input,update=at,mouse=input.UserInputType==Enum.UserInputType.MouseButton1}; pages.Effects.view.ScrollingEnabled=false; at(input.Position.X)
        end
    end)
end
endDrag=function()
    if drag then drag=nil; pages.Effects.view.ScrollingEnabled=true end
end
listen(UIS.InputChanged,function(input)
    if drag and ((drag.mouse and input.UserInputType==Enum.UserInputType.MouseMovement) or (not drag.mouse and input==drag.input)) then drag.update(input.Position.X) end
end)
listen(UIS.InputEnded,function(input)
    if drag and ((drag.mouse and input.UserInputType==Enum.UserInputType.MouseButton1) or input==drag.input) then endDrag(); apply() end
end)
listen(UIS.WindowFocusReleased,endDrag)
local fpsRead=plabel("Performance","FPS: --",40)
local fpsButton=pbutton("Performance","FPS HUD")
local adaptiveButton=pbutton("Performance","Adaptive Graphics")
local targetButton=pbutton("Performance","FPS Target")
local adaptiveRead=plabel("Performance","",48)
plabel("Performance","Adaptive quality lowers one tier after 3 low samples and raises one after 12 stable samples, with an 8-second cooldown. Manual effect edits disable adaptive mode.",78)
plabel("Performance","FPS is a render-frame estimate, not a GPU benchmark. Engine quality settings still limit visual effects.",55)
plabel("About","VORTEXA GRAPHICS / v"..VERSION,36)
local versionStatus=plabel("About","",66)
local check=pbutton("About","Refresh Version Status")
plabel("About","github.com/TAHABGX/Vortexa-Graphics",45)
plabel("About","Optional server-side version checker reads release metadata only. No code is downloaded or executed by this feature.",64)
plabel("About","Roblox-native graphics. No custom GPU shaders, ray tracing, or global quality override.",56)
local function parseVersion(v)
    if type(v)~="string" then return nil end
    local a,b,c=v:match("^(%d+)%.(%d+)%.(%d+)$"); if not a then return nil end
    return {tonumber(a),tonumber(b),tonumber(c)}
end
local function newer(remote,localVersion)
    local a,b=parseVersion(remote),parseVersion(localVersion); if not a or not b then return false end
    for i=1,3 do if a[i]~=b[i] then return a[i]>b[i] end end; return false
end
local function updateVersion()
    local v=ReplicatedStorage:GetAttribute("VortexaLatestVersion")
    local state=ReplicatedStorage:GetAttribute("VortexaVersionStatus")
    if state=="OK" and parseVersion(v) then
        versionStatus.Text=newer(v,VERSION) and ("Update available: v"..v.." / installed v"..VERSION) or ("Up to date / installed v"..VERSION.." / published v"..v)
    elseif state=="Checking" then versionStatus.Text="Checking release metadata on server..."
    elseif state=="Unavailable" then versionStatus.Text="Version check unavailable. Check HTTP settings or version.json."
    else versionStatus.Text="Offline version status / v"..VERSION..". Optional server checker is not installed." end
end
listen(check.Activated,updateVersion)
listen(ReplicatedStorage:GetAttributeChangedSignal("VortexaLatestVersion"),updateVersion)
listen(ReplicatedStorage:GetAttributeChangedSignal("VortexaVersionStatus"),updateVersion)
refresh=function()
    master.Text="Shaders: "..(enabled and "ON" or "OFF"); master.BackgroundColor3=enabled and C.green or C.surface
    status.Text=(not enabled and "Original graphics" or comparing and "BEFORE / Original graphics" or "AFTER / "..(custom and "Custom" or ORDER[activeIndex])).."  |  Client only"
    compare.Text=comparing and "Show AFTER / Enhanced" or "Show BEFORE / Original"; compare.BackgroundColor3=comparing and C.accent or C.surface
    for i,b in ipairs(presetButtons) do b.BackgroundColor3=not custom and i==activeIndex and C.accent or C.surface end
    for i,b in ipairs(featureButtons) do
        b.Text=flags[i] and "ON" or "OFF"; b.BackgroundColor3=flags[i] and C.accent or C.bg
        sliderLabels[i].Text=(i==1 and "Softness" or i==7 and "Density" or "Intensity")..string.format(": %.3f",values[i]); sliderFills[i].Size=UDim2.fromScale(values[i]/MAX[i],1)
    end
    load.Text=savedCustom and "Load Custom Preset" or "Load Custom Preset / None saved"; load.BackgroundColor3=savedCustom and C.accent or C.surface
    fpsButton.Text="FPS HUD: "..(showFPS and "ON" or "OFF"); fpsButton.BackgroundColor3=showFPS and C.green or C.surface; fpsHUD.Visible=showFPS
    adaptiveButton.Text="Adaptive Graphics: "..(adaptive and "ON" or "OFF"); adaptiveButton.BackgroundColor3=adaptive and C.green or C.surface
    targetButton.Text="FPS Target: "..targetFPS.." (tap to change)"
    adaptiveRead.Text="Current: "..(custom and "Custom" or ORDER[activeIndex]).." / Ceiling: "..ORDER[ceiling]..((not enabled or comparing) and " / Paused" or "")
end
local shown,animation=true,nil
local function toggle(value)
    endDrag(); shown=value; if animation then animation:Cancel() end; panel.Visible=true
    animation=TweenService:Create(panel,TweenInfo.new(0.18,Enum.EasingStyle.Quad),{GroupTransparency=value and 0 or 1})
    animation.Completed:Once(function(state) if state==Enum.PlaybackState.Completed and not shown and not closed then panel.Visible=false end end); animation:Play()
end
local meter
local frames,elapsed=0,0
syncMeter=function()
    if not showFPS and not adaptive then if meter then meter:Disconnect(); meter=nil end; frames,elapsed=0,0; return end
    if meter then return end
    frames,elapsed=0,0
    meter=RunService.PreRender:Connect(function(dt)
        if closed or dt<=0 then return end
        -- Count render frames only; no graphics/UI work until the sample interval.
        frames=frames+1; elapsed=elapsed+dt
        if elapsed<CFG.SampleSeconds then return end
        local fps=frames/elapsed; local valid=elapsed<=CFG.SampleSeconds*2.5; frames,elapsed=0,0
        local text=string.format("%d FPS",math.floor(fps+0.5)); fpsHUD.Text=text; fpsRead.Text="Render rate: "..text
        if adaptive and enabled and not comparing and not custom and valid then
            local nextIndex,d,u,t=adaptiveStep(fps,os.clock(),activeIndex,ceiling,targetFPS,downCount,upCount,lastChange)
            downCount,upCount,lastChange=d,u,t
            if nextIndex~=activeIndex then loadPreset(nextIndex); apply(); refresh() end
        elseif not valid then resetSamples() end
    end)
end
local function manualPreset(i)
    adaptive=false; comparing=false; enabled=true; ceiling=i; loadPreset(i); resetSamples(); apply(); refresh(); syncMeter()
end
local function cleanup(destroyGui)
    if closed then return end
    closed=true; enabled=false; endDrag(); restoreAll()
    if animation then animation:Cancel() end; if meter then meter:Disconnect(); meter=nil end
    for _,c in ipairs(connections) do c:Disconnect() end
    if destroyGui then gui:Destroy() end
end
listen(shutdown.Event,function() cleanup(true) end); listen(gui.Destroying,function() cleanup(false) end)
listen(exit.Activated,function() cleanup(true) end); listen(minimize.Activated,function() toggle(false) end)
listen(launcher.Activated,function() toggle(not shown) end)
listen(UIS.InputBegan,function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.RightShift then toggle(not shown) end
end)
listen(master.Activated,function() enabled=not enabled; comparing=false; resetSamples(); apply(); refresh() end)
for i,b in ipairs(presetButtons) do listen(b.Activated,function() manualPreset(i) end) end
for i,b in ipairs(featureButtons) do listen(b.Activated,function() flags[i]=not flags[i]; markCustom(); apply(); refresh(); syncMeter() end) end
listen(cinema.Activated,function() showFPS=false; manualPreset(5); toggle(false) end)
listen(compare.Activated,function() if not enabled then enabled=true; comparing=false else comparing=not comparing end; resetSamples(); apply(); refresh() end)
listen(save.Activated,function() savedCustom={flags=copyArray(flags),values=copyArray(values),index=activeIndex}; refresh(); save.Text="Custom Preset Saved"; task.delay(1.2,function() if not closed then save.Text="Save Custom Preset" end end) end)
listen(load.Activated,function()
    if not savedCustom then return end
    flags=copyArray(savedCustom.flags); values=copyArray(savedCustom.values); activeIndex=savedCustom.index; ceiling=activeIndex
    enabled=true; comparing=false; markCustom(); apply(); refresh(); syncMeter()
end)
listen(reset.Activated,function() enabled=false; comparing=false; adaptive=false; ceiling=CFG.StartPreset; loadPreset(CFG.StartPreset); resetSamples(); apply(); refresh(); syncMeter() end)
listen(fpsButton.Activated,function() showFPS=not showFPS; refresh(); syncMeter() end)
listen(adaptiveButton.Activated,function()
    adaptive=not adaptive
    if adaptive then if custom then loadPreset(activeIndex) end; ceiling=activeIndex; enabled=true; comparing=false end
    resetSamples(); apply(); refresh(); syncMeter()
end)
listen(targetButton.Activated,function() targetFPS=targetFPS==60 and 30 or 60; resetSamples(); refresh() end)
-- Slider edits can disable adaptive when FPS HUD is off. Synchronize the meter on edits.
local previousRefresh=refresh
refresh=function() previousRefresh(); syncMeter() end
apply(); refresh(); updateVersion()
