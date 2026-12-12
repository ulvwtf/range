--[[
    MATCHA · ULV CHEATS (v12 - Inmortal)
    - Cero .Connect. Todo usa task.spawn (no rompe la VM).
    - Car Boost: GC puro (el que te hacía volar).
    - Bullet TP: Teletransporte al enemigo + click forzado.
]]

-- Borramos la pestaña si ya existía por alguna ejecución anterior
pcall(function() UI.RemoveTab("ulv cheats") end)

-- Creamos la pestaña con la UI nativa
UI.AddTab("ulv cheats", function(tab)
    local bullet_sec = tab:Section("Combat", "Left")
    bullet_sec:Toggle("ulv_tp", "TP Kill (Bullet TP)", true)
    bullet_sec:SliderInt("ulv_tp_fov", "TP FOV", 10, 800, 300)
    bullet_sec:Tip("Te TP a la cabeza, dispara y volves")

    local car_sec = tab:Section("Vehicle", "Right")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 5000, 2000)
end)

-- ── 1. Car Boost (El GC que te funcionaba) ──
local car_keys = {
    "Speed", "MaxSpeed", "DriveSpeed", "TopSpeed", "VehicleSpeed", 
    "Torque", "Acceleration", "Throttle", "Power", "EnginePower"
}
local car_cache = nil

task.spawn(function()
    while task.wait(1) do
        if UI.GetValue("ulv_car_boost") then
            local ok, c = pcall(getgc, car_keys)
            if ok then car_cache = c end
        end
    end
end)

task.spawn(function()
    while task.wait(0.1) do
        if UI.GetValue("ulv_car_boost") and car_cache then
            local spd = UI.GetValue("ulv_car_speed") or 2000
            local v = {}
            for _, k in ipairs(car_keys) do v[k] = spd end
            pcall(applygc, car_cache, v)
        end
    end
end)

-- ── 2. Buscar Target (Blindado) ──
local current_target = nil
task.spawn(function()
    while task.wait(0.05) do
        if UI.GetValue("ulv_tp") then
            local fov = UI.GetValue("ulv_tp_fov") or 300
            local closest = nil
            local min_dist = fov
            local camera = workspace.CurrentCamera
            
            if camera and camera.ViewportSize then
                local cx = camera.ViewportSize.X / 2
                local cy = camera.ViewportSize.Y / 2
                
                for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
                    if p ~= game:GetService("Players").LocalPlayer and p.Character then
                        local head = p.Character:FindFirstChild("Head")
                        if head and head.Position then
                            local ok, pos, on_screen = pcall(WorldToScreen, head.Position)
                            if ok and on_screen and pos then
                                local dist = math.sqrt((pos.X - cx)^2 + (pos.Y - cy)^2)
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
        else
            current_target = nil
        end
    end
end)

-- ── 3. TP Kill (Disparo detectado por ismouse1pressed) ──
local firing = false
task.spawn(function()
    while task.wait(0.01) do
        if UI.GetValue("ulv_tp") and current_target and not firing then
            -- Usamos la API nativa de Matcha en vez de InputBegan
            if ismouse1pressed() then
                firing = true
                local lp = game:GetService("Players").LocalPlayer
                local char = lp.Character
                
                if char then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local orig_cframe = hrp.CFrame
                        
                        -- TP a la cabeza del enemigo
                        pcall(function() hrp.CFrame = current_target.CFrame * CFrame.new(0, 0, -3) end)
                        
                        -- Disparamos
                        task.wait(0.05)
                        pcall(mouse1click)
                        task.wait(0.05)
                        
                        -- Volvemos
                        pcall(function() hrp.CFrame = orig_cframe end)
                    end
                end
                task.wait(0.2) -- Cooldown para no crashear por spam
                firing = false
            end
        end
    end
end)
