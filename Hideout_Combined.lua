-- Hideout: Fly (Fixed) + SpeedBoost + ESP Realtime Beam + Brightness + UI Landscape

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local BG_URL = "https://raw.githubusercontent.com/gogel004-gif/Machi-ui/main/136.jpg"

local panelOpen = true
local flying = false
local speedBoost = false
local espEnabled = true

local flySpeed = 55
local boostSpeed = 120
local normalSpeed = 16
local espRange = 500
local brightnessValue = 0

local upDown = 0
local moveDir = Vector3.zero

local bodyVelocity, bodyGyro
local gui, mainPanel, toggleBtn, content
local flyBtn, upBtn, downBtn, speedBtn, espBtn
local joyFrame, joyKnob
local joyActive, joyInput

local espObjects = {}
local lastScan = 0

local origLighting = {
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    FogEnd = Lighting.FogEnd,
    ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows
}

local function getRoot(char) return char and char:FindFirstChild("HumanoidRootPart") end
local function getHum(char) return char and char:FindFirstChildOfClass("Humanoid") end

-- ====== FLY FIXED (tanpa ChangeState Physics) ======
local function stopFly()
    flying = false
    moveDir = Vector3.zero
    upDown = 0
    if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
    local char = player.Character
    local hum = getHum(char)
    if hum then
        hum.PlatformStand = false
        hum.AutoRotate = true
    end
    local root = getRoot(char)
    if root then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
        end)
    end
    if flyBtn then flyBtn.Text = "FLY" end
end

local function startFly()
    local char = player.Character
    local root = getRoot(char)
    local hum = getHum(char)
    if not root or not hum then return end

    flying = true
    hum.PlatformStand = true
    hum.AutoRotate = false

    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bodyGyro.P = 100000
    bodyGyro.D = 1000
    bodyGyro.Parent = root

    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = root

    if flyBtn then flyBtn.Text = "STOP" end
end

-- ====== SPEED ======
local function applySpeed()
    local hum = getHum(player.Character)
    if not hum then return end
    hum.WalkSpeed = speedBoost and boostSpeed or normalSpeed
end

local function toggleSpeed()
    speedBoost = not speedBoost
    applySpeed()
    if speedBtn then speedBtn.Text = speedBoost and "SPEED: ON" or "SPEED: OFF" end
end

-- ====== BRIGHTNESS ======
local function applyBrightness(v)
    brightnessValue = v
    if v <= 0 then
        Lighting.Brightness = origLighting.Brightness
        Lighting.Ambient = origLighting.Ambient
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
        Lighting.FogEnd = origLighting.FogEnd
        Lighting.ClockTime = origLighting.ClockTime
        Lighting.GlobalShadows = origLighting.GlobalShadows
    else
        Lighting.Brightness = 2 + v * 0.05
        Lighting.Ambient = Color3.fromRGB(120 + v, 120 + v, 120 + v)
        Lighting.OutdoorAmbient = Color3.fromRGB(120 + v, 120 + v, 120 + v)
        Lighting.FogEnd = 100000
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
    end
end

-- ====== UI LANDSCAPE ======
gui = Instance.new("ScreenGui")
gui.Name = "HideoutUnifiedGUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

-- Tombol MENU (pojok kanan atas)
toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 90, 0, 40)
toggleBtn.Position = UDim2.new(1, -110, 0, 20)
toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 30, 80)
toggleBtn.BackgroundTransparency = 0.15
toggleBtn.Text = "MENU"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextScaled = true
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.ZIndex = 10
toggleBtn.Parent = gui
local tc = Instance.new("UICorner")
tc.CornerRadius = UDim.new(1, 0)
tc.Parent = toggleBtn

-- Panel utama: WIDE / LANDSCAPE
mainPanel = Instance.new("Frame")
mainPanel.Size = UDim2.new(0, 520, 0, 240)
mainPanel.Position = UDim2.new(0.5, -260, 0.5, -120)
mainPanel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mainPanel.BorderSizePixel = 0
mainPanel.ClipsDescendants = true
mainPanel.Active = true
mainPanel.Parent = gui
local pc = Instance.new("UICorner")
pc.CornerRadius = UDim.new(0, 14)
pc.Parent = mainPanel

local bgImage = Instance.new("ImageLabel")
bgImage.Size = UDim2.new(1, 0, 1, 0)
bgImage.BackgroundTransparency = 1
bgImage.Image = BG_URL
bgImage.ScaleType = Enum.ScaleType.Crop
bgImage.ZIndex = 1
bgImage.Parent = mainPanel

local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 0.55
overlay.BorderSizePixel = 0
overlay.ZIndex = 2
overlay.Parent = mainPanel
local oc = Instance.new("UICorner")
oc.CornerRadius = UDim.new(0, 14)
oc.Parent = overlay

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 28)
title.Position = UDim2.new(0, 0, 0, 4)
title.BackgroundTransparency = 1
title.Text = "HIDEOUT MENU"
title.TextColor3 = Color3.fromRGB(255, 230, 240)
title.TextStrokeTransparency = 0.2
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.ZIndex = 3
title.Parent = mainPanel

content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -32)
content.Position = UDim2.new(0, 0, 0, 32)
content.BackgroundTransparency = 1
content.ZIndex = 3
content.Parent = mainPanel

-- Layout kiri: tombol, kanan: slider
local leftCol = Instance.new("Frame")
leftCol.Size = UDim2.new(0.48, -10, 1, 0)
leftCol.Position = UDim2.new(0, 10, 0, 0)
leftCol.BackgroundTransparency = 1
leftCol.ZIndex = 3
leftCol.Parent = content

local rightCol = Instance.new("Frame")
rightCol.Size = UDim2.new(0.5, -5, 1, 0)
rightCol.Position = UDim2.new(0.5, 0, 0, 0)
rightCol.BackgroundTransparency = 1
rightCol.ZIndex = 3
rightCol.Parent = content

local function makeBtn(parent, text, pos, size)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = Color3.fromRGB(180, 30, 80)
    b.BackgroundTransparency = 0.2
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = text
    b.TextScaled = true
    b.Font = Enum.Font.GothamBold
    b.ZIndex = 4
    b.AutoButtonColor = true
    b.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    return b
end

flyBtn = makeBtn(leftCol, "FLY", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 34))
flyBtn.MouseButton1Click:Connect(function()
    if flying then stopFly() else startFly() end
end)

upBtn = makeBtn(leftCol, "NAIK ▲", UDim2.new(0, 0, 0, 40), UDim2.new(0.48, -2, 0, 30))
downBtn = makeBtn(leftCol, "TURUN ▼", UDim2.new(0.52, 2, 0, 40), UDim2.new(0.48, -2, 0, 30))

upBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        upDown = 1
    end
end)
upBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if upDown > 0 then upDown = 0 end
    end
end)
downBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        upDown = -1
    end
end)
downBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if upDown < 0 then upDown = 0 end
    end
end)

speedBtn = makeBtn(leftCol, "SPEED: OFF", UDim2.new(0, 0, 0, 76), UDim2.new(1, 0, 0, 34))
speedBtn.MouseButton1Click:Connect(toggleSpeed)

espBtn = makeBtn(leftCol, "ESP: ON", UDim2.new(0, 0, 0, 116), UDim2.new(1, 0, 0, 34))
espBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espBtn.Text = espEnabled and "ESP: ON" or "ESP: OFF"
    if not espEnabled then
        for k, data in pairs(espObjects) do
            if data.gui then data.gui:Destroy() end
            if data.line then
                if data.line.isBeam then
                    if data.line.beam then data.line.beam:Destroy() end
                    if data.line.a then data.line.a:Destroy() end
                    if data.line.b then data.line.b:Destroy() end
                else
                    data.line:Remove()
                end
            end
            espObjects[k] = nil
        end
    end
end)

local function makeSlider(parent, y, labelText, initValue, minV, maxV, onChange)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 16)
    label.Position = UDim2.new(0, 0, 0, y)
    label.BackgroundTransparency = 1
    label.Text = labelText .. ": " .. initValue
    label.TextColor3 = Color3.fromRGB(255, 230, 240)
    label.TextScaled = true
    label.Font = Enum.Font.Gotham
    label.ZIndex = 4
    label.Parent = parent

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(1, 0, 0, 16)
    bar.Position = UDim2.new(0, 0, 0, y + 16)
    bar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    bar.Text = ""
    bar.ZIndex = 4
    bar.Parent = parent

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((initValue - minV) / (maxV - minV), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 90, 150)
    fill.BorderSizePixel = 0
    fill.ZIndex = 5
    fill.Parent = bar

    local dragging = false
    local function setVal(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = math.floor(minV + rel * (maxV - minV))
        fill.Size = UDim2.new(rel, 0, 1, 0)
        label.Text = labelText .. ": " .. val
        onChange(val)
    end
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            setVal(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            setVal(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

makeSlider(rightCol, 0, "Fly Speed", flySpeed, 10, 200, function(v) flySpeed = v end)
makeSlider(rightCol, 44, "Boost Speed", boostSpeed, 20, 300, function(v)
    boostSpeed = v
    if speedBoost then applySpeed() end
end)
makeSlider(rightCol, 88, "ESP Range", espRange, 0, 500, function(v) espRange = v end)
makeSlider(rightCol, 132, "Brightness", brightnessValue, 0, 100, function(v) applyBrightness(v) end)

local function setPanelOpen(open)
    panelOpen = open
    mainPanel.Visible = open
    toggleBtn.Text = open and "X" or "MENU"
end
toggleBtn.MouseButton1Click:Connect(function()
    setPanelOpen(not panelOpen)
end)

local dragging, dragStart, startPos
mainPanel.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainPanel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        mainPanel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

joyFrame = Instance.new("Frame")
joyFrame.Size = UDim2.new(0, 130, 0, 130)
joyFrame.Position = UDim2.new(0, 30, 1, -160)
joyFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
joyFrame.BackgroundTransparency = 0.4
joyFrame.BorderSizePixel = 0
joyFrame.ZIndex = 6
joyFrame.Parent = gui
local jc = Instance.new("UICorner")
jc.CornerRadius = UDim.new(1, 0)
jc.Parent = joyFrame

joyKnob = Instance.new("Frame")
joyKnob.Size = UDim2.new(0, 55, 0, 55)
joyKnob.Position = UDim2.new(0.5, -27, 0.5, -27)
joyKnob.BackgroundColor3 = Color3.fromRGB(255, 200, 220)
joyKnob.BackgroundTransparency = 0.1
joyKnob.BorderSizePixel = 0
joyKnob.ZIndex = 7
joyKnob.Parent = joyFrame
local kc = Instance.new("UICorner")
kc.CornerRadius = UDim.new(1, 0)
kc.Parent = joyKnob

local function updateJoy(pos)
    local center = joyFrame.AbsolutePosition + joyFrame.AbsoluteSize / 2
    local delta = Vector2.new(pos.X, pos.Y) - center
    local radius = joyFrame.AbsoluteSize.X / 2
    if delta.Magnitude > radius then delta = delta.Unit * radius end
    joyKnob.Position = UDim2.new(0.5, delta.X - 27, 0.5, delta.Y - 27)
    local norm = delta / radius
    moveDir = Vector3.new(norm.X, 0, norm.Y)
end

joyFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        joyActive = true
        joyInput = input
        updateJoy(input.Position)
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                joyActive = false
                joyInput = nil
                joyKnob.Position = UDim2.new(0.5, -27, 0.5, -27)
                moveDir = Vector3.zero
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if joyActive and joyInput and input == joyInput then updateJoy(input.Position) end
end)

-- ====== ESP REALTIME + BEAM LINE ======
local espFolder = Instance.new("Folder")
espFolder.Name = "ESP_Hideout"
espFolder.Parent = gui

local function createESP(adornee, labelText, color, isMonster, hasLine)
    if espObjects[adornee] then return espObjects[adornee] end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_BB"
    billboard.Adornee = adornee
    billboard.Size = UDim2.new(0, 120, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 2.8, 0)
    billboard.AlwaysOnTop = true
    billboard.Enabled = false
    billboard.Parent = espFolder

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 18)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = labelText
    nameLabel.TextColor3 = color
    nameLabel.TextStrokeTransparency = 0.2
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = billboard

    local healthBg = Instance.new("Frame")
    healthBg.Size = UDim2.new(1, 0, 0, 8)
    healthBg.Position = UDim2.new(0, 0, 0, 20)
    healthBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    healthBg.BorderSizePixel = 0
    healthBg.Visible = isMonster
    healthBg.Parent = billboard

    local healthFill = Instance.new("Frame")
    healthFill.Size = UDim2.new(1, 0, 1, 0)
    healthFill.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    healthFill.BorderSizePixel = 0
    healthFill.Parent = healthBg

    local line
    if hasLine then
        local a = Instance.new("Attachment")
        a.Name = "ESPA"
        a.Parent = adornee

        local b = Instance.new("Attachment")
        b.Name = "ESPB"
        b.Parent = adornee

        local beam = Instance.new("Beam")
        beam.Name = "ESP_Beam"
        beam.Attachment0 = a
        beam.Attachment1 = b
        beam.Color = ColorSequence.new(color)
        beam.LightEmission = 1
        beam.Width0 = 0.15
        beam.Width1 = 0.15
        beam.FaceCamera = true
        beam.Enabled = false
        beam.Parent = adornee

        line = { beam = beam, a = a, b = b, isBeam = true }
    end

    local data = {
        gui = billboard,
        label = nameLabel,
        fill = healthFill,
        isMonster = isMonster,
        hasLine = hasLine,
        adornee = adornee,
        line = line
    }
    espObjects[adornee] = data
    return data
end

local function destroyESPEntry(key, data)
    if data.gui then data.gui:Destroy() end
    if data.line then
        if data.line.isBeam then
            if data.line.beam then data.line.beam:Destroy() end
            if data.line.a then data.line.a:Destroy() end
            if data.line.b then data.line.b:Destroy() end
        else
            data.line:Remove()
        end
    end
    espObjects[key] = nil
end

local function isMonsterModel(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then
        if hum.MaxHealth >= 100 then return true end
        if CollectionService:HasTag(model, "Monster") then return true end
    end
    if model:GetAttribute("IsMonster") or model:GetAttribute("Monster") or model:GetAttribute("Enemy") then
        return true
    end
    local n = model.Name:lower()
    return n:find("monster") or n:find("zombie") or n:find("enemy") or n:find("mutant") or n:find("npc") or n:find("killer")
end

local function isLootModel(model)
    if not model:IsA("Model") then return false end
    local n = model.Name:lower()
    return n:find("loot") or n:find("item") or n:find("crate") or n:find("box") or n:find("cash") or n:find("chest") or n:find("bag") or n:find("pickup") or n:find("drop")
end

local function scanTargets()
    if not espEnabled then return end
    local myRoot = getRoot(player.Character)
    if not myRoot then return end
    local myPos = myRoot.Position

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local root = getRoot(plr.Character)
            if root and not espObjects[root] then
                local d = (root.Position - myPos).Magnitude
                if d <= espRange then
                    createESP(root, "PLAYER: " .. plr.Name, Color3.fromRGB(80, 200, 255), false, true)
                end
            end
        end
    end

    for _, desc in ipairs(Workspace:GetDescendants()) do
        if desc:IsA("Model") then
            local isMonster = isMonsterModel(desc)
            local isLoot = isLootModel(desc)
            if isMonster then
                local root = desc:FindFirstChild("HumanoidRootPart") or desc:FindFirstChild("Head") or desc.PrimaryPart
                if root and not espObjects[root] then
                    local d = (root.Position - myPos).Magnitude
                    if d <= espRange then
                        createESP(root, "MONSTER: " .. desc.Name, Color3.fromRGB(255, 80, 80), true, true)
                    end
                end
            elseif isLoot then
                local part = desc.PrimaryPart or desc:FindFirstChildWhichIsA("BasePart")
                if part and not espObjects[part] then
                    local d = (part.Position - myPos).Magnitude
                    if d <= espRange then
                        createESP(part, desc.Name, Color3.fromRGB(255, 230, 80), false, false)
                    end
                end
            end
        end
    end
end

-- ====== LOOP UTAMA ======
RunService.RenderStepped:Connect(function()
    -- Speed anti-rollback
    if speedBoost then
        local hum = getHum(player.Character)
        if hum and hum.WalkSpeed ~= boostSpeed then
            hum.WalkSpeed = boostSpeed
        end
    end

    -- Fly (tanpa ChangeState Physics)
    if flying then
        local char = player.Character
        local root = getRoot(char)
        local hum = getHum(char)
        if not root or not hum or hum.Health <= 0 then
            stopFly()
        elseif bodyVelocity and bodyGyro then
            if not hum.PlatformStand then hum.PlatformStand = true end
            if hum.AutoRotate then hum.AutoRotate = false end

            local worldDir = Vector3.zero
            if moveDir.Magnitude > 0.05 then
                local look = camera.CFrame.LookVector
                local right = camera.CFrame.RightVector
                local forward = Vector3.new(look.X, 0, look.Z)
                local rightFlat = Vector3.new(right.X, 0, right.Z)
                if forward.Magnitude > 0 then forward = forward.Unit end
                if rightFlat.Magnitude > 0 then rightFlat = rightFlat.Unit end
                worldDir = forward * (-moveDir.Z) + rightFlat * moveDir.X
            end
            worldDir += Vector3.new(0, upDown, 0)

            bodyVelocity.Velocity = worldDir.Magnitude > 0 and worldDir.Unit * flySpeed or Vector3.zero
            pcall(function()
                if worldDir.Magnitude > 0 then
                    root.AssemblyLinearVelocity = worldDir.Unit * flySpeed
                else
                    root.AssemblyLinearVelocity = Vector3.zero
                end
            end)
            bodyGyro.CFrame = camera.CFrame
        end
    end

    -- ESP realtime
    if espEnabled then
        local myRoot = getRoot(player.Character)
        local myPos = myRoot and myRoot.Position

        for adornee, data in pairs(espObjects) do
            if not adornee or not adornee.Parent then
                destroyESPEntry(adornee, data)
            else
                local inRange = true
                if myPos then
                    local d = (adornee.Position - myPos).Magnitude
                    inRange = d <= espRange
                    data.gui.Enabled = inRange
                end

                if data.hasLine and data.line and data.line.isBeam then
                    local beam = data.line.beam
                    local a = data.line.a
                    local b = data.line.b
                    if inRange and myRoot then
                        a.WorldPosition = myRoot.Position
                        b.WorldPosition = adornee.Position
                        beam.Enabled = true
                    else
                        beam.Enabled = false
                    end
                end

                if data.isMonster then
                    local model = adornee:FindFirstAncestorOfClass("Model")
                    local hum = model and model:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        data.fill.Size = UDim2.new(ratio, 0, 1, 0)
                        data.fill.BackgroundColor3 = ratio > 0.5 and Color3.fromRGB(80, 255, 80)
                            or ratio > 0.25 and Color3.fromRGB(255, 200, 80)
                            or Color3.fromRGB(255, 50, 50)
                        data.label.Text = string.format("%s %d/%d", model.Name, math.floor(hum.Health), math.floor(hum.MaxHealth))
                    end
                else
                    local plr = Players:GetPlayerFromCharacter(adornee.Parent)
                    if plr then
                        local h = getHum(adornee.Parent)
                        if h then
                            local ratio = math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1)
                            data.fill.Size = UDim2.new(ratio, 0, 1, 0)
                        end
                    else
                        data.fill.Size = UDim2.new(1, 0, 1, 0)
                    end
                end
            end
        end

        if tick() - lastScan > 0.15 then
            lastScan = tick()
            scanTargets()
        end
    end
end)

player.CharacterAdded:Connect(function()
    stopFly()
    task.wait(0.5)
    applySpeed()
end)

task.spawn(function()
    task.wait(2)
    scanTargets()
end)
