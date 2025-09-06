-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local plr = Players.LocalPlayer
local Char = plr.Character or plr.CharacterAdded:Wait()
local Main = plr.PlayerGui.Interface.Battle.Main
local status = plr.Status
local Moves = ReplicatedStorage:WaitForChild("Moves")
local StylesFolder = ReplicatedStorage:WaitForChild("Styles")
local Sounds = ReplicatedStorage:WaitForChild("Sounds")

-- Load Rayfield
local Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/UI-Interface/CustomFIeld/main/RayField.lua'))()

-- Create main window
local Window = Rayfield:CreateWindow({
    Name = "Move Replacement",
    LoadingTitle = "Loading...",
    LoadingSubtitle = "by YourName",
    Theme = "Light",
    ConfigurationSaving = {Enabled = true, FolderName = "MoveReplacer", FileName = "Config"},
    KeySystem = false
})

-- Utility: Play sounds
local function play_ingamesound(sfxname)
    local soundData = Sounds:FindFirstChild(sfxname)
    if not soundData then return end
    local sfx = Instance.new("Sound")
    sfx.SoundId = soundData.Value
    SoundService:PlayLocalSound(sfx)
    task.delay(10, function() sfx:Destroy() end)
end

-- Keep all old logic
local function UseHeatAction(HeatAction, Style, Bots)
    local args = {
        [1] = {
            [1] = "heatmove",
            [2] = Moves[HeatAction],
            [3] = {},
            [4] = Char.HumanoidRootPart.CFrame,
            [5] = Style
        }
    }
    for _, bot in pairs(Bots) do
        table.insert(args[1][3], {
            [1] = bot,
            [2] = 10.49982091806829,
            [3] = false,
            [4] = Vector3.new(0.85488, -0.4999, -3.0836)
        })
    end
    ReplicatedStorage.Events.ME:FireServer(unpack(args))
end

-- Update heat effects
local function updateHeatEffects()
    if status.Style.Value ~= "Brawler" then return end
    local DragonSequence = ColorSequence.new{
        ColorSequenceKeypoint.new(0, ReplicatedStorage.Styles.Brawler.Color.Value),
        ColorSequenceKeypoint.new(1, ReplicatedStorage.Styles.Brawler.Color.Value)
    }
    local char = Char
    local heat = status.Heat.Value
    local rateMain = heat >= 100 and 115 or heat >= 75 and 85 or 80
    local rateSecondary = heat >= 100 and 90 or heat >= 75 and 80 or 70
    local lineRate = heat >= 100 and 60 or heat >= 75 and 40 or 20
    char.HumanoidRootPart.Fire_Main.Color = DragonSequence
    char.HumanoidRootPart.Fire_Main.Rate = rateMain
    char.HumanoidRootPart.Fire_Secondary.Color = DragonSequence
    char.HumanoidRootPart.Fire_Secondary.Rate = rateSecondary
    char.HumanoidRootPart.Lines1.Color = DragonSequence
    char.HumanoidRootPart.Lines1.Rate = lineRate
    char.HumanoidRootPart.Lines2.Color = DragonSequence
    char.HumanoidRootPart.Lines2.Rate = lineRate
end

RunService.RenderStepped:Connect(updateHeatEffects)

-- Create Rayfield UI tabs for each style
for _, style in ipairs(StylesFolder:GetChildren()) do
    if style:IsA("Folder") then
        local Tab = Window:CreateTab(style.Name, 4483362458)
        local Section = Tab:CreateSection("Move Replacements")

        -- For each move in the style, create a textbox input
        for _, moveObj in ipairs(style:GetChildren()) do
            if moveObj:IsA("StringValue") then
                Tab:CreateInput({
                    Name = moveObj.Name,
                    PlaceholderText = moveObj.Value,
                    RemoveTextAfterFocusLost = false,
                    Callback = function(text)
                        moveObj.Value = text -- Updates the move in ReplicatedStorage
                        print("Updated move " .. moveObj.Name .. " to " .. text)
                    end
                })
            end
        end
    end
end

-- Automatically replace heat moves when they are activated
Main.HeatMove.TextLabel:GetPropertyChangedSignal("Text"):Connect(function()
    local currentText = Main.HeatMove.TextLabel.Text
    for _, style in ipairs(StylesFolder:GetChildren()) do
        if style:IsA("Folder") then
            for _, moveObj in ipairs(style:GetChildren()) do
                if moveObj:IsA("StringValue") and moveObj.Value == currentText then
                    local anim = moveObj:FindFirstChild("Anim")
                    if anim then
                        local a = Char.Humanoid:LoadAnimation(anim)
                        a.Priority = Enum.AnimationPriority.Action4
                        a:Play()
                        play_ingamesound("Teleport")
                        task.wait(0.3)
                        play_ingamesound("TigerDrop")
                        task.wait(0.5)
                        a:Destroy()
                    end
                end
            end
        end
    end
end)
