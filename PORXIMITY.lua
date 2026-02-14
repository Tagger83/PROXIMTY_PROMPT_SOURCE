pcall(function()
    if getreg and debug and debug.info and task.cancel then
        for _, v in next, getreg() do 
            if type(v) ~= "thread" then continue end 
            local source = debug.info(v, 1, "s") 
            if source and (source:find(".Core.Anti", nil, true) or source:find(".Plugins.Anti_Cheat", nil, true)) then 
                task.cancel(v) 
            end 
        end 
    end

    if filtergc and hookfunction and newcclosure and isfunctionhooked then
        for _, v in next, filtergc("table", {Keys = {"RLocked", "Detected"}}, true) or {} do 
            if type(v) ~= "function" or isfunctionhooked(v) then continue end 
            hookfunction(v, newcclosure(function() coroutine.yield() end)) 
        end
    end
end)

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local Config = {
    AutoInteract = false,
    AlwaysShow = false,
    SpamSpeed = "Hyper" -- Normal, Fast, Hyper
}


local CurrentPrompt = nil
local OriginalSettings = {}

local function RestorePrompt(prompt)
    if OriginalSettings[prompt] then
        prompt.HoldDuration = OriginalSettings[prompt].HoldDuration
        prompt.RequiresLineOfSight = OriginalSettings[prompt].RequiresLineOfSight
        prompt.MaxActivationDistance = OriginalSettings[prompt].MaxActivationDistance
        OriginalSettings[prompt] = nil
    end
end

local function EnhancePrompt(prompt)
    if not OriginalSettings[prompt] then
        OriginalSettings[prompt] = {
            HoldDuration = prompt.HoldDuration,
            RequiresLineOfSight = prompt.RequiresLineOfSight,
            MaxActivationDistance = prompt.MaxActivationDistance
        }
    end
    prompt.HoldDuration = 0
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = 10000 -- Safe large number (math.huge causes errors)
end

local function Interact()
    if not CurrentPrompt or not CurrentPrompt.Parent then return end
    
    if fireproximityprompt then
        fireproximityprompt(CurrentPrompt)
        return
    end

    -- METHOD 2: VIRTUAL INPUT (Fallback)
    -- Trigger multiple times for speed
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end

task.spawn(function()
    while true do
        if Config.AutoInteract and CurrentPrompt and CurrentPrompt.Enabled then
            Interact()
            -- Safe speed: Prevents crash while remaining very fast (approx 60-100 times/sec)
            task.wait(0.01) 
        else
            task.wait(0.1)
        end
    end
end)

ProximityPromptService.PromptShown:Connect(function(prompt)
    if CurrentPrompt and Config.AlwaysShow then
        RestorePrompt(CurrentPrompt)
    end
    
    CurrentPrompt = prompt
    
    prompt.HoldDuration = 0 
    
    if Config.AlwaysShow then
        EnhancePrompt(prompt)
    end
end)

ProximityPromptService.PromptHidden:Connect(function(prompt)
    if CurrentPrompt == prompt then
        if Config.AlwaysShow then
            RestorePrompt(prompt)
        end
        CurrentPrompt = nil
    end
end)

local function CreateUI()

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "WH01AM_Proximity_Glass"
    ScreenGui.ResetOnSpawn = false
    if gethui then ScreenGui.Parent = gethui() else ScreenGui.Parent = CoreGui end

    local Main = Instance.new("Frame")
    Main.Name = "MainFrame"
    Main.Size = UDim2.new(0, 280, 0, 240) -- Similar size
    Main.Position = UDim2.new(0.5, -140, 0.5, -120)
    Main.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Main.BackgroundTransparency = 0.3 -- Dark tint
    Main.BorderSizePixel = 0
    Main.Active = true
    Main.Draggable = true
    Main.Parent = ScreenGui

  local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 16)
    UICorner.Parent = Main

    -- Custom Background Image U CAN USE ANY IMAGE YOU WANT
    local BGImage = Instance.new("ImageLabel")
    BGImage.Name = "GlassBG"
    BGImage.Size = UDim2.new(1, 0, 1, 0)
    BGImage.BackgroundTransparency = 1
    BGImage.Image = "rbxassetid://108458500083995"
    BGImage.ImageTransparency = 0.2
    BGImage.ScaleType = Enum.ScaleType.Crop
    BGImage.ZIndex = 0
    BGImage.Parent = Main
    
    local BGCorner = Instance.new("UICorner")
    BGCorner.CornerRadius = UDim.new(0, 16)
    BGCorner.Parent = BGImage
    
    local Overlay = Instance.new("Frame")
    Overlay.Size = UDim2.new(1, 0, 1, 0)
    Overlay.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
    Overlay.BackgroundTransparency = 0.4
    Overlay.ZIndex = 1
    Overlay.Parent = Main
    local OverlayCorner = Instance.new("UICorner")
    OverlayCorner.CornerRadius = UDim.new(0, 16)
    OverlayCorner.Parent = Overlay

    local UIStroke = Instance.new("UIStroke")
    UIStroke.Parent = Main
    UIStroke.Color = Color3.fromRGB(255, 255, 255)
    UIStroke.Transparency = 0.8
    UIStroke.Thickness = 1

    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, -30, 1, -30)
    Container.Position = UDim2.new(0, 15, 0, 15)
    Container.BackgroundTransparency = 1
    Container.ZIndex = 2
    Container.Parent = Main

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 30)
    Title.BackgroundTransparency = 1
    Title.Text = "PROXIMITY <font color='#ff5555'>PROMPT</font>"
    Title.RichText = true
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 18
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = Container

    local Status = Instance.new("TextLabel")
    Status.Size = UDim2.new(1, 0, 0, 20)
    Status.Position = UDim2.new(0, 0, 0, 30)
    Status.BackgroundTransparency = 1
    Status.Text = "Target: None"
    Status.TextColor3 = Color3.fromRGB(200, 200, 200)
    Status.Font = Enum.Font.Gotham
    Status.TextSize = 12
    Status.TextXAlignment = Enum.TextXAlignment.Left
    Status.TextTruncate = Enum.TextTruncate.AtEnd
    Status.Parent = Container

    task.spawn(function()
        while true do
            if CurrentPrompt and CurrentPrompt.Parent then
                Status.Text = "Target: " .. (CurrentPrompt.Name or "Unknown") .. " [" .. math.floor((LocalPlayer.Character.PrimaryPart.Position - CurrentPrompt.Parent:GetPivot().Position).Magnitude) .. "m]"
                Status.TextColor3 = Color3.fromRGB(100, 255, 100)
            else
                Status.Text = "Target: None"
                Status.TextColor3 = Color3.fromRGB(200, 200, 200)
            end
            task.wait(0.2)
        end
    end)

    local function CreateButton(text, yPos, callback)
        local Btn = Instance.new("TextButton")
        Btn.Size = UDim2.new(1, 0, 0, 35)
        Btn.Position = UDim2.new(0, 0, 0, yPos)
        Btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Btn.BackgroundTransparency = 0.9
        Btn.Text = text
        Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        Btn.Font = Enum.Font.GothamMedium
        Btn.TextSize = 14
        Btn.Parent = Container

        local BtnCorner = Instance.new("UICorner")
        BtnCorner.CornerRadius = UDim.new(0, 8)
        BtnCorner.Parent = Btn
        
        local BtnStroke = Instance.new("UIStroke")
        BtnStroke.Parent = Btn
        BtnStroke.Color = Color3.fromRGB(255, 255, 255)
        BtnStroke.Transparency = 0.7
        BtnStroke.Thickness = 1
        
        Btn.MouseEnter:Connect(function()
            TweenService:Create(Btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.8}):Play()
        end)
        Btn.MouseLeave:Connect(function()
            TweenService:Create(Btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.9}):Play()
        end)
        
        Btn.MouseButton1Click:Connect(function()
            local newState = callback(Btn) -- Pass button instance
            if newState then
                TweenService:Create(BtnStroke, TweenInfo.new(0.3), {Color = Color3.fromRGB(100, 255, 100), Transparency = 0}):Play()
                Btn.TextColor3 = Color3.fromRGB(100, 255, 100)
            else
                TweenService:Create(BtnStroke, TweenInfo.new(0.3), {Color = Color3.fromRGB(255, 255, 255), Transparency = 0.7}):Play()
                Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end)
        
        return Btn
    end

    CreateButton("AUTO SPAM: OFF", 70, function(self)
        Config.AutoInteract = not Config.AutoInteract
        self.Text = Config.AutoInteract and "AUTO SPAM: ON ⚡" or "AUTO SPAM: OFF"
        return Config.AutoInteract
    end)

    CreateButton("ALWAYS SHOW: OFF", 115, function(self)
        Config.AlwaysShow = not Config.AlwaysShow
        
        if CurrentPrompt then
            if Config.AlwaysShow then EnhancePrompt(CurrentPrompt) else RestorePrompt(CurrentPrompt) end
        end
        
        self.Text = Config.AlwaysShow and "ALWAYS SHOW: ON 👁️" or "ALWAYS SHOW: OFF"
        return Config.AlwaysShow
    end)

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -30, 0, 0)
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Text = "×"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
    CloseBtn.Font = Enum.Font.Gotham
    CloseBtn.TextSize = 24
    CloseBtn.Parent = Main
    CloseBtn.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
        Config.AutoInteract = false
    end)
    
    local Credit = Instance.new("TextLabel")
    Credit.Size = UDim2.new(1, 0, 0, 20)
    Credit.Position = UDim2.new(0, 0, 1, -20)
    Credit.BackgroundTransparency = 1
    Credit.Text = "WH01AM / LLJ🕊️"
    Credit.TextColor3 = Color3.fromRGB(150, 150, 150)
    Credit.Font = Enum.Font.Code
    Credit.TextSize = 10
    Credit.Parent = Container
end

CreateUI()
