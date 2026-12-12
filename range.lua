--[[
    MATCHA · SPUD MULTI-MENU
    Pestañas: [1] Bullet (Range/Speed/Magic) [2] Vehicle (Turbo Físico)
]]

local state = {
    tab = 1,
    bullet_enabled = true,
    bullet_range = 10000,
    bullet_speed = 5000,
    magic_bullet = true,
    vehicle_turbo = true,
    vehicle_speed = 500,
    ui_visible = true
}

-- ── SISTEMA DE BALAS (GC) ──
local bullet_keys = {
    "Range", "range", "BulletRange", "MaxRange", "MaxDistance",
    "Speed", "BulletSpeed", "MuzzleVelocity", "Velocity",
    "RaycastDistance", "HitDistance", "Lifetime", "Life"
}
local cache_bullet, last_scan = nil, 0

local function scan_bullets()
    local ok, c = pcall(getgc, bullet_keys)
    if ok then cache_bullet, last_scan = c, tick() end
end

local function apply_bullets()
    if not cache_bullet or not state.bullet_enabled then return end
    local vals = {}
    for _, k in ipairs(bullet_keys) do
        if k == "Lifetime" or k == "Life" then
            vals[k] = 60.0
        elseif k == "Speed" or k == "BulletSpeed" or k == "Velocity" or k == "MuzzleVelocity" then
            vals[k] = state.bullet_speed
        else
            vals[k] = state.bullet_range
        end
    end
    pcall(applygc, cache_bullet, vals)
end

-- ── SISTEMA DE AUTO (FÍSICO) ──
-- Usamos RunService para multiplicar la velocidad del auto directamente
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local run = game:GetService("RunService")

run.Heartbeat:Connect(function()
    if not state.vehicle_turbo then return end
    
    local char = LP.Character
    if char then
        -- Busca el asiento del vehículo
        local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
        if seat then
            local vehicle_model = seat:FindFirstAncestorOfClass("Model")
            if vehicle_model then
                local primary = vehicle_model.PrimaryPart or vehicle_model:FindFirstChild("Base") or vehicle_model:FindFirstChild("Body")
                if primary and primary.AssemblyLinearVelocity then
                    -- Aplica una fuerza de empuje si el auto se mueve
                    local vel = primary.AssemblyLinearVelocity
                    if vel.Magnitude > 5 then -- Si el auto ya está andando
                        local dir = vel.Unit
                        -- Multiplicamos la velocidad actual (simula el turbo)
                        local target_vel = dir * state.vehicle_speed
                        primary.AssemblyLinearVelocity = target_vel
                    end
                end
            end
        end
    end
end)

-- ── LOOPS DE MEMORIA ──
task.spawn(function()
    while not LP do task.wait(0.5) end
    scan_bullets()
    task.spawn(function()
        while true do
            task.wait(0.1)
            if tick() - last_scan >= 10 then scan_bullets() end
            apply_bullets()
        end
    end)
end)

-- ── INPUT (BOTONES Y DRAG) ──
local uis = game:GetService("UserInputService")
local mouse = LP:GetMouse()
local ui_x, ui_y = 50, 50
local ui_w, ui_h = 260, 220
local dragging, drag_x, drag_y = false, 0, 0

uis.InputBegan:Connect(function(input, gp)
    if gp or not state.ui_visible then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mx, my = mouse.X, mouse.Y
        -- Drag
        if mx >= ui_x and mx <= ui_x + ui_w and my >= ui_y and my <= ui_y + 30 then
            dragging = true; drag_x = mx - ui_x; drag_y = my - ui_y
        end
        -- Tabs (Bullet / Vehicle)
        if my >= ui_y + 35 and my <= ui_y + 55 then
            if mx >= ui_x + 10 and mx <= ui_x + 120 then state.tab = 1 end
            if mx >= ui_x + 130 and mx <= ui_x + 240 then state.tab = 2 end
        end
        -- Toggle Botones
        if state.tab == 1 then
            -- Toggle Bullet
            if mx >= ui_x + 10 and mx <= ui_x + 120 and my >= ui_y + 70 and my <= ui_y + 90 then
                state.bullet_enabled = not state.bullet_enabled
            end
            -- Magic Bullet (Toggle)
            if mx >= ui_x + 10 and mx <= ui_x + 120 and my >= ui_y + 150 and my <= ui_y + 170 then
                state.magic_bullet = not state.magic_bullet
                if state.magic_bullet then
                    -- Magic bullet: intentamos forzar raycast a través de paredes (si el juego lo permite)
                    pcall(setgc, "CanCollide", false) 
                end
            end
        elseif state.tab == 2 then
            -- Toggle Turbo
            if mx >= ui_x + 10 and mx <= ui_x + 120 and my >= ui_y + 70 and my <= ui_y + 90 then
                state.vehicle_turbo = not state.vehicle_turbo
            end
        end
    end
end)

uis.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- ── RENDER UI (DRAWING) ──
local bg = Drawing.new("Square")
bg.Size = Vector2.new(ui_w, ui_h); bg.Color = Color3.fromRGB(20, 20, 20); bg.Filled = true

local title = Drawing.new("Text")
title.Text = "Spud Menu v4"; title.Size = 16; title.Color = Color3.fromRGB(180, 255, 180)

local tab1_txt = Drawing.new("Text") -- Bullet
local tab2_txt = Drawing.new("Text") -- Vehicle
local status_txt = Drawing.new("Text")
local magic_txt = Drawing.new("Text")

run.RenderStepped:Connect(function()
    bg.Position = Vector2.new(ui_x, ui_y)
    title.Position = Vector2.new(ui_x + 10, ui_y + 10)
    
    tab1_txt.Position = Vector2.new(ui_x + 10, ui_y + 40)
    tab1_txt.Text = " [BULLET] "
    tab1_txt.Color = state.tab == 1 and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(150, 150, 150)
    
    tab2_txt.Position = Vector2.new(ui_x + 130, ui_y + 40)
    tab2_txt.Text = " [VEHICLE] "
    tab2_txt.Color = state.tab == 2 and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(150, 150, 150)

    -- Contenido pestaña 1 (Bullet)
    if state.tab == 1 then
        tab1_txt.Visible = true; tab2_txt.Visible = true
        status_txt.Position = Vector2.new(ui_x + 10, ui_y + 70)
        status_txt.Text = state.bullet_enabled and "Bullet Mods: ON" or "Bullet Mods: OFF"
        status_txt.Color = state.bullet_enabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
        
        magic_txt.Visible = true
        magic_txt.Position = Vector2.new(ui_x + 10, ui_y + 150)
        magic_txt.Text = state.magic_bullet and "Magic Bullet: ON" or "Magic Bullet: OFF"
        magic_txt.Color = state.magic_bullet and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
    else
        status_txt.Visible = false
        magic_txt.Visible = false
    end

    -- Contenido pestaña 2 (Vehicle)
    if state.tab == 2 then
        tab1_txt.Visible = true; tab2_txt.Visible = true
        status_txt.Position = Vector2.new(ui_x + 10, ui_y + 70)
        status_txt.Text = state.vehicle_turbo and "Turbo: ON" or "Turbo: OFF"
        status_txt.Color = state.vehicle_turbo and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
    end
    
    -- Hacer visible la UI global
    bg.Visible = state.ui_visible
    title.Visible = state.ui_visible
    tab1_txt.Visible = state.ui_visible
    tab2_txt.Visible = state.ui_visible
    if state.tab == 1 then
        status_txt.Visible = state.ui_visible
        magic_txt.Visible = state.ui_visible
    else
        status_txt.Visible = state.ui_visible
    end
end)

-- Loop para arrastrar
task.spawn(function()
    while true do
        task.wait(0.01)
        if dragging then
            ui_x = mouse.X - drag_x
            ui_y = mouse.Y - drag_y
        end
    end
end)
