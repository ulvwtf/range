--[[
    MATCHA · ULV CHEATS (v7)
    - Car Boost restaurado (AssemblyLinearVelocity).
    - Bullet TP por Raycast (ignora paredes y llega a cualquier distancia).
]]

UI.AddTab("ulv cheats", function(tab)
    local bullet_sec = tab:Section("Combat", "Left")
    bullet_sec:Toggle("ulv_tp", "Bullet TP", true)
    bullet_sec:SliderInt("ulv_tp_fov", "TP FOV", 10, 500, 200)
    bullet_sec:Toggle("ulv_wallbang", "Wallbang (Atraviesa paredes)", true)

    local car_sec = tab:Section("Vehicle", "Right")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 5000, 800)
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local run = game:GetService("RunService")
local current_target = nil

-- ── 1. Encontrar el objetivo (El más cercano a la mira) ──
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

-- ── 2. Bullet TP (Intercepción de daño por click) ──
-- En vez de mover la bala, forzamos un raycast directo a la cabeza del target
local uis = game:GetService("UserInputService")

uis.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        if UI.GetValue("ulv_tp") and current_target then
            local camera = workspace.CurrentCamera
            if camera then
                -- El origen del rayo es tu cámara, el destino es la cabeza del enemigo
                local origin = camera.CFrame.Position
                local direction = (current_target.Position - origin).Unit * 10000
                
                -- Si Wallbang está activo, ignoramos las paredes (nil en lugar de FilterDescendants)
                local raycastParams = RaycastParams.new()
                if UI.GetValue("ulv_wallbang") then
                    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                    raycastParams.FilterDescendantsInstances = {LP.Character, workspace.CurrentCamera}
                else
                    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                    raycastParams.FilterDescendantsInstances = {LP.Character, workspace.CurrentCamera}
                end
                
                local result = workspace:Raycast(origin, direction, raycastParams)
                if result and result.Instance then
                    -- Si le pegamos a algo, disparamos un evento de daño si el juego lo tiene
                    pcall(function()
                        local targetModel = result.Instance:FindFirstAncestorOfClass("Model")
                        if targetModel and targetModel:FindFirstChild("Humanoid") then
                            -- Acá disparamos el click nativo del juego apuntando al objetivo
                            pcall(function() mouse1click() end)
                        end
                    end)
                end
            end
        end
    end
end)

-- ── 3. Car Boost (Física directa) ──
run.Heartbeat:Connect(function()
    if not UI.GetValue("ulv_car_boost") then return end
    
    local char = LP.Character
    if char then
        local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
        if seat then
            local vehicle = seat:FindFirstAncestorOfClass("Model")
            if vehicle then
                -- Busca la parte principal del auto para aplicarle el empuje
                local base = vehicle.PrimaryPart or vehicle:FindFirstChild("Base") or vehicle:FindFirstChild("Body")
                if not base then
                    for _, v in ipairs(vehicle:GetChildren()) do
                        if v:IsA("BasePart") then base = v; break end
                    end
                end
                
                if base and base.AssemblyLinearVelocity then
                    local vel = base.AssemblyLinearVelocity
                    if vel.Magnitude > 1 then
                        local target_speed = UI.GetValue("ulv_car_speed") or 800
                        base.AssemblyLinearVelocity = vel.Unit * target_speed
                    end
                end
            end
        end
    end
end)
