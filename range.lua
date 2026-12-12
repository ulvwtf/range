--[[
    MATCHA · ULV CHEATS
    - Bullet TP: Polling loop para cazar proyectiles.
    - Car Boost: Fuerza física al vehículo.
]]

UI.AddTab("ulv cheats", function(tab)
    local bullet_sec = tab:Section("Combat", "Left")
    bullet_sec:Toggle("ulv_tp", "Bullet TP", true)
    bullet_sec:SliderInt("ulv_tp_fov", "TP FOV", 10, 500, 200)
    bullet_sec:Tip("Teletransporta la bala al enemigo más cercano a la mira")

    local car_sec = tab:Section("Vehicle", "Right")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 3000, 800)
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ── 1. Buscar objetivo (el más cercano al centro de la pantalla) ──
local current_target = nil

task.spawn(function()
    while true do
        task.wait(0.05) -- 20 veces por segundo
        if not UI.GetValue("ulv_tp") then
            current_target = nil
        else
            local fov = UI.GetValue("ulv_tp_fov") or 200
            local closest = nil
            local min_dist = fov
            local center = camera.ViewportSize / 2

            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local head = p.Character:FindFirstChild("Head")
                    if head then
                        local screen_pos, on_screen = WorldToScreen(head.Position)
                        if on_screen then
                            local dist = (Vector2.new(screen_pos.X, screen_pos.Y) - center).Magnitude
                            if dist < min_dist then
                                min_dist = dist
                                closest = head
                            end
                        end
                    end
                end
            end
            current_target = closest
        end
    end
end)

-- ── 2. Interceptar y teletransportar la bala (POLLING) ──
-- Tabla débil para no llenar la memoria con las balas viejas
local known_bullets = setmetatable({}, {__mode = "k"})

task.spawn(function()
    while true do
        task.wait(0.01) -- Revisa el Workspace 100 veces por segundo
        if UI.GetValue("ulv_tp") and current_target then
            -- Buscamos en los hijos directos del Workspace
            for _, part in ipairs(workspace:GetChildren()) do
                if part:IsA("BasePart") and not known_bullets[part] then
                    
                    -- Filtramos basura (personajes, mapa, etc)
                    if part.Size.Magnitude < 5 and part.Name ~= "HumanoidRootPart" and part.Name ~= "Head" then
                        known_bullets[part] = true
                        
                        -- Teleport a la cabeza del target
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

-- ── 3. Car Boost ──
local run = game:GetService("RunService")
run.Heartbeat:Connect(function()
    if not UI.GetValue("ulv_car_boost") then return end
    
    local char = LP.Character
    if char then
        local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
        if seat then
            local vehicle = seat:FindFirstAncestorOfClass("Model")
            if vehicle then
                local base = vehicle.PrimaryPart or vehicle:FindFirstChild("Base") or vehicle:FindFirstChild("Body")
                if base and base.AssemblyLinearVelocity then
                    local vel = base.AssemblyLinearVelocity
                    if vel.Magnitude > 2 then
                        local target_speed = UI.GetValue("ulv_car_speed") or 800
                        base.AssemblyLinearVelocity = vel.Unit * target_speed
                    end
                end
            end
        end
    end
end)
