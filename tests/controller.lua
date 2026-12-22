-- Exercise the actual controller against two fake players and a mock event.
local function signal()
    local event = {}
    function event:Connect(fn) self.fire = fn end
    return event
end
local removing = signal()
local request = signal()
local mockRoot = {Pace = dofile("src/Pace.lua"), Request = {OnServerEvent = request}}
function mockRoot:WaitForChild(name) return self[name] end
local time = 1
local env = setmetatable({
    script = {Parent = mockRoot},
    game = {GetService = function(_, name)
        assert(name == "Players")
        return {PlayerRemoving = removing}
    end},
    require = function(module) return module end,
    os = {clock = function() return time end},
}, {__index = _G})
assert(loadfile("src/Controller.server.lua", "t", env))()

local function spawn()
    local humanoid = {WalkSpeed = 16, Health = 100, Sit = false}
    function humanoid:SetAttribute(key, value) self[key] = value end
    local player = {Character = {FindFirstChildOfClass = function(_, class)
        assert(class == "Humanoid")
        return humanoid
    end}}
    return player, humanoid
end
local a, first = spawn()
local b, second = spawn()
request.fire(a, "Run")
assert(first.WalkSpeed == 24 and second.WalkSpeed == 16)
request.fire(a, "Slow")
assert(first.WalkSpeed == 24)
request.fire(b, "Slow")
assert(second.WalkSpeed == 8)
time = 2
first.SeatPart = {}
request.fire(a, "Sit")
assert(not first.Sit)
first.SeatPart = nil
first.Health = 0
request.fire(a, "Walk")
assert(first.WalkSpeed == 24)
first.Health = 100
request.fire(a, 100)
assert(first.WalkSpeed == 24)
request.fire(a, "Sit")
assert(first.Sit and first.WalkSpeed == 24)
removing.fire(a)
request.fire(a, "Walk")
assert(not first.Sit and first.WalkSpeed == 16)
a.Character = nil
request.fire(a, "Run")
print("Controller simulation passed")
