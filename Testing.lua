--// Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local SoundService = game:GetService("SoundService")

--// References
local plr = Players.LocalPlayer
local Char = plr.Character or plr.CharacterAdded:Wait()
local Main = plr.PlayerGui.Interface.Battle.Main
local status = plr.Status
local Brawler = ReplicatedStorage.Styles.Brawler
local Moves = ReplicatedStorage.Moves
local Sounds = ReplicatedStorage.Sounds

local plr = game.Players.LocalPlayer
local pgui = plr.PlayerGui
local interf = pgui.Interface
local bt = interf.Battle
local main = bt.Main
local moves = game.ReplicatedStorage.Moves
local styles = game.ReplicatedStorage.Styles
local plr = game.Players.LocalPlayer
local brawler = styles.Brawler
local rush = styles.Rush
local beast = styles.Beast
local status = plr.Status
local menu = pgui.MenuUI.Menu 
local abil = menu.Abilities.Frame.Frame.Frame
local abilFolder = game.ReplicatedStorage.Abilities.Brawler

--// Utility Functions
local function IfNotThere(name, classType, parent)
	parent = parent or Brawler
	local obj = parent:FindFirstChild(name)
	if not obj then
		obj = Instance.new(classType)
		obj.Name = name
		obj.Parent = parent
	end
	return obj
end
local function sendNotification(text, color)
	if not color then color = Color3.new(1, 1, 1) end
	pgui.Notify.Awards.ChildAdded:Once(function(c)
		if c.Text == text then
			c.TextColor3 = color
			coroutine.wrap(function()
				local con;
				con = game:GetService("RunService").RenderStepped:Connect(function()
					if not c then
						con:Disconnect()
						return
					end
					c.TextColor3 = color
				end)()
			end)()
		end
	end)
	pgui["नोटिफ"]:Fire(text)
end
local function add_forcefield(duration)
	local invun = ReplicatedStorage.Invulnerable:Clone()
	invun.Parent = plr.Status
	if duration then
		spawn(function()
			task.wait(duration)
			invun:Destroy()
		end)
	end
	return invun
end

local function play_ingamesound(sfxname)
	local soundData = Sounds:FindFirstChild(sfxname)
	if not soundData then return end
	local sfx = Instance.new("Sound")
	sfx.SoundId = soundData.Value

	-- copy properties
	for _, prop in pairs(soundData:GetChildren()) do
		if sfx[prop.Name] ~= nil then
			sfx[prop.Name] = prop.Value
		end
	end

	SoundService:PlayLocalSound(sfx)
	task.delay(15, function() sfx:Destroy() end)
end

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
			[4] = Vector3.new(0.854888916015625, -0.499908447265625, -3.08367919921875)
		})
	end

	ReplicatedStorage.Events.ME:FireServer(unpack(args))
end

local function SetHeat(hexColor)
	local color = Color3.fromRGB(
		tonumber("0x"..hexColor:sub(2,3)),
		tonumber("0x"..hexColor:sub(4,5)),
		tonumber("0x"..hexColor:sub(6,7))
	)
	Brawler.Color.Value = color
end

local function updateHeatEffects()
	if status.Style.Value ~= "Brawler" then return end

	local DragonSequence = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Brawler.Color.Value),
		ColorSequenceKeypoint.new(1, Brawler.Color.Value)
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
	char.HumanoidRootPart.Sparks.Color = DragonSequence
	if not char.HumanoidRootPart.TimeFor.Enabled then
		char.HumanoidRootPart.TimeFor.Color = DragonSequence
	end

	local aura = char.UpperTorso["r2f_aura_burst"]
	aura.Lines1.Color = DragonSequence
	aura.Lines2.Color = DragonSequence
	aura.Flare.Color = DragonSequence
	aura.Lines1.Enabled = heat >= 100
	aura.Flare.Enabled = heat >= 100
	aura.Smoke.Color = DragonSequence
	char.UpperTorso.Evading.Color = DragonSequence
end

local function FillHeat()
	for i = 1, 6 do
		ReplicatedStorage.Events.ME:FireServer({
			[1] = "heat",
			[2] = Moves.Taunt
		})
	end
end

--// Connections
RunService.RenderStepped:Connect(updateHeatEffects)

Char.ChildAdded:Connect(function(v)
	if v.Name == "Grabbing" then
		while v.Parent == Char do
			if status.Heat.Value ~= 100 then
				FillHeat()
			end
			task.wait(0.1)
		end
	end
end)

Char.DescendantAdded:Connect(function(v)
	if v.ClassName:find("Trail") then
		local highlight = Instance.new("Highlight", Char.RightHand)
		local fadeout = TweenService:Create(highlight, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {FillTransparency = 1})

		local styleColor = ReplicatedStorage.Styles:FindFirstChild(status.Style.Value).Color
		highlight.FillColor = styleColor.Value
		highlight.Adornee = v.Parent
		highlight.OutlineTransparency = 1
		highlight.FillTransparency = 1
		TweenService:Create(highlight, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {FillTransparency = 0.2}):Play()

		fadeout.Completed:Once(function() highlight:Destroy() end)
		v.Destroying:Once(function() fadeout:Play() end)
	end
end)

--// Heat loop
local Activated = true
spawn(function()
	while Activated do
		task.wait(0)
		FillHeat()
	end
end)

--// Helper to set all style values in one table
local function SetStyleValues(valuesTable)
	for key, data in pairs(valuesTable) do
		local classType, value
		if type(data) == "table" then
			classType, value = data[1], data[2]
		else
			classType, value = "StringValue", data
		end
		local obj = IfNotThere(key, classType)
		obj.Value = value
	end
end

--// Parker Style Setup
SetStyleValues({
	-- Visual
	VisualName = "Insane",

	-- Rushes
	Rush1 = "龍Attack1",
	Rush2 = "龍Attack2",
	Rush3 = "龍Attack3",
	Rush4 = "龍Attack4",

	-- Strikes
	Strike1 = "龍Strike1",
	Strike2 = "RStrike2",
	Strike3 = "龍Strike3",
	Strike4 = "BTStrike2",

	-- Grabs/Throws
	Grab = "GGrab",
	HThrow = "T_FinishingHold4",
	Throw = "T_龍GParry",

	-- Extras
	StanceStrike = "T_龍GParry",
	NoBonus = "龍Stomp",
	Fallen = "龍Stomp",

	-- Heat Actions
	H_TwoHandeds = "H_SelfDestruct",
	H_RunningFallen = "H_FinishingBlow",
	H_FallenDown = "H_Beatdown",
	H_Fallen = "H_FinishingBlow",
	H_GrabStanding2 = "H_Swing",

	-- Numeric Example
	ComboSpeed = {"NumberValue", 10}
})

-- Set initial heat color
local plr = game:GetService("Players").LocalPlayer
local pgui = plr.PlayerGui
local interf = pgui.Interface

local cframe = plr.Character.LowerTorso.CFrame
---Badge 
pgui.Interface.Battle.Main.GUY.GUY.Image = "rbxassetid://128423692735250"
----------------Tab names
menu.Abilities.Frame.Frame.Frame.Tabs.Tabs.Brawler.Filled.Title.Text = "Insanity"
SetHeat("#cc0000")

-- ADDONS

v.Value = 'H_KnockoutFront'
v.Name = "H_StunnedFront"
if game.ReplicatedStorage.Moves["é¾TigerDrop"]:FindFirstChild("Anim") then
v = game.ReplicatedStorage.Moves["é¾TigerDrop"]["Anim"]
else
v = Instance.new("Animation", game.ReplicatedStorage.Moves["é¾TigerDrop"])
end
-- HEAT MOVE REPLACEMENTS

local Player = game.Players.LocalPlayer
local Rep = game.ReplicatedStorage
local Char = Player.Character
local Main = Player.PlayerGui.Interface.Battle.Main

Main.HeatMove.TextLabel:GetPropertyChangedSignal("Text"):Connect(function()
    if Main.HeatMove.TextLabel.Text == "Essence Of Face Twisting" then
        Main.HeatMove.TextLabel.Text = Rep.Moves.H_GUltimateEssence.MoveName.Value
        local Anim = Char.Humanoid:LoadAnimation(Rep.Moves.H_GUltimateEssence.Anim)
        Anim.Priority = Enum.AnimationPriority.Action4
        Anim:AdjustSpeed(0.9)
        Anim:Play()
        play_ingamesound("Ignite")
        task.wait(0.4)
        play_ingamesound("TigerSwing")
        task.wait(0.6)
        play_ingamesound("MassiveSlap")
        task.wait(0.3)
        Anim:Destroy()
    end
end)

local Player = game.Players.LocalPlayer
local Rep = game.ReplicatedStorage
local Char = Player.Character
local Main = Player.PlayerGui.Interface.Battle.Main

Main.HeatMove.TextLabel:GetPropertyChangedSignal("Text"):Connect(function()
    if Main.HeatMove.TextLabel.Text == "Essence Fisticuffs" then
        Main.HeatMove.TextLabel.Text = "Essence Of Insane Slapping"
        local Anim = Char.Humanoid:LoadAnimation(Rep.Moves.H_SumoSlap.Anim)
        Anim.Priority = Enum.AnimationPriority.Action4
        Anim:AdjustSpeed(0.9)
        Anim:Play()
        play_ingamesound("TigerDrop")
        play_ingamesound("MassiveSlap")
        task.wait(0.55)
		play_ingamesound("TigerDrop")
        play_ingamesound("MassiveSlap")
        task.wait(0.45)
		play_ingamesound("TigerDrop")
        play_ingamesound("MassiveSlap")
        task.wait(0.9)
		play_ingamesound("TigerDrop")
        play_ingamesound("MassiveSlap")
        Anim:Destroy()
    end
end)