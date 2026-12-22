local Players = game:GetService("Players")
local root = script.Parent
local Pace = require(root:WaitForChild("Pace"))
local request = root:WaitForChild("Request")
local last = {}

Players.PlayerRemoving:Connect(function(player)
    last[player] = nil
end)

request.OnServerEvent:Connect(function(player, action)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 or humanoid.SeatPart then
        return -- don't interfere with chairs or vehicles
    end
    local now = os.clock()
    local change = Pace.decide(action, humanoid.Sit, now, last[player])
    if not change then return end
    last[player] = now
    if change.speed then
        humanoid.WalkSpeed = change.speed
        humanoid:SetAttribute("PocketPace", change.mode)
    end
    humanoid.Sit = change.sit
end)
