--[[
    MATCHA · ULV CHEATS (v9 - La definitiva)
    - Car Boost: GC + Fuerza Física (a prueba de balas).
    - Bullet TP: Camera:lookAt + mouse1click (Silent Aim real).
]]

UI.AddTab("ulv cheats", function(tab)
    local bullet_sec = tab:Section("Combat", "Left")
    bullet_sec:Toggle("ulv_tp", "Bullet TP", true)
    bullet_sec:SliderInt("ulv_tp_fov", "TP FOV", 10, 800, 300)
    bullet_sec:Tip("Gira la cámara y dispara directo a la cabeza")

    local car_sec = tab:Section("Vehicle", "Right")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 5000, 1500)
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local run = game:GetService("RunService")
local uis = game:GetService("UserInputService")
local current_target = nil

-- ── 1. Encontrar el objetivo más cercano a la mira ──
task.spawn(function()
    while true do
        task.wait(0.02)
        if not UI.GetValue("ulv_tp") then
            current_target = nil
        else
            local fov = UI.GetValue("ulv_tp_fov") or 300
            local closest = nil
            local min_dist = fov
            local camera = workspace.CurrentCamera
            
            if camera and camera.ViewportSize then
                local cx = camera.ViewportSize.X / 2
                local cy = camera.ViewportSize.Y / 2
                
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and p.Character then
                        local head = p.Character:FindFirstChild("Head")
                        if head and head.Position then
                            local success, screen_pos, on_screen = pcall(WorldToScreen, head.Position)
                            if success and on_screen and screen_pos then
                                local dx = screen_pos.X - cx
                                local dy = screen_pos.Y - cy
                                local dist = math.sqrt(dx*dx + dy*dy)
                                if dist < min_dist then
                                    min_dist = dist
                                    closest = head
                                end
                            end
                        end
                    end
                end
            end
            current_target = closest
        end
    end
end)

-- ── 2. Bullet TP (Silent Aim con Camera:lookAt) ──
uis.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        if UI.GetValue("ulv_tp") and current_target then
            local camera = workspace.CurrentCamera
            if camera then
                -- Guardamos la rotación actual de la cámara
                local old_cframe = camera.CFrame
                
                -- Apuntamos la cámara directo a la cabeza del enemigo
                pcall(function()
                    camera:lookAt(camera.CFrame.Position, current_target.Position)
                end)
                
                -- Hacemos el click
                task.wait(0.01)
                pcall(mouse1click)
                
                -- Devolvemos la cámara a donde estaba
                task.wait(0.01)
                pcall(function()
                    camera.CFrame = old_cframe
                end)
            end
        end
    end
end)

-- ── 3. Car Boost (GC + Física) ──
local car_keys = {
    "Speed", "MaxSpeed", "DriveSpeed", "TopSpeed", "VehicleSpeed", 
    "Torque", "Acceleration", "Throttle", "Power", "EnginePower"
}
local car_cache = nil

-- Loop para escanear el GC (como el que te funcionaba)
task.spawn(function()
    while true do
        task.wait(5)
        if UI.GetValue("ulv_car_boost") then
            local ok, c = pcall(getgc, car_keys)
            if ok then car_cache = c end
        end
    end
end)

-- Loop de física (para el empuje real)
run.Heartbeat:Connect(function()
    if not UI.GetValue("ulv_car_boost") then return end
    
    local target_speed = UI.GetValue("ulv_car_speed") or 1500
    
    -- 1. Inyección por GC
    if car_cache then
        local v = {}
        for _, k in ipairs(car_keys) do v[k] = target_speed end
        pcall(applygc, car_cache, v)
    end
    
    -- 2. Fuerza física al asiento y al chasis
    local char = LP.Character
    if char then
        local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
        if seat then
            local vehicle = seat:FindFirstAncestorOfClass("Model")
            if vehicle then
                -- Aplica al asiento
                if seat.AssemblyLinearVelocity and seat.AssemblyLinearVelocity.Magnitude > 0.5 then
                    seat.AssemblyLinearVelocity = seat.AssemblyLinearVelocity.Unit * target_speed
                end
                -- Aplica a la parte principal del auto
                if vehicle.PrimaryPart and vehicle.PrimaryPart.AssemblyLinearVelocity then
                    local vel = vehicle.PrimaryPart.AssemblyLinearVelocity
                    if vel.Magnitude > 0.5 then
                        vehicle.PrimaryPart.AssemblyLinearVelocity = vel.Unit * target_speed
                    end
                end
            end
        end
    end
end)
