--[[
    MATCHA · ULV CHEATS (v10 - Fixed)
    - Car Boost: Física pura (exactamente el que te andaba).
    - Bullet TP: Teletransporte de personaje al objetivo (TP Kill).
]]

UI.AddTab("ulv cheats", function(tab)
    local bullet_sec = tab:Section("Combat", "Left")
    bullet_sec:Toggle("ulv_tp", "Bullet TP (TP Kill)", true)
    bullet_sec:SliderInt("ulv_tp_fov", "TP FOV", 10, 800, 300)
    bullet_sec:Tip("Te teletransporta al enemigo, dispara y vuelve")

    local car_sec = tab:Section("Vehicle", "Right")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 5000, 800)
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

-- ── 2. Bullet TP (Teletransporte Real) ──
uis.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        if UI.GetValue("ulv_tp") and current_target then
            local char = LP.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    -- Guardamos la posición original
                    local original_cframe = hrp.CFrame
                    
                    -- Teletransportamos al enemigo (2 studs detrás para no chocar)
                    pcall(function()
                        hrp.CFrame = current_target.CFrame * CFrame.new(0, 0, -2)
                    end)
                    
                    -- Disparamos
                    task.wait(0.05)
                    pcall(mouse1click)
                    
                    -- Volvemos a nuestra posición
                    task.wait(0.05)
                    pcall(function()
                        hrp.CFrame = original_cframe
                    end)
                end
            end
        end
    end
end)

-- ── 3. Car Boost (EXACTAMENTE el que te funcionaba) ──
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
                    -- El mismo umbral de 2 que usábamos cuando andaba
                    if vel.Magnitude > 2 then
                        local target_speed = UI.GetValue("ulv_car_speed") or 800
                        base.AssemblyLinearVelocity = vel.Unit * target_speed
                    end
                end
            end
        end
    end
end)
