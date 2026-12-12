--[[
    MATCHA · ULV CHEATS (v6 - FIXED)
    - Car Boost por GC (el que te andaba).
    - Bullet TP con polling (sin errores de Connect).
]]

UI.AddTab("ulv cheats", function(tab)
    local bullet_sec = tab:Section("Combat", "Left")
    bullet_sec:Toggle("ulv_tp", "Bullet TP", true)
    bullet_sec:SliderInt("ulv_tp_fov", "TP FOV", 10, 500, 200)

    local car_sec = tab:Section("Vehicle", "Right")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 50000, 10000)
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local run = game:GetService("RunService")

-- ── 1. Car Boost por GC (El original) ──
local car_keys = {
    "Speed", "MaxSpeed", "DriveSpeed", "TopSpeed", "VehicleSpeed", 
    "Torque", "Acceleration", "Throttle", "Power", "EnginePower"
}
local car_cache, last_scan = nil, 0

task.spawn(function()
    while true do
        task.wait(0.5)
        if UI.GetValue("ulv_car_boost") then
            if tick() - last_scan >= 5 then
                local ok, c = pcall(getgc, car_keys)
                if ok then car_cache, last_scan = c, tick() end
            end
            if car_cache then
                local spd = UI.GetValue("ulv_car_speed") or 10000
                local v = {
                    Speed = spd, MaxSpeed = spd, DriveSpeed = spd, TopSpeed = spd, VehicleSpeed = spd,
                    Torque = spd, Power = spd, EnginePower = spd,
                    Acceleration = spd, Throttle = spd
                }
                pcall(applygc, car_cache, v)
            end
        end
    end
end)

-- ── 2. Bullet TP (Blindado) ──
local current_target = nil

task.spawn(function()
    while true do
        task.wait(0.05)
        if not UI.GetValue("ulv_tp") then
            current_target = nil
        else
            local fov = UI.GetValue("ulv_tp_fov") or 200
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

-- ── 3. Polling de Balas para TP ──
local known_bullets = setmetatable({}, {__mode = "k"})

task.spawn(function()
    while true do
        task.wait(0.03)
        if UI.GetValue("ulv_tp") and current_target then
            local parts = {}
            pcall(function() parts = workspace:GetDescendants() end)
            
            for _, part in ipairs(parts) do
                if part:IsA("BasePart") and not known_bullets[part] then
                    -- Filtra partes del mapa y jugadores
                    if part.Size.Magnitude < 5 and part.Name ~= "HumanoidRootPart" and part.Name ~= "Head" then
                        known_bullets[part] = true
                        pcall(function()
                            part.CFrame = CFrame.new(current_target.Position)
                            part.AssemblyLinearVelocity = Vector3.zero
                        end)
                    end
                end
            end
        end
    end
end)
