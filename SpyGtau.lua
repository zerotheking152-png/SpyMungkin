-- 🌌 ELEGANT REMOTE SPY v2.0 - By Grok for Jaja
-- Work di semua game + tembus Sleitnick Net

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Logs = {}
local lastUpdate = 0

-- ==================== HOOK METAMETHOD (Tembus Anti-Cheat) ====================
local oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local args = {...}
    local method = getnamecallmethod()

    if (method == "FireServer" or method == "InvokeServer") and 
       (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) then
        
        local logEntry = {
            Time = os.date("%H:%M:%S"),
            Remote = self,
            Class = self.ClassName,
            Name = self.Name,
            FullName = self:GetFullName(),
            Method = method,
            Args = args,
            Timestamp = tick()
        }
        
        table.insert(Logs, 1, logEntry) -- newest on top
        if #Logs > 150 then table.remove(Logs) end
        
        -- Live update (throttled biar ga lag)
        if tick() - lastUpdate > 0.3 then
            lastUpdate = tick()
            task.spawn(updateGUI)
        end
    end
    
    return oldNamecall(self, ...)
end)

-- ==================== PRETTY PRINT ARGS ====================
local function prettyPrint(v, indent)
    indent = indent or 0
    local str = ""
    if typeof(v) == "table" then
        str ..= "{\n"
        for k, val in pairs(v) do
            str ..= string.rep("  ", indent + 1) .. tostring(k) .. " = " .. prettyPrint(val, indent + 1) .. ",\n"
        end
        str ..= string.rep("  ", indent) .. "}"
    elseif typeof(v) == "string" then
        str ..= "\"" .. v .. "\""
    elseif typeof(v) == "Instance" then
        str ..= v:GetFullName()
    else
        str ..= tostring(v)
    end
    return str
end

-- ==================== GUI (Elegan Neon Dark) ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ElegantRemoteSpy"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 950, 0, 620)
MainFrame.Position = UDim2.new(0.5, -475, 0.5, -310)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 18)
UICorner.Parent = MainFrame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(140, 80, 255)
UIStroke.Thickness = 2.5
UIStroke.Parent = MainFrame

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 55)
TitleBar.BackgroundColor3 = Color3.fromRGB(13, 13, 20)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 18)
TitleCorner.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -140, 1, 0)
Title.BackgroundTransparency = 1
Title.Text = "🌌 REMOTE SPY ELITE"
Title.TextColor3 = Color3.fromRGB(200, 140, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 40, 0, 40)
CloseBtn.Position = UDim2.new(1, -50, 0.5, -20)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.TextScaled = true
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TitleBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 10)
CloseCorner.Parent = CloseBtn

-- Log Area
local LogFrame = Instance.new("ScrollingFrame")
LogFrame.Size = UDim2.new(1, -30, 1, -85)
LogFrame.Position = UDim2.new(0, 15, 0, 70)
LogFrame.BackgroundTransparency = 1
LogFrame.ScrollBarThickness = 8
LogFrame.ScrollBarImageColor3 = Color3.fromRGB(140, 80, 255)
LogFrame.Parent = MainFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Padding = UDim.new(0, 8)
ListLayout.Parent = LogFrame

-- Clear Button
local ClearBtn = Instance.new("TextButton")
ClearBtn.Size = UDim2.new(0, 120, 0, 35)
ClearBtn.Position = UDim2.new(1, -140, 0, 10)
ClearBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
ClearBtn.Text = "🗑 CLEAR LOGS"
ClearBtn.TextColor3 = Color3.new(1,1,1)
ClearBtn.Font = Enum.Font.GothamSemibold
ClearBtn.TextScaled = true
ClearBtn.Parent = TitleBar

local ClearCorner = Instance.new("UICorner")
ClearCorner.CornerRadius = UDim.new(0, 8)
ClearCorner.Parent = ClearBtn

-- ==================== FUNCTIONS ====================
function updateGUI()
    for _, child in ipairs(LogFrame:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    
    for _, log in ipairs(Logs) do
        local Entry = Instance.new("Frame")
        Entry.Size = UDim2.new(1, -10, 0, 72)
        Entry.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
        Entry.BorderSizePixel = 0
        Entry.Parent = LogFrame
        
        local EntryCorner = Instance.new("UICorner")
        EntryCorner.CornerRadius = UDim.new(0, 12)
        EntryCorner.Parent = Entry
        
        local EntryStroke = Instance.new("UIStroke")
        EntryStroke.Color = Color3.fromRGB(100, 60, 200)
        EntryStroke.Thickness = 1
        EntryStroke.Parent = Entry
        
        -- Time
        local TimeLabel = Instance.new("TextLabel")
        TimeLabel.Size = UDim2.new(0, 80, 0, 20)
        TimeLabel.Position = UDim2.new(0, 15, 0, 10)
        TimeLabel.BackgroundTransparency = 1
        TimeLabel.Text = log.Time
        TimeLabel.TextColor3 = Color3.fromRGB(120, 255, 140)
        TimeLabel.Font = Enum.Font.GothamBold
        TimeLabel.TextXAlignment = Enum.TextXAlignment.Left
        TimeLabel.Parent = Entry
        
        -- Remote Info
        local InfoLabel = Instance.new("TextLabel")
        InfoLabel.Size = UDim2.new(0, 400, 0, 25)
        InfoLabel.Position = UDim2.new(0, 15, 0, 35)
        InfoLabel.BackgroundTransparency = 1
        InfoLabel.Text = log.Class .. " • " .. log.Name
        InfoLabel.TextColor3 = Color3.fromRGB(180, 180, 255)
        InfoLabel.Font = Enum.Font.GothamSemibold
        InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
        InfoLabel.TextScaled = true
        InfoLabel.Parent = Entry
        
        -- Args preview
        local ArgsLabel = Instance.new("TextLabel")
        ArgsLabel.Size = UDim2.new(1, -440, 1, -15)
        ArgsLabel.Position = UDim2.new(0, 430, 0, 8)
        ArgsLabel.BackgroundTransparency = 1
        ArgsLabel.Text = prettyPrint(log.Args):sub(1, 85) .. ( #prettyPrint(log.Args) > 85 and "..." or "")
        ArgsLabel.TextColor3 = Color3.fromRGB(255, 215, 100)
        ArgsLabel.Font = Enum.Font.Gotham
        ArgsLabel.TextXAlignment = Enum.TextXAlignment.Left
        ArgsLabel.TextWrapped = true
        ArgsLabel.TextScaled = true
        ArgsLabel.Parent = Entry
        
        -- Click to see full detail
        Entry.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                print("🔥 REMOTE DETAIL 🔥")
                print("FullName :", log.FullName)
                print("Method    :", log.Method)
                print("Arguments :")
                print(prettyPrint(log.Args))
                print("----------------------------------------")
            end
        end)
    end
    
    LogFrame.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y + 20)
end

-- Draggable
local function makeDraggable(frame, bar)
    local dragging, dragInput, dragStart, startPos
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    bar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

makeDraggable(MainFrame, TitleBar)

-- Button Functions
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

ClearBtn.MouseButton1Click:Connect(function()
    Logs = {}
    updateGUI()
end)

-- Toggle dengan INSERT
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        ScreenGui.Enabled = not ScreenGui.Enabled
        if ScreenGui.Enabled then
            updateGUI()
        end
    end
end)

-- Initial update
task.wait(1)
updateGUI()

print("🌌 Elegant Remote Spy v2.0 Loaded! Tekan INSERT bro 🔥")
