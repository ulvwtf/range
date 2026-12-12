--[[
    MATCHA · ULV CHEATS (v11 - La última)
    - Car Boost: getgc agresivo (el que andaba en la v1).
    - TP Kill: CFrame del Humanoid + Snap de Cámara + click.
]]

UI.AddTab("ulv cheats", function(tab)
    local bullet_sec = tab:Section("Combat", "Left")
    bullet_sec:Toggle("ulv_tp", "TP Kill", true)
    bullet_sec:SliderInt("ulv_tp_fov", "TP FOV", 10, 800, 300)

    local car_sec = tab:Section("Vehicle", "Right")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 5000, 1500)
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local uis = game:GetService("UserInputService")
local current_target = nil

-- ── 1. Car Boost (GC puro y duro) ──
local car_keys = {"Speed", "MaxSpeed", "Torque", "Acceleration", "Throttle", "Power", "DriveSpeed"}
local car_cache = nil

task.spawn(function()
    while true do
        task.wait(1)
        if UI.GetValue("ulv_car_boost") then
            -- Escaneo constante para que el anti-cheat no lo revierta
            local ok, c = pcall(getgc, car_keys)
            if ok then car_cache = c end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if UI.GetValue("ulv_car_boost") and car_cache then
            local spd = UI.GetValue("ulv_car_speed") or 1500
            local v = {}
            for _, k in ipairs(car_keys) do v[k] = spd end
            pcall(applygc, car_cache, v)
        end
    end
end)

-- ── 2. Buscar Target ──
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

-- ── 3. TP Kill (Teletransporte + Disparo) ──
uis.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        if UI.GetValue("ulv_tp") and current_target then
            local char = LP.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local camera = workspace.CurrentCamera
                
                if hrp and camera then
                    local old_cframe = hrp.CFrame
                    local old_cam = camera.CFrame
                    
                    -- TP al enemigo
                    pcall(function() hrp.CFrame = current_target.CFrame * CFrame.new(0, 0, -3) end)
                    -- Cámara al enemigo
                    pcall(function() camera:lookAt(camera.CFrame.Position, current_target.Position) end)
                    
                    task.wait(0.05)
                    pcall(mouse1click)
                    task.wait(0.05)
                    
                    -- Volver
                    pcall(function() hrp.CFrame = old_cframe end)
                    pcall(function() camera.CFrame = old_cam end)
                end
            end
        end
    end
end)
