local safe = pcall or function(fn, ...) return true, fn(...) end
local env = (getgenv and getgenv()) or _G

if env and env.BrainrotCleanup then
    safe(env.BrainrotCleanup)
end

local TARGET_PLACE_ID = 106848769832476
local inTargetGame = game.PlaceId == TARGET_PLACE_ID

local Fluent = loadstring(game:HttpGet("https://github.com/ActualMasterOogway/Fluent-Renewed/releases/latest/download/Fluent.luau"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/ActualMasterOogway/Fluent-Renewed/master/Addons/SaveManager.luau"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/ActualMasterOogway/Fluent-Renewed/master/Addons/InterfaceManager.luau"))()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local Window = Fluent:CreateWindow({
    Title = "Brainrot police",
    Icon = "house",
    SubTitle = "crime",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})

local Tabs = {
    Main = Window:CreateTab({ Title = "Main", Icon = "house" }),
    Farm = Window:CreateTab({ Title = "Farm", Icon = "sprout" }),
    Zones = Window:CreateTab({ Title = "Zones", Icon = "map" }),
    Misc = Window:CreateTab({ Title = "Misc", Icon = "wrench" }),
    Settings = Window:CreateTab({ Title = "Settings", Icon = "settings" })
}

local Options = Fluent.Options

local LOADSTRING = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/vipergangzzz-bit/brainrot/main/readable.lua?cb="..os.time()))()'

local SERVER_POS = CFrame.new(-7, 7, 0)
local IGNORED_TOOLS = { Trap = true, DumplingBat = true }
local handledItems = {}
local knownTools = {}
local deliveryBaseline = {}
local activeCleanup = nil
local idleConnection = nil

local function notify(title, content, duration)
    safe(function()
        Fluent:Notify({
            Title = title,
            Content = content,
            Duration = duration or 3
        })
    end)
end

local function inventoryTools()
    local result = {}
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")

    for _, container in ipairs({ character, backpack }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and not IGNORED_TOOLS[item.Name] then
                    result[#result + 1] = item
                end
            end
        end
    end

    return result
end

local function deliveredState()
    local state = {}
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return state end

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            local text = obj.Text
            if type(text) == "string" and string.find(string.lower(text), "delivered", 1, true) then
                state[obj] = text .. "|" .. tostring(obj.Visible)
            end
        end
    end

    return state
end

local function hasItem(name)
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")

    for _, container in ipairs({ character, backpack }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and item.Name == name then
                    return true
                end
            end
        end
    end

    return false
end

Tabs.Main:CreateSlider("WalkSpeed", {
    Title = "WalkSpeed",
    Default = 16,
    Min = 16,
    Max = 800,
    Rounding = 0,
    Callback = function(value)
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = value
        end
    end
})

Tabs.Main:CreateToggle("InstantSteal", {
    Title = "Instant Steal",
    Description = "ghost > delivered > snap",
    Default = false
})

local function startGhost(character, root, label)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local camera = workspace.CurrentCamera
    if not (humanoid and camera) then
        return notify("Instant Steal", "failed: no character")
    end

    if activeCleanup then
        activeCleanup()
    end

    local oldArchivable = character.Archivable
    character.Archivable = true
    local ghost = character:Clone()
    character.Archivable = oldArchivable
    if not ghost then
        return notify("Instant Steal", "failed: clone")
    end

    ghost.Name = "Ghost"

    for _, descendant in ipairs(ghost:GetDescendants()) do
        if descendant:IsA("LuaSourceContainer")
            or descendant:IsA("Tool")
            or descendant:IsA("Shirt")
            or descendant:IsA("Pants")
            or descendant:IsA("ShirtGraphic")
            or descendant:IsA("BodyColors")
            or descendant:IsA("Decal")
            or descendant:IsA("Texture")
            or descendant:IsA("SurfaceAppearance")
        then
            descendant:Destroy()
        elseif descendant:IsA("SpecialMesh") then
            descendant.TextureId = ""
        elseif descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
            if descendant:IsA("MeshPart") then
                descendant.TextureID = ""
            end
            descendant.Color = Color3.new(1, 1, 1)
            descendant.Material = Enum.Material.Glass
            descendant.Transparency = 0.5
            descendant.Reflectance = 0
            descendant.CastShadow = false
        end
    end

    local ghostRoot = ghost:FindFirstChild("HumanoidRootPart")
    local ghostHumanoid = ghost:FindFirstChildOfClass("Humanoid")
    if not (ghostRoot and ghostHumanoid) then
        ghost:Destroy()
        return notify("Instant Steal", "failed: ghost")
    end

    ghostHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    ghost.Parent = workspace
    camera.CameraSubject = ghostHumanoid

    local animator = ghostHumanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", ghostHumanoid)
    local isR15 = ghostHumanoid.RigType == Enum.HumanoidRigType.R15
    local source = character:FindFirstChild("Animate")
    local tracks = {}

    local animationData = {
        idle = { "idle", "Animation1", "507766666", "180435571" },
        walk = { "walk", "WalkAnim", "507777826", "180426354" },
        jump = { "jump", "JumpAnim", "507765000", "125750702" },
        fall = { "fall", "FallAnim", "507767968", "180436148" }
    }

    for name, data in pairs(animationData) do
        local folder = source and source:FindFirstChild(data[1])
        local animationObject = folder and folder:FindFirstChild(data[2])
        local animationId
        if animationObject and animationObject:IsA("Animation") and animationObject.AnimationId ~= "" then
            animationId = animationObject.AnimationId
        else
            animationId = "rbxassetid://" .. (isR15 and data[3] or data[4])
        end

        local animation = Instance.new("Animation")
        animation.AnimationId = animationId
        local ok, track = safe(function()
            return animator:LoadAnimation(animation)
        end)
        if ok and track then
            track.Priority = name == "idle" and Enum.AnimationPriority.Idle or Enum.AnimationPriority.Movement
            tracks[name] = track
        end
    end

    local currentTrack = nil

    local function playAnimation(name, speed)
        local track = tracks[name]
        if not track then return end

        if currentTrack ~= name then
            if currentTrack and tracks[currentTrack] then
                tracks[currentTrack]:Stop(0.15)
            end
            track:Play(0.15)
            currentTrack = name
        end

        track:AdjustSpeed(speed or 1)
    end

    local characterParts = {}
    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("BasePart") then
            characterParts[#characterParts + 1] = descendant
        end
    end

    root.CFrame = SERVER_POS
    local finished = false

    local heartbeat = RunService.Heartbeat:Connect(function()
        if not (root.Parent and ghostRoot.Parent and humanoid.Parent) then
            if activeCleanup then activeCleanup() end
            return
        end

        root.CFrame = SERVER_POS
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero

        ghostHumanoid:Move(humanoid.MoveDirection, false)
        ghostHumanoid.Jump = humanoid.Jump

        local velocity = ghostRoot.AssemblyLinearVelocity
        local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude

        if ghostHumanoid.FloorMaterial == Enum.Material.Air then
            if ghostHumanoid:GetState() == Enum.HumanoidStateType.Jumping then
                playAnimation("jump")
            else
                playAnimation("fall")
            end
        elseif speed > 0.75 then
            playAnimation("walk", speed / 16)
        else
            playAnimation("idle")
        end

        for _, part in ipairs(characterParts) do
            part.LocalTransparencyModifier = 1
        end
    end)

    local self
    self = function()
        if finished then return end
        finished = true
        heartbeat:Disconnect()

        if ghostRoot.Parent and root.Parent then
            root.CFrame = ghostRoot.CFrame
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end

        for _, part in ipairs(characterParts) do
            part.LocalTransparencyModifier = 0
        end

        if humanoid.Parent then
            camera.CameraSubject = humanoid
        end

        ghost:Destroy()
        if activeCleanup == self then
            activeCleanup = nil
        end

        task.spawn(function()
            task.wait(0.75)
            if not Fluent.Unloaded then
                notify("Instant Steal", hasItem(label) and ("stolen: " .. label) or ("failed: " .. label))
            end
        end)
    end

    activeCleanup = self
end

task.spawn(function()
    local ready = false

    while task.wait(0.05) do
        if Fluent.Unloaded then break end

        if Options.InstantSteal.Value and inTargetGame then
            local currentTools = inventoryTools()
            local state = deliveredState()

            if not ready then
                for _, item in ipairs(currentTools) do
                    knownTools[item] = true
                end
                ready = true
            else
                for _, item in ipairs(currentTools) do
                    if not knownTools[item] then
                        knownTools[item] = true
                        if not handledItems[item.Name] then
                            handledItems[item.Name] = true
                            local character = LocalPlayer.Character
                            local root = character and character:FindFirstChild("HumanoidRootPart")
                            if root then
                                startGhost(character, root, item.Name)
                            end
                        end
                    end
                end
            end

            if activeCleanup then
                for obj, value in pairs(state) do
                    if deliveryBaseline[obj] ~= value then
                        activeCleanup()
                        break
                    end
                end
            else
                deliveryBaseline = state
            end
        end
    end
end)

local function getPivot(object)
    if object:IsA("BasePart") then
        return object.CFrame
    elseif object:IsA("Model") then
        return object:GetPivot()
    elseif object:IsA("Attachment") then
        return object.WorldCFrame
    end
end

local function zoneList()
    local result = {}
    local regions = workspace:FindFirstChild("SteamerRegions")
    if not regions then
        return { "No zones found" }
    end

    for _, zone in ipairs(regions:GetChildren()) do
        local guard = zone:FindFirstChild("Guard", true)
        if guard then
            local pivot = getPivot(guard)
            local distance = pivot and (pivot.Position - Vector3.new(0, -7, 0)).Magnitude or -1
            result[#result + 1] = { name = zone.Name, distance = distance }
        end
    end

    table.sort(result, function(a, b)
        if a.distance ~= b.distance then
            return a.distance > b.distance
        end
        return a.name < b.name
    end)

    local names = {}
    for _, entry in ipairs(result) do
        names[#names + 1] = entry.name
    end

    return #names > 0 and names or { "No zones found" }
end

local zoneDropdown = Tabs.Zones:CreateDropdown("ZoneSelect", {
    Title = "Zone",
    Values = zoneList(),
    Multi = false,
    Default = 1
})

Tabs.Zones:CreateButton({
    Title = "Teleport",
    Description = "go to guard",
    Callback = function()
        local regions = workspace:FindFirstChild("SteamerRegions")
        local zone = regions and regions:FindFirstChild(Options.ZoneSelect.Value)
        local guard = zone and zone:FindFirstChild("Guard", true)
        local pivot = guard and getPivot(guard)
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

        if not pivot then
            return notify("Zones", "no guard")
        end
        if not root then
            return notify("Zones", "no character")
        end

        root.CFrame = pivot + Vector3.new(0, 3, 0)
        root.AssemblyLinearVelocity = Vector3.zero
    end
})

Tabs.Zones:CreateButton({
    Title = "Refresh Zones",
    Description = "reload list",
    Callback = function()
        local zones = zoneList()
        zoneDropdown:SetValues(zones)
        zoneDropdown:SetValue(zones[1])
        notify("Zones", "found " .. #zoneList() .. " zone(s)")
    end
})

local function runScript(name, url)
    local ok, err = safe(function()
        loadstring(game:HttpGet(url))()
    end)
    notify(name, ok and "Loaded." or ("Failed: " .. tostring(err)), 4)
end

local misc = Tabs.Misc

misc:CreateButton({
    Title = "Remote Spy",
    Callback = function()
        runScript("Remote Spy", "https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua")
    end
})

misc:CreateButton({
    Title = "Dex Explorer",
    Callback = function()
        runScript("Dex Explorer", "https://raw.githubusercontent.com/infyiff/backup/main/dex.lua")
    end
})

misc:CreateButton({
    Title = "Infinite Yield",
    Callback = function()
        runScript("Infinite Yield", "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")
    end
})

misc:CreateButton({
    Title = "Copy Loadstring",
    Description = LOADSTRING,
    Callback = function()
        if setclipboard then
            setclipboard(LOADSTRING)
            notify("Loadstring", "copied")
        else
            notify("Loadstring", LOADSTRING, 6)
        end
    end
})

misc:CreateToggle("HideGameplayPaused", {
    Title = "Remove Gameplay Paused",
    Description = "hide popup",
    Default = false,
    Callback = function(value)
        safe(function()
            GuiService:SetGameplayPausedNotificationEnabled(not value)
        end)
    end
})

task.spawn(function()
    while task.wait(1) do
        if Fluent.Unloaded then break end
        if Options.HideGameplayPaused.Value then
            safe(function()
                GuiService:SetGameplayPausedNotificationEnabled(false)
            end)
        end
    end
end)

idleConnection = LocalPlayer.Idled:Connect(function()
    if Options.AntiAFK and Options.AntiAFK.Value then
        local virtualUser = game:GetService("VirtualUser")
        virtualUser:CaptureController()
        virtualUser:ClickButton2(Vector2.new())
    end
end)

if env then
    env.BrainrotCleanup = function()
        if activeCleanup then safe(activeCleanup) end
        safe(function()
            GuiService:SetGameplayPausedNotificationEnabled(true)
        end)
        if idleConnection then idleConnection:Disconnect() end
        Fluent:Destroy()
    end
end

SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})
InterfaceManager:SetFolder("ExampleHub")
SaveManager:SetFolder("ExampleHub/configs")
InterfaceManager:BuildInterfaceSection(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)
Window:SelectTab(1)

notify("Game Detector", inTargetGame and ("supported: " .. TARGET_PLACE_ID) or ("unsupported: " .. tostring(game.PlaceId)), 5)
notify("Example Hub", "loaded | RightCtrl", 5)
SaveManager:LoadAutoloadConfig()
