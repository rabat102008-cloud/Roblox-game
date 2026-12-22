local pace = dofile("src/Pace.lua")
local count = 0
local function check(value, label)
    assert(value, label)
    count = count + 1
end
for mode, speed in pairs({Slow = 8, Walk = 16, Run = 24}) do
    local change = pace.decide(mode, true, 1, nil)
    check(change.speed == speed and change.mode == mode, mode)
    check(change.sit == false, "stand to move")
end
check(pace.decide("Sit", false, 1).sit == true, "sit")
check(pace.decide("Sit", true, 1).sit == false, "stand")
check(pace.decide("Sit", false, 1).speed == nil, "preserve current speed")
local denied, reason = pace.decide("Walk", false, 1.24, 1)
check(not denied and reason == "cooldown", "cooldown")
check(pace.decide("Run", false, 1.25, 1).speed == 24, "boundary")
for _, invalid in ipairs({false, {}, 999, "run", "Fly", ""}) do
    local result, why = pace.decide(invalid, false, 1)
    check(not result and why == "unknown", "malformed request")
end
check(not pace.decide(nil, false, 1), "missing action")
print(count .. " checks passed")
