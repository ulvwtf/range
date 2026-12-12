--[[
    MATCHA · SPUD MENU NATIVO (Range + No Recoil)
    UI nativa de Roblox para evitar fallos de ImGui en Matcha.
]]

local state = {
    range_enabled = true,
    range_val     = 10000,
    no_recoil     = true,
}

local GROUPS = {
    { keys = {"Range", "BulletRange", "MaxRange", "WeaponRange", "ProjectileRange", "RangeStuds", "MaxDistance", "TravelDistance"} },
    { keys = {"BulletLifetime", "Lifetime", "ProjectileLifetime", "BulletLife", "TimeToLive"} },
    { keys = {"BulletSpeed", "ProjectileSpeed", "MuzzleVelocity", "BulletVelocity", "ProjectileVelocity"} },
    { keys = {"BulletDrop", "ProjectileDrop", "DropCompensation"} },
    { keys = {"Recoil", "RecoilAmount", "VerticalRecoil", "HorizontalRecoil", "CameraRecoil", "RecoilKick", "RecoilPitch", "RecoilYaw", "RecoilModifier", "WeaponRecoil", "GunRecoil"} }
}

local ALL_KEYS = {}
for _, g in ipairs(GROUPS) do
    for _, k in ipairs(g.keys) do
        ALL_KEYS[#ALL_KEYS + 1] = k
    end
end

local cache, lastScan = nil, 0

local function rescan(reason)
    local ok, c = pcall(getgc, ALL_KEYS)
    if ok then
        cache, lastScan = c, tick()
    end
end

local function apply()
    if not cache then return 0 end
    local v = {}
    
    if state.range_enabled then
        for _, k in ipairs(GROUPS[1].keys) do v[k] = state.range_val end
        for _, k in ipairs(GROUPS[2].keys) do v[k] = 60.0 end
        for _, k in ipairs(GROUPS[3].keys) do v[k] = 2000.0 end
        for _, k in ipairs(GROUPS[4].keys) do v[k] = 0.0 end
    end

    if state.no_recoil then
        for _, k in ipairs(GROUPS[5].keys) do v[k] = 0.0 end
    end

    pcall(applygc, cache, v)
end

-- ── Sistema de Respawn ──
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
while not LP do task.wait(0.5) LP = Players.LocalPlayer end

rescan("inicio")

local lastChar = LP.Character
task.spawn(function()
    while task.wait(1) do
        if LP.Character ~= lastChar then
            lastChar = LP.Character
            task.wait(2)
            rescan("respawn")
        end
    end
end)

-- ── Loop de Memoria ──
task.spawn(function()
    while true do
        task.wait(0.5)
        if tick() - lastScan >= 10 then rescan("refresh") end
        apply()
    end
end)

-- ── Menú Nativo (ScreenGui) ──
local function createUI()
    local playerGui = LP:WaitForChild("PlayerGui")
    local parent = playerGui
    
    -- Si el executor soporta gethui, lo usamos para evitar que el juego lo oculte
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and hui then parent = hui end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "SpudMenu"
    gui.ResetOnSpawn = false
    gui.Parent = parent

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 220, 0, 160)
    frame.Position = UDim2.new(0.1, 0, 0.1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    title.Text = "Spud Menu | Matcha"
    title.TextColor3 = Color3.fromRGB(180, 255, 180)
    title.Font = Enum.Font.Code
    title.TextSize = 14
    title.Parent = frame

    -- Toggle Range
    local rangeBtn = Instance.new("TextButton")
    rangeBtn.Size = UDim2.new(1, -20, 0, 30)
    rangeBtn.Position = UDim2.new(0, 10, 0, 40)
    rangeBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    rangeBtn.Text = "Range: ON"
    rangeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    rangeBtn.Font = Enum.Font.Code
    rangeBtn.TextSize = 14
    rangeBtn.Parent = frame

    rangeBtn.MouseButton1Click:Connect(function()
        state.range_enabled = not state.range_enabled
        rangeBtn.Text = "Range: " .. (state.range_enabled and "ON" or "OFF")
        rangeBtn.BackgroundColor3 = state.range_enabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
    end)

    -- Toggle No Recoil
    local recoilBtn = Instance.new("TextButton")
    recoilBtn.Size = UDim2.new(1, -20, 0, 30)
    recoilBtn.Position = UDim2.new(0, 10, 0, 80)
    recoilBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    recoilBtn.Text = "No Recoil: ON"
    recoilBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    recoilBtn.Font = Enum.Font.Code
    recoilBtn.TextSize = 14
    recoilBtn.Parent = frame

    recoilBtn.MouseButton1Click:Connect(function()
        state.no_recoil = not state.no_recoil
        recoilBtn.Text = "No Recoil: " .. (state.no_recoil and "ON" or "OFF")
        recoilBtn.BackgroundColor3 = state.no_recoil and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
    end)

    -- Caja de texto para el valor del Range
    local valBox = Instance.new("TextBox")
    valBox.Size = UDim2.new(1, -20, 0, 30)
    valBox.Position = UDim2.new(0, 10, 0, 120)
    valBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    valBox.Text = tostring(state.range_val)
    valBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    valBox.Font = Enum.Font.Code
    valBox.TextSize = 14
    valBox.Parent = frame

    valBox.FocusLost:Connect(function()
        local num = tonumber(valBox.Text)
        if num then
            state.range_val = num
        else
            valBox.Text = tostring(state.range_val)
        end
    end)
end

-- Arrancamos la UI
createUI()
