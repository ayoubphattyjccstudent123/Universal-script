--[[
	=========================================================
	 KEY SYSTEM GUI
	 A clean, modern key-check interface for Roblox.
	 Put this in a LocalScript (e.g. StarterPlayerScripts).
	=========================================================

	HOW TO EDIT:
	- Change `Config.ValidKeys` to whatever key(s) should unlock the script.
	- Change `Config.Link`  to whatever link the "Copy Link" button should give out.
	- Change `Config.OnKeySuccess` to whatever should happen once the key is valid
	  (load your main script, fire an event, destroy the GUI, etc.)
]]

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

----------------------------------------------------------------
-- CONFIG -- edit this section any time
----------------------------------------------------------------
local Config = {
	ValidKeys = {
		"FREE-KEY-2026",      -- add as many valid keys as you want
	},

	Link = "https:https://www.roblox.com.mu/communities/4655966117/unset",  -- <-- change this any time

	-- Runs once a correct key is entered
	OnKeySuccess = function()
		print("[KeySystem] Key accepted. Unlocking script...")
		-- e.g. require(script.Main):Init()  /  or fire a BindableEvent here
	end,
}

----------------------------------------------------------------
-- THEME
----------------------------------------------------------------
local Theme = {
	Background   = Color3.fromRGB(18, 18, 24),
	Panel        = Color3.fromRGB(26, 26, 34),
	Accent       = Color3.fromRGB(138, 99, 255),   -- purple
	AccentDim    = Color3.fromRGB(95, 70, 180),
	Success      = Color3.fromRGB(85, 220, 140),
	Error        = Color3.fromRGB(235, 90, 90),
	Text         = Color3.fromRGB(235, 235, 245),
	SubText      = Color3.fromRGB(160, 160, 175),
}

----------------------------------------------------------------
-- HELPERS
----------------------------------------------------------------
local function new(class, props)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	return inst
end

local function tween(obj, props, time, style)
	TweenService:Create(obj, TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quad), props):Play()
end

local function makeDraggable(frame, dragHandle)
	local dragging, dragInput, startPos, startMousePos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = frame.Position
			startMousePos = input.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	game:GetService("UserInputService").InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - startMousePos
			frame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

----------------------------------------------------------------
-- BUILD GUI
----------------------------------------------------------------
local ScreenGui = new("ScreenGui", {
	Name = "KeySystemUI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = PlayerGui,
})

-- Soft shadow behind the panel
local Shadow = new("ImageLabel", {
	Name = "Shadow",
	Parent = ScreenGui,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 8),
	Size = UDim2.new(0, 420, 0, 300),
	BackgroundTransparency = 1,
	Image = "rbxassetid://1316045217",
	ImageColor3 = Color3.fromRGB(0, 0, 0),
	ImageTransparency = 0.5,
	ScaleType = Enum.ScaleType.Slice,
	SliceCenter = Rect.new(10, 10, 118, 118),
})

local Main = new("Frame", {
	Name = "Main",
	Parent = ScreenGui,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 420, 0, 290),
	BackgroundColor3 = Theme.Background,
	BorderSizePixel = 0,
	ClipsDescendants = true,
})
new("UICorner", { CornerRadius = UDim.new(0, 16), Parent = Main })
new("UIStroke", {
	Parent = Main,
	Color = Theme.Accent,
	Transparency = 0.5,
	Thickness = 1.5,
})

-- Subtle gradient across the whole panel
local MainGradient = new("UIGradient", {
	Parent = Main,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 22, 32)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 16, 22)),
	}),
	Rotation = 90,
})

----------------------------------------------------------------
-- TOP BAR (title + draggable handle + close button)
----------------------------------------------------------------
local TopBar = new("Frame", {
	Name = "TopBar",
	Parent = Main,
	Size = UDim2.new(1, 0, 0, 46),
	BackgroundColor3 = Theme.Panel,
	BorderSizePixel = 0,
})
new("UICorner", { CornerRadius = UDim.new(0, 16), Parent = TopBar })

-- mask the bottom corners of the topbar so only top stays rounded
local TopBarMask = new("Frame", {
	Parent = TopBar,
	Size = UDim2.new(1, 0, 0, 16),
	Position = UDim2.new(0, 0, 1, -16),
	BackgroundColor3 = Theme.Panel,
	BorderSizePixel = 0,
	ZIndex = 0,
})

local AccentDot = new("Frame", {
	Parent = TopBar,
	Size = UDim2.new(0, 8, 0, 8),
	Position = UDim2.new(0, 18, 0.5, 0),
	AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = Theme.Accent,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AccentDot })

local Title = new("TextLabel", {
	Parent = TopBar,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 36, 0, 0),
	Size = UDim2.new(1, -80, 1, 0),
	Font = Enum.Font.GothamBold,
	Text = "ACCESS PANEL",
	TextColor3 = Theme.Text,
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
})

local CloseBtn = new("TextButton", {
	Parent = TopBar,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -14, 0.5, 0),
	Size = UDim2.new(0, 26, 0, 26),
	BackgroundColor3 = Color3.fromRGB(40, 40, 50),
	Text = "×",
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	TextColor3 = Theme.SubText,
	AutoButtonColor = false,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = CloseBtn })

CloseBtn.MouseEnter:Connect(function()
	tween(CloseBtn, { BackgroundColor3 = Theme.Error, TextColor3 = Theme.Text }, 0.15)
end)
CloseBtn.MouseLeave:Connect(function()
	tween(CloseBtn, { BackgroundColor3 = Color3.fromRGB(40, 40, 50), TextColor3 = Theme.SubText }, 0.15)
end)
CloseBtn.MouseButton1Click:Connect(function()
	tween(Main, { Size = UDim2.new(0, 420, 0, 0) }, 0.25)
	task.wait(0.25)
	ScreenGui:Destroy()
end)

makeDraggable(Main, TopBar)

----------------------------------------------------------------
-- BODY
----------------------------------------------------------------
local Subtitle = new("TextLabel", {
	Parent = Main,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 30, 0, 60),
	Size = UDim2.new(1, -60, 0, 36),
	Font = Enum.Font.Gotham,
	Text = "Enter your key below to unlock the script.\nDon't have one? Grab it with the link button.",
	TextColor3 = Theme.SubText,
	TextSize = 13,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
})

-- Key input box
local InputHolder = new("Frame", {
	Parent = Main,
	Position = UDim2.new(0, 30, 0, 108),
	Size = UDim2.new(1, -60, 0, 46),
	BackgroundColor3 = Theme.Panel,
	BorderSizePixel = 0,
})
new("UICorner", { CornerRadius = UDim.new(0, 10), Parent = InputHolder })
local InputStroke = new("UIStroke", {
	Parent = InputHolder,
	Color = Theme.Accent,
	Transparency = 0.7,
	Thickness = 1.2,
})

local KeyBox = new("TextBox", {
	Parent = InputHolder,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 14, 0, 0),
	Size = UDim2.new(1, -28, 1, 0),
	Font = Enum.Font.Gotham,
	PlaceholderText = "Paste your key here...",
	PlaceholderColor3 = Theme.SubText,
	Text = "",
	TextColor3 = Theme.Text,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
})

KeyBox.Focused:Connect(function()
	tween(InputStroke, { Transparency = 0.1 }, 0.15)
end)
KeyBox.FocusLost:Connect(function()
	tween(InputStroke, { Transparency = 0.7 }, 0.15)
end)

-- Status label (feedback after checking key)
local StatusLabel = new("TextLabel", {
	Parent = Main,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 30, 0, 158),
	Size = UDim2.new(1, -60, 0, 20),
	Font = Enum.Font.GothamMedium,
	Text = "",
	TextColor3 = Theme.SubText,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
})

----------------------------------------------------------------
-- BUTTON ROW: Check Key (left) | Copy Link (right)
----------------------------------------------------------------
local ButtonRow = new("Frame", {
	Parent = Main,
	Position = UDim2.new(0, 30, 0, 192),
	Size = UDim2.new(1, -60, 0, 48),
	BackgroundTransparency = 1,
})

local CheckKeyBtn = new("TextButton", {
	Parent = ButtonRow,
	Size = UDim2.new(0.5, -6, 1, 0),
	Position = UDim2.new(0, 0, 0, 0),
	BackgroundColor3 = Theme.Accent,
	Text = "Check Key",
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = Color3.new(1, 1, 1),
	AutoButtonColor = false,
})
new("UICorner", { CornerRadius = UDim.new(0, 10), Parent = CheckKeyBtn })
new("UIGradient", {
	Parent = CheckKeyBtn,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.Accent),
		ColorSequenceKeypoint.new(1, Theme.AccentDim),
	}),
	Rotation = 90,
})

local CopyLinkBtn = new("TextButton", {
	Parent = ButtonRow,
	Size = UDim2.new(0.5, -6, 1, 0),
	Position = UDim2.new(0.5, 6, 0, 0),
	BackgroundColor3 = Theme.Panel,
	Text = "Copy Link",
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = Theme.Text,
	AutoButtonColor = false,
})
new("UICorner", { CornerRadius = UDim.new(0, 10), Parent = CopyLinkBtn })
new("UIStroke", {
	Parent = CopyLinkBtn,
	Color = Theme.Accent,
	Transparency = 0.5,
	Thickness = 1.2,
})

-- Hover feedback
CheckKeyBtn.MouseEnter:Connect(function() tween(CheckKeyBtn, { BackgroundTransparency = 0 }, 0.15) end)
CopyLinkBtn.MouseEnter:Connect(function() tween(CopyLinkBtn, { BackgroundColor3 = Color3.fromRGB(34, 34, 44) }, 0.15) end)
CopyLinkBtn.MouseLeave:Connect(function() tween(CopyLinkBtn, { BackgroundColor3 = Theme.Panel }, 0.15) end)

local function pulse(button)
	tween(button, { Size = button.Size - UDim2.new(0, 4, 0, 4) }, 0.08)
	task.delay(0.08, function()
		tween(button, { Size = button.Size }, 0.08)
	end)
end

----------------------------------------------------------------
-- CHECK KEY LOGIC
----------------------------------------------------------------
local function setStatus(text, color)
	StatusLabel.Text = text
	StatusLabel.TextColor3 = color
end

CheckKeyBtn.MouseButton1Click:Connect(function()
	pulse(CheckKeyBtn)
	local entered = KeyBox.Text

	if entered == "" then
		setStatus("⚠ Please enter a key first.", Theme.Error)
		return
	end

	local valid = false
	for _, k in ipairs(Config.ValidKeys) do
		if entered == k then
			valid = true
			break
		end
	end

	if valid then
		setStatus("✔ Key accepted! Unlocking...", Theme.Success)
		tween(InputStroke, { Color = Theme.Success, Transparency = 0 }, 0.2)
		task.wait(0.6)
		Config.OnKeySuccess()
		tween(Main, { Size = UDim2.new(0, 420, 0, 0) }, 0.3)
		task.wait(0.3)
		ScreenGui:Destroy()
	else
		setStatus("✘ Invalid key. Try again.", Theme.Error)
		tween(InputStroke, { Color = Theme.Error, Transparency = 0 }, 0.15)
		task.delay(1, function()
			tween(InputStroke, { Color = Theme.Accent, Transparency = 0.7 }, 0.3)
		end)
	end
end)

----------------------------------------------------------------
-- COPY LINK LOGIC
----------------------------------------------------------------
CopyLinkBtn.MouseButton1Click:Connect(function()
	pulse(CopyLinkBtn)

	-- setclipboard only exists on certain executors, not in vanilla Roblox.
	-- We try it safely, and always fall back to showing the link for manual copy.
	local copied = false
	local ok = pcall(function()
		if setclipboard then
			setclipboard(Config.Link)
			copied = true
		end
	end)

	if ok and copied then
		setStatus("🔗 Link copied to clipboard!", Theme.Success)
	else
		-- Fallback: drop the link into the key box, selected, so the player can copy it manually
		KeyBox.Text = Config.Link
		KeyBox:CaptureFocus()
		setStatus("🔗 Link ready below — select & copy (Ctrl+C).", Theme.Accent)
	end
end)

----------------------------------------------------------------
-- INTRO ANIMATION
----------------------------------------------------------------
Main.Size = UDim2.new(0, 420, 0, 0)
Main.ClipsDescendants = true
tween(Main, { Size = UDim2.new(0, 420, 0, 290) }, 0.35, Enum.EasingStyle.Back)