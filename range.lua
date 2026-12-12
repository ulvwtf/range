--[[
    MATCHA · ROBRUSH CARRO A TODA LECHITA
    Modifica la velocidad, aceleración y torque del vehículo.
]]

local state = {
    car_enabled = true,
    speed_val   = 5000,   -- Ajustá acá si querés ir más rápido (o más lento)
    torque_val  = 10000,  -- Fuerza del motor
    accel_val   = 2000,   -- Qué tan rápido acelera
    ui_visible  = true
}

-- Variables que afectan el movimiento del vehículo en RobRush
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
        Speed = state.speed_val,
        MaxSpeed = state.speed_val,
        DriveSpeed = state.speed_val,
        TopSpeed = state.speed_val,
        VehicleSpeed = state.speed_val,
        
        Torque = state.torque_val,
        Power = state.torque_val,
        EnginePower = state.torque_val,
        
        Acceleration = state.accel_val,
        Throttle = state.accel_val
    }

    local ok, n = pcall(applygc, cache, v)
    if not ok then print("[car][err] " .. tostring(n)) end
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
        task.wait(0.1) -- Re-aplica rápido para que el juego no lo resetee
        if tick() - lastScan >= 10 then rescan("refresh") end
        apply()
    end
end)

-- ── Hotkeys ──
local uis = game:GetService("UserInputService")
uis.InputBegan:Connect(function(input, gp)
    if gp then return end
    -- Tecla V (0x56) para prender/apagar
    if input.KeyCode == Enum.KeyCode.V then
        state.car_enabled = not state.car_enabled
        print("[car] Carro a toda lechita: " .. (state.car_enabled and "ON" or "OFF"))
    end
    -- RightShift para UI
    if input.KeyCode == Enum.KeyCode.RightShift then
        state.ui_visible = not state.ui_visible
    end
end)

-- ── UI (Drawing API) ──
local ok_ui, err_ui = pcall(function()
    local menu_x, menu_y = 50, 50
    local menu_w, menu_h = 240, 130

    local bg = Drawing.new("Square")
    bg.Size = Vector2.new(menu_w, menu_h)
    bg.Position = Vector2.new(menu_x, menu_y)
    bg.Color = Color3.fromRGB(20, 20, 20)
    bg.Filled = true
    
    local title = Drawing.new("Text")
    title.Text = "Spud Car | RobRush"
    title.Size = 16
    title.Position = Vector2.new(menu_x + 10, menu_y + 10)
    title.Color = Color3.fromRGB(180, 255, 180)
    
    local info_txt = Drawing.new("Text")
    info_txt.Size = 14
    info_txt.Position = Vector2.new(menu_x + 10, menu_y + 50)
    info_txt.Text = "[V] Speed: " .. tostring(state.speed_val) .. " (ON)"

    local drag_txt = Drawing.new("Text")
    drag_txt.Size = 12
    drag_txt.Position = Vector2.new(menu_x + 10, menu_y + 90)
    drag_txt.Text = "Apreta V para prender/apagar"

    local function update_ui_loop()
        while true do
            task.wait(0.05)
            bg.Visible = state.ui_visible
            title.Visible = state.ui_visible
            info_txt.Visible = state.ui_visible
            drag_txt.Visible = state.ui_visible
            
            if state.ui_visible then
                info_txt.Text = (state.car_enabled and "[ON] " or "[OFF] ") .. "Speed: " .. tostring(state.speed_val)
                info_txt.Color = state.car_enabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
            end
        end
    end
    task.spawn(update_ui_loop)
end)

if not ok_ui then
    print("[car] Drawing API falló. Usa la tecla V. Error: " .. tostring(err_ui))
end
