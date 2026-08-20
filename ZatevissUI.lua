-- init
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()

-- services
local input = game:GetService("UserInputService")
local run = game:GetService("RunService")
local tween = game:GetService("TweenService")
local textService = game:GetService("TextService")
local httpService = game:GetService("HttpService")
local tweeninfo = TweenInfo.new

-- additional
local utility = {}

-- themes
local objects = {}
local themes = {
	Background = Color3.fromRGB(13, 15, 19),
	Glow = Color3.fromRGB(0, 0, 0),
	Accent = Color3.fromRGB(61, 167, 255),
	LightContrast = Color3.fromRGB(27, 31, 39),
	DarkContrast = Color3.fromRGB(19, 22, 28),
	TextColor = Color3.fromRGB(245, 247, 250),
	MutedText = Color3.fromRGB(165, 174, 188),
	Success = Color3.fromRGB(62, 190, 126),
	Danger = Color3.fromRGB(238, 88, 103)
}

local UI_LAYOUT = {
	MainWidth = 560,
	MainHeight = 430,
	CompactWidth = 468,
	TopBarHeight = 40,
	SidebarWidth = 132,
	Padding = 12,
	MinScale = 0.56
}

-- Edit these values for your own build.
local ZATEVISS_CONFIG = {
	Discord = "discord.gg/ZBHbk34Mj3",
	Logo = "rbxassetid://6031075938",
	SettingsIcon = "6031280882",
	ToggleKey = Enum.KeyCode.PageUp,
	FPSCap = 240
}

-- Ownership lock. Keep these values unchanged for official Zateviss UI builds.
local ZATEVISS_LOCK = {
	Brand = "Zateviss Hub UI",
	Owner = "Zateviss",
	Build = "2026.08-Pro",
	Signature = 73707
}

local function getOwnershipSignature()
	local source = ZATEVISS_LOCK.Brand .. "|" .. ZATEVISS_LOCK.Owner .. "|" .. ZATEVISS_LOCK.Build .. "|" .. ZATEVISS_CONFIG.Discord .. "|" .. ZATEVISS_CONFIG.Logo
	local total = 0

	for index = 1, #source do
		total = (total + string.byte(source, index) * index) % 100000
	end

	return total
end

if getOwnershipSignature() ~= ZATEVISS_LOCK.Signature then
	error("[Zateviss UI] Ownership lock failed. Official UI fields were changed.", 0)
end

if type(table.freeze) == "function" then
	table.freeze(ZATEVISS_CONFIG)
	table.freeze(ZATEVISS_LOCK)
end

local function applyPerformanceDefaults()
	if type(setfpscap) == "function" then
		pcall(setfpscap, ZATEVISS_CONFIG.FPSCap)
	end
end

applyPerformanceDefaults()

local SETTINGS_FILE = "zateviss-ui.json"
local uiPreferences = {
	Theme = "Zateviss Pro",
	Glow = false,
	Animations = false,
	FullHideOnToggleKey = true
}

local themePresets = {
	["Zateviss Pro"] = {
		Background = Color3.fromRGB(13, 15, 19), Accent = Color3.fromRGB(61, 167, 255),
		LightContrast = Color3.fromRGB(27, 31, 39), DarkContrast = Color3.fromRGB(19, 22, 28),
		TextColor = Color3.fromRGB(245, 247, 250), MutedText = Color3.fromRGB(165, 174, 188)
	},
	Obsidian = {
		Background = Color3.fromRGB(17, 18, 24), Accent = Color3.fromRGB(111, 83, 255),
		LightContrast = Color3.fromRGB(31, 33, 43), DarkContrast = Color3.fromRGB(23, 24, 32),
		TextColor = Color3.fromRGB(242, 244, 255), MutedText = Color3.fromRGB(195, 199, 218)
	},
	["VS Code Dark"] = {
		Background = Color3.fromRGB(24, 24, 24), Accent = Color3.fromRGB(0, 122, 204),
		LightContrast = Color3.fromRGB(45, 45, 48), DarkContrast = Color3.fromRGB(30, 30, 30),
		TextColor = Color3.fromRGB(235, 235, 235), MutedText = Color3.fromRGB(190, 190, 190)
	},
	Midnight = {
		Background = Color3.fromRGB(10, 15, 28), Accent = Color3.fromRGB(66, 135, 245),
		LightContrast = Color3.fromRGB(25, 34, 52), DarkContrast = Color3.fromRGB(16, 23, 38),
		TextColor = Color3.fromRGB(235, 242, 255), MutedText = Color3.fromRGB(166, 181, 207)
	},
	Graphite = {
		Background = Color3.fromRGB(24, 25, 27), Accent = Color3.fromRGB(132, 139, 148),
		LightContrast = Color3.fromRGB(43, 45, 48), DarkContrast = Color3.fromRGB(31, 32, 35),
		TextColor = Color3.fromRGB(241, 241, 241), MutedText = Color3.fromRGB(190, 192, 196)
	},
	Dracula = {
		Background = Color3.fromRGB(30, 31, 46), Accent = Color3.fromRGB(189, 147, 249),
		LightContrast = Color3.fromRGB(52, 53, 73), DarkContrast = Color3.fromRGB(40, 42, 58),
		TextColor = Color3.fromRGB(248, 248, 242), MutedText = Color3.fromRGB(189, 193, 213)
	}
}

local function loadPreferences()
	if type(isfile) ~= "function" or type(readfile) ~= "function" or not isfile(SETTINGS_FILE) then
		return
	end

	local success, saved = pcall(function()
		return httpService:JSONDecode(readfile(SETTINGS_FILE))
	end)
	if success and type(saved) == "table" then
		uiPreferences.Theme = themePresets[saved.Theme] and saved.Theme or uiPreferences.Theme
		uiPreferences.Glow = type(saved.Glow) == "boolean" and saved.Glow or uiPreferences.Glow
		uiPreferences.Animations = type(saved.Animations) == "boolean" and saved.Animations or uiPreferences.Animations
		uiPreferences.FullHideOnToggleKey = type(saved.FullHideOnToggleKey) == "boolean" and saved.FullHideOnToggleKey or uiPreferences.FullHideOnToggleKey
	end
end

local function savePreferences()
	if type(writefile) ~= "function" then
		return false
	end

	return pcall(function()
		writefile(SETTINGS_FILE, httpService:JSONEncode(uiPreferences))
	end)
end

loadPreferences()

for property, color in pairs(themePresets[uiPreferences.Theme]) do
	themes[property] = color
end

do
	function utility:Create(instance, properties, children)
		local object = Instance.new(instance)

		for i, v in pairs(properties or {}) do
			object[i] = v

			if typeof(v) == "Color3" then -- save for theme changer later
				local theme = utility:Find(themes, v)

				if theme then
					objects[theme] = objects[theme] or {}
					objects[theme][i] = objects[theme][i] or setmetatable({}, {__mode = "k"})

					table.insert(objects[theme][i], object)
				end
			end
		end

		for i, module in pairs(children or {}) do
			if typeof(module) == "Instance" then
				module.Parent = object
			end
		end

		-- Keep every clickable surface feeling consistent without changing the
		-- public component API.
		if object:IsA("ImageButton") and object.Image ~= "" then
			local restingTransparency = object.ImageTransparency
			object.MouseEnter:Connect(function()
				if object.Parent then
					utility:Tween(object, {ImageTransparency = math.min(restingTransparency + 0.08, 1)}, 0.12)
				end
			end)
			object.MouseLeave:Connect(function()
				if object.Parent then
					utility:Tween(object, {ImageTransparency = restingTransparency}, 0.16)
				end
			end)
		end

		return object
	end

	function utility:Tween(instance, properties, duration, ...)
		if not uiPreferences.Animations then
			for property, value in pairs(properties) do
				instance[property] = value
			end
			return
		end

		local animation = tween:Create(instance, tweeninfo(math.min(duration or 0.12, 0.16), ...), properties)
		animation:Play()
		return animation
	end

	function utility:Call(callback, ...)
		if type(callback) ~= "function" then
			return false
		end

		local arguments = table.pack(...)
		local success, result = xpcall(function()
			return callback(table.unpack(arguments, 1, arguments.n))
		end, function(message)
			return debug.traceback(tostring(message), 2)
		end)

		if not success then
			warn("[Zateviss UI] Callback error:\n" .. tostring(result))
		end
		return success, result
	end

	function utility:Wait()
		run.RenderStepped:Wait()
		return true
	end

	function utility:Find(table, value) -- table.find doesn't work for dictionaries
		for i, v in  pairs(table) do
			if v == value then
				return i
			end
		end
	end

	function utility:Sort(pattern, values)
		local new = {}
		pattern = pattern:lower()

		if pattern == "" then
			return values
		end

		for i, value in pairs(values) do
			if tostring(value):lower():find(pattern, 1, true) then
				table.insert(new, value)
			end
		end

		return new
	end

	function utility:Pop(object, shrink)
		local restingTransparency = object.ImageTransparency
		object.ImageTransparency = math.clamp(restingTransparency + 0.08, 0, 1)
		utility:Tween(object, {ImageTransparency = restingTransparency}, 0.12)
		return object
	end

	function utility:InitializeKeybind()
		if self.keybindConnection then
			return
		end

		self.keybinds = {}
		self.ended = {}

		self.keybindConnection = input.InputBegan:Connect(function(key, gameProcessed)
			if gameProcessed or input:GetFocusedTextBox() or self.capturingKey then
				return
			end

			if self.keybinds[key.KeyCode] then
				for i, bind in pairs(self.keybinds[key.KeyCode]) do
					bind()
				end
			end
		end)

		self.inputEndedConnection = input.InputEnded:Connect(function(key)
			if key.UserInputType == Enum.UserInputType.MouseButton1 or key.UserInputType == Enum.UserInputType.Touch then
				for i, callback in pairs(self.ended) do
					utility:Call(callback)
				end
			end
		end)
	end

	function utility:BindToKey(key, callback)

		self.keybinds[key] = self.keybinds[key] or {}

		table.insert(self.keybinds[key], callback)

		return {
			UnBind = function()
				for i, bind in pairs(self.keybinds[key]) do
					if bind == callback then
						table.remove(self.keybinds[key], i)
					end
				end
			end
		}
	end

	function utility:KeyPressed() -- yield until next key is pressed
		self.capturingKey = true
		local key = input.InputBegan:Wait()

		while key.UserInputType ~= Enum.UserInputType.Keyboard	 do
			key = input.InputBegan:Wait()
		end

		task.wait()
		self.capturingKey = false

		return key
	end

	function utility:DraggingEnabled(frame, parent)

		parent = parent or frame

		local dragging = false
		local dragInput, mousePos, framePos

		frame.InputBegan:Connect(function(currentInput)
			if currentInput.UserInputType == Enum.UserInputType.MouseButton1 or currentInput.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				mousePos = currentInput.Position
				framePos = parent.Position

				currentInput.Changed:Connect(function()
					if currentInput.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)

		frame.InputChanged:Connect(function(currentInput)
			if currentInput.UserInputType == Enum.UserInputType.MouseMovement or currentInput.UserInputType == Enum.UserInputType.Touch then
				dragInput = currentInput
			end
		end)

		local moveConnection
		moveConnection = input.InputChanged:Connect(function(currentInput)
			if currentInput == dragInput and dragging and parent.Parent then
				local delta = currentInput.Position - mousePos
				local camera = workspace.CurrentCamera
				local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
				local size = parent.AbsoluteSize
				local targetX = framePos.X.Scale * viewport.X + framePos.X.Offset + delta.X
				local targetY = framePos.Y.Scale * viewport.Y + framePos.Y.Offset + delta.Y
				local minX = 8 + size.X * parent.AnchorPoint.X
				local maxX = viewport.X - 8 - size.X * (1 - parent.AnchorPoint.X)
				local minY = 8 + size.Y * parent.AnchorPoint.Y
				local maxY = viewport.Y - 8 - size.Y * (1 - parent.AnchorPoint.Y)

				parent.Position = UDim2.fromOffset(
					math.clamp(targetX, math.min(minX, maxX), math.max(minX, maxX)),
					math.clamp(targetY, math.min(minY, maxY), math.max(minY, maxY))
				)
			end
		end)

		parent.AncestryChanged:Connect(function(_, newParent)
			if newParent == nil and moveConnection then
				moveConnection:Disconnect()
				moveConnection = nil
			end
		end)

	end

	function utility:DraggableButton(button, activated)
		local pressing = false
		local moved = false
		local pressInput, movementInput, pressPosition, startPosition
		local moveConnection

		local function finish()
			if not pressing then
				return
			end

			pressing = false
			if not moved and activated then
				activated()
			end
		end

		button.InputBegan:Connect(function(currentInput)
			if currentInput.UserInputType ~= Enum.UserInputType.MouseButton1 and currentInput.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			pressing = true
			moved = false
			pressInput = currentInput
			movementInput = currentInput.UserInputType == Enum.UserInputType.Touch and currentInput or nil
			pressPosition = currentInput.Position
			startPosition = button.AbsolutePosition

			currentInput.Changed:Connect(function()
				if currentInput.UserInputState == Enum.UserInputState.End then
					finish()
				end
			end)
		end)

		button.InputChanged:Connect(function(currentInput)
			if currentInput.UserInputType == Enum.UserInputType.MouseMovement then
				movementInput = currentInput
			end
		end)

		moveConnection = input.InputChanged:Connect(function(currentInput)
			if not pressing or (currentInput ~= movementInput and currentInput ~= pressInput) then
				return
			end

			local delta = currentInput.Position - pressPosition
			if delta.Magnitude >= 6 then
				moved = true
			end

			if moved then
				local camera = workspace.CurrentCamera
				local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
				local size = button.AbsoluteSize
				local x = math.clamp(startPosition.X + delta.X, 8, math.max(viewport.X - size.X - 8, 8))
				local y = math.clamp(startPosition.Y + delta.Y, 8, math.max(viewport.Y - size.Y - 8, 8))
				button.Position = UDim2.fromOffset(x + size.X, y + size.Y)
			end
		end)

		button.AncestryChanged:Connect(function(_, parent)
			if parent == nil and moveConnection then
				moveConnection:Disconnect()
				moveConnection = nil
			end
		end)
	end

	function utility:DraggingEnded(callback)
		table.insert(self.ended, callback)
	end

end

-- classes

local library = {} -- main
local page = {}
local section = {}

do
	library.__index = library
	page.__index = page
	section.__index = section

	-- new classes

	function library.new(title)
		title = title or ZATEVISS_LOCK.Brand
		if title ~= ZATEVISS_LOCK.Brand then
			error("[Zateviss UI] Ownership lock failed. Window title cannot be changed.", 0)
		end
		local guiParent = player:WaitForChild("PlayerGui")

		local container = utility:Create("ScreenGui", {
			Name = tostring(title):gsub("%s+", "") .. "_Interface",
			DisplayOrder = 100,
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Parent = guiParent
		}, {
			utility:Create("ImageLabel", {
				Name = "Main",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(0, UI_LAYOUT.MainWidth, 0, UI_LAYOUT.MainHeight),
				Image = "rbxassetid://4641149554",
				ImageColor3 = themes.Background,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(4, 4, 296, 296)
			}, {
				utility:Create("UIScale", {
					Name = "ResponsiveScale",
					Scale = 1
				}),
				utility:Create("UIStroke", {
					Name = "Border",
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = themes.Accent,
					Thickness = 1,
					Transparency = 0.35
				}),
				utility:Create("ImageLabel", {
					Name = "Glow",
					BackgroundTransparency = 1,
					Position = UDim2.new(0, -15, 0, -15),
					Size = UDim2.new(1, 30, 1, 30),
					ZIndex = 0,
					Image = "rbxassetid://5028857084",
					ImageColor3 = themes.Glow,
					ImageTransparency = 0.25,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(24, 24, 276, 276)
				}),
				utility:Create("ImageLabel", {
					Name = "Pages",
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Position = UDim2.new(0, 0, 0, UI_LAYOUT.TopBarHeight),
					Size = UDim2.new(0, UI_LAYOUT.SidebarWidth, 1, -UI_LAYOUT.TopBarHeight),
					ZIndex = 3,
					Image = "rbxassetid://5012534273",
					ImageColor3 = themes.DarkContrast,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(4, 4, 296, 296)
				}, {
					utility:Create("ScrollingFrame", {
						Name = "Pages_Container",
						Active = true,
						BackgroundTransparency = 1,
						Position = UDim2.new(0, 0, 0, 10),
						Size = UDim2.new(1, 0, 1, -54),
						CanvasSize = UDim2.new(0, 0, 0, 314),
						ScrollBarThickness = 0
					}, {
						utility:Create("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, 10)
						})
					}),
					utility:Create("TextLabel", {
						Name = "OfficialMark",
						AnchorPoint = Vector2.new(0, 1),
						BackgroundTransparency = 1,
						Position = UDim2.new(0, 12, 1, -10),
						Size = UDim2.new(1, -24, 0, 28),
						ZIndex = 4,
						Font = Enum.Font.GothamSemibold,
						Text = ZATEVISS_CONFIG.Discord,
						TextColor3 = themes.MutedText,
						TextSize = 10,
						TextTransparency = 0.18,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center
					})
				}),
				utility:Create("ImageLabel", {
					Name = "TopBar",
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Size = UDim2.new(1, 0, 0, UI_LAYOUT.TopBarHeight),
					ZIndex = 5,
					Image = "rbxassetid://4595286933",
					ImageColor3 = themes.DarkContrast,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(4, 4, 296, 296)
				}, {
					utility:Create("ImageLabel", {
						Name = "Logo",
						AnchorPoint = Vector2.new(0, 0.5),
						BackgroundColor3 = themes.DarkContrast,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 10, 0.5, 0),
						Size = UDim2.new(0, 22, 0, 22),
						ZIndex = 7,
						Image = "",
						ScaleType = Enum.ScaleType.Fit
					}, {
						utility:Create("UICorner", {
							CornerRadius = UDim.new(1, 0)
						}),
						utility:Create("TextLabel", {
							Name = "Placeholder",
							BackgroundTransparency = 1,
							Size = UDim2.new(1, 0, 1, 0),
							ZIndex = 8,
							Font = Enum.Font.GothamBold,
							Text = "ZH",
							TextColor3 = themes.TextColor,
							TextSize = 10
						}),
						utility:Create("UIStroke", {
							Color = themes.TextColor,
							Thickness = 1,
							Transparency = 0.72
						})
					}),
					utility:Create("Frame", {
						Name = "AccentLine",
						AnchorPoint = Vector2.new(0, 1),
						BackgroundColor3 = themes.Accent,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 0, 1, 0),
						Size = UDim2.new(1, 0, 0, 2),
						ZIndex = 6
					}),
					utility:Create("TextLabel", { -- title
						Name = "Title",
						AnchorPoint = Vector2.new(0, 0.5),
						BackgroundTransparency = 1,
						Position = UDim2.new(0, 42, 0, 19),
						Size = UDim2.new(1, -112, 0, 16),
						ZIndex = 5,
						Font = Enum.Font.GothamBold,
						Text = title,
						TextColor3 = themes.TextColor,
						TextSize = 14,
						TextXAlignment = Enum.TextXAlignment.Left
					}),
					utility:Create("TextButton", {
						Name = "Minimize",
						AnchorPoint = Vector2.new(1, 0.5),
						AutoButtonColor = false,
						BackgroundTransparency = 1,
						Position = UDim2.new(1, -12, 0.5, 0),
						Size = UDim2.new(0, 24, 0, 24),
						ZIndex = 7,
						Font = Enum.Font.GothamBold,
						Text = "-",
						TextColor3 = themes.TextColor,
						TextSize = 18,
						TextTransparency = 0.2
					})
				})
			}),
			utility:Create("ImageButton", {
				Name = "MobileToggle",
				AnchorPoint = Vector2.new(1, 1),
				AutoButtonColor = false,
				BackgroundColor3 = themes.DarkContrast,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -18, 1, -18),
				Size = UDim2.new(0, 40, 0, 40),
				Visible = false,
				ZIndex = 100,
				Image = "",
				ScaleType = Enum.ScaleType.Fit
			}, {
				utility:Create("ImageLabel", {
					Name = "DockIcon",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Size = UDim2.new(0, 24, 0, 24),
					ZIndex = 101,
					Image = ZATEVISS_CONFIG.Logo,
					ScaleType = Enum.ScaleType.Fit
				}),
				utility:Create("UICorner", {
					CornerRadius = UDim.new(1, 0)
				}),
				utility:Create("UIStroke", {
					Color = themes.Accent,
					Thickness = 1,
					Transparency = 0.28
				}),
				utility:Create("UIAspectRatioConstraint", {
					AspectRatio = 1
				})
			})
		})

		utility:InitializeKeybind()
		utility:DraggingEnabled(container.Main.TopBar, container.Main)

		local self
		local function updateLayout()
			local camera = workspace.CurrentCamera
			if camera and container.Parent then
				local viewport = camera.ViewportSize
				local isCompact = viewport.X < 620 or viewport.Y < 440
				local width = isCompact and UI_LAYOUT.CompactWidth or UI_LAYOUT.MainWidth
				local height = UI_LAYOUT.MainHeight
				local edgePadding = isCompact and 8 or 18
				local widthScale = (viewport.X - edgePadding * 2) / width
				local heightScale = (viewport.Y - edgePadding * 2) / height
				local scale = math.clamp(math.min(widthScale, heightScale), UI_LAYOUT.MinScale, 1)
				local sidebarWidth = isCompact and 112 or UI_LAYOUT.SidebarWidth
				local contentInset = sidebarWidth + UI_LAYOUT.Padding

				local targetSize = UDim2.new(0, width, 0, height)
				container.Main.Size = targetSize
				container.Main.ResponsiveScale.Scale = scale
				container.Main.Pages.Position = UDim2.new(0, 0, 0, UI_LAYOUT.TopBarHeight)
				container.Main.Pages.Size = UDim2.new(0, sidebarWidth, 1, -UI_LAYOUT.TopBarHeight)
				container.MobileToggle.Position = UDim2.new(1, -edgePadding, 1, -edgePadding)
				container.MobileToggle.Size = UDim2.new(0, isCompact and 36 or 40, 0, isCompact and 36 or 40)
				container.MobileToggle.DockIcon.Size = UDim2.new(0, isCompact and 21 or 24, 0, isCompact and 21 or 24)

				for _, pageObject in pairs(self and self.pages or {}) do
					pageObject.container.Position = UDim2.new(0, contentInset, 0, UI_LAYOUT.TopBarHeight + 8)
					pageObject.container.Size = UDim2.new(1, -(contentInset + UI_LAYOUT.Padding), 1, -(UI_LAYOUT.TopBarHeight + 18))
					pageObject:Resize()
				end
			end
		end

		self = setmetatable({
			container = container,
			pagesContainer = container.Main.Pages.Pages_Container,
			pages = {},
			baseSize = Vector2.new(UI_LAYOUT.MainWidth, UI_LAYOUT.MainHeight),
			updateLayout = updateLayout,
			connections = {}
		}, library)

		updateLayout()
		local viewportConnection = workspace.CurrentCamera and workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout)
		if viewportConnection then
			table.insert(self.connections, viewportConnection)
		end
		local navigationLayout = self.pagesContainer:FindFirstChildOfClass("UIListLayout")
		if navigationLayout then
			table.insert(self.connections, navigationLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				self:RefreshNavigation()
			end))
		end

		container.Main.TopBar.Minimize.MouseButton1Click:Connect(function()
			self:toggle()
		end)
		utility:DraggableButton(container.MobileToggle, function()
			self:toggle()
		end)
		container.Main.TopBar.Minimize.MouseEnter:Connect(function()
			utility:Tween(container.Main.TopBar.Minimize, {TextTransparency = 0}, 0.12)
		end)
		container.Main.TopBar.Minimize.MouseLeave:Connect(function()
			utility:Tween(container.Main.TopBar.Minimize, {TextTransparency = 0.2}, 0.12)
		end)

		return self
	end

	function page.new(library, title, icon)
		local iconImage
		if icon then
			iconImage = tostring(icon)
			if iconImage:match("^%d+$") then
				iconImage = "rbxassetid://" .. iconImage
			end
		end

		local button = utility:Create("TextButton", {
			Name = title,
			Parent = library.pagesContainer,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -6, 0, 30),
			ZIndex = 3,
			AutoButtonColor = false,
			BackgroundColor3 = themes.LightContrast,
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = "",
			TextSize = 14
		}, {
			utility:Create("UICorner", {
				CornerRadius = UDim.new(0, 6)
			}),
			utility:Create("Frame", {
				Name = "Indicator",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = themes.Accent,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.new(0, 3, 0, 16),
				ZIndex = 4
			}),
			utility:Create("TextLabel", {
				Name = "Title",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 40, 0.5, 0),
				Size = UDim2.new(1, -48, 1, 0),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = themes.TextColor,
				TextSize = 12,
				TextTransparency = 0.35,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			iconImage and utility:Create("ImageLabel", {
				Name = "Icon",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.new(0, 16, 0, 16),
				ZIndex = 3,
				Image = iconImage,
				ImageColor3 = themes.TextColor,
				ImageTransparency = 0.64,
				ScaleType = Enum.ScaleType.Fit
			}) or {}
		})

		button.MouseEnter:Connect(function()
			if library.focusedPage == nil or library.focusedPage.button ~= button then
				utility:Tween(button.Title, {TextTransparency = 0.25}, 0.12)
				utility:Tween(button, {BackgroundTransparency = 0.92}, 0.12)
			end
		end)
		button.MouseLeave:Connect(function()
			if library.focusedPage == nil or library.focusedPage.button ~= button then
				utility:Tween(button.Title, {TextTransparency = 0.35}, 0.12)
				utility:Tween(button, {BackgroundTransparency = 1}, 0.12)
			end
		end)

		local container = utility:Create("ScrollingFrame", {
			Name = title,
			Parent = library.container.Main,
			Active = true,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, UI_LAYOUT.SidebarWidth + UI_LAYOUT.Padding, 0, UI_LAYOUT.TopBarHeight + 8),
			Size = UDim2.new(1, -(UI_LAYOUT.SidebarWidth + UI_LAYOUT.Padding * 2), 1, -(UI_LAYOUT.TopBarHeight + 18)),
			CanvasSize = UDim2.new(0, 0, 0, 466),
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = themes.DarkContrast,
			Visible = false
		}, {
			utility:Create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 10)
			})
		})

		return setmetatable({
			library = library,
			container = container,
			button = button,
			sections = {}
		}, page)
	end

	function section.new(page, title)
		local container = utility:Create("ImageLabel", {
			Name = title,
			Parent = page.container,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -10, 0, 28),
			ZIndex = 2,
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.LightContrast,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(4, 4, 296, 296),
			ClipsDescendants = true
		}, {
			utility:Create("Frame", {
				Name = "Container",
				Active = true,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 8, 0, 8),
				Size = UDim2.new(1, -16, 1, -16)
			}, {
				utility:Create("TextLabel", {
					Name = "Title",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 20),
					ZIndex = 2,
					Font = Enum.Font.GothamBold,
					Text = title,
					TextColor3 = themes.TextColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTransparency = 1
				}),
				utility:Create("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 4)
				})
			})
		})

		return setmetatable({
			page = page,
			container = container.Container,
			colorpickers = {},
			modules = {},
			binds = {},
			lists = {},
		}, section)
	end

	function library:RefreshNavigation()
		local layout = self.pagesContainer and self.pagesContainer:FindFirstChildOfClass("UIListLayout")
		if layout then
			self.pagesContainer.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y)
		end
	end

	function library:addCategory(title)
		local category = utility:Create("Frame", {
			Name = tostring(title or "Category") .. "_Category",
			Parent = self.pagesContainer,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -6, 0, 30),
			ZIndex = 3
		}, {
			utility:Create("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 8, 0, 0),
				Size = UDim2.new(1, -16, 0, 18),
				ZIndex = 4,
				Font = Enum.Font.GothamSemibold,
				Text = string.upper(tostring(title or "CATEGORY")),
				TextColor3 = themes.MutedText,
				TextSize = 10,
				TextTransparency = 0.08,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("Frame", {
				Name = "Line",
				BackgroundColor3 = themes.Accent,
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 8, 1, -7),
				Size = UDim2.new(1, -16, 0, 1),
				ZIndex = 4
			})
		})

		self:RefreshNavigation()
		return category
	end

	function library:addDivider()
		return self:addCategory("")
	end

	function library:addPage(...)

		local page = page.new(self, ...)
		local button = page.button

		table.insert(self.pages, page)
		self:RefreshNavigation()
		if self.updateLayout then
			self.updateLayout()
		end

		button.MouseButton1Click:Connect(function()
			self:SelectPage(page, true)
		end)

		return page
	end

	function page:addSection(...)
		local section = section.new(self, ...)

		table.insert(self.sections, section)
		if self.library.focusedPage == self then
			section.container.Title.TextTransparency = 0
			task.defer(function()
				section:Resize()
				self:Resize()
			end)
		end

		return section
	end

	-- functions

	function library:setTheme(theme, color3)
		if themes[theme] == nil or typeof(color3) ~= "Color3" then
			warn("[Zateviss UI] Invalid theme or Color3:", theme)
			return false
		end

		themes[theme] = color3

		for property, themedObjects in pairs(objects[theme] or {}) do
			for i, object in pairs(themedObjects) do
				if not object.Parent or (object.Name == "Button" and object.Parent.Name == "ColorPicker") then
					themedObjects[i] = nil
				else
					utility:Tween(object, {[property] = color3}, 0.18)
				end
			end
		end

		return true
	end

	function library:applyTheme(name, persist)
		local preset = themePresets[name]
		if not preset then
			return false
		end

		uiPreferences.Theme = name
		for property, color in pairs(preset) do
			self:setTheme(property, color)
		end

		if persist ~= false then
			savePreferences()
		end
		return true
	end

	function library:setTitle(title)
		if tostring(title or ZATEVISS_LOCK.Brand) ~= ZATEVISS_LOCK.Brand then
			error("[Zateviss UI] Ownership lock failed. Window title cannot be changed.", 0)
		end

		if self.container and self.container.Parent then
			self.container.Main.TopBar.Title.Text = ZATEVISS_LOCK.Brand
		end
	end

	function library:setLogo(asset)
		if not self.container or not self.container.Parent then
			return false
		end

		local image = tostring(asset or "")
		if image:match("^%d+$") then
			image = "rbxassetid://" .. image
		end

		if image ~= ZATEVISS_CONFIG.Logo then
			error("[Zateviss UI] Ownership lock failed. Logo cannot be changed.", 0)
		end

		local hasImage = image ~= "" and image ~= "rbxassetid://0"
		self.container.Main.TopBar.Logo.Image = hasImage and image or ""
		self.container.Main.TopBar.Logo.Placeholder.Visible = not hasImage
		self.container.MobileToggle.DockIcon.Image = hasImage and image or ""
		return hasImage
	end

	function library:setToggleKey(keyCode)
		if self.toggleBind then
			self.toggleBind.UnBind()
			self.toggleBind = nil
		end

		if keyCode then
			self.toggleBind = utility:BindToKey(keyCode, function()
				self:toggleVisibility()
			end)
		end

		return self.toggleBind
	end

	function library:setDocked(enabled)
		if not self.container or not self.container.Parent then
			return
		end

		self.docked = enabled == true
		self.hiddenByKey = false
		self.container.Main.Visible = not self.docked
		self.container.MobileToggle.Visible = self.docked
		self.container.Main.TopBar.Minimize.Text = self.docked and "+" or "-"

		if not self.docked and self.updateLayout then
			self.updateLayout()
		end
	end

	function library:toggleVisibility()
		if not self.container or not self.container.Parent then
			return
		end

		if uiPreferences.FullHideOnToggleKey then
			self.hiddenByKey = not self.hiddenByKey
			self.container.Main.Visible = not self.hiddenByKey
			self.container.MobileToggle.Visible = false

			if not self.hiddenByKey then
				self.docked = false
				self.container.Main.TopBar.Minimize.Text = "-"
				if self.updateLayout then
					self.updateLayout()
				end
			end
		else
			self:toggle()
		end
	end

	function library:destroy()
		if self.toggleBind then
			self.toggleBind.UnBind()
		end

		for _, connection in pairs(self.connections or {}) do
			if connection then
				connection:Disconnect()
			end
		end

		if self.container then
			self.container:Destroy()
		end
	end

	function library:toggle()

		if self.toggling then
			return
		end

		self.toggling = true

		if not self.container or not self.container.Parent then
			self.toggling = false
			return
		end

		if self.docked then
			self:setDocked(false)
		else
			self:setDocked(true)
		end

		self.toggling = false
	end

	-- new modules

	function library:Notify(title, text, callback)

		-- overwrite last notification
		if self.activeNotification then
			self.activeNotification = self.activeNotification()
		end

		-- standard create
		local notification = utility:Create("ImageLabel", {
			Name = "Notification",
			Parent = self.container,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 200, 0, 60),
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.Background,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(4, 4, 296, 296),
			ZIndex = 3,
			ClipsDescendants = true
		}, {
			utility:Create("ImageLabel", {
				Name = "Flash",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Image = "rbxassetid://4641149554",
				ImageColor3 = themes.TextColor,
				ZIndex = 5
			}),
			utility:Create("ImageLabel", {
				Name = "Glow",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, -15, 0, -15),
				Size = UDim2.new(1, 30, 1, 30),
				ZIndex = 2,
				Image = "rbxassetid://5028857084",
				ImageColor3 = themes.Glow,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(24, 24, 276, 276)
			}),
			utility:Create("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 8),
				Size = UDim2.new(1, -40, 0, 16),
				ZIndex = 4,
				Font = Enum.Font.GothamBold,
				TextColor3 = themes.TextColor,
				TextSize = 14.000,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("TextLabel", {
				Name = "Text",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 1, -24),
				Size = UDim2.new(1, -40, 0, 16),
				ZIndex = 4,
				Font = Enum.Font.GothamBold,
				TextColor3 = themes.TextColor,
				TextSize = 12.000,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("ImageButton", {
				Name = "Accept",
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -26, 0, 8),
				Size = UDim2.new(0, 16, 0, 16),
				Image = "rbxassetid://5012538259",
				ImageColor3 = themes.TextColor,
				ZIndex = 4
			}),
			utility:Create("ImageButton", {
				Name = "Decline",
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -26, 1, -24),
				Size = UDim2.new(0, 16, 0, 16),
				Image = "rbxassetid://5012538583",
				ImageColor3 = themes.TextColor,
				ZIndex = 4
			})
		})

		-- dragging
		utility:DraggingEnabled(notification)

		-- position and size
		title = title or "Notification"
		text = text or ""

		notification.Title.Text = title
		notification.Text.Text = text

		local padding = 10
		local textSize = textService:GetTextSize(text, 12, Enum.Font.GothamBold, Vector2.new(math.huge, 16))
		local camera = workspace.CurrentCamera
		local maxNotificationWidth = camera and math.max(camera.ViewportSize.X - 20, 180) or 420
		maxNotificationWidth = math.min(maxNotificationWidth, 420)
		local notificationWidth = math.clamp(textSize.X + 70, math.min(220, maxNotificationWidth), maxNotificationWidth)

		notification.Position = self.lastNotification or UDim2.new(0, padding, 1, -(notification.AbsoluteSize.Y + padding))
		notification.Size = UDim2.new(0, 0, 0, 60)

		utility:Tween(notification, {Size = UDim2.new(0, notificationWidth, 0, 60)}, 0.14)
		task.wait(uiPreferences.Animations and 0.14 or 0)

		notification.ClipsDescendants = false
		utility:Tween(notification.Flash, {
			Size = UDim2.new(0, 0, 0, 60),
			Position = UDim2.new(1, 0, 0, 0)
		}, 0.14)

		-- callbacks
		local active = true
		local close = function()

			if not active then
				return
			end

			active = false
			notification.ClipsDescendants = true

			self.lastNotification = notification.Position
			notification.Flash.Position = UDim2.new(0, 0, 0, 0)
			utility:Tween(notification.Flash, {Size = UDim2.new(1, 0, 1, 0)}, 0.14)

			task.wait(uiPreferences.Animations and 0.14 or 0)
			utility:Tween(notification, {
				Size = UDim2.new(0, 0, 0, 60),
				Position = notification.Position + UDim2.new(0, notificationWidth, 0, 0)
			}, 0.14)

			task.wait(uiPreferences.Animations and 0.14 or 0)
			notification:Destroy()
		end

		self.activeNotification = close

		-- Notifications never remain on-screen longer than roughly 1.5 seconds,
		-- including their lightweight closing animation.
		task.delay(1.1, close)

		notification.Accept.MouseButton1Click:Connect(function()

			if not active then
				return
			end

			if callback then
				utility:Call(callback, true)
			end

			close()
		end)

		notification.Decline.MouseButton1Click:Connect(function()

			if not active then
				return
			end

			if callback then
				utility:Call(callback, false)
			end

			close()
		end)
	end

	function section:addPlayerInfo(targetPlayer)
		targetPlayer = targetPlayer or player

		local card = utility:Create("ImageLabel", {
			Name = "PlayerInfo",
			Parent = self.container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 62),
			ZIndex = 2,
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.DarkContrast,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(2, 2, 298, 298)
		}, {
			utility:Create("ImageLabel", {
				Name = "Avatar",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = themes.LightContrast,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 9, 0.5, 0),
				Size = UDim2.new(0, 44, 0, 44),
				ZIndex = 3,
				Image = "",
				ScaleType = Enum.ScaleType.Crop
			}, {
				utility:Create("UICorner", {
					CornerRadius = UDim.new(1, 0)
				}),
				utility:Create("UIStroke", {
					Color = themes.Accent,
					Thickness = 1,
					Transparency = 0.35
				})
			}),
			utility:Create("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 64, 0, 11),
				Size = UDim2.new(1, -74, 0, 20),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = targetPlayer.DisplayName,
				TextColor3 = themes.TextColor,
				TextSize = 14,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("TextLabel", {
				Name = "Username",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 64, 0, 32),
				Size = UDim2.new(1, -88, 0, 18),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = "@" .. targetPlayer.Name,
				TextColor3 = themes.MutedText,
				TextSize = 12,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("Frame", {
				Name = "Status",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = themes.Success,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.new(0, 8, 0, 8),
				ZIndex = 4
			}, {
				utility:Create("UICorner", {
					CornerRadius = UDim.new(1, 0)
				})
			})
		})

		table.insert(self.modules, card)
		task.defer(function() self:Resize() end)

		task.spawn(function()
			local success, thumbnail = pcall(function()
				return game:GetService("Players"):GetUserThumbnailAsync(
					targetPlayer.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
			end)

			if success and card.Parent then
				card.Avatar.Image = thumbnail
			end
		end)

		return card
	end

	function section:addLabel(text)
		local label = utility:Create("ImageLabel", {
			Name = "Label",
			Parent = self.container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 2,
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.DarkContrast,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(2, 2, 298, 298)
		}, {
			utility:Create("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -20, 1, 0),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = tostring(text or ""),
				TextColor3 = themes.MutedText,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left
			})
		})

		table.insert(self.modules, label)
		task.defer(function() self:Resize() end)
		return label
	end

	function section:addDivider(title)
		local divider = utility:Create("Frame", {
			Name = "Divider",
			Parent = self.container,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, title and 28 or 14),
			ZIndex = 2
		}, {
			title and utility:Create("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 2, 0, 0),
				Size = UDim2.new(1, -4, 0, 16),
				ZIndex = 3,
				Font = Enum.Font.GothamSemibold,
				Text = string.upper(tostring(title)),
				TextColor3 = themes.MutedText,
				TextSize = 10,
				TextTransparency = 0.12,
				TextXAlignment = Enum.TextXAlignment.Left
			}) or {},
			utility:Create("Frame", {
				Name = "Line",
				BackgroundColor3 = themes.Accent,
				BackgroundTransparency = 0.62,
				BorderSizePixel = 0,
				Position = title and UDim2.new(0, 2, 1, -6) or UDim2.new(0, 2, 0.5, 0),
				Size = UDim2.new(1, -4, 0, 1),
				ZIndex = 3
			})
		})

		table.insert(self.modules, divider)
		task.defer(function() self:Resize() end)
		return divider
	end

	function section:addParagraph(title, text)
		local paragraph = utility:Create("ImageLabel", {
			Name = "Paragraph",
			Parent = self.container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 58),
			ZIndex = 2,
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.DarkContrast,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(2, 2, 298, 298)
		}, {
			utility:Create("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 7),
				Size = UDim2.new(1, -20, 0, 16),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = tostring(title or "Info"),
				TextColor3 = themes.TextColor,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("TextLabel", {
				Name = "Text",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 25),
				Size = UDim2.new(1, -20, 0, 26),
				ZIndex = 3,
				Font = Enum.Font.Gotham,
				Text = tostring(text or ""),
				TextColor3 = themes.MutedText,
				TextSize = 11,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top
			})
		})

		table.insert(self.modules, paragraph)
		task.defer(function() self:Resize() end)
		return paragraph
	end

	function section:addButton(title, callback)
		local button = utility:Create("ImageButton", {
			Name = "Button",
			Parent = self.container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 2,
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.DarkContrast,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(2, 2, 298, 298)
		}, {
			utility:Create("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = themes.TextColor,
				TextSize = 13,
				TextTransparency = 0.10000000149012
			})
		})

		table.insert(self.modules, button)
		task.defer(function() self:Resize() end)

		local debounce

		button.MouseButton1Click:Connect(function()

			if debounce then
				return
			end

			utility:Pop(button, 10)

			debounce = true

			if callback then
				utility:Call(callback, function(...)
					self:updateButton(button, ...)
				end)
			end

			task.delay(0.08, function()
				debounce = false
			end)
		end)

		return button
	end

	function section:addToggle(title, default, callback)
		local toggle = utility:Create("ImageButton", {
			Name = "Toggle",
			Parent = self.container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 2,
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.DarkContrast,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(2, 2, 298, 298)
		},{
			utility:Create("TextLabel", {
				Name = "Title",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0.5, 1),
				Size = UDim2.new(0.5, 0, 1, 0),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = themes.TextColor,
				TextSize = 13,
				TextTransparency = 0.10000000149012,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("ImageLabel", {
				Name = "Button",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -50, 0.5, -8),
				Size = UDim2.new(0, 40, 0, 16),
				ZIndex = 2,
				Image = "rbxassetid://5028857472",
				ImageColor3 = themes.LightContrast,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(2, 2, 298, 298)
			}, {
				utility:Create("ImageLabel", {
					Name = "Frame",
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 2, 0.5, -6),
					Size = UDim2.new(1, -22, 1, -4),
					ZIndex = 2,
					Image = "rbxassetid://5028857472",
					ImageColor3 = themes.TextColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(2, 2, 298, 298)
				})
			})
		})

		table.insert(self.modules, toggle)
		task.defer(function() self:Resize() end)

		local active = default
		self:updateToggle(toggle, nil, active)

		toggle.MouseButton1Click:Connect(function()
			active = not active
			self:updateToggle(toggle, nil, active)

			if callback then
				utility:Call(callback, active, function(...)
					self:updateToggle(toggle, ...)
				end)
			end
		end)

		return toggle
	end

	function section:addTextbox(title, default, callback)
		local textbox = utility:Create("ImageButton", {
			Name = "Textbox",
			Parent = self.container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 2,
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.DarkContrast,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(2, 2, 298, 298)
		}, {
			utility:Create("TextLabel", {
				Name = "Title",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0.5, 1),
				Size = UDim2.new(0.5, 0, 1, 0),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = themes.TextColor,
				TextSize = 13,
				TextTransparency = 0.10000000149012,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("ImageLabel", {
				Name = "Button",
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -110, 0.5, -8),
				Size = UDim2.new(0, 100, 0, 16),
				ZIndex = 2,
				Image = "rbxassetid://5028857472",
				ImageColor3 = themes.LightContrast,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(2, 2, 298, 298)
			}, {
				utility:Create("TextBox", {
					Name = "Textbox",
					BackgroundTransparency = 1,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Position = UDim2.new(0, 5, 0, 0),
					Size = UDim2.new(1, -10, 1, 0),
					ZIndex = 3,
					Font = Enum.Font.GothamBold,
					Text = default or "",
					TextColor3 = themes.TextColor,
					TextSize = 11
				})
			})
		})

		table.insert(self.modules, textbox)
		task.defer(function() self:Resize() end)

		local button = textbox.Button
		local input = button.Textbox

		textbox.MouseButton1Click:Connect(function()

			if textbox.Button.Size ~= UDim2.new(0, 100, 0, 16) then
				return
			end

			utility:Tween(textbox.Button, {
				Size = UDim2.new(0, 200, 0, 16),
				Position = UDim2.new(1, -210, 0.5, -8)
			}, 0.2)

			task.wait()

			input.TextXAlignment = Enum.TextXAlignment.Left
			input:CaptureFocus()
		end)

		input:GetPropertyChangedSignal("Text"):Connect(function()

			if button.ImageTransparency == 0 and (button.Size == UDim2.new(0, 200, 0, 16) or button.Size == UDim2.new(0, 100, 0, 16)) then
				utility:Pop(button, 10)
			end

			if callback then
				utility:Call(callback, input.Text, nil, function(...)
					self:updateTextbox(textbox, ...)
				end)
			end
		end)

		input.FocusLost:Connect(function()

			input.TextXAlignment = Enum.TextXAlignment.Center

			utility:Tween(textbox.Button, {
				Size = UDim2.new(0, 100, 0, 16),
				Position = UDim2.new(1, -110, 0.5, -8)
			}, 0.2)

			if callback then
				utility:Call(callback, input.Text, true, function(...)
					self:updateTextbox(textbox, ...)
				end)
			end
		end)

		return textbox
	end

	function section:addKeybind(title, default, callback, changedCallback)
		local keybind = utility:Create("ImageButton", {
			Name = "Keybind",
			Parent = self.container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 2,
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.DarkContrast,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(2, 2, 298, 298)
		}, {
			utility:Create("TextLabel", {
				Name = "Title",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0.5, 1),
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = themes.TextColor,
				TextSize = 12,
				TextTransparency = 0.10000000149012,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("ImageLabel", {
				Name = "Button",
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -110, 0.5, -8),
				Size = UDim2.new(0, 100, 0, 16),
				ZIndex = 2,
				Image = "rbxassetid://5028857472",
				ImageColor3 = themes.LightContrast,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(2, 2, 298, 298)
			}, {
				utility:Create("TextLabel", {
					Name = "Text",
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Size = UDim2.new(1, 0, 1, 0),
					ZIndex = 3,
					Font = Enum.Font.GothamBold,
					Text = default and default.Name or "None",
					TextColor3 = themes.TextColor,
					TextSize = 11
				})
			})
		})

		table.insert(self.modules, keybind)
		task.defer(function() self:Resize() end)

		local text = keybind.Button.Text
		local button = keybind.Button

		local animate = function()
			if button.ImageTransparency == 0 then
				utility:Pop(button, 10)
			end
		end

		self.binds[keybind] = {callback = function()
			animate()

			if callback then
				utility:Call(callback, function(...)
					self:updateKeybind(keybind, ...)
				end)
			end
		end}

		if default and callback then
			self:updateKeybind(keybind, nil, default)
		end

		keybind.MouseButton1Click:Connect(function()

			animate()

			if self.binds[keybind].connection then -- unbind
				return self:updateKeybind(keybind)
			end

			if text.Text == "None" then -- new bind
				text.Text = "..."

				local key = utility:KeyPressed()

				self:updateKeybind(keybind, nil, key.KeyCode)
				animate()

				if changedCallback then
					utility:Call(changedCallback, key, function(...)
						self:updateKeybind(keybind, ...)
					end)
				end
			end
		end)

		return keybind
	end

	function section:addColorPicker(title, default, callback)
		local colorpicker = utility:Create("ImageButton", {
			Name = "ColorPicker",
			Parent = self.container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 2,
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.DarkContrast,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(2, 2, 298, 298)
		},{
			utility:Create("TextLabel", {
				Name = "Title",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0.5, 1),
				Size = UDim2.new(0.5, 0, 1, 0),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = themes.TextColor,
				TextSize = 13,
				TextTransparency = 0.10000000149012,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("ImageButton", {
				Name = "Button",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -50, 0.5, -7),
				Size = UDim2.new(0, 40, 0, 14),
				ZIndex = 2,
				Image = "rbxassetid://5028857472",
				ImageColor3 = Color3.fromRGB(255, 255, 255),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(2, 2, 298, 298)
			})
		})

		local tab = utility:Create("ImageLabel", {
			Name = "ColorPicker",
			Parent = self.page.library.container,
			BackgroundTransparency = 1,
			Position = UDim2.new(0.75, 0, 0.400000006, 0),
			Selectable = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(0, 162, 0, 169),
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.Background,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(2, 2, 298, 298),
			Visible = false,
		}, {
			utility:Create("ImageLabel", {
				Name = "Glow",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, -15, 0, -15),
				Size = UDim2.new(1, 30, 1, 30),
				ZIndex = 0,
				Image = "rbxassetid://5028857084",
				ImageColor3 = themes.Glow,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(22, 22, 278, 278)
			}),
			utility:Create("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 8),
				Size = UDim2.new(1, -40, 0, 16),
				ZIndex = 2,
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = themes.TextColor,
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("ImageButton", {
				Name = "Close",
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -26, 0, 8),
				Size = UDim2.new(0, 16, 0, 16),
				ZIndex = 2,
				Image = "rbxassetid://5012538583",
				ImageColor3 = themes.TextColor
			}),
			utility:Create("Frame", {
				Name = "Container",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 8, 0, 32),
				Size = UDim2.new(1, -18, 1, -40)
			}, {
				utility:Create("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 6)
				}),
				utility:Create("ImageButton", {
					Name = "Canvas",
					BackgroundTransparency = 1,
					BorderColor3 = themes.LightContrast,
					Size = UDim2.new(1, 0, 0, 60),
					AutoButtonColor = false,
					Image = "rbxassetid://5108535320",
					ImageColor3 = Color3.fromRGB(255, 0, 0),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(2, 2, 298, 298)
				}, {
					utility:Create("ImageLabel", {
						Name = "White_Overlay",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 60),
						Image = "rbxassetid://5107152351",
						SliceCenter = Rect.new(2, 2, 298, 298)
					}),
					utility:Create("ImageLabel", {
						Name = "Black_Overlay",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 60),
						Image = "rbxassetid://5107152095",
						SliceCenter = Rect.new(2, 2, 298, 298)
					}),
					utility:Create("ImageLabel", {
						Name = "Cursor",
						BackgroundColor3 = themes.TextColor,
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1.000,
						Size = UDim2.new(0, 10, 0, 10),
						Position = UDim2.new(0, 0, 0, 0),
						Image = "rbxassetid://5100115962",
						SliceCenter = Rect.new(2, 2, 298, 298)
					})
				}),
				utility:Create("ImageButton", {
					Name = "Color",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 0, 4),
					Selectable = false,
					Size = UDim2.new(1, 0, 0, 16),
					ZIndex = 2,
					AutoButtonColor = false,
					Image = "rbxassetid://5028857472",
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(2, 2, 298, 298)
				}, {
					utility:Create("Frame", {
						Name = "Select",
						BackgroundColor3 = themes.TextColor,
						BorderSizePixel = 1,
						Position = UDim2.new(1, 0, 0, 0),
						Size = UDim2.new(0, 2, 1, 0),
						ZIndex = 2
					}),
					utility:Create("UIGradient", { -- rainbow canvas
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
							ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
							ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
							ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
							ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 0, 255)),
							ColorSequenceKeypoint.new(0.82, Color3.fromRGB(255, 0, 255)),
							ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
						})
					})
				}),
				utility:Create("Frame", {
					Name = "Inputs",
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 10, 0, 158),
					Size = UDim2.new(1, 0, 0, 16)
				}, {
					utility:Create("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 6)
					}),
					utility:Create("ImageLabel", {
						Name = "R",
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(0.305, 0, 1, 0),
						ZIndex = 2,
						Image = "rbxassetid://5028857472",
						ImageColor3 = themes.DarkContrast,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(2, 2, 298, 298)
					}, {
						utility:Create("TextLabel", {
							Name = "Text",
							BackgroundTransparency = 1,
							Size = UDim2.new(0.400000006, 0, 1, 0),
							ZIndex = 2,
							Font = Enum.Font.GothamBold,
							Text = "R:",
							TextColor3 = themes.TextColor,
							TextSize = 10.000
						}),
						utility:Create("TextBox", {
							Name = "Textbox",
							BackgroundTransparency = 1,
							Position = UDim2.new(0.300000012, 0, 0, 0),
							Size = UDim2.new(0.600000024, 0, 1, 0),
							ZIndex = 2,
							Font = Enum.Font.GothamBold,
							PlaceholderColor3 = themes.DarkContrast,
							Text = "255",
							TextColor3 = themes.TextColor,
							TextSize = 10.000
						})
					}),
					utility:Create("ImageLabel", {
						Name = "G",
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(0.305, 0, 1, 0),
						ZIndex = 2,
						Image = "rbxassetid://5028857472",
						ImageColor3 = themes.DarkContrast,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(2, 2, 298, 298)
					}, {
						utility:Create("TextLabel", {
							Name = "Text",
							BackgroundTransparency = 1,
							ZIndex = 2,
							Size = UDim2.new(0.400000006, 0, 1, 0),
							Font = Enum.Font.GothamBold,
							Text = "G:",
							TextColor3 = themes.TextColor,
							TextSize = 10.000
						}),
						utility:Create("TextBox", {
							Name = "Textbox",
							BackgroundTransparency = 1,
							Position = UDim2.new(0.300000012, 0, 0, 0),
							Size = UDim2.new(0.600000024, 0, 1, 0),
							ZIndex = 2,
							Font = Enum.Font.GothamBold,
							Text = "255",
							TextColor3 = themes.TextColor,
							TextSize = 10.000
						})
					}),
					utility:Create("ImageLabel", {
						Name = "B",
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(0.305, 0, 1, 0),
						ZIndex = 2,
						Image = "rbxassetid://5028857472",
						ImageColor3 = themes.DarkContrast,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(2, 2, 298, 298)
					}, {
						utility:Create("TextLabel", {
							Name = "Text",
							BackgroundTransparency = 1,
							Size = UDim2.new(0.400000006, 0, 1, 0),
							ZIndex = 2,
							Font = Enum.Font.GothamBold,
							Text = "B:",
							TextColor3 = themes.TextColor,
							TextSize = 10.000
						}),
						utility:Create("TextBox", {
							Name = "Textbox",
							BackgroundTransparency = 1,
							Position = UDim2.new(0.300000012, 0, 0, 0),
							Size = UDim2.new(0.600000024, 0, 1, 0),
							ZIndex = 2,
							Font = Enum.Font.GothamBold,
							Text = "255",
							TextColor3 = themes.TextColor,
							TextSize = 10.000
						})
					}),
				}),
				utility:Create("ImageButton", {
					Name = "Button",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 20),
					ZIndex = 2,
					Image = "rbxassetid://5028857472",
					ImageColor3 = themes.DarkContrast,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(2, 2, 298, 298)
				}, {
					utility:Create("TextLabel", {
						Name = "Text",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 1, 0),
						ZIndex = 3,
						Font = Enum.Font.GothamBold,
						Text = "Submit",
						TextColor3 = themes.TextColor,
						TextSize = 11.000
					})
				})
			})
		})

		utility:DraggingEnabled(tab)
		table.insert(self.modules, colorpicker)
		task.defer(function() self:Resize() end)

		local allowed = {
			[""] = true
		}

		local canvas = tab.Container.Canvas
		local color = tab.Container.Color

		local canvasSize, canvasPosition = canvas.AbsoluteSize, canvas.AbsolutePosition
		local colorSize, colorPosition = color.AbsoluteSize, color.AbsolutePosition

		local draggingColor, draggingCanvas

		local color3 = default or Color3.fromRGB(255, 255, 255)
		local hue, sat, brightness = 0, 0, 1
		local rgb = {
			r = 255,
			g = 255,
			b = 255
		}

		self.colorpickers[colorpicker] = {
			tab = tab,
			callback = function(prop, value)
				rgb[prop] = value
				hue, sat, brightness = Color3.toHSV(Color3.fromRGB(rgb.r, rgb.g, rgb.b))
			end
		}

		local onChanged = callback
		local emitColor = function(value)
			if onChanged then
				local success = utility:Call(onChanged, value, function(...)
					self:updateColorPicker(colorpicker, ...)
				end)
				if not success then
					onChanged = nil
				end
			end
		end

		utility:DraggingEnded(function()
			draggingColor, draggingCanvas = false, false
		end)

		if default then
			self:updateColorPicker(colorpicker, nil, default)

			hue, sat, brightness = Color3.toHSV(default)
			default = Color3.fromHSV(hue, sat, brightness)

			for i, prop in pairs({"r", "g", "b"}) do
				rgb[prop] = default[prop:upper()] * 255
			end
		end

		for i, container in pairs(tab.Container.Inputs:GetChildren()) do
			if container:IsA("ImageLabel") then
				local textbox = container.Textbox
				local focused

				textbox.Focused:Connect(function()
					focused = true
				end)

				textbox.FocusLost:Connect(function()
					focused = false

					if not tonumber(textbox.Text) then
						textbox.Text = math.floor(rgb[container.Name:lower()])
					end
				end)

				textbox:GetPropertyChangedSignal("Text"):Connect(function()
					local text = textbox.Text

					if not allowed[text] and not tonumber(text) then
						textbox.Text = text:sub(1, #text - 1)
					elseif focused and not allowed[text] then
						rgb[container.Name:lower()] = math.clamp(tonumber(textbox.Text), 0, 255)

						local color3 = Color3.fromRGB(rgb.r, rgb.g, rgb.b)
						hue, sat, brightness = Color3.toHSV(color3)

						self:updateColorPicker(colorpicker, nil, color3)
						emitColor(color3)
					end
				end)
			end
		end

		canvas.InputBegan:Connect(function(currentInput)
			if currentInput.UserInputType ~= Enum.UserInputType.MouseButton1 and currentInput.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			draggingCanvas = true

			while draggingCanvas do

				local x = currentInput.UserInputType == Enum.UserInputType.Touch and currentInput.Position.X or mouse.X
				local y = currentInput.UserInputType == Enum.UserInputType.Touch and currentInput.Position.Y or mouse.Y

				sat = math.clamp((x - canvasPosition.X) / canvasSize.X, 0, 1)
				brightness = 1 - math.clamp((y - canvasPosition.Y) / canvasSize.Y, 0, 1)

				color3 = Color3.fromHSV(hue, sat, brightness)

				for i, prop in pairs({"r", "g", "b"}) do
					rgb[prop] = color3[prop:upper()] * 255
				end

				self:updateColorPicker(colorpicker, nil, {hue, sat, brightness})
				utility:Tween(canvas.Cursor, {Position = UDim2.new(sat, 0, 1 - brightness, 0)}, 0.1) -- overwrite

				emitColor(color3)
				utility:Wait()
			end
		end)

		color.InputBegan:Connect(function(currentInput)
			if currentInput.UserInputType ~= Enum.UserInputType.MouseButton1 and currentInput.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			draggingColor = true

			while draggingColor do

				local pointerX = currentInput.UserInputType == Enum.UserInputType.Touch and currentInput.Position.X or mouse.X
				hue = 1 - math.clamp(1 - ((pointerX - colorPosition.X) / colorSize.X), 0, 1)
				color3 = Color3.fromHSV(hue, sat, brightness)

				for i, prop in pairs({"r", "g", "b"}) do
					rgb[prop] = color3[prop:upper()] * 255
				end

				local x = hue -- hue is updated
				self:updateColorPicker(colorpicker, nil, {hue, sat, brightness})
				utility:Tween(tab.Container.Color.Select, {Position = UDim2.new(x, 0, 0, 0)}, 0.1) -- overwrite

				emitColor(color3)
				utility:Wait()
			end
		end)

		-- click events
		local button = colorpicker.Button
		local toggle, debounce, animate

		lastColor = Color3.fromHSV(hue, sat, brightness)
		animate = function(visible, overwrite)

			if overwrite then

				if not toggle then
					return
				end

				if debounce then
					while debounce do
						utility:Wait()
					end
				end
			elseif not overwrite then
				if debounce then
					return
				end

				if button.ImageTransparency == 0 then
					utility:Pop(button, 10)
				end
			end

			toggle = visible
			debounce = true

			if visible then

				if self.page.library.activePicker and self.page.library.activePicker ~= animate then
					self.page.library.activePicker(nil, true)
				end

				self.page.library.activePicker = animate
				lastColor = Color3.fromHSV(hue, sat, brightness)

				local x1, x2 = button.AbsoluteSize.X / 2, 162--tab.AbsoluteSize.X
				local px, py = button.AbsolutePosition.X, button.AbsolutePosition.Y

				tab.ClipsDescendants = true
				tab.Visible = true
				tab.Size = UDim2.new(0, 0, 0, 0)

				tab.Position = UDim2.new(0, x1 + x2 + px, 0, py)
				utility:Tween(tab, {Size = UDim2.new(0, 162, 0, 169)}, 0.14)

				-- update size and position
				task.wait(uiPreferences.Animations and 0.14 or 0)
				tab.ClipsDescendants = false

				canvasSize, canvasPosition = canvas.AbsoluteSize, canvas.AbsolutePosition
				colorSize, colorPosition = color.AbsoluteSize, color.AbsolutePosition
			else
				utility:Tween(tab, {Size = UDim2.new(0, 0, 0, 0)}, 0.14)
				tab.ClipsDescendants = true

				task.wait(uiPreferences.Animations and 0.14 or 0)
				tab.Visible = false
			end

			debounce = false
		end

		local toggleTab = function()
			animate(not toggle)
		end

		button.MouseButton1Click:Connect(toggleTab)
		colorpicker.MouseButton1Click:Connect(toggleTab)

		tab.Container.Button.MouseButton1Click:Connect(function()
			animate()
		end)

		tab.Close.MouseButton1Click:Connect(function()
			self:updateColorPicker(colorpicker, nil, lastColor)
			animate()
		end)

		return colorpicker
	end

	function section:addSlider(title, default, min, max, callback)
		local slider = utility:Create("ImageButton", {
			Name = "Slider",
			Parent = self.container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0.292817682, 0, 0.299145311, 0),
			Size = UDim2.new(1, 0, 0, 50),
			ZIndex = 2,
			Image = "rbxassetid://5028857472",
			ImageColor3 = themes.DarkContrast,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(2, 2, 298, 298)
		}, {
			utility:Create("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 6),
				Size = UDim2.new(0.5, 0, 0, 16),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = themes.TextColor,
				TextSize = 12,
				TextTransparency = 0.10000000149012,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			utility:Create("TextBox", {
				Name = "TextBox",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -30, 0, 6),
				Size = UDim2.new(0, 20, 0, 16),
				ZIndex = 3,
				Font = Enum.Font.GothamBold,
				Text = default or min,
				TextColor3 = themes.TextColor,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right
			}),
			utility:Create("TextLabel", {
				Name = "Slider",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 28),
				Size = UDim2.new(1, -20, 0, 16),
				ZIndex = 3,
				Text = "",
			}, {
				utility:Create("ImageLabel", {
					Name = "Bar",
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(1, 0, 0, 4),
					ZIndex = 3,
					Image = "rbxassetid://5028857472",
					ImageColor3 = themes.LightContrast,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(2, 2, 298, 298)
				}, {
					utility:Create("ImageLabel", {
						Name = "Fill",
						BackgroundTransparency = 1,
						Size = UDim2.new(0.8, 0, 1, 0),
						ZIndex = 3,
						Image = "rbxassetid://5028857472",
						ImageColor3 = themes.TextColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(2, 2, 298, 298)
					}, {
						utility:Create("ImageLabel", {
							Name = "Circle",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							ImageTransparency = 1.000,
							ImageColor3 = themes.TextColor,
							Position = UDim2.new(1, 0, 0.5, 0),
							Size = UDim2.new(0, 10, 0, 10),
							ZIndex = 3,
							Image = "rbxassetid://4608020054"
						})
					})
				})
			})
		})

		table.insert(self.modules, slider)
		task.defer(function() self:Resize() end)

		local allowed = {
			[""] = true,
			["-"] = true
		}

		local textbox = slider.TextBox
		local circle = slider.Slider.Bar.Fill.Circle

		local value = default or min
		local dragging

		local onChanged = callback
		local emitValue = function(value)
			if onChanged then
				local success = utility:Call(onChanged, value, function(...)
					self:updateSlider(slider, ...)
				end)
				if not success then
					onChanged = nil
				end
			end
		end

		self:updateSlider(slider, nil, value, min, max)

		utility:DraggingEnded(function()
			dragging = false
		end)

		slider.InputBegan:Connect(function(currentInput)
			if currentInput.UserInputType ~= Enum.UserInputType.MouseButton1 and currentInput.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			dragging = true

			while dragging do
				utility:Tween(circle, {ImageTransparency = 0}, 0.1)

				local pointerX = currentInput.UserInputType == Enum.UserInputType.Touch and currentInput.Position.X or mouse.X
				value = self:updateSlider(slider, nil, nil, min, max, value, pointerX)
				emitValue(value)

				utility:Wait()
			end

			wait(0.5)
			utility:Tween(circle, {ImageTransparency = 1}, 0.2)
		end)

		textbox.FocusLost:Connect(function()
			if not tonumber(textbox.Text) then
				value = self:updateSlider(slider, nil, default or min, min, max)
				emitValue(value)
			end
		end)

		textbox:GetPropertyChangedSignal("Text"):Connect(function()
			local text = textbox.Text

			if not allowed[text] and not tonumber(text) then
				textbox.Text = text:sub(1, #text - 1)
			elseif not allowed[text] then
				value = self:updateSlider(slider, nil, tonumber(text) or value, min, max)
				emitValue(value)
			end
		end)

		return slider
	end

	function section:addDropdown(title, list, callback)
		local dropdown = utility:Create("Frame", {
			Name = "Dropdown",
			Parent = self.container,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 30),
			ClipsDescendants = true
		}, {
			utility:Create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4)
			}),
			utility:Create("ImageLabel", {
				Name = "Search",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 30),
				ZIndex = 2,
				Image = "rbxassetid://5028857472",
				ImageColor3 = themes.DarkContrast,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(2, 2, 298, 298)
			}, {
				utility:Create("TextBox", {
					Name = "TextBox",
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Position = UDim2.new(0, 10, 0.5, 1),
					Size = UDim2.new(1, -42, 1, 0),
					ZIndex = 3,
					Font = Enum.Font.GothamBold,
					Text = title,
					TextColor3 = themes.TextColor,
					TextSize = 12,
					TextTransparency = 0.10000000149012,
					TextXAlignment = Enum.TextXAlignment.Left
				}),
				utility:Create("ImageButton", {
					Name = "Button",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.new(1, -28, 0.5, -9),
					Size = UDim2.new(0, 18, 0, 18),
					ZIndex = 3,
					Image = "rbxassetid://5012539403",
					ImageColor3 = themes.TextColor,
					SliceCenter = Rect.new(2, 2, 298, 298)
				})
			}),
			utility:Create("ImageLabel", {
				Name = "List",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, -34),
				ZIndex = 2,
				Image = "rbxassetid://5028857472",
				ImageColor3 = themes.Background,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(2, 2, 298, 298)
			}, {
				utility:Create("ScrollingFrame", {
					Name = "Frame",
					Active = true,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 4, 0, 4),
					Size = UDim2.new(1, -8, 1, -8),
					CanvasPosition = Vector2.new(0, 28),
					CanvasSize = UDim2.new(0, 0, 0, 120),
					ZIndex = 2,
					ScrollBarThickness = 3,
					ScrollBarImageColor3 = themes.DarkContrast
				}, {
					utility:Create("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 4)
					})
				})
			})
		})

		table.insert(self.modules, dropdown)
		task.defer(function() self:Resize() end)

		local search = dropdown.Search
		local focused

		list = list or {}

		search.Button.MouseButton1Click:Connect(function()
			if search.Button.Rotation == 0 then
				self:updateDropdown(dropdown, nil, list, callback)
			else
				self:updateDropdown(dropdown, nil, nil, callback)
			end
		end)

		search.TextBox.Focused:Connect(function()
			if search.Button.Rotation == 0 then
				self:updateDropdown(dropdown, nil, list, callback)
			end

			focused = true
		end)

		search.TextBox.FocusLost:Connect(function()
			focused = false
		end)

		search.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
			if focused then
				local list = utility:Sort(search.TextBox.Text, list)
				list = #list ~= 0 and list

				self:updateDropdown(dropdown, nil, list, callback)
			end
		end)

		dropdown:GetPropertyChangedSignal("Size"):Connect(function()
			self:Resize()
		end)

		return dropdown
	end

	-- class functions

	function library:SelectPage(page, toggle)

		if toggle and self.focusedPage == page then -- already selected
			return
		end

		local button = page.button
		local pageStep = uiPreferences.Animations and 0.04 or 0

		if toggle then
			-- page button
			button.Title.TextTransparency = 0
			button.Title.Font = Enum.Font.GothamBold
			utility:Tween(button, {BackgroundTransparency = 0.86}, 0.12)
			utility:Tween(button.Indicator, {BackgroundTransparency = 0}, 0.15)

			if button:FindFirstChild("Icon") then
				button.Icon.ImageTransparency = 0
			end

			-- update selected page
			local focusedPage = self.focusedPage
			self.focusedPage = page

			if focusedPage then
				self:SelectPage(focusedPage)
			end

			-- sections
			local existingSections = focusedPage and #focusedPage.sections or 0
			local sectionsRequired = #page.sections - existingSections

			page:Resize()

			for i, section in pairs(page.sections) do
				section.container.Parent.ImageTransparency = 0
			end

			if sectionsRequired < 0 then -- "hides" some sections
				for i = existingSections, #page.sections + 1, -1 do
					local section = focusedPage.sections[i].container.Parent

					utility:Tween(section, {ImageTransparency = 1}, 0.1)
				end
			end

			task.wait(pageStep)
			page.container.Visible = true

			if focusedPage then
				focusedPage.container.Visible = false
			end

			if sectionsRequired > 0 then -- "creates" more section
				for i = existingSections + 1, #page.sections do
					local section = page.sections[i].container.Parent

					section.ImageTransparency = 1
					utility:Tween(section, {ImageTransparency = 0}, 0.05)
				end
			end

			task.wait(pageStep)

			for i, section in pairs(page.sections) do

				utility:Tween(section.container.Title, {TextTransparency = 0}, 0.1)
				section:Resize(true)

				task.wait(pageStep)
			end

			task.wait(pageStep)
			page:Resize(true)
		else
			-- page button
			button.Title.Font = Enum.Font.GothamBold
			button.Title.TextTransparency = 0.35
			utility:Tween(button, {BackgroundTransparency = 1}, 0.12)
			utility:Tween(button.Indicator, {BackgroundTransparency = 1}, 0.15)

			if button:FindFirstChild("Icon") then
				button.Icon.ImageTransparency = 0.65
			end

			-- sections
			for i, section in pairs(page.sections) do
				utility:Tween(section.container.Parent, {Size = UDim2.new(1, -10, 0, 28)}, 0.1)
				utility:Tween(section.container.Title, {TextTransparency = 1}, 0.1)
			end

			task.wait(pageStep)

			page.lastPosition = page.container.CanvasPosition.Y
			page:Resize()
		end
	end

	function page:Resize(scroll)
		local padding = 10
		local size = 0

		for i, section in pairs(self.sections) do
			size = size + section.container.Parent.AbsoluteSize.Y + padding
		end

		self.container.CanvasSize = UDim2.new(0, 0, 0, size)
		self.container.ScrollBarImageTransparency = size > self.container.AbsoluteSize.Y and 0 or 1

		if scroll then
			utility:Tween(self.container, {CanvasPosition = Vector2.new(0, self.lastPosition or 0)}, 0.2)
		end
	end

	function section:Resize(smooth)

		if self.page.library.focusedPage ~= self.page then
			return
		end

		local padding = 4
		local size = (4 * padding) + self.container.Title.AbsoluteSize.Y -- offset

		for i, module in pairs(self.modules) do
			size = size + module.AbsoluteSize.Y + padding
		end

		if smooth then
			utility:Tween(self.container.Parent, {Size = UDim2.new(1, -10, 0, size)}, 0.05)
		else
			self.container.Parent.Size = UDim2.new(1, -10, 0, size)
			self.page:Resize()
		end
	end

	function section:getModule(info)

		if table.find(self.modules, info) then
			return info
		end

		for i, module in pairs(self.modules) do
			local textObject = module:FindFirstChild("Title") or module:FindFirstChild("TextBox", true)
			if textObject and textObject.Text == info then
				return module
			end
		end

		error("No module found under "..tostring(info))
	end

	-- updates

	function section:updateButton(button, title)
		button = self:getModule(button)

		button.Title.Text = title
	end

	function section:updateToggle(toggle, title, value)
		toggle = self:getModule(toggle)

		local position = {
			In = UDim2.new(0, 2, 0.5, -6),
			Out = UDim2.new(0, 20, 0.5, -6)
		}

		local frame = toggle.Button.Frame
		local isEnabled = value == true
		value = isEnabled and "Out" or "In"

		if title then
			toggle.Title.Text = title
		end

		utility:Tween(frame, {
			Size = UDim2.new(1, -22, 1, -9),
			Position = position[value] + UDim2.new(0, 0, 0, 2.5),
			ImageColor3 = isEnabled and themes.Success or themes.Danger
		}, 0.12)

		task.wait(uiPreferences.Animations and 0.08 or 0)
		utility:Tween(frame, {
			Size = UDim2.new(1, -22, 1, -4),
			Position = position[value]
		}, 0.1)
	end

	function section:updateTextbox(textbox, title, value)
		textbox = self:getModule(textbox)

		if title then
			textbox.Title.Text = title
		end

		if value then
			textbox.Button.Textbox.Text = value
		end

	end

	function section:updateKeybind(keybind, title, key)
		keybind = self:getModule(keybind)

		local text = keybind.Button.Text
		local bind = self.binds[keybind]

		if title then
			keybind.Title.Text = title
		end

		if bind.connection then
			bind.connection = bind.connection:UnBind()
		end

		if key then
			self.binds[keybind].connection = utility:BindToKey(key, bind.callback)
			text.Text = key.Name
		else
			text.Text = "None"
		end
	end

	function section:updateColorPicker(colorpicker, title, color)
		colorpicker = self:getModule(colorpicker)

		local picker = self.colorpickers[colorpicker]
		local tab = picker.tab
		local callback = picker.callback

		if title then
			colorpicker.Title.Text = title
			tab.Title.Text = title
		end

		local color3
		local hue, sat, brightness

		if type(color) == "table" then
			hue, sat, brightness = unpack(color)
			color3 = Color3.fromHSV(hue, sat, brightness)
		else
			color3 = color
			hue, sat, brightness = Color3.toHSV(color3)
		end

		utility:Tween(colorpicker.Button, {ImageColor3 = color3}, 0.5)
		utility:Tween(tab.Container.Color.Select, {Position = UDim2.new(hue, 0, 0, 0)}, 0.1)

		utility:Tween(tab.Container.Canvas, {ImageColor3 = Color3.fromHSV(hue, 1, 1)}, 0.5)
		utility:Tween(tab.Container.Canvas.Cursor, {Position = UDim2.new(sat, 0, 1 - brightness, 0)}, 0.5)

		for i, container in pairs(tab.Container.Inputs:GetChildren()) do
			if container:IsA("ImageLabel") then
				local value = math.clamp(color3[container.Name], 0, 1) * 255

				container.Textbox.Text = math.floor(value)
				--callback(container.Name:lower(), value)
			end
		end
	end

	function section:updateSlider(slider, title, value, min, max, lvalue, pointerX)
		slider = self:getModule(slider)

		if title then
			slider.Title.Text = title
		end

		local bar = slider.Slider.Bar
		local range = max - min
		local barWidth = math.max(bar.AbsoluteSize.X, 1)
		local percent = ((pointerX or mouse.X) - bar.AbsolutePosition.X) / barWidth

		if value then -- support negative ranges
			percent = range == 0 and 0 or (value - min) / range
		end

		percent = math.clamp(percent, 0, 1)
		value = value or math.floor(min + range * percent)

		slider.TextBox.Text = value
		utility:Tween(bar.Fill, {Size = UDim2.new(percent, 0, 1, 0)}, 0.1)

		if value ~= lvalue and slider.ImageTransparency == 0 then
			utility:Pop(slider, 10)
		end

		return value
	end

	function section:updateDropdown(dropdown, title, list, callback)
		dropdown = self:getModule(dropdown)

		if title then
			dropdown.Search.TextBox.Text = title
		end

		local entries = 0

		utility:Pop(dropdown.Search, 10)

		for i, button in pairs(dropdown.List.Frame:GetChildren()) do
			if button:IsA("ImageButton") then
				button:Destroy()
			end
		end

		for i, value in pairs(list or {}) do
			local button = utility:Create("ImageButton", {
				Parent = dropdown.List.Frame,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 30),
				ZIndex = 2,
				Image = "rbxassetid://5028857472",
				ImageColor3 = themes.DarkContrast,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(2, 2, 298, 298)
			}, {
				utility:Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 10, 0, 0),
					Size = UDim2.new(1, -10, 1, 0),
					ZIndex = 3,
					Font = Enum.Font.GothamBold,
					Text = value,
					TextColor3 = themes.TextColor,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTransparency = 0.10000000149012
				})
			})

			button.MouseButton1Click:Connect(function()
				if callback then
					utility:Call(callback, value, function(...)
						self:updateDropdown(dropdown, ...)
					end)
				end

				self:updateDropdown(dropdown, value, nil, callback)
			end)

			entries = entries + 1
		end

		local frame = dropdown.List.Frame

		utility:Tween(dropdown, {Size = UDim2.new(1, 0, 0, (entries == 0 and 30) or math.clamp(entries, 0, 3) * 34 + 38)}, 0.3)
		utility:Tween(dropdown.Search.Button, {Rotation = list and 180 or 0}, 0.3)

		if entries > 3 then

			for i, button in pairs(dropdown.List.Frame:GetChildren()) do
				if button:IsA("ImageButton") then
					button.Size = UDim2.new(1, -6, 0, 30)
				end
			end

			frame.CanvasSize = UDim2.new(0, 0, 0, (entries * 34) - 4)
			frame.ScrollBarImageTransparency = 0
		else
			frame.CanvasSize = UDim2.new(0, 0, 0, 0)
			frame.ScrollBarImageTransparency = 1
		end
	end
end

local playerGui = player:WaitForChild("PlayerGui")
for _, interfaceName in pairs({"ZatevissUI_Interface", "ZatevissHubUI_Interface"}) do
	local previousInterface = playerGui:FindFirstChild(interfaceName)
	if previousInterface then
		previousInterface:Destroy()
	end
end

local interface = library.new("Zateviss Hub UI")
interface:setLogo(ZATEVISS_CONFIG.Logo)

interface:addCategory("Settings")
local settingsPage = interface:addPage("Settings", ZATEVISS_CONFIG.SettingsIcon)
local playerInfoSection = settingsPage:addSection("Player Info")
playerInfoSection:addPlayerInfo(player)

local settingsSection = settingsPage:addSection("UI Settings")
settingsSection:addLabel("Discord: " .. ZATEVISS_CONFIG.Discord)
settingsSection:addButton("Copy Discord Address", function()
	local copied = pcall(function()
		setclipboard(ZATEVISS_CONFIG.Discord)
	end)

	if copied then
		interface:Notify("Discord Copied", ZATEVISS_CONFIG.Discord)
	else
		interface:Notify("Discord", ZATEVISS_CONFIG.Discord)
	end
end)

local themeSection = settingsPage:addSection("Theme & Performance")
themeSection:addParagraph("Panel Layout", "Use categories and section dividers to keep script controls clean.")
themeSection:addDropdown(uiPreferences.Theme, {
	"Zateviss Pro",
	"Obsidian",
	"VS Code Dark",
	"Midnight",
	"Graphite",
	"Dracula"
}, function(themeName)
	interface:applyTheme(themeName)
end)
themeSection:addToggle("UI Glow", uiPreferences.Glow, function(enabled)
	uiPreferences.Glow = enabled
	interface.container.Main.Glow.Visible = enabled
	savePreferences()
end)
themeSection:addToggle("Light Animations", uiPreferences.Animations, function(enabled)
	uiPreferences.Animations = enabled
	savePreferences()
end)
themeSection:addColorPicker("Custom Accent", themes.Accent, function(color)
	interface:setTheme("Accent", color)
end)

local controlsSection = settingsPage:addSection("Controls")
controlsSection:addLabel("Toggle key: PAGE UP")
controlsSection:addToggle("PageUp Full Hide", uiPreferences.FullHideOnToggleKey, function(enabled)
	uiPreferences.FullHideOnToggleKey = enabled
	savePreferences()
end)
controlsSection:addKeybind("Open / Close UI", ZATEVISS_CONFIG.ToggleKey, function()
	interface:toggleVisibility()
end)
controlsSection:addButton("Center Window", function()
	interface:setDocked(false)
	interface.container.Main.Position = UDim2.new(0.5, 0, 0.5, 0)
end)

interface:addCategory("Scripts")

interface.container.Main.Glow.Visible = uiPreferences.Glow
interface:SelectPage(settingsPage, true)
library.instance = interface
library.config = ZATEVISS_CONFIG
library.preferences = uiPreferences
library.themePresets = themePresets

task.defer(function()
	task.wait(0.35)
	interface:Notify("UI Loaded.", "Discord: " .. ZATEVISS_CONFIG.Discord, function(accepted)
		if accepted then
			pcall(function()
				setclipboard(ZATEVISS_CONFIG.Discord)
			end)
		end
	end)
end)

print("Zateviss Hub UI Loaded. - discord.gg/ZBHbk34Mj3")
return library
