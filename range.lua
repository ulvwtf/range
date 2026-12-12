--[[
    MATCHA · ROBRUSH SPUD MENU (Range + No Recoil)
    UI dibujada con Drawing API. Valores ajustados para RobRush.
]]

local state = {
    range_enabled = true,
    range_val     = 10000,
    no_recoil     = true,
}

-- Agregamos los nombres exactos que encontró el decompilador.
local GROUPS = {
    -- Rango y distancia
    { keys = {"Range", "range", "BulletRange", "MaxRange", "WeaponRange", "ProjectileRange", "RangeStuds", "MaxDistance", "TravelDistance"} },
    -- Vida y velocidad del proyectil
    { keys = {"Lifetime", "life", "BulletLifetime", "ProjectileLifetime", "BulletLife", "TimeToLive"} },
    { keys = {"Speed", "BulletSpeed", "ProjectileSpeed", "MuzzleVelocity", "BulletVelocity", "ProjectileVelocity"} },
    -- Dispersión (Spread)
    { keys = {"Spread", "spread", "SpreadAngle", "BulletDrop", "ProjectileDrop", "DropCompensation"} },
    -- Recoil (¡AHORA EN MINÚSCULAS!)
    { keys = {"recoil", "Recoil", "RecoilAmount", "VerticalRecoil", "HorizontalRecoil", "CameraRecoil", "RecoilKick", "RecoilPitch", "RecoilYaw", "RecoilModifier", "WeaponRecoil", "GunRecoil", "RecoilCamera", "RecoilV", "RecoilH", "RecoilX", "RecoilY", "RecoilMult", "RecoilPower"} }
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
        local recoil_count = 0
        for _, e in ipairs(c) do
            if e.key:lower():find("recoil") then
                recoil_count = recoil_count + 1
            end
        end
        print(string.format("[range] getgc (%s): %d entradas | Recoil encontrado: %d", reason, #c, recoil_count))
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
        -- Setea a 0 todas las variantes de recoil (minúscula y mayúscula)
        for _, k in ipairs(GROUPS[5].keys) do v[k] = 0.0 end
    end

    local ok, n = pcall(applygc, cache, v)
    if not ok then print("[range][err] " .. tostring(n)) end
    return ok and n or 0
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

-- ── UI (Drawing API) ──
local menu_x, menu_y = 50, 50
local menu_w, menu_h = 260, 180

local bg = Drawing.new("Square")
bg.Size = Vector2.new(menu_w, menu_h)
bg.Position = Vector2.new(menu_x, menu_y)
bg.Color = Color3.fromRGB(25, 25, 25)
bg.Filled = true
bg.Visible = true

local title = Drawing.new("Text")
title.Text = "Spud Menu | RobRush"
title.Size = 16
title.Position = Vector2.new(menu_x + 10, menu_y + 10)
title.Color = Color3.fromRGB(180, 255, 180)
title.Visible = true

local range_txt = Drawing.new("Text")
range_txt.Text = "[ON] Range: " .. tostring(state.range_val)
range_txt.Size = 14
range_txt.Position = Vector2.new(menu_x + 10, menu_y + 50)
range_txt.Color = Color3.fromRGB(0, 255, 0)
range_txt.Visible = true

local recoil_txt = Drawing.new("Text")
recoil_txt.Text = "[ON] No Recoil"
recoil_txt.Size = 14
recoil_txt.Position = Vector2.new(menu_x + 10, menu_y + 90)
recoil_txt.Color = Color3.fromRGB(0, 255, 0)
recoil_txt.Visible = true

local function update_ui()
    bg.Position = Vector2.new(menu_x, menu_y)
    title.Position = Vector2.new(menu_x + 10, menu_y + 10)
    range_txt.Position = Vector2.new(menu_x + 10, menu_y + 50)
    recoil_txt.Position = Vector2.new(menu_x + 10, menu_y + 90)
end

-- ── Input ──
local uis = game:GetService("UserInputService")
local mouse = LP:GetMouse()

local dragging = false
local drag_offset = Vector2.new(0, 0)

uis.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mx, my = mouse.X, mouse.Y
        -- Drag
        if mx >= menu_x and mx <= menu_x + menu_w and my >= menu_y and my <= menu_y + 30 then
            dragging = true
            drag_offset = Vector2.new(mx - menu_x, my - menu_y)
        end
        -- Toggle Range
        if mx >= menu_x + 10 and mx <= menu_x + 150 and my >= menu_y + 45 and my <= menu_y + 65 then
            state.range_enabled = not state.range_enabled
            range_txt.Text = (state.range_enabled and "[ON] " or "[OFF] ") .. "Range: " .. tostring(state.range_val)
            range_txt.Color = state.range_enabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
        end
        -- Toggle No Recoil
        if mx >= menu_x + 10 and mx <= menu_x + 150 and my >= menu_y + 85 and my <= menu_y + 105 then
            state.no_recoil = not state.no_recoil
            recoil_txt.Text = state.no_recoil and "[ON] No Recoil" or "[OFF] No Recoil"
            recoil_txt.Color = state.no_recoil and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
        end
    end
end)

uis.InputEnded:Connect(function(input, gp)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

task.spawn(function()
    while true do
        if dragging then
            local mx, my = mouse.X, mouse.Y
            menu_x = mx - drag_offset.X
            menu_y = my - drag_offset.Y
            update_ui()
        end
        task.wait(0.01)
    end
end)
