--[[
    Title: Knight Hub | A Dusty Trip
    Author: Devansh
    Version: 7.0.0 (Omnibus Build - True God Mode & Full Feature Retention)
    Architecture: Sirius Rayfield / Comprehensive Memory & Physics Injection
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
    LoadingSubtitle = "Made by Devansh | V7 Omnibus",
    ConfigurationSaving = { Enabled = false },
    Discord = { Enabled = true, Invite = "https://discord.gg/YourInviteCode", RememberJoins = true },
    KeySystem = false
})

-- [2] SERVICES & VARIABLES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- [3] MASTER STATE DICTIONARY
local State = {
    -- Player Base
    GodMode = false, InfHunger = false, InfStamina = false, 
    -- Movement
    Noclip = false, Flying = false, FlySpeed = 50, WalkSpeed = 16, JumpPower = 50,
    -- Vehicle Base
    InfFuel = false, InfWater = false, GodCar = false, AutoSiphon = false,
    -- Combat & Events
    KillAura = false, TaskMaster = false, EventType = "Plains",
    -- Teleport & Flight
    CheckpointFlight = false, FlightSpeed = 150, AntiVoid = false, SelectedDistance = 1500,
    SelectedPlayer = nil, SelectedVehicle = nil,
    -- System
    DevMode = false, ConsoleLogs = ""
}

-- [4] INTERNAL LOGGING API
local DevConsoleParagraph = nil
local function devPrint(msg)
    print("[KNIGHT HUB]: " .. msg)
    if State.DevMode and DevConsoleParagraph then
        local timeStamp = os.date("%H:%M:%S")
        State.ConsoleLogs = "[" .. timeStamp .. "] " .. msg .. "\n" .. State.ConsoleLogs
        if string.len(State.ConsoleLogs) > 2500 then State.ConsoleLogs = string.sub(State.ConsoleLogs, 1, 2500) end
        pcall(function() DevConsoleParagraph:Set({Title = "Live System Logs", Content = State.ConsoleLogs}) end)
    end
end

-- [5] CORE HELPER FUNCTIONS
local function EnforceStats(keywords, targetValue)
    local searchAreas = {LocalPlayer, LocalPlayer.Character}
    for _, area in ipairs(searchAreas) do
        if area then
            for _, obj in pairs(area:GetDescendants()) do
                if obj:IsA("ValueBase") then
                    local name = string.lower(obj.Name)
                    for _, kw in ipairs(keywords) do
                        if string.find(name, kw) then
                            pcall(function() obj.Value = targetValue end)
                        end
                    end
                end
            end
        end
    end
end

local function GetActiveVehicle()
    local char = LocalPlayer.Character
    if not char or not char.PrimaryPart then return nil end
    for _, model in pairs(Workspace:GetChildren()) do
        if model:IsA("Model") and (model.Name:match("Car") or model.Name:match("Van") or model.Name:match("Truck") or model:FindFirstChild("Engine")) then
            if (model:GetPivot().Position - char.PrimaryPart.Position).Magnitude < 150 then return model end
        end
    end
    return nil
end

local function GetPlayerNames()
    local names = {}
    for _, p in pairs(Players:GetPlayers()) do if p ~= LocalPlayer then table.insert(names, p.Name) end end
    return names
end

local function GetVehicleNames()
    local list = {}
    for _, model in pairs(Workspace:GetChildren()) do
        if model:IsA("Model") and (model.Name:match("Car") or model.Name:match("Van") or model.Name:match("Truck") or model:FindFirstChild("Engine")) then
            table.insert(list, model.Name)
        end
    end
    return list
end

-- Aegis Protocol: True God Mode Sphere
local function ManageGodSphere(enabled)
    local char = LocalPlayer.Character
    if not char or not char.PrimaryPart then return end

    if enabled then
        if not char:FindFirstChild("AegisSphere") then
            local sphere = Instance.new("Part")
            sphere.Name = "AegisSphere"
            sphere.Shape = Enum.PartType.Ball
            sphere.Size = Vector3.new(20, 20, 20)
            sphere.Transparency = 0.7
            sphere.Material = Enum.Material.ForceField
            sphere.Color = Color3.new(0, 1, 1)
            sphere.CanCollide = false
            sphere.Massless = true
            sphere.Parent = char

            local weld = Instance.new("WeldConstraint")
            weld.Part0 = char.PrimaryPart
            weld.Part1 = sphere
            weld.Parent = sphere
            
            local ff = Instance.new("ForceField")
            ff.Name = "AegisFF"
            ff.Visible = false
            ff.Parent = char

            devPrint("Aegis Protocol (Physical God Mode) Deployed.")
        end
    else
        if char:FindFirstChild("AegisSphere") then char.AegisSphere:Destroy() end
        if char:FindFirstChild("AegisFF") then char.AegisFF:Destroy() end
        devPrint("Aegis Protocol Disabled.")
    end
end

-- [6] RENDER & PHYSICS ENGINE HOOKS
RunService.RenderStepped:Connect(function(deltaTime)
    local char = LocalPlayer.Character
    if not char then return end

    -- 1. WalkSpeed & JumpPower Overwrite
    if char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = State.WalkSpeed
        char.Humanoid.UseJumpPower = true
        char.Humanoid.JumpPower = State.JumpPower
    end

    -- 2. Universal Vector Flight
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

    -- 3. God Car (Anti-Shatter Weld Enforcement)
    if State.GodCar then
        local car = GetActiveVehicle()
        if car then
            for _, part in pairs(car:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.Velocity = Vector3.new(part.Velocity.X, math.min(part.Velocity.Y, 40), part.Velocity.Z) 
                end
            end
        end
    end
end)

RunService.Stepped:Connect(function()
    -- Noclip bypass
    if State.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
        end
    end
end)

-- Background State Enforcers (Threading)
task.spawn(function()
    while true do
        task.wait(0.5)
        
        -- Physical God Mode Defensive Loop
        if State.GodMode and LocalPlayer.Character and LocalPlayer.Character.PrimaryPart then
            EnforceStats({"health", "blood", "hp"}, 100)
            local myPos = LocalPlayer.Character.PrimaryPart.Position
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj:FindFirstChild("Humanoid") and obj ~= LocalPlayer.Character then
                    local root = obj.PrimaryPart or obj:FindFirstChild("Head")
                    -- If mutant enters the 20-stud Aegis Sphere, instantly delete it before it attacks
                    if root and (root.Position - myPos).Magnitude <= 10 then 
                        pcall(function() obj:Destroy() end) 
                    end
                end
            end
        end

        -- Survival Stats
        if State.InfHunger then EnforceStats({"hunger", "food", "thirst", "water", "hydration"}, 100) end
        if State.InfStamina then EnforceStats({"stamina", "energy", "breath"}, 100) end

        -- Vehicle Stats
        if State.InfFuel then
            local car = GetActiveVehicle()
            if car then
                for _, obj in pairs(car:GetDescendants()) do
                    if obj:IsA("ValueBase") and (string.match(string.lower(obj.Name), "fuel") or string.match(string.lower(obj.Name), "gas")) then
                        obj.Value = 9999
                    end
                end
            end
        end

        if State.InfWater then
            local car = GetActiveVehicle()
            if car then
                for _, obj in pairs(car:GetDescendants()) do
                    if obj:IsA("ValueBase") and (string.match(string.lower(obj.Name), "water") or string.match(string.lower(obj.Name), "oil") or string.match(string.lower(obj.Name), "coolant")) then
                        obj.Value = 9999
                    end
                end
            end
        end

        -- Wireless Siphon
        if State.AutoSiphon then
            local car = GetActiveVehicle()
            if car then
                local cFuel = nil
                for _, obj in pairs(car:GetDescendants()) do
                    if obj:IsA("ValueBase") and (string.match(string.lower(obj.Name), "fuel") or string.match(string.lower(obj.Name), "gas")) then cFuel = obj break end
                end
                if cFuel then
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if obj:IsA("Model") and (obj.Name:match("Jerry") or obj.Name:match("Bottle") or obj.Name:match("Can")) then
                            for _, val in pairs(obj:GetDescendants()) do
                                if val:IsA("ValueBase") and (string.match(string.lower(val.Name), "fuel") or string.match(string.lower(val.Name), "gas")) then
                                    if val.Value > 0 then
                                        cFuel.Value = cFuel.Value + val.Value
                                        val.Value = 0
                                        devPrint("Siphoned fluid wirelessly.")
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- [7] UI TABS & MODULES
local TabPlayer = Window:CreateTab("Player", 4483362458)
local TabMovement = Window:CreateTab("Movement", 4483362458)
local TabVehicle = Window:CreateTab("Vehicle", 4483362458)
local TabTeleport = Window:CreateTab("Teleport", 4483362458)
local TabCombat = Window:CreateTab("Combat & Events", 4483362458)
local TabVisuals = Window:CreateTab("Visuals", 4483362458)
local TabDev = Window:CreateTab("Settings & Dev", 4483362458)

-- ==========================================
-- PLAYER TAB
-- ==========================================
TabPlayer:CreateToggle({ 
    Name = "True God Mode (Aegis Sphere)", 
    CurrentValue = false, 
    Callback = function(V) 
        State.GodMode = V 
        ManageGodSphere(V)
    end 
})
TabPlayer:CreateToggle({ Name = "Infinite Hunger & Thirst", CurrentValue = false, Callback = function(V) State.InfHunger = V end })
TabPlayer:CreateToggle({ Name = "Infinite Stamina", CurrentValue = false, Callback = function(V) State.InfStamina = V end })

-- ==========================================
-- MOVEMENT TAB
-- ==========================================
TabMovement:CreateToggle({ Name = "Toggle Fly (Cross-Platform)", CurrentValue = false, Callback = function(V) State.Flying = V end })
TabMovement:CreateSlider({ Name = "Fly Speed", Range = {16, 500}, Increment = 10, CurrentValue = 50, Callback = function(V) State.FlySpeed = V end })
TabMovement:CreateToggle({ Name = "Toggle Noclip", CurrentValue = false, Callback = function(V) State.Noclip = V end })
TabMovement:CreateSlider({ Name = "WalkSpeed Override", Range = {16, 300}, Increment = 1, CurrentValue = 16, Callback = function(V) State.WalkSpeed = V end })
TabMovement:CreateSlider({ Name = "JumpPower Override", Range = {50, 300}, Increment = 1, CurrentValue = 50, Callback = function(V) State.JumpPower = V end })
TabMovement:CreateSlider({ Name = "Gravity Modifier", Range = {0, 196}, Increment = 1, CurrentValue = 196, Callback = function(V) Workspace.Gravity = V end })

-- ==========================================
-- VEHICLE TAB
-- ==========================================
TabVehicle:CreateToggle({ Name = "Infinite Fuel", CurrentValue = false, Callback = function(V) State.InfFuel = V end })
TabVehicle:CreateToggle({ Name = "Infinite Water & Oil", CurrentValue = false, Callback = function(V) State.InfWater = V end })
TabVehicle:CreateToggle({ Name = "Wireless Liquid Siphon", CurrentValue = false, Callback = function(V) State.AutoSiphon = V end })
TabVehicle:CreateToggle({ Name = "God Car (Anti-Shatter)", CurrentValue = false, Callback = function(V) State.GodCar = V end })

TabVehicle:CreateButton({
    Name = "Flip Vehicle Upright",
    Callback = function()
        local car = GetActiveVehicle()
        if car then
            local p = car:GetPivot()
            car:PivotTo(CFrame.new(p.Position) * CFrame.Angles(0, math.rad(p.Rotation.Y), 0) + Vector3.new(0, 5, 0))
            devPrint("Vehicle flipped.")
        end
    end
})

-- ==========================================
-- TELEPORT TAB (Comprehensive Relocation)
-- ==========================================
-- >> PLAYER RELOCATION <<
local TeleportPlayerDropdown = TabTeleport:CreateDropdown({
    Name = "Select Target Player", Options = GetPlayerNames(), CurrentOption = {""}, MultipleOptions = false,
    Callback = function(Option) State.SelectedPlayer = Option[1] or Option end
})
TabTeleport:CreateButton({ Name = "Refresh Player List", Callback = function() TeleportPlayerDropdown:Refresh(GetPlayerNames(), true) end })

TabTeleport:CreateButton({
    Name = "TP TO Player",
    Callback = function()
        if State.SelectedPlayer and Players:FindFirstChild(State.SelectedPlayer) and LocalPlayer.Character then
            local targetChar = Players[State.SelectedPlayer].Character
            if targetChar and targetChar.PrimaryPart then
                LocalPlayer.Character:PivotTo(targetChar.PrimaryPart.CFrame * CFrame.new(0,0,5))
                devPrint("Teleported to " .. State.SelectedPlayer)
            end
        end
    end
})

TabTeleport:CreateButton({
    Name = "BRING Player",
    Callback = function()
        if State.SelectedPlayer and Players:FindFirstChild(State.SelectedPlayer) and LocalPlayer.Character then
            local targetChar = Players[State.SelectedPlayer].Character
            if targetChar and targetChar.PrimaryPart and LocalPlayer.Character.PrimaryPart then
                targetChar:PivotTo(LocalPlayer.Character.PrimaryPart.CFrame * CFrame.new(0,0,-5))
                devPrint("Brought " .. State.SelectedPlayer)
            end
        end
    end
})

-- >> VEHICLE RELOCATION <<
local TeleportVehicleDropdown = TabTeleport:CreateDropdown({
    Name = "Select Vehicle", Options = GetVehicleNames(), CurrentOption = {""}, MultipleOptions = false,
    Callback = function(Option) State.SelectedVehicle = Option[1] or Option end
})
TabTeleport:CreateButton({ Name = "Refresh Vehicle List", Callback = function() TeleportVehicleDropdown:Refresh(GetVehicleNames(), true) end })

TabTeleport:CreateButton({
    Name = "TP TO Vehicle",
    Callback = function()
        if State.SelectedVehicle and Workspace:FindFirstChild(State.SelectedVehicle) and LocalPlayer.Character then
            local v = Workspace[State.SelectedVehicle]
            if v and v:IsA("Model") and v.PrimaryPart then
                LocalPlayer.Character:PivotTo(v.PrimaryPart.CFrame * CFrame.new(0, 5, 5))
                devPrint("Teleported to vehicle: " .. State.SelectedVehicle)
            end
        end
    end
})

TabTeleport:CreateButton({
    Name = "BRING Vehicle",
    Callback = function()
        if State.SelectedVehicle and Workspace:FindFirstChild(State.SelectedVehicle) and LocalPlayer.Character then
            local v = Workspace[State.SelectedVehicle]
            if v and v:IsA("Model") and v.PrimaryPart and LocalPlayer.Character.PrimaryPart then
                v:PivotTo(LocalPlayer.Character.PrimaryPart.CFrame * CFrame.new(0, 10, -20))
                devPrint("Brought vehicle: " .. State.SelectedVehicle)
            end
        end
    end
})

-- >> CHECKPOINT RELOCATION <<
TabTeleport:CreateDropdown({
    Name = "Select Checkpoint Destination",
    Options = {"1500 (Recycling Plant)", "3000 (Taxi Quest)", "7500 (Barricade)", "15000 (Tunnel Camp)", "25000 (Ghost Town)", "35000 (Fort Ironpass)"},
    CurrentOption = {"35000 (Fort Ironpass)"},
    MultipleOptions = false,
    Callback = function(Option)
        local val = Option[1] or Option
        State.SelectedDistance = tonumber(string.match(val, "%d+"))
    end
})

TabTeleport:CreateSlider({ Name = "Checkpoint Flight Speed", Range = {50, 1000}, Increment = 10, CurrentValue = 300, Callback = function(V) State.FlightSpeed = V end })
TabTeleport:CreateToggle({ Name = "Enable Anti-Void Road Builder", CurrentValue = false, Callback = function(V) State.AntiVoid = V end })

TabTeleport:CreateToggle({
    Name = "Engage High-Speed Terrain Flight", CurrentValue = false,
    Callback = function(Value)
        State.CheckpointFlight = Value
        local vehicle = GetActiveVehicle()
        local root = vehicle and vehicle.PrimaryPart or (LocalPlayer.Character and LocalPlayer.Character.PrimaryPart)
        
        if not root then Rayfield:Notify({Title="Flight Error", Content="Must sit in a vehicle.", Duration=3}) return end

        task.spawn(function()
            while State.CheckpointFlight and root and root.Parent do
                root.Velocity = Vector3.new(0,0,0)
                local rayOrigin = root.Position + Vector3.new(0, 1000, 0)
                local rayResult = Workspace:Raycast(rayOrigin, Vector3.new(0, -2000, 0))
                local targetY = root.Position.Y
                
                if rayResult then 
                    targetY = rayResult.Position.Y + 40
                else
                    if State.AntiVoid then
                        local pad = Instance.new("Part")
                        pad.Size, pad.Anchored, pad.Transparency = Vector3.new(100, 5, 100), true, 0.5
                        pad.Position = root.Position - Vector3.new(0, 20, 0)
                        pad.Parent = Workspace
                        targetY = pad.Position.Y + 40
                        task.delay(3, function() pcall(function() pad:Destroy() end) end)
                    end
                end
                
                local currentZ = root.Position.Z
                local targetZ = -(State.SelectedDistance * 3)
                if currentZ > targetZ then
                    root.CFrame = CFrame.new(root.Position.X, targetY, currentZ) * CFrame.Angles(0, math.rad(180), 0) * CFrame.new(0, 0, -State.FlightSpeed)
                    task.wait(0.05)
                else
                    State.CheckpointFlight = false
                    Rayfield:Notify({Title="Flight System", Content="Destination Reached.", Duration=5})
                end
            end
        end)
    end
})

-- ==========================================
-- COMBAT & EVENTS TAB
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
                            if root and (root.Position - pos).Magnitude <= 50 then pcall(function() obj:Destroy() end) end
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

TabCombat:CreateDropdown({
    Name = "Select Event Module (TaskMaster)", Options = {"Plains", "Desert", "Jurassic/Rebirth"}, CurrentOption = {"Plains"}, MultipleOptions = false,
    Callback = function(Option) State.EventType = Option[1] or Option end
})

TabCombat:CreateToggle({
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
                            if text:match(kw) and prompt.Parent and prompt.Parent:IsA("BasePart") then
                                pcall(function()
                                    prompt.Parent.CFrame = char.PrimaryPart.CFrame
                                    task.wait(0.05)
                                    fireproximityprompt(prompt, 0, true)
                                end)
                            end
                        end
                    end
                end
                task.wait(1)
            end
        end)
    end
})

-- ==========================================
-- VISUALS TAB
-- ==========================================
TabVisuals:CreateButton({
    Name = "Break All Doors (Anti-Obstruction)",
    Callback = function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and string.lower(obj.Name):match("door") then pcall(function() obj:Destroy() end) end
        end
        devPrint("Doors purged.")
    end
})

TabVisuals:CreateButton({
    Name = "Purge All Weather/Fog/Sandstorms",
    Callback = function()
        Lighting.FogEnd = 9e9
        Lighting.ClockTime = 14
        for _, v in pairs(Lighting:GetChildren()) do
            if v:IsA("Atmosphere") or v:IsA("FogModifier") or v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect") then pcall(function() v:Destroy() end) end
        end
        devPrint("Visual impairments purged.")
    end
})

TabVisuals:CreateSlider({ Name = "Field of View (FOV)", Range = {70, 120}, Increment = 1, CurrentValue = 70, Callback = function(V) Camera.FieldOfView = V end })

-- ==========================================
-- SETTINGS & DEV TAB
-- ==========================================
TabDev:CreateLabel("👑 Author: Devansh")
TabDev:CreateLabel("🛡️ Architecture: Knight Hub V7 Omnibus API")
TabDev:CreateButton({ Name = "Copy Discord Invite", Callback = function() pcall(function() setclipboard("https://discord.gg/YourInviteCode") end) end })

TabDev:CreateToggle({
    Name = "Enable Developer Console (Live Logs)", CurrentValue = false,
    Callback = function(Value) State.DevMode = Value end
})

DevConsoleParagraph = TabDev:CreateParagraph({ Title = "Live Execution Logs", Content = "Console initialized. Awaiting commands..." })
TabDev:CreateButton({ Name = "Destroy Hub (Panic Switch)", Callback = function() Rayfield:Destroy() end })

Rayfield:LoadConfiguration()
devPrint("V7 Omnibus Initialization Complete. All subsystems nominal.")
