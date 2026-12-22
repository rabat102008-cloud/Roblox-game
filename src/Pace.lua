-- No Roblox dependencies. Keep the decision logic testable outside Studio.
local Pace = {}
local speeds = {Slow = 8, Walk = 16, Run = 24}
Pace.cooldown = 0.25

function Pace.speed(mode)
    return speeds[mode]
end

function Pace.decide(action, seated, now, last)
    if type(action) ~= "string" or (not speeds[action] and action ~= "Sit") then
        return nil, "unknown"
    end
    if last and now - last < Pace.cooldown then
        return nil, "cooldown"
    end
    if action == "Sit" then
        return {sit = not seated}
    end
    return {speed = speeds[action], mode = action, sit = false}
end

return Pace
