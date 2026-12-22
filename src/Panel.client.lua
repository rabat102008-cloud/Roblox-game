local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local root = script.Parent
local remote = root:WaitForChild("Request")
local Pace = require(root:WaitForChild("Pace"))

if gui:FindFirstChild("PocketPaceUI") then return end
local screen = Instance.new("ScreenGui")
screen.Name = "PocketPaceUI"
screen.ResetOnSpawn = false
screen.Parent = gui

local ink = Color3.fromRGB(16, 23, 38)
local tile = Color3.fromRGB(40, 53, 75)
local mint = Color3.fromRGB(97, 237, 186)
local white = Color3.fromRGB(244, 248, 255)

local function round(target, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = target
end

local function button(parent, title, x, y, width, height)
    local b = Instance.new("TextButton")
    b.Name = title
    b.Size = UDim2.fromOffset(width, height)
    b.Position = UDim2.fromOffset(x, y)
    b.Text = title
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.BackgroundColor3 = tile
    b.TextColor3 = white
    b.BorderSizePixel = 0
    round(b, 12)
    b.Parent = parent
    return b
end

local dock = Instance.new("Frame")
dock.Name = "Dock"
dock.AnchorPoint = Vector2.new(1, 0.5)
dock.Position = UDim2.new(1, -12, 0.44, 0)
dock.Size = UDim2.fromOffset(230, 180)
dock.BackgroundTransparency = 1
dock.Parent = screen

local toggle = button(dock, "Pace", 154, 132, 76, 46)
toggle.BackgroundColor3 = mint
toggle.TextColor3 = ink

local panel = Instance.new("Frame")
panel.Name = "Actions"
panel.Size = UDim2.fromOffset(230, 124)
panel.BackgroundColor3 = ink
panel.BorderSizePixel = 0
panel.Visible = false
round(panel, 18)
panel.Parent = dock
local slide = TweenService:Create(panel, TweenInfo.new(0.16, Enum.EasingStyle.Quad,
    Enum.EasingDirection.Out), {Position = UDim2.fromOffset(0, 0)})
toggle.Activated:Connect(function()
    panel.Visible = not panel.Visible
    toggle.Text = panel.Visible and "Close" or "Pace"
    slide:Cancel()
    if panel.Visible then
        panel.Position = UDim2.fromOffset(0, 6)
        slide:Play()
    end
end)

local buttons = {}
local humanoid
local nextPress = 0
for i, name in ipairs({"Slow", "Walk", "Run", "Sit"}) do
    local action = name
    local x = 10 + ((i - 1) % 2) * 109
    local y = 10 + math.floor((i - 1) / 2) * 56
    local b = button(panel, action, x, y, 101, 48)
    buttons[action] = b
    b.Activated:Connect(function()
        local now = os.clock()
        if not humanoid or humanoid.Health <= 0 or humanoid.SeatPart or now < nextPress then
            return
        end
        nextPress = now + Pace.cooldown
        remote:FireServer(action)
    end)
end

local function render()
    if not humanoid then return end
    buttons.Sit.Text = humanoid.Sit and "Stand" or "Sit"
    for name, b in pairs(buttons) do
        local selected = (name == "Sit" and humanoid.Sit)
            or (not humanoid.Sit and Pace.speed(name) == humanoid.WalkSpeed)
        b.BackgroundColor3 = selected and mint or tile
        b.TextColor3 = selected and ink or white
    end
    dock.Visible = humanoid.Health > 0 and not humanoid.SeatPart
end

local listeners = {}
local function bind(character)
    local h = character:WaitForChild("Humanoid", 15)
    if not h or player.Character ~= character or h == humanoid then return end
    for _, connection in ipairs(listeners) do connection:Disconnect() end
    listeners = {}
    humanoid = h
    for _, key in ipairs({"Sit", "WalkSpeed", "SeatPart", "Health"}) do
        table.insert(listeners, h:GetPropertyChangedSignal(key):Connect(render))
    end
    render()
end
player.CharacterAdded:Connect(bind)
if player.Character then task.spawn(bind, player.Character) end
