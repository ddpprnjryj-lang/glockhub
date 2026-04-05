repeat wait() until game:IsLoaded()

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
StarterGui:SetCore("SendNotification", {
    Title = "glok hub",
    Text = "Loaded!",
    Duration = 5
})
-- SETTINGS
getgenv().MoneyTarget = 100000000
getgenv().ServerHop = true
getgenv().AutoGrab = true
getgenv().ESPPlayers = false
getgenv().ESPBrainrot = false
getgenv().XRay = false
getgenv().Desync = false
getgenv().AutoTeleportBase = true
getgenv().AutoExecute = false
-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "GlokHub"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,250,0,300)
frame.Position = UDim2.new(0.5,-125,0.5,-150)
frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
frame.Active = true
frame.Draggable = true

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,30)
title.Text = "GLOK HUB"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundColor3 = Color3.fromRGB(20,20,20)

local function makeButton(text, posY, callback)
    local button = Instance.new("TextButton", frame)
    button.Size = UDim2.new(1,-20,0,30)
    button.Position = UDim2.new(0,10,0,posY)
    button.Text = text
    button.TextColor3 = Color3.new(1,1,1)
    button.BackgroundColor3 = Color3.fromRGB(30,30,30)

    button.MouseButton1Click:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(0,170,0)
        callback()
    end)
end
local visitedServers = {}
local basePosition = Vector3.new(0,0,0) -- PUT YOUR BASE POSITION

-- NOTIFY + BELL
local function playBell()
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://9118823104"
    sound.Volume = 5
    sound.Parent = workspace
    sound:Play()
    game.Debris:AddItem(sound, 5)
end

local function notify(msg)
    StarterGui:SetCore("SendNotification", {
        Title = "glok hub",
        Text = msg,
        Duration = 5
    })
    playBell()
end

notify("Loaded!")

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "GlokHub"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,250,0,300)
frame.Position = UDim2.new(0.5,-125,0.5,-150)
frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
frame.Active = true
frame.Draggable = true

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,30)
title.Text = "GLOK HUB"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundColor3 = Color3.fromRGB(20,20,20)

local function makeButton(text, posY, setting)
    local button = Instance.new("TextButton", frame)
    button.Size = UDim2.new(1,-20,0,30)
    button.Position = UDim2.new(0,10,0,posY)
    button.Text = text
    button.TextColor3 = Color3.new(1,1,1)
    button.BackgroundColor3 = Color3.fromRGB(30,30,30)

    button.MouseButton1Click:Connect(function()
        getgenv()[setting] = not getgenv()[setting]
        if getgenv()[setting] then
            button.BackgroundColor3 = Color3.fromRGB(0,170,0)
        else
            button.BackgroundColor3 = Color3.fromRGB(30,30,30)
        end
    end)
end

makeButton("Auto Grab", 40, "AutoGrab")
makeButton("ESP Players", 80, "ESPPlayers")
makeButton("ESP Brainrot", 120, "ESPBrainrot")
makeButton("X-Ray", 160, "XRay")
makeButton("Desync", 200, "Desync")
makeButton("Auto Execute", 240, "AutoExecute")

-- DESYNC
local fakePosition
RunService.Heartbeat:Connect(function()
    if getgenv().Desync and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = player.Character.HumanoidRootPart
        if not fakePosition then
            fakePosition = hrp.CFrame
        end
        hrp.CFrame = fakePosition
        RunService.RenderStepped:Wait()
        hrp.CFrame = hrp.CFrame
    end
end)

-- XRAY
RunService.RenderStepped:Connect(function()
    if getgenv().XRay then
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") then
                v.LocalTransparencyModifier = 0.6
            end
        end
    end
end)

-- ESP PLAYERS
local function updatePlayerESP()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            if getgenv().ESPPlayers then
                if not p.Character:FindFirstChild("Highlight") then
                    local hl = Instance.new("Highlight")
                    hl.Parent = p.Character
                    hl.FillColor = Color3.new(1,1,1)
                end
            else
                if p.Character:FindFirstChild("Highlight") then
                    p.Character.Highlight:Destroy()
                end
            end
        end
    end
end

-- ESP BRAINROT
local function espBrainrot(model)
    if not model:FindFirstChild("Highlight") then
        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.new(1,1,1)
        hl.Parent = model
    end
end

-- AUTO GRAB
local function grabBrainrot(model)
    if getgenv().AutoGrab then
        player.Character.HumanoidRootPart.CFrame =
            model.HumanoidRootPart.CFrame + Vector3.new(0,3,0)
        wait(0.4)
        local prompt = model:FindFirstChildOfClass("ProximityPrompt")
        if prompt then
            fireproximityprompt(prompt)
        end
    end
end

-- TP BASE
local function teleportToBase()
    if getgenv().AutoTeleportBase then
        player.Character.HumanoidRootPart.CFrame = CFrame.new(basePosition)
    end
end

-- MONEY STRING TO NUMBER
local function parseMoney(str)
    if not str then return 0 end
    str = tostring(str):lower()
    str = str:gsub("%$", "")
    
    if str:find("b") then
        return tonumber(str:gsub("b","")) * 1000000000
    elseif str:find("m") then
        return tonumber(str:gsub("m","")) * 1000000
    elseif str:find("k") then
        return tonumber(str:gsub("k","")) * 1000
    else
        return tonumber(str) or 0
    end
end

-- FIND BRAINROT
local function scan()
    for _, v in pairs(workspace:GetDescendants()) do
        if v.Name == "MoneyPerSecond" or v.Name == "$/sec" or v.Name == "CashPerSecond" then
            
            local val = 0
            if v:IsA("NumberValue") or v:IsA("IntValue") then
                val = v.Value
            elseif v:IsA("StringValue") or v:IsA("TextLabel") then
                val = parseMoney(v.Value or v.Text)
            end

            if val >= getgenv().MoneyTarget then
                local model = v:FindFirstAncestorOfClass("Model")
                if model and model:FindFirstChild("HumanoidRootPart") then
                    notify("100M+/sec Brainrot Found!")
                    
                    if getgenv().ESPBrainrot then
                        espBrainrot(model)
                    end
                    
                    if getgenv().AutoGrab then
                        grabBrainrot(model)
                        wait(0.5)
                        teleportToBase()
                    end
                    
                    return model
                end
            end
        end
    end
end

-- SERVER HOP
local function hopServer()
    local placeId = game.PlaceId
    local url = "https://games.roblox.com/v1/games/"..placeId.."/servers/Public?sortOrder=Asc&limit=100"
    local data = HttpService:JSONDecode(game:HttpGet(url))

    for _, server in pairs(data.data) do
        if server.playing < server.maxPlayers and not visitedServers[server.id] then
            visitedServers[server.id] = true
            TeleportService:TeleportToPlaceInstance(placeId, server.id)
            wait(2)
        end
    end
end

-- MAIN LOOP
spawn(function()
    while true do
        wait(5)
        updatePlayerESP()
        
        local found = scan()
        
        if not found and getgenv().ServerHop then
            hopServer()
        end
    end
end)
