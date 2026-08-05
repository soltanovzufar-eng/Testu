--[[
    ============================================
    🔥 MM2 ULTIMATE PANEL v8.0
    ============================================
    КАЖДАЯ ФУНКЦИЯ В ОТДЕЛЬНОМ МЕСТЕ:
    - Главная кнопка 🔥 - открывает меню
    - Каждая функция - отдельная кнопка на экране
    - Ничего не мешает друг другу
    ============================================
--]]

-- ==============================================
-- НАСТРОЙКИ
-- ==============================================
local Config = {
    ESP = {Enabled = true, ShowNames = true, ShowBoxes = true, ShowLines = true},
    Aimbot = {Enabled = true, AutoShoot = true, AimPart = "Head", FOV = 200},
    Farm = {Enabled = true, Teleport = true, Radius = 80},
    Fly = {Enabled = false, Speed = 50, Smooth = true},
    Speed = {Enabled = false, Value = 40},
    AntiAFK = {Enabled = true},
    NoClip = {Enabled = false},
}

-- ==============================================
-- ОСНОВНАЯ СИСТЕМА
-- ==============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local VirtualUser = game:GetService("VirtualUser")

-- ==============================================
-- УВЕДОМЛЕНИЯ
-- ==============================================
local function Notify(text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "MM2 PANEL",
            Text = text,
            Duration = 1
        })
    end)
end

-- ==============================================
-- ФУНКЦИЯ ОПРЕДЕЛЕНИЯ РОЛИ
-- ==============================================
local function GetPlayerRole(player)
    if not player or not player.Character then return "Innocent" end
    if player.Character:FindFirstChild("Murderer") or player.Backpack:FindFirstChild("Knife") or player.Character:FindFirstChild("Knife") then
        return "Murderer"
    end
    if player.Backpack:FindFirstChild("Gun") or player.Character:FindFirstChild("Gun") or player.Backpack:FindFirstChild("Pistol") then
        return "Sheriff"
    end
    return "Innocent"
end

local function GetRoleColor(role)
    if role == "Murderer" then return Color3.fromRGB(255, 50, 50)
    elseif role == "Sheriff" then return Color3.fromRGB(50, 150, 255)
    else return Color3.fromRGB(50, 255, 50) end
end

local function GetRoleText(role)
    if role == "Murderer" then return "🔴 МАРДЕР"
    elseif role == "Sheriff" then return "🔵 ШЕРИФ"
    else return "🟢 МИРНЫЙ" end
end

-- ==============================================
-- СОЗДАНИЕ GUI
-- ==============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.CoreGui
ScreenGui.Name = "MM2_PANEL"
ScreenGui.ResetOnSpawn = false

-- ==============================================
-- ФУНКЦИЯ СОЗДАНИЯ КНОПКИ В ОТДЕЛЬНОМ МЕСТЕ
-- ==============================================
local function CreatePanelButton(text, icon, position, size, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = size or UDim2.new(0, 70, 0, 70)
    btn.Position = position
    btn.BackgroundColor3 = color or Color3.fromRGB(50, 50, 80)
    btn.BackgroundTransparency = 0.2
    btn.Text = icon .. "\n" .. text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamMedium
    btn.Parent = ScreenGui
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(1, 0)
    btnCorner.Parent = btn
    
    -- Тень
    local shadow = Instance.new("UIShadow")
    shadow.Parent = btn
    
    -- Статус (ON/OFF)
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(0, 20, 0, 20)
    status.Position = UDim2.new(1, -25, 0, -25)
    status.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
    status.BackgroundTransparency = 0.3
    status.Text = "ON"
    status.TextColor3 = Color3.fromRGB(255, 255, 255)
    status.TextSize = 8
    status.Font = Enum.Font.GothamBold
    status.Parent = btn
    
    local statusCorner = Instance.new("UICorner")
    statusCorner.CornerRadius = UDim.new(1, 0)
    statusCorner.Parent = status
    
    local state = false
    
    btn.MouseButton1Click:Connect(function()
        state = not state
        status.BackgroundColor3 = state and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        status.Text = state and "ON" or "OFF"
        callback(state)
    end)
    
    return btn
end

-- ==============================================
-- СОЗДАНИЕ ВСЕХ КНОПОК В РАЗНЫХ МЕСТАХ
-- ==============================================

-- 1️⃣ ESP (Левый верхний угол)
CreatePanelButton(
    "ESP", "👁️",
    UDim2.new(0, 20, 0, 100),
    UDim2.new(0, 70, 0, 70),
    Color3.fromRGB(80, 50, 180),
    function(s)
        Config.ESP.Enabled = s
        Notify("ESP: " .. (s and "ON" or "OFF"))
    end
)

-- 2️⃣ Aimbot (Правый верхний угол)
CreatePanelButton(
    "Aimbot", "🎯",
    UDim2.new(1, -90, 0, 100),
    UDim2.new(0, 70, 0, 70),
    Color3.fromRGB(180, 50, 50),
    function(s)
        Config.Aimbot.Enabled = s
        Notify("Aimbot: " .. (s and "ON" or "OFF"))
    end
)

-- 3️⃣ Farm (Левый нижний угол)
CreatePanelButton(
    "Farm", "💰",
    UDim2.new(0, 20, 1, -90),
    UDim2.new(0, 70, 0, 70),
    Color3.fromRGB(50, 180, 50),
    function(s)
        Config.Farm.Enabled = s
        Notify("Farm: " .. (s and "ON" or "OFF"))
    end
)

-- 4️⃣ Fly (Правый нижний угол)
CreatePanelButton(
    "Fly", "✈️",
    UDim2.new(1, -90, 1, -90),
    UDim2.new(0, 70, 0, 70),
    Color3.fromRGB(50, 150, 255),
    function(s)
        Config.Fly.Enabled = s
        local character = LocalPlayer.Character
        if character and character:FindFirstChild("Humanoid") then
            character.Humanoid.PlatformStand = s
        end
        Notify("Fly: " .. (s and "ON" or "OFF"))
    end
)

-- 5️⃣ Speed (Центр слева)
CreatePanelButton(
    "Speed", "🏃",
    UDim2.new(0, 20, 0.5, -35),
    UDim2.new(0, 70, 0, 70),
    Color3.fromRGB(200, 150, 50),
    function(s)
        Config.Speed.Enabled = s
        if not s then
            local character = LocalPlayer.Character
            if character and character:FindFirstChild("Humanoid") then
                character.Humanoid.WalkSpeed = 16
            end
        end
        Notify("Speed: " .. (s and "ON" or "OFF"))
    end
)

-- 6️⃣ Anti-AFK (Центр справа)
CreatePanelButton(
    "Anti-AFK", "🛡️",
    UDim2.new(1, -90, 0.5, -35),
    UDim2.new(0, 70, 0, 70),
    Color3.fromRGB(100, 100, 200),
    function(s)
        Config.AntiAFK.Enabled = s
        Notify("Anti-AFK: " .. (s and "ON" or "OFF"))
    end
)

-- 7️⃣ NoClip (Центр снизу)
CreatePanelButton(
    "NoClip", "🧊",
    UDim2.new(0.5, -35, 1, -90),
    UDim2.new(0, 70, 0, 70),
    Color3.fromRGB(50, 200, 200),
    function(s)
        Config.NoClip.Enabled = s
        Notify("NoClip: " .. (s and "ON" or "OFF"))
    end
)

-- ==============================================
-- ГЛАВНАЯ КНОПКА ОТКРЫТИЯ/ЗАКРЫТИЯ (Центр)
-- ==============================================
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 80, 0, 80)
OpenBtn.Position = UDim2.new(0.5, -40, 0.5, -40)
OpenBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 50)
OpenBtn.BackgroundTransparency = 0.1
OpenBtn.Text = "🔥"
OpenBtn.TextSize = 45
OpenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenBtn.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(1, 0)
OpenCorner.Parent = OpenBtn

local OpenShadow = Instance.new("UIShadow")
OpenShadow.Parent = OpenBtn

-- Переменная для видимости панели
local PanelVisible = true
local AllButtons = {}

-- Собираем все кнопки
for _, child in pairs(ScreenGui:GetChildren()) do
    if child:IsA("TextButton") and child ~= OpenBtn then
        table.insert(AllButtons, child)
    end
end

OpenBtn.MouseButton1Click:Connect(function()
    PanelVisible = not PanelVisible
    for _, btn in pairs(AllButtons) do
        btn.Visible = PanelVisible
    end
    OpenBtn.BackgroundColor3 = PanelVisible and Color3.fromRGB(255, 100, 50) or Color3.fromRGB(50, 50, 50)
    Notify(PanelVisible and "Панель открыта" or "Панель скрыта")
end)

-- ==============================================
-- 1️⃣ ESP СИСТЕМА
-- ==============================================
local ESPObjects = {}

local function CreateESPForPlayer(player)
    if player == LocalPlayer then return end
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(0, 200, 0, 40)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextStrokeTransparency = 0.3
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.Parent = ScreenGui
    nameLabel.ZIndex = 10
    nameLabel.Visible = false
    
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 0, 0, 0)
    box.BackgroundTransparency = 0.6
    box.BorderSizePixel = 2
    box.Parent = ScreenGui
    box.ZIndex = 9
    box.Visible = false
    
    local line = Instance.new("Frame")
    line.Size = UDim2.new(0, 2, 0, 0)
    line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    line.BackgroundTransparency = 0.4
    line.Parent = ScreenGui
    line.ZIndex = 8
    line.Visible = false
    
    ESPObjects[player] = {NameLabel = nameLabel, Box = box, Line = line}
end

local function UpdateESP()
    for player, data in pairs(ESPObjects) do
        if not player or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
            if data.NameLabel then data.NameLabel.Visible = false end
            if data.Box then data.Box.Visible = false end
            if data.Line then data.Line.Visible = false end
            continue
        end
        
        local rootPart = player.Character.HumanoidRootPart
        local role = GetPlayerRole(player)
        local color = GetRoleColor(role)
        local roleText = GetRoleText(role)
        
        local screenPos, onScreen = Camera:WorldToScreenPoint(rootPart.Position)
        
        if onScreen and Config.ESP.Enabled then
            if data.NameLabel and Config.ESP.ShowNames then
                data.NameLabel.Visible = true
                data.NameLabel.Position = UDim2.new(0, screenPos.X - 100, 0, screenPos.Y - 70)
                data.NameLabel.Text = player.Name .. "\n" .. roleText
                data.NameLabel.TextColor3 = color
            else
                data.NameLabel.Visible = false
            end
            
            if data.Box and Config.ESP.ShowBoxes then
                data.Box.Visible = true
                local distance = (Camera.CFrame.Position - rootPart.Position).Magnitude
                local boxSize = math.clamp(400 / distance * 5, 30, 80)
                data.Box.Position = UDim2.new(0, screenPos.X - boxSize/2, 0, screenPos.Y - boxSize/2)
                data.Box.Size = UDim2.new(0, boxSize, 0, boxSize)
                data.Box.BorderColor3 = color
                data.Box.BackgroundColor3 = color
            else
                data.Box.Visible = false
            end
            
            if data.Line and Config.ESP.ShowLines then
                data.Line.Visible = true
                data.Line.Position = UDim2.new(0, screenPos.X - 1, 0, screenPos.Y + 20)
                data.Line.Size = UDim2.new(0, 2, 0, Camera.ViewportSize.Y - screenPos.Y - 20)
                data.Line.BackgroundColor3 = color
            else
                data.Line.Visible = false
            end
        else
            if data.NameLabel then data.NameLabel.Visible = false end
            if data.Box then data.Box.Visible = false end
            if data.Line then data.Line.Visible = false end
        end
    end
end

for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then CreateESPForPlayer(player) end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        wait(0.5)
        if not ESPObjects[player] then CreateESPForPlayer(player) end
    end)
    if player.Character then wait(0.5); CreateESPForPlayer(player) end
end)

Players.PlayerRemoving:Connect(function(player)
    if ESPObjects[player] then
        for _, obj in pairs(ESPObjects[player]) do
            if obj then obj:Destroy() end
        end
        ESPObjects[player] = nil
    end
end)

RunService.RenderStepped:Connect(UpdateESP)

-- ==============================================
-- 2️⃣ AIMBOT СИСТЕМА
-- ==============================================
local function GetBestTarget()
    if not Config.Aimbot.Enabled then return nil end
    
    local bestTarget, bestDistance = nil, Config.Aimbot.FOV
    local mousePos = UserInputService:GetMouseLocation()
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then continue end
        if GetPlayerRole(player) ~= "Murderer" then continue end
        
        local rootPart = player.Character:FindFirstChild(Config.Aimbot.AimPart) or player.Character.HumanoidRootPart
        if not rootPart then continue end
        
        local screenPos, onScreen = Camera:WorldToScreenPoint(rootPart.Position)
        if not onScreen then continue end
        
        local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(mousePos.X, mousePos.Y)).Magnitude
        if distance < bestDistance then
            bestDistance = distance
            bestTarget = player
        end
    end
    return bestTarget
end

local function AimAt(target)
    if not target or not target.Character then return end
    local aimPart = target.Character:FindFirstChild(Config.Aimbot.AimPart) or target.Character.HumanoidRootPart
    if not aimPart then return end
    
    local direction = (aimPart.Position - Camera.CFrame.Position).Unit
    local newCFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + direction)
    Camera.CFrame = Camera.CFrame:Lerp(newCFrame, 0.7)
end

RunService.RenderStepped:Connect(function()
    local target = GetBestTarget()
    if target then
        AimAt(target)
        if Config.Aimbot.AutoShoot then
            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if tool and (tool.Name == "Gun" or tool.Name == "Pistol") then
                local mouse = LocalPlayer:GetMouse()
                if mouse then
                    mouse.Button1Down:Fire()
                    wait(0.05)
                    mouse.Button1Up:Fire()
                end
            end
        end
    end
end)

-- ==============================================
-- 3️⃣ AUTO FARM СИСТЕМА
-- ==============================================
local function CollectCoins()
    if not Config.Farm.Enabled then return end
    local playerPos = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not playerPos then return end
    
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:IsA("BasePart") then
            local name = obj.Name:lower()
            if name:find("coin") or name:find("money") or name:find("cash") then
                local distance = (obj.Position - playerPos.Position).Magnitude
                if distance < Config.Farm.Radius then
                    if Config.Farm.Teleport and distance > 10 then
                        playerPos.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                        wait(0.05)
                    end
                    pcall(function()
                        firetouchinterest(playerPos, obj, 0)
                        wait(0.05)
                        firetouchinterest(playerPos, obj, 1)
                    end)
                end
            end
        end
    end
end

RunService.RenderStepped:Connect(CollectCoins)

-- ==============================================
-- 4️⃣ FLY СИСТЕМА
-- ==============================================
local function Fly()
    if not Config.Fly.Enabled then return end
    local character = LocalPlayer.Character
    if not character then return end
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end
    
    humanoid.PlatformStand = true
    local camera = workspace.CurrentCamera
    local forward = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
    local right = camera.CFrame.RightVector * Vector3.new(1, 0, 1)
    forward = forward.Unit
    right = right.Unit
    
    local moveVector = forward
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVector = forward end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVector = -forward end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVector = -right end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVector = right end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVector = Vector3.new(0, 1, 0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVector = Vector3.new(0, -1, 0) end
    
    if Config.Fly.Smooth then
        rootPart.Velocity = rootPart.Velocity:Lerp(moveVector * Config.Fly.Speed, 0.3)
    else
        rootPart.Velocity = moveVector * Config.Fly.Speed
    end
end

RunService.RenderStepped:Connect(Fly)

-- ==============================================
-- 5️⃣ SPEED BOOST СИСТЕМА
-- ==============================================
local function ApplySpeed()
    if not Config.Speed.Enabled then return end
    local character = LocalPlayer.Character
    if not character then return end
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    if humanoid.WalkSpeed < Config.Speed.Value then
        humanoid.WalkSpeed = math.min(humanoid.WalkSpeed + 5, Config.Speed.Value)
    elseif humanoid.WalkSpeed > Config.Speed.Value then
        humanoid.WalkSpeed = math.max(humanoid.WalkSpeed - 5, Config.Speed.Value)
    end
end

RunService.RenderStepped:Connect(ApplySpeed)

-- ==============================================
-- 6️⃣ ANTI-AFK СИСТЕМА
-- ==============================================
local function AntiAFK()
    if not Config.AntiAFK.Enabled then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end

RunService.RenderStepped:Connect(AntiAFK)

-- ==============================================
-- 7️⃣ NOCLIP СИСТЕМА
-- ==============================================
local function NoClip()
    if not Config.NoClip.Enabled then return end
    local character = LocalPlayer.Character
    if not character then return end
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end

RunService.RenderStepped:Connect(NoClip)

-- ==============================================
-- ИНФОРМАЦИЯ
-- ==============================================
print("========================================")
print("  🔥 MM2 ULTIMATE PANEL загружен!")
print("========================================")
print("  ✅ Каждая функция в отдельном месте!")
print("  📍 ESP - левый верх")
print("  📍 Aimbot - правый верх")
print("  📍 Farm - левый низ")
print("  📍 Fly - правый низ")
print("  📍 Speed - центр слева")
print("  📍 Anti-AFK - центр справа")
print("  📍 NoClip - центр низ")
print("========================================")
print("  🔥 Нажми 🔥 в центре экрана")
print("  чтобы скрыть/показать панель")
print("========================================")

Notify("🔥 Нажми 🔥 в центре экрана!")
