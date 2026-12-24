-- Common HUD, shop and shortcut visuals. Each game can name its optional goal and actions in HudOptions.
local playerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local TweenService = game:GetService("TweenService")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Mining")
local UI = require(shared:WaitForChild("UI"))
local options = require(shared:WaitForChild("HudOptions"))
local hex = Color3.fromHex
local cream = hex("FFF6DC")
local gold = hex("FFCE72")
local mint = hex("84E6B1")
local pine = hex("132F30")

local function round(object, radius)
	local corner = object:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", object)
	corner.CornerRadius = UDim.new(0, radius)
end

local function edge(object, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Transparency = transparency
	stroke.Parent = object
	return stroke
end

local function wash(object, top, bottom)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(top, bottom)
	gradient.Parent = object
	return gradient
end

local function surface(object, color, trim, radius)
	object.BackgroundColor3 = color
	round(object, radius)
	wash(object, Color3.new(1,1,1), hex("C4D7DC"))
	edge(object, trim, 1.4, .32)
end

-- Keep the hit area fixed while the highlight responds to mouse and touch.
local function button(object, trim, rim)
	rim = rim or edge(object, trim, 1.4, .52)
	local idle = rim.Transparency
	local function highlight(alpha)
		TweenService:Create(rim, TweenInfo.new(.13), {Transparency=alpha}):Play()
	end
	object.MouseEnter:Connect(function() highlight(.05) end)
	object.MouseLeave:Connect(function() highlight(idle) end)
	object.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then highlight(0) end
	end)
	object.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then highlight(idle) end
	end)
end

local function readable(label)
	label.TextStrokeColor3 = hex("0B2328")
	label.TextStrokeTransparency = .22
end

local function meter(bar, trim, fill)
	bar.BackgroundColor3 = hex("162D32")
	edge(bar, trim, 1.4, .25)
	-- Tint the live fill so exhaustion and capacity warnings still come through.
	local shine = wash(fill, Color3.new(1,1,1), hex("ABC6CD"))
	shine.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, hex("CEFFEE")),
		ColorSequenceKeypoint.new(.44, Color3.new(1,1,1)),
		ColorSequenceKeypoint.new(.48, hex("E0F8EF")),
		ColorSequenceKeypoint.new(1, hex("ABC6CD")),
	})
end

local function energy(bar)
	meter(bar, mint, bar:WaitForChild("Fill"))
	round(bar, 12)
	round(bar.Fill, 12)
	local label = bar:WaitForChild("EnergyText")
	label.TextColor3 = cream
	label.TextWrapped = false
	readable(label)
	readable(bar:WaitForChild("RecoveryMultiplier"))
	label:WaitForChild("UITextSizeConstraint").MaxTextSize = 14
	for index = 1, 3 do
		local tick = Instance.new("Frame")
		tick.Name = "QuarterMark"
		tick.Position = UDim2.fromScale(index/4, .08)
		tick.Size = UDim2.new(0, 1, .84, 0)
		tick.BackgroundColor3 = pine
		tick.BackgroundTransparency = .66
		tick.BorderSizePixel = 0
		tick.ZIndex = 2
		tick.Parent = bar
	end
end

local wallet = {Cash=gold, Gems=mint, CandyCanes=hex("FFA3A0")}
local function hud(object)
	if wallet[object.Name] then
		surface(object, pine, wallet[object.Name], 8)
		object.BackgroundTransparency = .03
	elseif object.Name == "WarehouseBar" then
		meter(object, mint, object:WaitForChild("Fill"))
		readable(object:WaitForChild("Capacity"))
	elseif object.Name == "XPBar" then
		meter(object, hex("97DCFF"), object:WaitForChild("Fill"))
		readable(object:WaitForChild("TextLabel"))
	end
end

-- Preserve the preview's aspect ratio while moving it above the caption.
local function itemPreview(card, scale, centerY)
	local picture = card:FindFirstChildOfClass("ViewportFrame")
	if not picture then return end
	picture.Size = UDim2.fromScale(scale, scale)
	picture.Position = UDim2.fromScale((1-scale)/2, centerY-scale/2)
end

local function shop(object)
	if object.Name == "MainPanel" then
		surface(object, hex("193B39"), gold, 15)
		object.BackgroundTransparency = .025
	elseif object.Name == "Caption" then
		itemPreview(object.Parent, .72, .27)
	elseif object.Name == "Card" and object.Parent.Name == "PickaxeStats" then
		surface(object, hex("223638"), gold, 16)
	elseif object.Name == "ShopHeading" then
		object.TextColor3 = gold
	elseif object.Name == "ShopBalances" then
		object.TextColor3 = hex("D4F5DA")
	elseif object:IsA("ScrollingFrame") then
		object.ScrollBarImageColor3 = mint
	elseif object:IsA("TextButton") and object.BackgroundTransparency == 0 then
		local categoryRim = object:FindFirstChild("CategoryRim")
		if categoryRim then
			button(object, categoryRim.Color, categoryRim)
			return
		end
		if object.Name == "CloseShop" or object.Name == "CloseStats" or object.Name == "CloseCropDetails" then
			object.BackgroundColor3 = hex("AB493C")
		elseif object.BackgroundColor3 == UI.Colors.Row then
			object.BackgroundColor3 = hex("345953")
		end
		if not object:FindFirstChildOfClass("UIGradient") then
			wash(object, Color3.new(1,1,1), hex("C5D9E0"))
			button(object, mint)
		end
	end
end

local function belt(object)
	if object:IsA("TextButton") then
		local bag = object.Name == "BagButton"
		-- Occupied slots receive live equipped and unavailable colors from the belt.
		if bag then object.BackgroundColor3 = hex("815734") end
		button(object, bag and gold or mint)
	elseif object.Name == "Caption" then
		if object.Parent.Name == "BagButton" then
			itemPreview(object.Parent, .84, .30)
		else
			itemPreview(object.Parent, .68, .22)
		end
		object.BackgroundColor3 = hex("10282B")
		object.BackgroundTransparency = .08
		if object.TextColor3 == UI.Colors.Text then object.TextColor3 = cream end
	elseif object.Name == "Hotkey" then
		object.TextColor3 = gold
	end
end

local function goal(object)
	if object.Name == "Goal" then
		surface(object, pine, gold, 10)
		object.BackgroundTransparency = .04
	elseif object.Name == options.GoalAction then
		surface(object, hex("287555"), mint, 8)
	elseif object:IsA("TextLabel") then
		object.TextColor3 = cream
	end
end

local function controls(object)
	if options.ActionButtons[object.Name] then
		button(object, gold)
		wash(object, Color3.new(1,1,1), hex("B5D9CC"))
		object.TextColor3 = cream
		readable(object)
	end
end

-- Some screens arrive fully assembled. Shop pages and belt slots are rebuilt on demand.
local screens = {
	MiningHUD = hud,
	GameInterface = shop,
	Toolbelt = belt,
}
if options.ActionButtons then screens.MiningControls = controls end
if options.GoalScreen then screens[options.GoalScreen] = goal end

local function attach(gui)
	local style = screens[gui.Name]
	if not style then return end
	local styled = setmetatable({}, {__mode="k"})
	local function added(object)
		if object:IsA("GuiObject") and not styled[object] then
			styled[object] = true
			task.defer(function()
				if object.Parent then style(object) end
			end)
		end
	end
	gui.DescendantAdded:Connect(added)
	for _, object in gui:GetDescendants() do added(object) end
end
playerGui.ChildAdded:Connect(attach)
for _, gui in playerGui:GetChildren() do attach(gui) end
energy(playerGui:WaitForChild("EnergyHUD"):WaitForChild("EnergyBar"))
