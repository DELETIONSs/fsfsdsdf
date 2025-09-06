-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- WindUI
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

-- Add a theme
WindUI:AddTheme({
    Name = "Vision",
    Accent = "#37D037",
    Dialog = "#09090B",
    Outline = "#FFFFFF",
    Text = "#FFFFFF",
    Placeholder = "#09090B",
    Background = "#09090B",
    Button = "#37D037",
    Icon = "#a1a1aa"
})

-- Create the main window
local Window = WindUI:CreateWindow({
    Title = "Style Move Finder",
    Icon = "sword",
    Folder = "MoveEditor",
    Size = UDim2.fromOffset(700, 500),
    Transparent = true,
    Theme = "Vision",
    Resizable = true,
    SideBarWidth = 200
})

-- Get all move names from Moves folder
local MovesFolder = ReplicatedStorage:WaitForChild("Moves")
local allMoveNames = {}
for _, move in pairs(MovesFolder:GetChildren()) do
    table.insert(allMoveNames, move.Name)
end

-- Loop through all styles
local StylesFolder = ReplicatedStorage:WaitForChild("Styles")
for _, style in pairs(StylesFolder:GetChildren()) do
    -- Only include actual styles (folders)
    if style:IsA("Folder") then
        local styleTab = Window:Tab({
            Title = style.Name,
            Icon = "flash"
        })
        
        -- Loop through all children in style
        for _, obj in pairs(style:GetChildren()) do
            -- Only include StringValues (which are moves)
            if obj:IsA("StringValue") then
                styleTab:Dropdown({
                    Title = obj.Name,
                    Options = allMoveNames,
                    Callback = function(selectedMove)
                        obj.Value = selectedMove -- replace the move value
                    end
                })
            end
        end
    end
end

-- Notification
game:GetService("StarterGui"):SetCore("SendNotification",{
    Title = "Style Move Editor",
    Text = "Dropdowns ready for all styles and moves!",
    Icon = "",
    Duration = 5
})
