--[[
    MATCHA · ULV CHEATS (SOLO CAR BOOST - GC REAL)
]]

pcall(function() UI.RemoveTab("ulv cheats") end)

UI.AddTab("ulv cheats", function(tab)
    local car_sec = tab:Section("Vehicle", "Left")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 100000, 15000)
    car_sec:Tip("Subilo al palo, acelerá y volá")
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

-- Variables que el RobRush CarClient lee para mover el auto
local car_keys = {
    "Speed", "MaxSpeed", "DriveSpeed", "TopSpeed", "VehicleSpeed", 
    "Torque", "Acceleration", "Throttle", "Power", "EnginePower"
}

local car_cache = nil

-- 1. Escaneamos el GC cada 5 segundos para mantener el cache fresco
task.spawn(function()
    while true do
        task.wait(5)
        if UI.GetValue("ulv_car_boost") then
            local ok, c = pcall(getgc, car_keys)
            if ok then car_cache = c end
        end
    end
end)

-- 2. Aplicamos los valores constantemente para que el juego no los resetee
task.spawn(function()
    while true do
        task.wait(0.1) -- 10 veces por segundo
        if UI.GetValue("ulv_car_boost") and car_cache then
            local spd = UI.GetValue("ulv_car_speed") or 15000
            
            -- Inyectamos la velocidad en el GC
            local v = {}
            for _, k in ipairs(car_keys) do 
                v[k] = spd 
            end
            pcall(applygc, car_cache, v)

            -- Como refuerzo extra, le subimos el límite al asiento físico
            local char = LP.Character
            if char then
                local seat = char:FindFirstChildOfClass("VehicleSeat")
                if seat then
                    pcall(function()
                        seat.MaxSpeed = spd
                        seat.Torque = spd * 10
                    end)
                end
            end
        end
    end
end)
