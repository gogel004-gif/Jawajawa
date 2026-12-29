--[[
    ❄️ BAGIAN 1: CORE & UI
    Berisi: Config, GUI, Toggle, Slider, Drawing helper
    Load dulu sebelum Bagian 2!
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- ============================================
-- SHARED GLOBAL
-- ============================================
_G.Antartika = _G.Antartika or {}

local A = _G.Antartika

-- ============================================
-- CONFIG
-- ============================================
A.Config = {
    ESPEnabled = true,
    ShowBox = true,
    ShowLine = true,
    ShowHealth = true,
    ShowDistance = true,
    ShowSkeleton = true,
    ShowName = true,
    FlyEnabled = false,
    AutoSummit = false,
    FlySpeed = 80,
    BoxColor = Color3.fromRGB(255, 255, 255),
    LineColor = Color3.fromRGB(255, 0, 0),
    SkeletonColor = Color3.fromRGB(255, 255, 0),
    MaxDistance = 2000,
    SummitPart = nil,
}

-- ============================================
-- GUI
-- ============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AntartikaUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
A.ScreenGui = ScreenGui

-- Toggle Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Position = UDim2.new(1, -60, 0, 10)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 100, 180)
ToggleBtn.Text = "☰"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.TextSize = 28
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 10)
ToggleCorner.Parent = ToggleBtn

-- Panel
local MainPanel = Instance.new("Frame")
MainPanel.Size = UDim2.new(0, 260, 0, 420)
MainPanel.Position = UDim2.new(0, 20, 0.5, -210)
MainPanel.BackgroundColor3 = Color3.fromRGB(15, 25, 40)
MainPanel.BackgroundTransparency = 0.1
MainPanel.BorderSizePixel = 0
MainPanel.Parent = ScreenGui
MainPanel.Visible = false
A.MainPanel = MainPanel

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 12)
PanelCorner.Parent = MainPanel

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = Color3.fromRGB(0, 200, 255)
PanelStroke.Thickness = 2
PanelStroke.Parent = MainPanel

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "❄️ EKSPEDISI ANTARTIKA"
Title.TextColor3 = Color3.fromRGB(0, 220, 255)
Title.TextSize = 14
Title.Font = Enum.Font.GothamBold
Title.Parent = MainPanel

-- Scroll
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -10, 1, -45)
Scroll.Position = UDim2.new(0, 5, 0, 40)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.CanvasSize = UDim2.new(0, 0, 0, 400)
Scroll.Parent = MainPanel

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 6)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = Scroll

A.Scroll = Scroll
A.ListLayout = ListLayout

-- ============================================
-- TOGGLE MENU
-- ============================================
ToggleBtn.MouseButton1Click:Connect(function()
    MainPanel.Visible = not MainPanel.Visible
    ToggleBtn.Text = MainPanel.Visible and "✕" or "☰"
end)

-- ============================================
-- TOGGLE BUILDER
-- ============================================
function A.createToggle(name, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -10, 0, 32)
    Frame.BackgroundColor3 = Color3.fromRGB(30, 45, 70)
    Frame.BorderSizePixel = 0
    Frame.Parent = Scroll

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -60, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(220, 220, 220)
    Label.TextSize = 13
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 50, 0, 22)
    Btn.Position = UDim2.new(1, -55, 0.5, -11)
    Btn.BackgroundColor3 = default and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(80, 80, 80)
    Btn.Text = default and "ON" or "OFF"
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 12
    Btn.Font = Enum.Font.GothamBold
    Btn.Parent = Frame

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = Btn

    local state = default
    Btn.MouseButton1Click:Connect(function()
        state = not state
        Btn.BackgroundColor3 = state and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(80, 80, 80)
        Btn.Text = state and "ON" or "OFF"
        if callback then callback(state) end
    end)

    return Frame
end

-- ============================================
-- SLIDER BUILDER
-- ============================================
function A.createSlider(name, min, max, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -10, 0, 40)
    Frame.BackgroundColor3 = Color3.fromRGB(30, 45, 70)
    Frame.BorderSizePixel = 0
    Frame.Parent = Scroll

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -10, 0, 18)
    Label.Position = UDim2.new(0, 10, 0, 2)
    Label.BackgroundTransparency = 1
    Label.Text = name .. ": " .. default
    Label.TextColor3 = Color3.fromRGB(220, 220, 220)
    Label.TextSize = 13
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, -20, 0, 8)
    Bar.Position = UDim2.new(0, 10, 0, 24)
    Bar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    Bar.BorderSizePixel = 0
    Bar.Parent = Frame

    local BarCorner = Instance.new("UICorner")
    BarCorner.CornerRadius = UDim.new(0, 4)
    BarCorner.Parent = Bar

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
    Fill.BorderSizePixel = 0
    Fill.Parent = Bar

    local FillCorner = Instance.new("UICorner")
    FillCorner.CornerRadius = UDim.new(0, 4)
    FillCorner.Parent = Fill

    local dragging = false

    local function update(input)
        local pos = input.Position.X
        local barPos = Bar.AbsolutePosition.X
        local barSize = Bar.AbsoluteSize.X
        local pct = math.clamp((pos - barPos) / barSize, 0, 1)
        local val = math.floor(min + (max - min) * pct)
        Fill.Size = UDim2.new(pct, 0, 1, 0)
        Label.Text = name .. ": " .. val
        if callback then callback(val) end
    end

    Bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return Frame
end

-- ============================================
-- DRAWING HELPER
-- ============================================
local hasDrawing = pcall(function() return Drawing.new("Square") end)
A.HasDrawing = hasDrawing

function A.createDrawing(class, props)
    local ok, obj = pcall(function()
        return Drawing.new(class)
    end)
    if ok and obj then
        for k, v in pairs(props) do
            obj[k] = v
        end
        return obj
    end
    return nil
end

-- ============================================
-- REGISTER FITUR TOGGLE
-- ============================================
A.createToggle("ESP Master", A.Config.ESPEnabled, function(v) A.Config.ESPEnabled = v end)
A.createToggle("Box ESP", A.Config.ShowBox, function(v) A.Config.ShowBox = v end)
A.createToggle("Line ESP", A.Config.ShowLine, function(v) A.Config.ShowLine = v end)
A.createToggle("Health Bar", A.Config.ShowHealth, function(v) A.Config.ShowHealth = v end)
A.createToggle("Distance", A.Config.ShowDistance, function(v) A.Config.ShowDistance = v end)
A.createToggle("Skeleton", A.Config.ShowSkeleton, function(v) A.Config.ShowSkeleton = v end)
A.createToggle("Nama Player", A.Config.ShowName, function(v) A.Config.ShowName = v end)
A.createToggle("Auto Summit", A.Config.AutoSummit, function(v) A.Config.AutoSummit = v end)
A.createToggle("Fly Mode", A.Config.FlyEnabled, function(v) A.Config.FlyEnabled = v end)
A.createSlider("Fly Speed", 20, 300, A.Config.FlySpeed, function(v) A.Config.FlySpeed = v end)

print("❄️ [Bagian 1] Core & UI loaded!")

--[[
    ❄️ BAGIAN 2: ESP, FLY & AUTO SUMMIT
    Berisi: ESP system, Skeleton, Fly, Auto Summit
    Butuh _G.Antartika dari Bagian 1!
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Tunggu Bagian 1 siap
repeat task.wait(0.1) until _G.Antartika and _G.Antartika.Config

local A = _G.Antartika
local Config = A.Config

if not A.HasDrawing then
    warn("❄️ [Bagian 2] Drawing library tidak tersedia! ESP tidak akan tampil.")
end

-- ============================================
-- ESP SYSTEM
-- ============================================
local ESP = {}

local function createPlayerESP(player)
    if player == LocalPlayer then return end
    local data = {}

    data.Box = A.createDrawing("Square", {
        Color = Config.BoxColor, Thickness = 1, Filled = false, Visible = false
    })
    data.BoxOutline = A.createDrawing("Square", {
        Color = Color3.fromRGB(0,0,0), Thickness = 2, Filled = false, Visible = false
    })
    data.HealthBg = A.createDrawing("Square", {
        Color = Color3.fromRGB(0,0,0), Thickness = 1, Filled = true, Visible = false
    })
    data.HealthBar = A.createDrawing("Square", {
        Color = Color3.fromRGB(0, 255, 0), Thickness = 1, Filled = true, Visible = false
    })
    data.Line = A.createDrawing("Line", {
        Color = Config.LineColor, Thickness = 1, Visible = false
    })
    data.Name = A.createDrawing("Text", {
        Color = Color3.fromRGB(255,255,255), Size = 14, Center = true,
        Outline = true, OutlineColor = Color3.fromRGB(0,0,0), Visible = false
    })
    data.Distance = A.createDrawing("Text", {
        Color = Color3.fromRGB(255,255,0), Size = 13, Center = true,
        Outline = true, OutlineColor = Color3.fromRGB(0,0,0), Visible = false
    })
    data.Skeleton = {}

    local bonePairs = {
        {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
        {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},
        {"LeftLowerArm","LeftHand"},
        {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},
        {"RightLowerArm","RightHand"},
        {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},
        {"LeftLowerLeg","LeftFoot"},
        {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},
        {"RightLowerLeg","RightFoot"}
    }
    for i = 1, #bonePairs do
        data.Skeleton[i] = A.createDrawing("Line", {
            Color = Config.SkeletonColor, Thickness = 1, Visible = false
        })
    end

    ESP[player] = { Data = data, BonePairs = bonePairs }
end

local function removePlayerESP(player)
    local entry = ESP[player]
    if not entry then return end
    local function destroy(obj)
        if typeof(obj) == "table" then
            for _, sub in pairs(obj) do
                if typeof(sub) == "userdata" then pcall(function() sub:Remove() end) end
            end
        else
            pcall(function() obj:Remove() end)
        end
    end
    for _, obj in pairs(entry.Data) do destroy(obj) end
    ESP[player] = nil
end

local function hideAll(data)
    for _, obj in pairs(data) do
        if typeof(obj) == "table" then
            for _, sub in pairs(obj) do
                if typeof(sub) == "userdata" then pcall(function() sub.Visible = false end) end
            end
        elseif typeof(obj) == "userdata" then
            pcall(function() obj.Visible = false end)
        end
    end
end

local function getBonePos(character, boneName)
    local part = character:FindFirstChild(boneName)
    if part and part:IsA("BasePart") then return part.Position end
    return nil
end

local function updateESP()
    if not Config.ESPEnabled then
        for _, entry in pairs(ESP) do hideAll(entry.Data) end
        return
    end

    for player, entry in pairs(ESP) do
        local data = entry.Data
        local character = player.Character
        if not character then hideAll(data) continue end

        local hrp = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not hrp or not humanoid or humanoid.Health <= 0 then
            hideAll(data) continue
        end

        local distance = (Camera.CFrame.Position - hrp.Position).Magnitude
        if distance > Config.MaxDistance then hideAll(data) continue end

        local head = getBonePos(character, "Head")
        local torso = getBonePos(character, "UpperTorso") or getBonePos(character, "Torso")
        if not head or not torso then hideAll(data) continue end

        local top = head + Vector3.new(0, 0.5, 0)
        local bottom = hrp.Position - Vector3.new(0, 3, 0)
        local topScreen, topOn = Camera:WorldToViewportPoint(top)
        local botScreen, botOn = Camera:WorldToViewportPoint(bottom)

        if not topOn or not botOn then hideAll(data) continue end

        local height = math.abs(topScreen.Y - botScreen.Y)
        local width = height * 0.55
        local x = topScreen.X - width / 2
        local y = topScreen.Y

        -- Box
        if Config.ShowBox and data.Box then
            data.Box.Visible = true
            data.BoxOutline.Visible = true
            data.Box.Size = Vector2.new(width, height)
            data.Box.Position = Vector2.new(x, y)
            data.BoxOutline.Size = Vector2.new(width, height)
            data.BoxOutline.Position = Vector2.new(x, y)
        elseif data.Box then
            data.Box.Visible = false
            data.BoxOutline.Visible = false
        end

        -- Health Bar
        if Config.ShowHealth and data.HealthBar then
            local hpPct = humanoid.Health / humanoid.MaxHealth
            local barW = 4
            data.HealthBg.Visible = true
            data.HealthBar.Visible = true
            data.HealthBg.Size = Vector2.new(barW + 2, height)
            data.HealthBg.Position = Vector2.new(x - barW - 4, y)
            data.HealthBar.Size = Vector2.new(barW, height * hpPct)
            data.HealthBar.Position = Vector2.new(x - barW - 3, y + height * (1 - hpPct))
            data.HealthBar.Color = Color3.fromRGB(255 * (1 - hpPct), 255 * hpPct, 0)
        elseif data.HealthBar then
            data.HealthBg.Visible = false
            data.HealthBar.Visible = false
        end

        -- Line
        if Config.ShowLine and data.Line then
            data.Line.Visible = true
            data.Line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
            data.Line.To = Vector2.new(topScreen.X, topScreen.Y + height)
        elseif data.Line then
            data.Line.Visible = false
        end

        -- Name
        if Config.ShowName and data.Name then
            data.Name.Visible = true
            data.Name.Text = player.Name
            data.Name.Position = Vector2.new(topScreen.X, y - 18)
        elseif data.Name then
            data.Name.Visible = false
        end

        -- Distance
        if Config.ShowDistance and data.Distance then
            data.Distance.Visible = true
            data.Distance.Text = string.format("[%d studs]", math.floor(distance))
            data.Distance.Position = Vector2.new(topScreen.X, y + height + 4)
        elseif data.Distance then
            data.Distance.Visible = false
        end

        -- Skeleton
        if Config.ShowSkeleton then
            for i, pair in ipairs(entry.BonePairs) do
                local line = data.Skeleton[i]
                if line then
                    local p1 = getBonePos(character, pair[1])
                    local p2 = getBonePos(character, pair[2])
                    if p1 and p2 then
                        local s1, on1 = Camera:WorldToViewportPoint(p1)
                        local s2, on2 = Camera:WorldToViewportPoint(p2)
                        if on1 and on2 then
                            line.Visible = true
                            line.From = Vector2.new(s1.X, s1.Y)
                            line.To = Vector2.new(s2.X, s2.Y)
                        else
                            line.Visible = false
                        end
                    else
                        line.Visible = false
                    end
                end
            end
        else
            for _, line in ipairs(data.Skeleton) do
                if line then line.Visible = false end
            end
        end
    end
end

-- Setup ESP
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then createPlayerESP(p) end
end
Players.PlayerAdded:Connect(function(p)
    task.wait(0.5)
    if p ~= LocalPlayer then createPlayerESP(p) end
end)
Players.PlayerRemoving:Connect(function(p)
    removePlayerESP(p)
end)

RunService.RenderStepped:Connect(function()
    pcall(updateESP)
end)

-- ============================================
-- FLY SYSTEM (MOBILE SUPPORT)
-- ============================================
local flyBodyVelocity = nil
local flyBodyGyro = nil
local flyConnection = nil

local function startFly()
    local character = LocalPlayer.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not hrp then return end

    humanoid.PlatformStand = true

    flyBodyVelocity = Instance.new("BodyVelocity")
    flyBodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    flyBodyVelocity.Velocity = Vector3.zero
    flyBodyVelocity.Parent = hrp

    flyBodyGyro = Instance.new("BodyGyro")
    flyBodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    flyBodyGyro.P = 10000
    flyBodyGyro.Parent = hrp

    flyConnection = RunService.RenderStepped:Connect(function()
        if not Config.FlyEnabled then return end
        local camCF = Camera.CFrame
        flyBodyGyro.CFrame = camCF

        local forward, right, up = 0, 0, 0

        -- Keyboard
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then forward += 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then forward -= 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then right -= 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then right += 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then up += 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then up -= 1 end

        -- Mobile joystick (pakai MoveDirection)
        local moveDir = humanoid.MoveDirection
        if moveDir.Magnitude > 0.05 then
            forward += 1
        end

        local direction = (camCF.LookVector * forward
            + camCF.RightVector * right
            + Vector3.new(0, up, 0))

        if direction.Magnitude > 0 then
            flyBodyVelocity.Velocity = direction.Unit * Config.FlySpeed
        else
            flyBodyVelocity.Velocity = Vector3.zero
        end
    end)
end

local function stopFly()
    if flyBodyVelocity then flyBodyVelocity:Destroy() flyBodyVelocity = nil end
    if flyBodyGyro then flyBodyGyro:Destroy() flyBodyGyro = nil end
    if flyConnection then flyConnection:Disconnect() flyConnection = nil end
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.PlatformStand = false end
    end
end

RunService.Heartbeat:Connect(function()
    if Config.FlyEnabled and not flyBodyVelocity then
        startFly()
    elseif not Config.FlyEnabled and flyBodyVelocity then
        stopFly()
    end
end)

-- ============================================
-- AUTO SUMMIT
-- ============================================
local summitConnection = nil

local function findSummit()
    local keywords = {"Summit", "Puncak", "Finish", "Goal", "Antartika", "Antarctica", "Peak"}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            for _, kw in ipairs(keywords) do
                if string.find(string.lower(obj.Name), string.lower(kw)) then
                    return obj
                end
            end
        end
    end
    return nil
end

local function startAutoSummit()
    if summitConnection then return end
    summitConnection = RunService.Heartbeat:Connect(function()
        if not Config.AutoSummit then return end
        local character = LocalPlayer.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local summit = Config.SummitPart or findSummit()
        if not summit then return end
        Config.SummitPart = summit

        local targetPos = summit.Position + Vector3.new(0, 3, 0)
        local dir = targetPos - hrp.Position
        if dir.Magnitude > 5 then
            hrp.CFrame = hrp.CFrame + dir.Unit * math.min(dir.Magnitude, 2)
        else
            hrp.CFrame = CFrame.new(targetPos)
            Config.AutoSummit = false
        end
    end)
end

RunService.Heartbeat:Connect(function()
    if Config.AutoSummit and not summitConnection then
        startAutoSummit()
    end
end)

-- ============================================
-- RESPAWN HANDLER
-- ============================================
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    if Config.FlyEnabled then
        stopFly()
        task.wait(0.5)
        startFly()
    end
end)

print("❄️ [Bagian 2] ESP, Fly & Auto Summit loaded!")