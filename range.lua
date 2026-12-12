--[[
    MATCHA · SPUD TURBO (Integrado al menú nativo)
    - Crea la pestaña "Spud Turbo" usando UI.AddTab.
    - UI flotante con Drawing API para controlar Turbo y Bullets.
]]

-- 1. Registrar la pestaña en el menú de Matcha
if UI and UI.AddTab then
    pcall(UI.AddTab, "Spud Turbo")
end

local state = {
    bullet_enabled = true,
    bullet_range = 10000,
    bullet_speed = 5000,
    vehicle_turbo = true,
    vehicle_speed = 500,
    ui_visible = true
}

-- 2. Lógica de Balas Mágicas (GC)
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

-- 3. Lógica del Turbo (Física del Vehículo)
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local run = game:GetService("RunService")

run.Heartbeat:Connect(function()
    if not state.vehicle_turbo then return end
    local char = LP.Character
    if char then
        local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
        if seat then
            local vehicle = seat:FindFirstAncestorOfClass("Model")
            if vehicle then
                local base = vehicle.PrimaryPart or vehicle:FindFirstChild("Base") or vehicle:FindFirstChild("Body")
                if base and base.AssemblyLinearVelocity then
                    local vel = base.AssemblyLinearVelocity
                    if vel.Magnitude > 5 then
                        -- Multiplica la velocidad actual por el turbo
                        base.AssemblyLinearVelocity = vel.Unit * state.vehicle_speed
                    end
                end
            end
        end
    end
end)

-- 4. Loop de memoria para balas
task.spawn(function()
    while not LP do task.wait(0.5) end
    scan_bullets()
    while true do
        task.wait(0.1)
        if tick() - last_scan >= 10 then scan_bullets() end
        apply_bullets()
    end
end)

-- 5. Interfaz Gráfica (Drawing API)
local uis = game:GetService("UserInputService")
local mouse = LP:GetMouse()
local ui_x, ui_y = 50, 50
local ui_w, ui_h = 260, 180
local dragging, drag_x, drag_y = false, 0, 0

uis.InputBegan:Connect(function(input, gp)
    if gp or not state.ui_visible then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mx, my = mouse.X, mouse.Y
        
        -- Arrastrar ventana
        if mx >= ui_x and mx <= ui_x + ui_w and my >= ui_y and my <= ui_y + 30 then
            dragging = true; drag_x = mx - ui_x; drag_y = my - ui_y
        end
        
        -- Toggle Turbo
        if mx >= ui_x + 10 and mx <= ui_x + 200 and my >= ui_y + 60 and my <= ui_y + 80 then
            state.vehicle_turbo = not state.vehicle_turbo
        end
        
        -- Toggle Balas
        if mx >= ui_x + 10 and mx <= ui_x + 200 and my >= ui_y + 100 and my <= ui_y + 120 then
            state.bullet_enabled = not state.bullet_enabled
        end
    end
end)

uis.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- Hotkey para ocultar UI (RightShift)
uis.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        state.ui_visible = not state.ui_visible
    end
end)

-- Dibujo de la UI
local bg = Drawing.new("Square")
bg.Size = Vector2.new(ui_w, ui_h); bg.Color = Color3.fromRGB(25, 25, 25); bg.Filled = true

local title = Drawing.new("Text")
title.Text = "Spud Turbo"; title.Size = 16; title.Color = Color3.fromRGB(180, 255, 180)

local turbo_txt = Drawing.new("Text")
turbo_txt.Size = 14

local bullet_txt = Drawing.new("Text")
bullet_txt.Size = 14

local info_txt = Drawing.new("Text")
info_txt.Text = "[RightShift] Ocultar"; info_txt.Size = 12; info_txt.Color = Color3.fromRGB(150, 150, 150)

run.RenderStepped:Connect(function()
    if dragging then
        ui_x = mouse.X - drag_x
        ui_y = mouse.Y - drag_y
    end
    
    bg.Position = Vector2.new(ui_x, ui_y)
    title.Position = Vector2.new(ui_x + 10, ui_y + 10)
    
    turbo_txt.Position = Vector2.new(ui_x + 10, ui_y + 60)
    turbo_txt.Text = state.vehicle_turbo and "[ON] Vehicle Turbo" or "[OFF] Vehicle Turbo"
    turbo_txt.Color = state.vehicle_turbo and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
    
    bullet_txt.Position = Vector2.new(ui_x + 10, ui_y + 100)
    bullet_txt.Text = state.bullet_enabled and "[ON] Magic Bullets" or "[OFF] Magic Bullets"
    bullet_txt.Color = state.bullet_enabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
    
    info_txt.Position = Vector2.new(ui_x + 10, ui_y + 150)
    
    bg.Visible = state.ui_visible
    title.Visible = state.ui_visible
    turbo_txt.Visible = state.ui_visible
    bullet_txt.Visible = state.ui_visible
    info_txt.Visible = state.ui_visible
end)
