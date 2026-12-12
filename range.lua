--[[
    MATCHA · ULV CHEATS (Car Boost Original)
    - El que te andaba petadísimo.
    - AssemblyLinearVelocity a la PrimaryPart/Base del auto.
]]

pcall(function() UI.RemoveTab("ulv cheats") end)

UI.AddTab("ulv cheats", function(tab)
    local car_sec = tab:Section("Vehicle", "Left")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 3000, 800)
    car_sec:Tip("Subí el slider, acelerá con W y volá")
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

task.spawn(function()
    while true do
        task.wait(0.1) -- Revisa 10 veces por segundo
        
        if UI.GetValue("ulv_car_boost") then
            local char = LP.Character
            if char then
                local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
                if seat then
                    local vehicle = seat:FindFirstAncestorOfClass("Model")
                    if vehicle then
                        local base = vehicle.PrimaryPart or vehicle:FindFirstChild("Base") or vehicle:FindFirstChild("Body")
                        if base and base.AssemblyLinearVelocity then
                            local vel = base.AssemblyLinearVelocity
                            -- El umbral mágico de 2 studs que fue el que te anduvo
                            if vel.Magnitude > 2 then
                                local target_speed = UI.GetValue("ulv_car_speed") or 800
                                base.AssemblyLinearVelocity = vel.Unit * target_speed
                            end
                        end
                    end
                end
            end
        end
    end
end)
