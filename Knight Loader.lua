--[[
    Title: Knight Hub | A Dusty Trip
    Author: Devansh
    Version: 5.0.0 (Ultimate OP Build - Plains & Desert Event Ready)
    Architecture: Rayfield API / Dynamic Memory & Physics Injection
]]

-- [1] INITIALIZATION & SECURITY
local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
end)

if not success then
    warn("[KNIGHT HUB]: Critical Error - Could not load Rayfield Library.")
    return
end

local Window = Rayfield:CreateWindow({
    Name = "Knight Hub | A Dusty Trip",
    LoadingTitle = "Authenticating Knight Hub...",
    LoadingSubtitle = "Made by Devansh | V5 Ultimate",
    ConfigurationSaving = { Enabled = false },
    Discord = { Enabled = true, Invite = "https://discord.gg/YourInviteCode", RememberJoins = true },
    KeySystem = false
})

-- [2] SERVICES & VARIABLES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- [3] MASTER STATE DICTIONARY
local State = {
    -- Player
    Noclip = false, Flying = false, FlySpeed = 50, GodMode = false, InfHunger = false, WalkSpeed = 16,
    -- Vehicle
    InfFuel = false, InfWater = false, GodCar = false, AutoSiphon = false, StickyWheels = false,
    -- Combat & Events
    KillAura = false, TaskMaster = false, EventType = "Plains",
    -- World & TP
    CheckpointFlight = false, FlightSpeed = 150, AntiVoid = false, SelectedDistance = 1500,
    -- Misc
    DevMode = false, ConsoleLogs = "", SelectedPlayer = nil, SelectedVehicle = nil
}

local DevConsoleParagraph = nil
local function devPrint(msg)
    print("[KNIGHT HUB]: " .. msg)
    if State.DevMode and DevConsoleParagraph then
        local timeStamp = os.date("%H:%M:%S")
        State.ConsoleLogs = "[" .. timeStamp .. "] " .. msg .. "\n" .. State.ConsoleLogs
        if string.len(State.ConsoleLogs) > 2500 then State.ConsoleLogs = string.sub(State.ConsoleLogs, 1, 2500) end
        DevConsoleParagraph:Set({Title = "Live System Logs", Content = State.ConsoleLogs})
    end
end

-- [4] EXCLUSIVE HELPER FUNCTIONS
local function DeepScanStats(keyword, valueToSet)
    local targets = {LocalPlayer, LocalPlayer.Character}
    for _, parent in pairs(targets) do
        if parent then
            for _, obj in pairs(parent:GetDescendants()) do
                if (obj:IsA("NumberValue") or obj:IsA("IntValue")) and string.match(string.lower(obj.Name), keyword) then
                    obj.Value = valueToSet
                end
            end
        end
    end
end

local function FindValueWithKeyword(parent, keyword)
    for _, obj in pairs(parent:GetDescendants()) do
        if obj:IsA("ValueBase") and string.match(string.lower(obj.Name), string.lower(keyword)) then return obj end
    end
    return nil
end

local function GetActiveVehicle()
    local char = LocalPlayer.Character
    if not char or not char.PrimaryPart then return nil end
    for _, model in pairs(Workspace:GetChildren()) do
        if model:IsA("Model") and (model.Name:match("Car") or model.Name:match("Van") or model.Name:match("Truck") or model:FindFirstChild("Engine")) then
            if (model:GetPivot().Position - char.PrimaryPart.Position).Magnitude < 100 then return model end
        end
    end
    return nil
end

local function GetPlayerNames()
    local names = {}
    for _, p in pairs(Players:GetPlayers()) do if p ~= LocalPlayer then table.insert(names, p.Name) end end
    return names
end

-- [5] CORE PHYSICS & AUTOMATION LOOPS
RunService.RenderStepped:Connect(function(deltaTime)
    local char = LocalPlayer.Character
    if not char then return end

    -- Cross-Platform Universal Fly
    if State.Flying and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") then
        local root = char.HumanoidRootPart
        local hum = char.Humanoid
        root.Velocity = Vector3.new(0, 0, 0)
        local moveDir = hum.MoveDirection
        if moveDir.Magnitude > 0 then
            local relMove = Camera.CFrame:VectorToObjectSpace(moveDir)
            local targetDir = (Camera.CFrame * CFrame.new(relMove.X, 0, relMove.Z)).Position - Camera.CFrame.Position
            root.CFrame = root.CFrame + (targetDir.Unit * State.FlySpeed * deltaTime)
        end
    end

    -- WalkSpeed & God Mode
    if char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = State.WalkSpeed
        if State.GodMode then char.Humanoid.Health = char.Humanoid.MaxHealth end
    end

    -- God Car (Anti-Shatter / Sticky Wheels)
    local car = GetActiveVehicle()
    if car and State.GodCar then
        for _, part in pairs(car:GetDescendants()) do
            if part:IsA("BasePart") then
                -- Prevent parts from detaching on impact
                part.Velocity = Vector3.new(part.Velocity.X, math.min(part.Velocity.Y, 50), part.Velocity.Z) 
            end
        end
    end
end)

RunService.Stepped:Connect(function()
    if State.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
        end
    end
end)

-- Resource Loops (Hunger, Fluid, Siphon)
task.spawn(function()
    while true do
        task.wait(1)
        if State.InfHunger then DeepScanStats("hunger", 100) DeepScanStats("thirst", 100) DeepScanStats("water", 100) end
        
        -- Wireless Auto-Siphon Logic (UNIQUE)
        if State.AutoSiphon then
            local car = GetActiveVehicle()
            if car then
                local cFuel = FindValueWithKeyword(car, "fuel") or FindValueWithKeyword(car, "gas")
                for _, obj in pairs(Workspace:GetDescendants()) do
                    if obj:IsA("Model") and (obj.Name:match("Jerry") or obj.Name:match("Bottle") or obj.Name:match("Can")) then
                        local lFuel = FindValueWithKeyword(obj, "fuel") or FindValueWithKeyword(obj, "gas")
                        if lFuel and lFuel.Value > 0 and cFuel then
                            cFuel.Value = cFuel.Value + lFuel.Value
                            lFuel.Value = 0
                            devPrint("Siphoned fluid wirelessly from " .. obj.Name)
                        end
                    end
                end
            end
        end
    end
end)

-- [6] UI CONSTRUCTORS
local TabPlayer = Window:CreateTab("Player Settings", 4483362458)
local TabMovement = Window:CreateTab("Movement", 4483362458)
local TabVehicle = Window:CreateTab("Vehicle Hub", 4483362458)
local TabCombat = Window:CreateTab("Combat API", 4483362458)
local TabEvents = Window:CreateTab("TaskMaster (Events)", 4483362458)
local TabFlight = Window:CreateTab("Fort Ironpass Flight", 4483362458)
local TabVisuals = Window:CreateTab("ESP & Visuals", 4483362458)
local TabDev = Window:CreateTab("Logs & Credits", 4483362458)

-- ==========================================
-- PLAYER TAB
-- ==========================================
TabPlayer:CreateToggle({ Name = "God Mode (Auto-Heal)", CurrentValue = false, Callback = function(V) State.GodMode = V end })
TabPlayer:CreateToggle({ Name = "Infinite Hunger & Thirst", CurrentValue = false, Callback = function(V) State.InfHunger = V end })

local PlayerDropdown = TabPlayer:CreateDropdown({
    Name = "Select Target Player", Options = GetPlayerNames(), CurrentOption = {""}, MultipleOptions = false,
    Callback = function(Option) State.SelectedPlayer = Option[1] or Option end
})
TabPlayer:CreateButton({ Name = "Refresh Player List", Callback = function() PlayerDropdown:Refresh(GetPlayerNames(), true) end })
TabPlayer:CreateButton({
    Name = "Teleport To Player",
    Callback = function()
        if State.SelectedPlayer and Players:FindFirstChild(State.SelectedPlayer) and LocalPlayer.Character then
            LocalPlayer.Character:PivotTo(Players[State.SelectedPlayer].Character.PrimaryPart.CFrame * CFrame.new(0,0,3))
        end
    end
})

-- ==========================================
-- MOVEMENT TAB
-- ==========================================
TabMovement:CreateToggle({ Name = "Toggle Fly (Mobile/PC)", CurrentValue = false, Callback = function(V) State.Flying = V end })
TabMovement:CreateSlider({ Name = "Fly Speed", Range = {16, 500}, Increment = 10, CurrentValue = 50, Callback = function(V) State.FlySpeed = V end })
TabMovement:CreateToggle({ Name = "Toggle Noclip", CurrentValue = false, Callback = function(V) State.Noclip = V end })
TabMovement:CreateSlider({ Name = "WalkSpeed Override", Range = {16, 300}, Increment = 1, CurrentValue = 16, Callback = function(V) State.WalkSpeed = V end })

-- ==========================================
-- VEHICLE TAB (OP Features)
-- ==========================================
TabVehicle:CreateToggle({
    Name = "Infinite Fuel", CurrentValue = false,
    Callback = function(Value)
        State.InfFuel = Value
        task.spawn(function()
            while State.InfFuel do
                local car = GetActiveVehicle()
                if car then
                    local f = FindValueWithKeyword(car, "fuel") or FindValueWithKeyword(car, "gas")
                    if f then f.Value = 9999 end
                end
                task.wait(1)
            end
        end)
    end
})

TabVehicle:CreateToggle({ Name = "Wireless Liquid Siphon (Auto-Fill)", CurrentValue = false, Callback = function(V) State.AutoSiphon = V end })
TabVehicle:CreateToggle({ Name = "God Car (Anti-Shatter/Anti-Break)", CurrentValue = false, Callback = function(V) State.GodCar = V end })

TabVehicle:CreateButton({
    Name = "Flip Vehicle Upright",
    Callback = function()
        local car = GetActiveVehicle()
        if car then
            local p = car:GetPivot()
            car:PivotTo(CFrame.new(p.Position) * CFrame.Angles(0, math.rad(p.Rotation.Y), 0) + Vector3.new(0, 5, 0))
        end
    end
})

-- ==========================================
-- COMBAT TAB
-- ==========================================
TabCombat:CreateToggle({
    Name = "Mutant Kill Aura (50 Studs)", CurrentValue = false,
    Callback = function(Value)
        State.KillAura = Value
        task.spawn(function()
            while State.KillAura do
                task.wait(0.1)
                if LocalPlayer.Character and LocalPlayer.Character.PrimaryPart then
                    local pos = LocalPlayer.Character.PrimaryPart.Position
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if obj:FindFirstChild("Humanoid") and obj ~= LocalPlayer.Character then
                            local root = obj.PrimaryPart or obj:FindFirstChild("Head")
                            if root and (root.Position - pos).Magnitude <= 50 then
                                pcall(function() obj:Destroy() end)
                            end
                        end
                    end
                end
            end
        end)
    end
})

TabCombat:CreateButton({
    Name = "Wipe Map of Hostiles",
    Callback = function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:FindFirstChild("Humanoid") and obj ~= LocalPlayer.Character then pcall(function() obj:Destroy() end) end
        end
        devPrint("Map wiped of hostiles.")
    end
})

-- ==========================================
-- TASKMASTER: QUESTS & EVENTS TAB (UNIQUE)
-- ==========================================
TabEvents:CreateDropdown({
    Name = "Select Current Map / Event",
    Options = {"Plains", "Desert", "Jurassic/Rebirth"},
    CurrentOption = {"Plains"},
    MultipleOptions = false,
    Callback = function(Option) State.EventType = Option[1] or Option end
})

TabEvents:CreateToggle({
    Name = "Engage TaskMaster Automator", CurrentValue = false,
    Callback = function(Value)
        State.TaskMaster = Value
        task.spawn(function()
            while State.TaskMaster do
                local char = LocalPlayer.Character
                if not char or not char.PrimaryPart then task.wait(1) continue end
                
                local keywords = {}
                if State.EventType == "Plains" then keywords = {"apple", "wood", "scrap", "relic"}
                elseif State.EventType == "Desert" then keywords = {"artifact", "sand", "pyramid", "gold"}
                elseif State.EventType == "Jurassic/Rebirth" then keywords = {"bone", "fossil", "egg", "amber", "dna"} end

                for _, prompt in pairs(Workspace:GetDescendants()) do
                    if prompt:IsA("ProximityPrompt") then
                        local text = string.lower(prompt.ActionText .. (prompt.Parent and prompt.Parent.Name or ""))
                        for _, kw in pairs(keywords) do
                            if text:match(kw) then
                                -- Teleport item to player instantly
                                if prompt.Parent and prompt.Parent:IsA("BasePart") then
                                    prompt.Parent.CFrame = char.PrimaryPart.CFrame
                                    task.wait(0.05)
                                    fireproximityprompt(prompt, 0, true)
                                    devPrint("TaskMaster Looted: " .. text)
                                end
                            end
                        end
                    end
                end
                task.wait(1)
            end
        end)
    end
})

TabEvents:CreateButton({
    Name = "Force Teleport to Current Map Boss",
    Callback = function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:FindFirstChild("Humanoid") and (obj.Name:match("Boss") or obj.Name:match("Vampire") or obj.Name:match("MutantKing")) then
                LocalPlayer.Character:PivotTo(obj:GetPivot() * CFrame.new(0, 15, 15))
                devPrint("Teleported to Boss.")
                return
            end
        end
        Rayfield:Notify({Title="TaskMaster", Content="No Boss entity found.", Duration=3})
    end
})

-- ==========================================
-- CHECKPOINTS & FLIGHT (FORT IRONPASS)
-- ==========================================
TabFlight:CreateDropdown({
    Name = "Select Destination",
    Options = {"1500 (Recycling Plant)", "3000 (Taxi Quest)", "7500 (Barricade)", "15000 (Tunnel Camp)", "25000 (Ghost Town)", "35000 (Fort Ironpass)"},
    CurrentOption = {"35000 (Fort Ironpass)"},
    MultipleOptions = false,
    Callback = function(Option)
        local val = Option[1] or Option
        State.SelectedDistance = tonumber(string.match(val, "%d+"))
    end
})

TabFlight:CreateSlider({ Name = "Flight Speed (Studs/Tick)", Range = {50, 1000}, Increment = 10, CurrentValue = 300, Callback = function(V) State.FlightSpeed = V end })
TabFlight:CreateToggle({ Name = "Enable Anti-Void Road Builder", CurrentValue = false, Callback = function(V) State.AntiVoid = V end })

TabFlight:CreateToggle({
    Name = "Engage High-Speed Terrain Flight", CurrentValue = false,
    Callback = function(Value)
        State.CheckpointFlight = Value
        local vehicle = GetActiveVehicle()
        local root = vehicle and vehicle.PrimaryPart or (LocalPlayer.Character and LocalPlayer.Character.PrimaryPart)
        
        if not root then Rayfield:Notify({Title="Flight Error", Content="Must sit in a car.", Duration=3}) return end

        task.spawn(function()
            while State.CheckpointFlight and root and root.Parent do
                root.Velocity = Vector3.new(0,0,0)
                
                -- Terrain Raycast
                local rayOrigin = root.Position + Vector3.new(0, 1000, 0)
                local rayResult = Workspace:Raycast(rayOrigin, Vector3.new(0, -2000, 0))
                
                local targetY = root.Position.Y
                if rayResult then 
                    targetY = rayResult.Position.Y + 40 -- Keep 40 studs above terrain
                else
                    -- ANTI-VOID SYSTEM (UNIQUE)
                    if State.AntiVoid then
                        local pad = Instance.new("Part")
                        pad.Size, pad.Anchored, pad.Transparency = Vector3.new(100, 5, 100), true, 0.5
                        pad.Position = root.Position - Vector3.new(0, 20, 0)
                        pad.Parent = Workspace
                        targetY = pad.Position.Y + 40
                        task.delay(3, function() pad:Destroy() end)
                        devPrint("Anti-Void deployed road base.")
                    end
                end
                
                local currentZ = root.Position.Z
                local targetZ = -(State.SelectedDistance * 3)
                
                if currentZ > targetZ then
                    root.CFrame = CFrame.new(root.Position.X, targetY, currentZ) * CFrame.Angles(0, math.rad(180), 0) * CFrame.new(0, 0, -State.FlightSpeed)
                    task.wait(0.05)
                else
                    State.CheckpointFlight = false
                    Rayfield:Notify({Title="Flight System", Content="Destination Reached: " .. State.SelectedDistance, Duration=5})
                end
            end
        end)
    end
})

-- ==========================================
-- VISUALS TAB
-- ==========================================
TabVisuals:CreateButton({
    Name = "Purge All Weather/Fog/Sandstorms",
    Callback = function()
        Lighting.FogEnd = 9e9
        Lighting.ClockTime = 14
        for _, v in pairs(Lighting:GetChildren()) do
            if v:IsA("Atmosphere") or v:IsA("FogModifier") or v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect") then v:Destroy() end
        end
        devPrint("Visuals purged.")
    end
})

-- ==========================================
-- DEV, SETTINGS & CREDITS
-- ==========================================
TabDev:CreateLabel("👑 Author: Devansh")
TabDev:CreateLabel("🛡️ Architecture: Knight Hub Ultimate API")
TabDev:CreateButton({ Name = "Copy Discord Invite", Callback = function() pcall(function() setclipboard("https://discord.gg/YourInviteCode") end) end })

TabDev:CreateToggle({
    Name = "Enable Developer Console (Live Logs)", CurrentValue = false,
    Callback = function(Value) State.DevMode = Value end
})

DevConsoleParagraph = TabDev:CreateParagraph({ Title = "Live Execution Logs", Content = "Console initialized. Awaiting commands..." })
TabDev:CreateButton({ Name = "Destroy Hub (Panic Switch)", Callback = function() Rayfield:Destroy() end })

Rayfield:LoadConfiguration()
devPrint("Initialization complete. Welcome to the Ultimate Build, Devansh.")
