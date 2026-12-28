-- ============================================================
-- BAGIAN 1: VD ESP CORE
-- ============================================================

local Players     = game:GetService("Players")
local RunService  = game:GetService("RunService")
local Workspace   = game:GetService("Workspace")
local UIS         = game:GetService("UserInputService")
local CoreGui     = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Konfigurasi ESP
local CONFIG = {
    Enabled        = false,
    ShowBox        = true,
    ShowName       = true,
    ShowDistance   = true,
    ShowLine       = true,
    ShowHealthBar  = true,
    ShowTeam       = true,
    MaxDistance    = 500,
    LineFrom       = "Bottom",
    BoxThickness   = 1,
    TextSize       = 13,
    HealthBarWidth = 3,
    SurvivorColor  = Color3.fromRGB(0, 140, 255),
    KillerColor    = Color3.fromRGB(255, 40, 40),
    UnknownColor   = Color3.fromRGB(200, 200, 200),
    HealthColor    = Color3.fromRGB(0, 255, 100),
    HealthBgColor  = Color3.fromRGB(40, 40, 40),
}

local hasDrawing = (Drawing ~= nil)

-- Role detection
local function getRole(player)
    if player.Team then
        local tn = player.Team.Name:lower()
        if tn:find("survivor") then return "Survivor" end
        if tn:find("killer") or tn:find("jason") then return "Killer" end
    end
    local ra = player:GetAttribute("Role") or player:GetAttribute("role")
    if ra then
        local r = tostring(ra):lower()
        if r:find("survivor") then return "Survivor" end
        if r:find("killer") then return "Killer" end
    end
    local char = player.Character
    if char then
        if char:GetAttribute("MorphedKiller") then return "Killer" end
        if char:GetAttribute("Butcher") == true then return "Killer" end
        if char:GetAttribute("Veil") == true then return "Killer" end
    end
    return "Unknown"
end

local function getRoleColor(role)
    if role == "Survivor" then return CONFIG.SurvivorColor end
    if role == "Killer" then return CONFIG.KillerColor end
    return CONFIG.UnknownColor
end

-- ESP cache
local espCache = {}

local function createESP(player)
    if espCache[player] then return espCache[player] end
    if not hasDrawing then return nil end
    local d = {}
    d.box = Drawing.new("Square")
    d.box.Thickness = CONFIG.BoxThickness
    d.box.Filled = false
    d.box.Visible = false
    d.name = Drawing.new("Text")
    d.name.Size = CONFIG.TextSize
    d.name.Center = true
    d.name.Outline = true
    d.name.OutlineColor = Color3.new(0, 0, 0)
    d.name.Visible = false
    d.dist = Drawing.new("Text")
    d.dist.Size = CONFIG.TextSize - 2
    d.dist.Center = true
    d.dist.Outline = true
    d.dist.OutlineColor = Color3.new(0, 0, 0)
    d.dist.Visible = false
    d.line = Drawing.new("Line")
    d.line.Thickness = 1
    d.line.Transparency = 0.7
    d.line.Visible = false
    d.hpBg = Drawing.new("Square")
    d.hpBg.Filled = true
    d.hpBg.Color = CONFIG.HealthBgColor
    d.hpBg.Thickness = 0
    d.hpBg.Visible = false
    d.hpBar = Drawing.new("Square")
    d.hpBar.Filled = true
    d.hpBar.Color = CONFIG.HealthColor
    d.hpBar.Thickness = 0
    d.hpBar.Visible = false
    d.team = Drawing.new("Text")
    d.team.Size = CONFIG.TextSize - 3
    d.team.Center = true
    d.team.Outline = true
    d.team.OutlineColor = Color3.new(0, 0, 0)
    d.team.Visible = false
    espCache[player] = d
    return d
end

local function hideESP(d)
    if not d then return end
    d.box.Visible = false
    d.name.Visible = false
    d.dist.Visible = false
    d.line.Visible = false
    d.hpBar.Visible = false
    d.hpBg.Visible = false
    d.team.Visible = false
end

local function removeESP(player)
    local d = espCache[player]
    if not d then return end
    for _, obj in pairs(d) do
        pcall(function() obj:Remove() end)
    end
    espCache[player] = nil
end

local function getBoundingBox(character, camera)
    local head = character:FindFirstChild("Head")
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not head or not hrp then return nil end
    local headPos = head.Position + Vector3.new(0, head.Size.Y / 2, 0)
    local footPos = hrp.Position - Vector3.new(0, 3, 0)
    local topScreen, topOn = camera:WorldToViewportPoint(headPos)
    local botScreen, botOn = camera:WorldToViewportPoint(footPos)
    if not topOn or not botOn then return nil end
    if topScreen.Z <= 0 or botScreen.Z <= 0 then return nil end
    local height = math.abs(botScreen.Y - topScreen.Y)
    local width = height * 0.45
    local centerX = (topScreen.X + botScreen.X) / 2
    return {
        x = centerX - width / 2,
        y = topScreen.Y,
        w = width,
        h = height,
        centerX = centerX,
        centerY = (topScreen.Y + botScreen.Y) / 2,
    }
end

local function updatePlayerESP(player)
    if player == LocalPlayer then return end
    local character = player.Character
    if not character then hideESP(espCache[player]) return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not hrp or humanoid.Health <= 0 then
        hideESP(espCache[player]) return
    end
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local distance = (hrp.Position - camera.CFrame.Position).Magnitude
    if CONFIG.MaxDistance > 0 and distance > CONFIG.MaxDistance then
        hideESP(espCache[player]) return
    end
    local box = getBoundingBox(character, camera)
    if not box then hideESP(espCache[player]) return end
    local d = createESP(player)
    if not d then return end
    local role = getRole(player)
    local color = getRoleColor(role)

    if CONFIG.ShowBox then
        d.box.Size = Vector2.new(box.w, box.h)
        d.box.Position = Vector2.new(box.x, box.y)
        d.box.Color = color
        d.box.Visible = true
    else
        d.box.Visible = false
    end

    if CONFIG.ShowName then
        d.name.Text = player.Name .. " [" .. math.floor(distance) .. "m]"
        d.name.Position = Vector2.new(box.centerX, box.y - 16)
        d.name.Color = color
        d.name.Visible = true
    else
        d.name.Visible = false
    end

    if CONFIG.ShowDistance then
        d.dist.Text = string.format("%d studs", math.floor(distance))
        d.dist.Position = Vector2.new(box.centerX, box.y + box.h + 2)
        d.dist.Color = color
        d.dist.Visible = true
    else
        d.dist.Visible = false
    end

    if CONFIG.ShowLine then
        local vp = camera.ViewportSize
        local fromPos
        if CONFIG.LineFrom == "Bottom" then
            fromPos = Vector2.new(vp.X / 2, vp.Y)
        elseif CONFIG.LineFrom == "Top" then
            fromPos = Vector2.new(vp.X / 2, 0)
        else
            fromPos = Vector2.new(vp.X / 2, vp.Y / 2)
        end
        d.line.From = fromPos
        d.line.To = Vector2.new(box.centerX, box.centerY)
        d.line.Color = color
        d.line.Visible = true
    else
        d.line.Visible = false
    end

    if CONFIG.ShowHealthBar then
        local hpRatio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
        local barH = box.h
        local barW = CONFIG.HealthBarWidth
        local barX = box.x - barW - 4
        local barY = box.y
        d.hpBg.Size = Vector2.new(barW, barH)
        d.hpBg.Position = Vector2.new(barX, barY)
        d.hpBg.Visible = true
        local fillH = barH * hpRatio
        d.hpBar.Size = Vector2.new(barW, fillH)
        d.hpBar.Position = Vector2.new(barX, barY + barH - fillH)
        if hpRatio > 0.6 then
            d.hpBar.Color = Color3.fromRGB(0, 255, 100)
        elseif hpRatio > 0.3 then
            d.hpBar.Color = Color3.fromRGB(255, 200, 0)
        else
            d.hpBar.Color = Color3.fromRGB(255, 40, 40)
        end
        d.hpBar.Visible = true
    else
        d.hpBg.Visible = false
        d.hpBar.Visible = false
    end

    if CONFIG.ShowTeam then
        d.team.Text = role
        d.team.Position = Vector2.new(box.centerX, box.y + box.h + 16)
        d.team.Color = color
        d.team.Visible = true
    else
        d.team.Visible = false
    end
end

-- Render loop
local renderConn = RunService.RenderStepped:Connect(function()
    if not CONFIG.Enabled then
        for _, d in pairs(espCache) do hideESP(d) end
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        pcall(updatePlayerESP, player)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    removeESP(player)
end)

-- Expose ke global untuk Bagian 2
_G.VDESP = {
    CONFIG = CONFIG,
    getRole = getRole,
    getRoleColor = getRoleColor,
    Players = Players,
    LocalPlayer = LocalPlayer,
    Workspace = Workspace,
    UIS = UIS,
    CoreGui = CoreGui,
    hideESP = hideESP,
    removeESP = removeESP,
    espCache = espCache,
    renderConn = renderConn,
}

print("[VD ESP] Bagian 1 loaded (core).")

-- ============================================================
-- BAGIAN 2: VD ESP UI MENU (LANDSCAPE + MOBILE)
-- ============================================================

local VD = _G.VDESP
if not VD then
    warn("[VD ESP] Bagian 1 belum dijalankan! Jalankan core dulu.")
end

local CONFIG = VD.CONFIG
local Players = VD.Players
local LocalPlayer = VD.LocalPlayer
local UIS = VD.UIS
local CoreGui = VD.CoreGui

local function makeUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "VDESPMenu"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local parent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    gui.Parent = parent

    local COL_BG      = Color3.fromRGB(18, 18, 24)
    local COL_PANEL   = Color3.fromRGB(26, 26, 36)
    local COL_BORDER  = Color3.fromRGB(60, 60, 90)
    local COL_ACCENT  = Color3.fromRGB(0, 140, 255)
    local COL_TEXT    = Color3.fromRGB(230, 230, 240)
    local COL_SUBTEXT = Color3.fromRGB(150, 150, 170)
    local COL_ON      = Color3.fromRGB(0, 200, 100)
    local COL_OFF     = Color3.fromRGB(80, 80, 100)

    local root = Instance.new("Frame")
    root.Name = "Root"
    root.Size = UDim2.new(0, 520, 0, 280)
    root.Position = UDim2.new(0.5, -260, 0.5, -140)
    root.BackgroundColor3 = COL_BG
    root.BackgroundTransparency = 0.05
    root.BorderSizePixel = 0
    root.Active = true
    root.Draggable = true
    root.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = root

    local stroke = Instance.new("UIStroke")
    stroke.Color = COL_BORDER
    stroke.Thickness = 1.5
    stroke.Parent = root

    -- HEADER
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = COL_PANEL
    header.BorderSizePixel = 0
    header.Parent = root
    local hCorner = Instance.new("UICorner")
    hCorner.CornerRadius = UDim.new(0, 10)
    hCorner.Parent = header
    local hPatch = Instance.new("Frame")
    hPatch.Size = UDim2.new(1, 0, 0, 12)
    hPatch.Position = UDim2.new(0, 0, 1, -12)
    hPatch.BackgroundColor3 = COL_PANEL
    hPatch.BorderSizePixel = 0
    hPatch.Parent = header

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -80, 1, 0)
    title.Position = UDim2.new(0, 16, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "VD ESP"
    title.TextColor3 = COL_ACCENT
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(0, 120, 1, 0)
    subtitle.Position = UDim2.new(1, -140, 0, 0)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = "Violence District"
    subtitle.TextColor3 = COL_SUBTEXT
    subtitle.Font = Enum.Font.Gotham
    subtitle.TextSize = 11
    subtitle.TextXAlignment = Enum.TextXAlignment.Right
    subtitle.Parent = header

    -- BODY
    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, 0, 1, -40)
    body.Position = UDim2.new(0, 0, 0, 40)
    body.BackgroundTransparency = 1
    body.Parent = root

    -- LEFT COL
    local leftCol = Instance.new("Frame")
    leftCol.Size = UDim2.new(0.5, -8, 1, -16)
    leftCol.Position = UDim2.new(0, 8, 0, 8)
    leftCol.BackgroundColor3 = COL_PANEL
    leftCol.BackgroundTransparency = 0.3
    leftCol.BorderSizePixel = 0
    leftCol.Parent = body
    local lc = Instance.new("UICorner")
    lc.CornerRadius = UDim.new(0, 8)
    lc.Parent = leftCol

    local lcTitle = Instance.new("TextLabel")
    lcTitle.Size = UDim2.new(1, -16, 0, 24)
    lcTitle.Position = UDim2.new(0, 8, 0, 6)
    lcTitle.BackgroundTransparency = 1
    lcTitle.Text = "FITUR"
    lcTitle.TextColor3 = COL_ACCENT
    lcTitle.Font = Enum.Font.GothamBold
    lcTitle.TextSize = 12
    lcTitle.TextXAlignment = Enum.TextXAlignment.Left
    lcTitle.Parent = leftCol

    local lcList = Instance.new("ScrollingFrame")
    lcList.Size = UDim2.new(1, -16, 1, -36)
    lcList.Position = UDim2.new(0, 8, 0, 30)
    lcList.BackgroundTransparency = 1
    lcList.BorderSizePixel = 0
    lcList.ScrollBarThickness = 3
    lcList.ScrollBarImageColor3 = COL_ACCENT
    lcList.CanvasSize = UDim2.new(0, 0, 0, 0)
    lcList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    lcList.Parent = leftCol

    local lcLayout = Instance.new("UIListLayout")
    lcLayout.SortOrder = Enum.SortOrder.LayoutOrder
    lcLayout.Padding = UDim.new(0, 4)
    lcLayout.Parent = lcList

    -- RIGHT COL
    local rightCol = Instance.new("Frame")
    rightCol.Size = UDim2.new(0.5, -8, 1, -16)
    rightCol.Position = UDim2.new(0.5, 0, 0, 8)
    rightCol.BackgroundColor3 = COL_PANEL
    rightCol.BackgroundTransparency = 0.3
    rightCol.BorderSizePixel = 0
    rightCol.Parent = body
    local rc = Instance.new("UICorner")
    rc.CornerRadius = UDim.new(0, 8)
    rc.Parent = rightCol

    local rcTitle = Instance.new("TextLabel")
    rcTitle.Size = UDim2.new(1, -16, 0, 24)
    rcTitle.Position = UDim2.new(0, 8, 0, 6)
    rcTitle.BackgroundTransparency = 1
    rcTitle.Text = "INFO & KONTROL"
    rcTitle.TextColor3 = COL_ACCENT
    rcTitle.Font = Enum.Font.GothamBold
    rcTitle.TextSize = 12
    rcTitle.TextXAlignment = Enum.TextXAlignment.Left
    rcTitle.Parent = rightCol

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(1, -16, 0, 20)
    statusLbl.Position = UDim2.new(0, 8, 0, 34)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = "Status: OFF"
    statusLbl.TextColor3 = COL_OFF
    statusLbl.Font = Enum.Font.Gotham
    statusLbl.TextSize = 12
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.Parent = rightCol

    local infoLbl = Instance.new("TextLabel")
    infoLbl.Size = UDim2.new(1, -16, 0, 20)
    infoLbl.Position = UDim2.new(0, 8, 0, 56)
    infoLbl.BackgroundTransparency = 1
    infoLbl.Text = "Players: 0"
    infoLbl.TextColor3 = COL_SUBTEXT
    infoLbl.Font = Enum.Font.Gotham
    infoLbl.TextSize = 11
    infoLbl.TextXAlignment = Enum.TextXAlignment.Left
    infoLbl.Parent = rightCol

    local keyLbl = Instance.new("TextLabel")
    keyLbl.Size = UDim2.new(1, -16, 0, 20)
    keyLbl.Position = UDim2.new(0, 8, 0, 76)
    keyLbl.BackgroundTransparency = 1
    keyLbl.Text = "Buka/Tutup: Tombol ESP / RightShift"
    keyLbl.TextColor3 = COL_SUBTEXT
    keyLbl.Font = Enum.Font.Gotham
    keyLbl.TextSize = 11
    keyLbl.TextXAlignment = Enum.TextXAlignment.Left
    keyLbl.Parent = rightCol

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(1, -16, 0, 32)
    closeBtn.Position = UDim2.new(0, 8, 1, -40)
    closeBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = "TUTUP MENU"
    closeBtn.TextColor3 = COL_TEXT
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 12
    closeBtn.Parent = rightCol
    local cbCorner = Instance.new("UICorner")
    cbCorner.CornerRadius = UDim.new(0, 6)
    cbCorner.Parent = closeBtn

    closeBtn.MouseButton1Click:Connect(function()
        gui.Enabled = false
    end)

    -- Toggle switch helper
    local function makeToggle(parent, label, initial, callback)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 30)
        row.BackgroundTransparency = 1
        row.Parent = parent

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -50, 1, 0)
        lbl.Position = UDim2.new(0, 4, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = label
        lbl.TextColor3 = COL_TEXT
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local sw = Instance.new("TextButton")
        sw.Size = UDim2.new(0, 40, 0, 20)
        sw.Position = UDim2.new(1, -44, 0.5, -10)
        sw.BackgroundColor3 = initial and COL_ON or COL_OFF
        sw.BorderSizePixel = 0
        sw.Text = ""
        sw.AutoButtonColor = false
        sw.Parent = row

        local swCorner = Instance.new("UICorner")
        swCorner.CornerRadius = UDim.new(1, 0)
        swCorner.Parent = sw

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 16, 0, 16)
        knob.Position = initial and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        knob.BackgroundColor3 = COL_TEXT
        knob.BorderSizePixel = 0
        knob.Parent = sw
        local knobCorner = Instance.new("UICorner")
        knobCorner.CornerRadius = UDim.new(1, 0)
        knobCorner.Parent = knob

        local state = initial
        local function refresh()
            if state then
                sw.BackgroundColor3 = COL_ON
                knob.Position = UDim2.new(1, -18, 0.5, -8)
            else
                sw.BackgroundColor3 = COL_OFF
                knob.Position = UDim2.new(0, 2, 0.5, -8)
            end
        end

        sw.MouseButton1Click:Connect(function()
            state = not state
            refresh()
            callback(state)
        end)
        return sw
    end

    local function addToggle(label, key, initial)
        makeToggle(lcList, label, initial, function(v)
            CONFIG[key] = v
            if key == "Enabled" then
                statusLbl.Text = "Status: " .. (v and "ON" or "OFF")
                statusLbl.TextColor3 = v and COL_ON or COL_OFF
            end
        end)
    end

    addToggle("ESP Aktif",        "Enabled",       CONFIG.Enabled)
    addToggle("Box",              "ShowBox",       CONFIG.ShowBox)
    addToggle("Nama Player",      "ShowName",      CONFIG.ShowName)
    addToggle("Jarak (Distance)", "ShowDistance",  CONFIG.ShowDistance)
    addToggle("Line",             "ShowLine",      CONFIG.ShowLine)
    addToggle("Health Bar",       "ShowHealthBar", CONFIG.ShowHealthBar)
    addToggle("Role / Team",      "ShowTeam",      CONFIG.ShowTeam)

    task.spawn(function()
        while gui.Parent do
            infoLbl.Text = "Players: " .. #Players:GetPlayers()
            task.wait(0.5)
        end
    end)

    return gui
end

-- Floating button (mobile friendly)
local function makeFloatingButton()
    local btn = Instance.new("TextButton")
    btn.Name = "VDESP_FloatBtn"
    btn.Size = UDim2.new(0, 56, 0, 56)
    btn.Position = UDim2.new(0, 12, 0.5, -28)
    btn.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
    btn.BackgroundTransparency = 0.15
    btn.BorderSizePixel = 0
    btn.Text = "ESP"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Active = true
    btn.Draggable = true
    btn.Parent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 2
    stroke.Transparency = 0.5
    stroke.Parent = btn

    btn.MouseButton1Click:Connect(function()
        if ui then
            ui.Enabled = not ui.Enabled
        end
    end)
    return btn
end

local ui = makeUI()
local floatBtn = makeFloatingButton()

-- Keybind PC
local TOGGLE_KEY = Enum.KeyCode.RightShift
UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == TOGGLE_KEY then
        if ui then
            ui.Enabled = not ui.Enabled
        end
    end
end)

-- Cleanup
local function cleanup()
    if VD.renderConn then VD.renderConn:Disconnect() end
    for player in pairs(VD.espCache) do VD.removeESP(player) end
    if ui then ui:Destroy() end
    if floatBtn then floatBtn:Destroy() end
end
_G.VDESP_Cleanup = cleanup

print("[VD ESP] Bagian 2 loaded (UI). Tekan tombol ESP / RightShift.")

-- ============================================================
-- BAGIAN 3: MOBILE TOGGLE + KEY SYSTEM
-- ============================================================

-- Pastikan ui & floatBtn sudah ada dari Bagian 2
if ui and floatBtn then

    -- ========================================================
    -- 1. MOBILE TOGGLE BUTTON (buka/tutup UI)
    -- ========================================================
    -- Floating button "ESP" sudah ada dari Bagian 2, tapi kita
    -- pertegas fungsinya + tambah efek visual saat aktif/nonaktif

    local floatActive = false

    local function setFloatState(active)
        floatActive = active
        if active then
            floatBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
            floatBtn.Text = "ON"
        else
            floatBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
            floatBtn.Text = "ESP"
        end
    end

    -- Override klik floating button: buka/tutup UI + ubah warna
    floatBtn.MouseButton1Click:Connect(function()
        if ui then
            ui.Enabled = not ui.Enabled
            setFloatState(ui.Enabled)
        end
    end)

    -- ========================================================
    -- 2. KEY SYSTEM (keybind dinamis + simpan)
    -- ========================================================

    -- Storage keybind (default: RightShift)
    local KEYBIND_KEY = "VDESP_ToggleKey"

    -- Ambil key tersimpan, fallback ke RightShift
    local savedKey = nil
    if type(getgenv) == "function" then
        local env = getgenv()
        savedKey = env[KEYBIND_KEY]
    end

    local currentKey = savedKey or Enum.KeyCode.RightShift

    -- Fungsi: ubah keybind
    local function setToggleKey(newKey)
        currentKey = newKey
        if type(getgenv) == "function" then
            getgenv()[KEYBIND_KEY] = newKey
        end
        print("[VD ESP] Keybind diubah ke: " .. tostring(newKey))
    end

    -- Fungsi: cek apakah keybind cocok
    local function isToggleKey(input)
        return input.KeyCode == currentKey
    end

    -- ========================================================
    -- 3. KEYBIND LISTENER (PC)
    -- ========================================================
    UIS.InputBegan:Connect(function(input, processed)
        if processed then return end
        if isToggleKey(input) then
            if ui then
                ui.Enabled = not ui.Enabled
                setFloatState(ui.Enabled)
            end
        end
    end)

    -- ========================================================
    -- 4. UI KEY SETTINGS (panel kecil di dalam menu)
    -- ========================================================
    -- Tambahkan tombol "Ganti Keybind" di kolom kanan

    local function addKeybindButton()
        -- Cari rightCol dari UI (lewat parent tree)
        local root = ui:FindFirstChild("Root")
        if not root then return end
        local body = root:FindFirstChild("Body")
        if not body then return end
        local rightCol = body:FindFirstChild("RightCol")
        if not rightCol then
            -- fallback: cari frame yang punya TextLabel "INFO & KONTROL"
            for _, child in ipairs(body:GetChildren()) do
                if child:IsA("Frame") then
                    for _, desc in ipairs(child:GetDescendants()) do
                        if desc:IsA("TextLabel") and desc.Text == "INFO & KONTROL" then
                            rightCol = child
                            break
                        end
                    end
                end
            end
        end
        if not rightCol then
            warn("[VD ESP] rightCol tidak ditemukan, skip keybind button.")
            return
        end

        -- Tombol ganti keybind
        local keyBtn = Instance.new("TextButton")
        keyBtn.Name = "KeybindBtn"
        keyBtn.Size = UDim2.new(1, -16, 0, 26)
        keyBtn.Position = UDim2.new(0, 8, 1, -78)
        keyBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
        keyBtn.BorderSizePixel = 0
        keyBtn.Text = "Key: " .. tostring(currentKey.Name)
        keyBtn.TextColor3 = Color3.fromRGB(230, 230, 240)
        keyBtn.Font = Enum.Font.Gotham
        keyBtn.TextSize = 11
        keyBtn.Parent = rightCol

        local kbCorner = Instance.new("UICorner")
        kbCorner.CornerRadius = UDim.new(0, 6)
        kbCorner.Parent = keyBtn

        -- Mode listening
        local listening = false

        keyBtn.MouseButton1Click:Connect(function()
            if listening then return end
            listening = true
            keyBtn.Text = "Tekan tombol..."
            keyBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 255)

            local conn
            conn = UIS.InputBegan:Connect(function(input, processed)
                if processed then return end
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    setToggleKey(input.KeyCode)
                    keyBtn.Text = "Key: " .. tostring(input.KeyCode.Name)
                    keyBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
                    listening = false
                    conn:Disconnect()
                end
            end)

            -- Auto cancel setelah 5 detik
            task.delay(5, function()
                if listening then
                    listening = false
                    keyBtn.Text = "Key: " .. tostring(currentKey.Name)
                    keyBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
                    if conn then conn:Disconnect() end
                end
            end)
        end)
    end

    -- Delay sedikit agar UI selesai dibuat
    task.defer(addKeybindButton)

    -- ========================================================
    -- 5. MOBILE: TOMBOL KEYBIND TIDAK PERLU (touch only)
    -- ========================================================
    -- Di mobile, buka/tutup via floating button "ESP"
    -- Keybind hanya untuk PC

    print("[VD ESP] Mobile toggle + key system loaded.")
end