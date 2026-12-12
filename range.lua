--[[
    MATCHA · ROBRUSH CARRO A TODA LECHITA (UI Interactiva)
    - Menú arrastrable con sliders para Velocidad, Torque y Aceleración.
    - Toggle de prendido/apagado.
    - 100% Drawing API (nativo de Matcha).
]]

local state = {
    car_enabled = true,
    speed = 5000,
    torque = 10000,
    accel = 2000,
}

local KEYS = {
    "Speed", "MaxSpeed", "DriveSpeed", "TopSpeed", "VehicleSpeed", 
    "Torque", "Acceleration", "Throttle", "Power", "EnginePower"
}

local cache, lastScan = nil, 0

local function rescan(reason)
    local ok, c = pcall(getgc, KEYS)
    if ok then
        cache, lastScan = c, tick()
        print(string.format("[car] getgc (%s): %d entradas", reason, #c))
    end
end

local function apply()
    if not cache or not state.car_enabled then return 0 end
    local v = {
        Speed = state.speed, MaxSpeed = state.speed, DriveSpeed = state.speed,
        TopSpeed = state.speed, VehicleSpeed = state.speed,
        Torque = state.torque, Power = state.torque, EnginePower = state.torque,
        Acceleration = state.accel, Throttle = state.accel
    }
    pcall(applygc, cache, v)
end

-- ── Sistema de Respawn y Loop de Memoria ──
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

task.spawn(function()
    while true do
        task.wait(0.1)
        if tick() - lastScan >= 10 then rescan("refresh") end
        apply()
    end
end)

-- ── UI Interactiva (Drawing API) ──
local uis = game:GetService("UserInputService")
local mouse = LP:GetMouse()
local run = game:GetService("RunService")

local ui = {
    x = 50, y = 50,
    w = 280, h = 240,
    dragging = false,
    drag_x = 0, drag_y = 0,
    active_slider = nil
}

-- Elementos del menú
local bg = Drawing.new("Square")
bg.Size = Vector2.new(ui.w, ui.h)
bg.Color = Color3.fromRGB(20, 20, 25)
bg.Filled = true

local title = Drawing.new("Text")
title.Text = "Spud Car Menu"
title.Size = 16
title.Color = Color3.fromRGB(180, 255, 180)

-- Función auxiliar para crear sliders
local function create_slider(label, min_val, max_val, initial_val)
    local slider = {
        label = Drawing.new("Text"),
        bg = Drawing.new("Square"),
        fill = Drawing.new("Square"),
        knob = Drawing.new("Square"),
        min = min_val, max = max_val, val = initial_val
    }
    slider.label.Text = label .. ": " .. tostring(initial_val)
    slider.label.Size = 14
    slider.label.Color = Color3.fromRGB(255, 255, 255)
    
    slider.bg.Filled = true
    slider.bg.Color = Color3.fromRGB(50, 50, 50)
    slider.bg.Size = Vector2.new(200, 6)
    
    slider.fill.Filled = true
    slider.fill.Color = Color3.fromRGB(0, 200, 0)
    slider.fill.Size = Vector2.new(100, 6) -- Se actualiza en el render
    
    slider.knob.Filled = true
    slider.knob.Color = Color3.fromRGB(255, 255, 255)
    slider.knob.Size = Vector2.new(8, 14)
    
    return slider
end

local speed_slider = create_slider("Speed", 500, 20000, state.speed)
local torque_slider = create_slider("Torque", 1000, 50000, state.torque)
local accel_slider = create_slider("Accel", 500, 10000, state.accel)
local toggle_btn = Drawing.new("Square")
toggle_btn.Filled = true
local toggle_txt = Drawing.new("Text")
toggle_txt.Size = 14

-- Render loop (para que se actualice fluidamente)
run.RenderStepped:Connect(function()
    -- Actualizar posiciones base
    bg.Position = Vector2.new(ui.x, ui.y)
    title.Position = Vector2.new(ui.x + 10, ui.y + 10)
    
    -- Posiciones de los sliders
    local sliders = { speed_slider, torque_slider, accel_slider }
    for i, s in ipairs(sliders) do
        local sy = ui.y + 40 + (i - 1) * 50
        s.label.Position = Vector2.new(ui.x + 10, sy)
        s.bg.Position = Vector2.new(ui.x + 10, sy + 20)
        s.knob.Position = Vector2.new(ui.x + 10 + (s.val / s.max) * 200 - 4, sy + 16)
        s.fill.Size = Vector2.new((s.val / s.max) * 200, 6)
        s.label.Text = s.label.Text:match("^[^:]+") .. ": " .. string.format("%.0f", s.val)
    end
    
    -- Toggle button
    toggle_btn.Position = Vector2.new(ui.x + 10, ui.y + 200)
    toggle_btn.Size = Vector2.new(100, 25)
    toggle_btn.Color = state.car_enabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
    toggle_txt.Position = Vector2.new(ui.x + 20, ui.y + 205)
    toggle_txt.Text = state.car_enabled and "CAR: ON" or "CAR: OFF"
end)

-- Input Loop (para arrastrar la ventana, los sliders y el botón)
uis.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mx, my = mouse.X, mouse.Y
        
        -- Arrastrar ventana
        if mx >= ui.x and mx <= ui.x + ui.w and my >= ui.y and my <= ui.y + 30 then
            ui.dragging = true
            ui.drag_x = mx - ui.x
            ui.drag_y = my - ui.y
        end
        
        -- Interactuar con sliders
        local sliders = { speed_slider, torque_slider, accel_slider }
        for i, s in ipairs(sliders) do
            local sy = ui.y + 40 + (i - 1) * 50 + 20
            if mx >= ui.x + 10 and mx <= ui.x + 210 and my >= sy - 5 and my <= sy + 15 then
                ui.active_slider = s
            end
        end
        
        -- Toggle del botón
        if mx >= ui.x + 10 and mx <= ui.x + 110 and my >= ui.y + 200 and my <= ui.y + 225 then
            state.car_enabled = not state.car_enabled
            print("[car] Carro a toda lechita: " .. (state.car_enabled and "ON" or "OFF"))
        end
    end
end)

uis.InputEnded:Connect(function(input, gp)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        ui.dragging = false
        ui.active_slider = nil
    end
end)

-- Update Loop
task.spawn(function()
    while true do
        task.wait(0.02)
        local mx, my = mouse.X, mouse.Y
        
        if ui.dragging then
            ui.x = mx - ui.drag_x
            ui.y = my - ui.drag_y
        end
        
        if ui.active_slider then
            local s = ui.active_slider
            local relative_x = math.clamp(mx - (ui.x + 10), 0, 200)
            local pct = relative_x / 200
            s.val = s.min + (s.max - s.min) * pct
            
            -- Sincronizar con el estado
            if s == speed_slider then state.speed = s.val end
            if s == torque_slider then state.torque = s.val end
            if s == accel_slider then state.accel = s.val end
        end
    end
end)
