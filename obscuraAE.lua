local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local LIB_URL = "https://raw.githubusercontent.com/obscuravs/Window/refs/heads/main/obscura.lua"
local LOGO_URL = "https://raw.githubusercontent.com/obscuravs/Window/refs/heads/main/logo.png"
local DISCORD_LINK = "https://discord.gg/3Eyam42gNQ"
local DISCORD_IMAGE = "rbxthumb://type=Asset&id=114452675067716&w=420&h=420"

local source = game:HttpGet(LIB_URL)
for spanish, english in pairs({
	["Minimizar"] = "Minimize",
	["Maximizar"] = "Maximize",
	["Cerrar"] = "Close",
	["Cancelar"] = "Cancel",
	["¿Deseas cerrar la interfaz?"] = "Do you want to close the interface?",
	["Amigos"] = "Friends",
	["Seguidores"] = "Followers",
	["Siguiendo"] = "Following",
	["No se pudo cargar"] = "Could not load",
}) do
	local pattern = ('"' .. spanish .. '"'):gsub("%p", "%%%0")
	source = source:gsub(pattern, '"' .. english .. '"')
end
local Library = loadstring(source)()

local Window = Library:CreateWindow({
	Author = "By 7.dui, sanoxx",
	FloatBackground = LOGO_URL,
	FloatTransparency = 0,
	Systems = false,
})

Library.LoadImageId(LOGO_URL, function()
	local root = gethui and gethui() or game:GetService("CoreGui")
	local gui = root:FindFirstChild("ObscuraUI")
	local floating = gui and gui:FindFirstChildOfClass("ImageButton")
	if not floating then return end
	for _, child in ipairs(floating:GetChildren()) do
		if child:IsA("ImageLabel") or child:IsA("TextLabel") then
			child.Visible = false
		end
	end
end)

local Home = Window:Tab({ Title = "Home", Icon = "house" })
local Profile = Home:SubTab("Profile")

Profile:Section({ Title = "Information", Icon = "user" })

local gameName = Profile:Note({ Title = "Game Name", Text = "Loading..." })
Profile:Label({ Title = "Place ID", Value = tostring(game.PlaceId) })
local playerCount = Profile:Label({ Title = "Players", Value = "..." })

local executor = "Unknown"
pcall(function()
	local identify = identifyexecutor or getexecutorname
	local name = identify()
	if name then executor = tostring(name) end
end)
Profile:Label({ Title = "Executor", Value = executor })

local localTime = Profile:Label({ Title = "Local Time", Value = os.date("%I:%M:%S %p") })

Profile:Section({ Title = "Discord", Icon = "message-circle" })
Profile:Image({ Image = DISCORD_IMAGE, AspectRatio = 3 })

for _, object in ipairs(Profile.scroll:GetDescendants()) do
	if object:IsA("ImageLabel") and object.Image == DISCORD_IMAGE then
		object.ScaleType = Enum.ScaleType.Fit
		object.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
		object.BackgroundTransparency = 0
	end
end

Profile:Button({
	Title = "discord.gg/3Eyam42gNQ",
	Text = "Copy",
	Callback = function()
		local copy = setclipboard or toclipboard
		local ok = copy ~= nil and pcall(copy, DISCORD_LINK)
		Window:Notify({
			Title = ok and "Link copied" or "Could not copy",
			Content = "discord.gg/3Eyam42gNQ",
			Type = ok and "success" or "warning",
			Duration = 3,
		})
	end,
})

local Developers = Home:SubTab("Developers")
local developersBody = Developers:Section({ Title = "Developers", Icon = "users" }):_body()

local row = Instance.new("Frame")
row.Size = UDim2.new(1, 0, 0, 172)
row.BackgroundTransparency = 1
row.LayoutOrder = 1
row.Parent = developersBody

local function text(parent, value, y, height, size, font, color)
	local label = Instance.new("TextLabel")
	label.Position = UDim2.fromOffset(4, y)
	label.Size = UDim2.new(1, -8, 0, height)
	label.BackgroundTransparency = 1
	label.Font = font
	label.Text = value
	label.TextSize = size
	label.TextColor3 = color
	label.TextWrapped = true
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.Parent = parent
end

local function developer(side, name, role, url)
	local card = Instance.new("Frame")
	card.Position = UDim2.fromScale(side, 0)
	card.Size = UDim2.fromScale(0.5, 1)
	card.BackgroundTransparency = 1
	card.Parent = row

	local photo = Instance.new("ImageLabel")
	photo.AnchorPoint = Vector2.new(0.5, 0)
	photo.Position = UDim2.fromScale(0.5, 0)
	photo.Size = UDim2.fromOffset(110, 110)
	photo.BackgroundColor3 = Color3.fromRGB(32, 32, 35)
	photo.BorderSizePixel = 0
	photo.ScaleType = Enum.ScaleType.Crop
	photo.Parent = card
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = photo

	text(card, name, 116, 18, 14, Enum.Font.GothamBold, Color3.fromRGB(236, 237, 239))
	text(card, role, 136, 30, 12, Enum.Font.Gotham, Color3.fromRGB(162, 163, 168))

	Library.LoadImageId(url, function(id)
		photo.Image = id
	end)
end

developer(0, "7.dui", "Developer Obscura ae", "https://raw.githubusercontent.com/obscuravs/Window/refs/heads/main/fondo.png")
developer(0.5, "sanoxx", "Fundador de obscura ae", "https://raw.githubusercontent.com/obscuravs/Window/refs/heads/main/Fondo2.png")

local Cheats = Window:Tab({ Title = "Cheats", Icon = "shield" })
local PlayerTab = Cheats:SubTab("Player")

PlayerTab:Section({ Title = "Movement", Icon = "move" })

local jumpPower = 45
local jumpSmooth = 14
local jumpRequested = false
local verticalVelocity = 0
local jumpMovementConnection
local jumpRequestConnection

local function getCharacterParts()
	local character = player.Character
	if not character then return nil, nil end
	return character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart")
end

local function stopInfiniteJump()
	if jumpMovementConnection then
		jumpMovementConnection:Disconnect()
		jumpMovementConnection = nil
	end
	if jumpRequestConnection then
		jumpRequestConnection:Disconnect()
		jumpRequestConnection = nil
	end
	jumpRequested = false
	verticalVelocity = 0
end

local function setInfiniteJump(enabled)
	stopInfiniteJump()
	if not enabled then return end

	jumpRequestConnection = UserInputService.JumpRequest:Connect(function()
		jumpRequested = true
	end)

	jumpMovementConnection = RunService.Stepped:Connect(function(_, dt)
		local humanoid, root = getCharacterParts()
		if not humanoid or not root or humanoid.Health <= 0 then return end

		local holdingJump = UserInputService:IsKeyDown(Enum.KeyCode.Space) or humanoid.Jump
		if jumpRequested and not holdingJump then
			jumpRequested = false
		end

		local target = jumpRequested and jumpPower or 0
		verticalVelocity += (target - verticalVelocity) * (1 - math.exp(-jumpSmooth * dt))

		if verticalVelocity > 0.5 then
			root.CFrame += Vector3.new(0, verticalVelocity * dt, 0)
			local velocity = root.AssemblyLinearVelocity
			if velocity.Y < 0 then
				root.AssemblyLinearVelocity = Vector3.new(velocity.X, 0, velocity.Z)
			end
		end
	end)
end

player.CharacterAdded:Connect(function()
	jumpRequested = false
	verticalVelocity = 0
end)

PlayerTab:Toggle({
	Title = "Infinite Jump",
	Value = false,
	Callback = setInfiniteJump,
})

PlayerTab:Section({ Title = "Collision", Icon = "shield" })

local noclipEnabled = false
local savedCollisions = {}

local function restoreCollisions()
	for part, value in pairs(savedCollisions) do
		if part and part.Parent then
			pcall(function()
				part.CanCollide = value
			end)
		end
	end
	table.clear(savedCollisions)
end

local function applyNoclip(character)
	if not character then return end
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") then
			if savedCollisions[descendant] == nil then
				savedCollisions[descendant] = descendant.CanCollide
			end
			descendant.CanCollide = false
		end
	end
end

local function setNoclip(enabled)
	noclipEnabled = enabled == true
	if not noclipEnabled then
		restoreCollisions()
		return
	end
	if player.Character then
		applyNoclip(player.Character)
	end
end

RunService.Heartbeat:Connect(function()
	if noclipEnabled and player.Character then
		applyNoclip(player.Character)
	end
end)

player.CharacterRemoving:Connect(restoreCollisions)

player.CharacterAdded:Connect(function(character)
	if noclipEnabled then
		task.wait(0.3)
		applyNoclip(character)
	end
end)

PlayerTab:Toggle({
	Title = "Noclip",
	Value = false,
	Callback = setNoclip,
})

local Aims = Window:Tab({ Title = "Aims", Icon = "crosshair" })

local autoShootEnabled = false
local autoShootTotal = false
local silentAimManual = false
local silentAimFov = false
local triggerEnabled = false
local teamCheck = true
local wallCheck = true
local targetPartName = "Cabeza"
local fovRadius = 180
local fovVisible = false
local triggerDelay = 0.12

local aimTargets = { Auto = nil, Silent = nil, Trig = nil }
local autoFireUntil = 0
local trigUntil = 0
local autoWorkerRunning = false
local silentWorkerRunning = false
local triggerWorkerRunning = false

local function esCuchillo(tool)
	if not tool or not tool:IsA("Tool") then return false end
	if tool:FindFirstChild("Slash") or tool:FindFirstChild("SlashStart") then return true end
	local n = string.lower(tool.Name)
	return n:find("knife", 1, true) or n:find("cuchillo", 1, true) or n:find("dagger", 1, true)
end

local function esPistola(tool)
	if not tool or not tool:IsA("Tool") then return false end
	local beam = tool:FindFirstChild("showBeam")
	if beam and beam:IsA("RemoteEvent") then return true end
	if tool:FindFirstChild("fire") or tool:FindFirstChild("Fire") then return true end
	local n = string.lower(tool.Name)
	return n:find("gun", 1, true) or n:find("pistol", 1, true) or n:find("rifle", 1, true)
		or n:find("revolver", 1, true) or n:find("arma", 1, true)
end

local function obtenerArma()
	local char = player.Character
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if esPistola(t) then return t end
		end
	end
	local bp = player:FindFirstChildOfClass("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if esPistola(t) then return t end
		end
	end
	return nil
end

local function estaRecargando(arma)
	if not arma then return false end
	for _, name in ipairs({ "Reloading", "IsReloading", "reloading", "isReloading", "Reload" }) do
		local v = arma:GetAttribute(name)
		if v == true or v == "true" then return true end
	end
	for _, child in ipairs(arma:GetChildren()) do
		if child:IsA("BoolValue") and child.Value and string.find(string.lower(child.Name), "reload") then
			return true
		end
	end
	return false
end

local function estaEnLobby()
	local team = player.Team
	if team then
		local n = string.lower(team.Name)
		if n:find("lobby") or n:find("spectat") or n:find("menu") or n:find("dead") then
			return true
		end
	end
	local char = player.Character
	if char and char:FindFirstChildOfClass("ForceField") then
		return true
	end
	return false
end

local function isEnemy(other)
	if not other or other == player or not other.Parent then return false end
	local char = other.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	if teamCheck and other.Team and player.Team and other.Team == player.Team then
		return false
	end
	if char:FindFirstChildOfClass("ForceField") then return false end
	return true
end

local function getTargetParts(character)
	if not character then return {} end
	if targetPartName == "Cabeza" then
		local h = character:FindFirstChild("Head")
		return h and { h } or {}
	elseif targetPartName == "Torso" then
		local list = {}
		for _, n in ipairs({ "UpperTorso", "Torso", "HumanoidRootPart" }) do
			local p = character:FindFirstChild(n)
			if p then list[#list + 1] = p end
		end
		return list
	else
		local list = {}
		for _, n in ipairs({ "Head", "UpperTorso", "Torso", "HumanoidRootPart", "LowerTorso" }) do
			local p = character:FindFirstChild(n)
			if p then list[#list + 1] = p end
		end
		return list
	end
end

local function posEstable(part)
	if not part or not part.Parent then return nil end
	local ok, pos = pcall(function()
		return part.Position
	end)
	return ok and pos or nil
end

local function validTarget(part)
	if not part or not part.Parent then return false end
	local model = part:FindFirstAncestorOfClass("Model")
	if not model then return false end
	local pl = Players:GetPlayerFromCharacter(model)
	return pl ~= nil and isEnemy(pl)
end

local function setAimTarget(source, target)
	aimTargets[source] = validTarget(target) and target or nil
end

local function aimActive()
	return autoShootEnabled or autoShootTotal or silentAimManual or silentAimFov or triggerEnabled
end

local function selectedAimTarget()
	local now = os.clock()
	if triggerEnabled and now <= trigUntil and validTarget(aimTargets.Trig) then
		return aimTargets.Trig
	end
	if (autoShootEnabled or autoShootTotal) and now <= autoFireUntil and validTarget(aimTargets.Auto) then
		return aimTargets.Auto
	end
	if (silentAimManual or silentAimFov) and validTarget(aimTargets.Silent) then
		return aimTargets.Silent
	end
	if (autoShootEnabled or autoShootTotal) and validTarget(aimTargets.Auto) then
		return aimTargets.Auto
	end
	return nil
end

local hooks = {
	Enabled = false,
	Metatable = nil,
	IndexHook = nil,
	NamecallHook = nil,
	OriginalIndex = nil,
	OriginalNamecall = nil,
	ResolvingRay = false,
}

local function getAimPoint()
	if not hooks.Enabled or not aimActive() or estaEnLobby() then
		return nil
	end
	local char = player.Character
	if not char then return nil end
	local equipped = char:FindFirstChildOfClass("Tool")
	if not (esPistola(equipped) or (autoShootTotal and equipped and not esCuchillo(equipped))) then
		return nil
	end
	local target = selectedAimTarget()
	if not target then return nil end
	return posEstable(target), target
end

local function screenDistToCenter(worldPos)
	local cam = Workspace.CurrentCamera
	if not cam then return math.huge end
	local screen, onScreen = cam:WorldToViewportPoint(worldPos)
	if not onScreen or screen.Z <= 0 then return math.huge end
	local center = cam.ViewportSize / 2
	local dx, dy = screen.X - center.X, screen.Y - center.Y
	return math.sqrt(dx * dx + dy * dy)
end

local function inFov(worldPos)
	return screenDistToCenter(worldPos) <= fovRadius
end

local function canSee(fromPos, toPart)
	if not wallCheck then return true end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filter = { player.Character }
	local model = toPart:FindFirstAncestorOfClass("Model")
	if model then filter[#filter + 1] = model end
	params.FilterDescendantsInstances = filter
	local dir = toPart.Position - fromPos
	local result = Workspace:Raycast(fromPos, dir, params)
	if not result then return true end
	return result.Instance:IsDescendantOf(model)
end

local function likelyWeaponOrigin(origin)
	if typeof(origin) ~= "Vector3" then return false end
	local cam = Workspace.CurrentCamera
	if cam and (origin - cam.CFrame.Position).Magnitude <= 3 then return true end
	local char = player.Character
	if not char then return false end
	local tool = char:FindFirstChildOfClass("Tool")
	local handle = tool and tool:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") and (origin - handle.Position).Magnitude <= 18 then
		return true
	end
	local head = char:FindFirstChild("Head")
	return head ~= nil and (origin - head.Position).Magnitude <= 8
end

local function restoreHooks()
	local mt = hooks.Metatable
	if not mt then
		hooks.Enabled = false
		return
	end
	pcall(function()
		local wasReadonly = false
		pcall(function()
			wasReadonly = isreadonly and isreadonly(mt)
		end)
		pcall(setreadonly, mt, false)
		if hooks.IndexHook and mt.__index == hooks.IndexHook then
			mt.__index = hooks.OriginalIndex
		end
		if hooks.NamecallHook and mt.__namecall == hooks.NamecallHook then
			mt.__namecall = hooks.OriginalNamecall
		end
		pcall(setreadonly, mt, wasReadonly)
	end)
	hooks.Enabled = false
	hooks.IndexHook = nil
	hooks.NamecallHook = nil
	hooks.Metatable = nil
end

local function installHooks()
	if hooks.Enabled then return true end
	local okMt, mt = pcall(getrawmetatable, game)
	if not okMt or type(mt) ~= "table" then return false end

	local originalIndex, originalNamecall = mt.__index, mt.__namecall
	local wasReadonly = false
	pcall(function()
		wasReadonly = isreadonly and isreadonly(mt)
	end)

	local function indexHook(self, key)
		if hooks.ResolvingRay then
			return originalIndex(self, key)
		end
		if key == "Hit" or key == "Target" then
			local point, target = nil, nil
			local ok, p, t = pcall(getAimPoint)
			if ok then point, target = p, t end
			if point then
				if key == "Hit" then
					return CFrame.new(point)
				end
				if key == "Target" and target then
					return target
				end
			end
		end
		return originalIndex(self, key)
	end

	local namecallHook
	if type(originalNamecall) == "function" and type(getnamecallmethod) == "function" then
		namecallHook = function(self, ...)
			if hooks.ResolvingRay then
				return originalNamecall(self, ...)
			end
			local method = getnamecallmethod()

			if method == "Raycast" or method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList"
				or method == "FindPartOnRayWithWhitelist" then
				local args = table.pack(...)
				local origin, length
				if method == "Raycast" then
					if typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
						origin, length = args[1], args[2].Magnitude
					end
				elseif typeof(args[1]) == "Ray" then
					origin, length = args[1].Origin, args[1].Direction.Magnitude
				end
				if origin and length and length >= 40 and likelyWeaponOrigin(origin) then
					hooks.ResolvingRay = true
					local ok, point = pcall(getAimPoint)
					hooks.ResolvingRay = false
					if ok and point then
						local toward = point - origin
						if toward.Magnitude > 0.001 then
							if method == "Raycast" then
								args[2] = toward.Unit * length
							else
								args[1] = Ray.new(origin, toward.Unit * length)
							end
						end
					end
				end
				return originalNamecall(self, table.unpack(args, 1, args.n))
			end
			return originalNamecall(self, ...)
		end
	end

	if not pcall(setreadonly, mt, false) then return false end
	local installed = pcall(function()
		mt.__index = indexHook
		if namecallHook then
			mt.__namecall = namecallHook
		end
	end)
	if not installed then
		pcall(function()
			if mt.__index == indexHook then mt.__index = originalIndex end
			if namecallHook and mt.__namecall == namecallHook then mt.__namecall = originalNamecall end
		end)
		pcall(setreadonly, mt, wasReadonly)
		return false
	end
	pcall(setreadonly, mt, wasReadonly)

	hooks.Metatable = mt
	hooks.OriginalIndex = originalIndex
	hooks.OriginalNamecall = originalNamecall
	hooks.IndexHook = indexHook
	hooks.NamecallHook = namecallHook
	hooks.Enabled = true
	return true
end

local function updateHooks()
	if aimActive() then
		installHooks()
	else
		restoreHooks()
		aimTargets.Auto = nil
		aimTargets.Silent = nil
		aimTargets.Trig = nil
		autoFireUntil = 0
		trigUntil = 0
	end
end

local function pickClosestPart(useFov, preferScreen)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	if not root then return nil end
	local origin = head and head.Position or root.Position

	local bestPart, bestScore = nil, math.huge
	for _, other in ipairs(Players:GetPlayers()) do
		if isEnemy(other) then
			local ech = other.Character
			if ech then
				for _, part in ipairs(getTargetParts(ech)) do
					if part:IsA("BasePart") then
						local pos = part.Position
						if (not useFov or inFov(pos)) and canSee(origin, part) then
							local score
							if preferScreen then
								score = screenDistToCenter(pos)
							else
								score = (pos - origin).Magnitude
							end
							if score < bestScore then
								bestScore = score
								bestPart = part
							end
						end
					end
				end
			end
		end
	end
	return bestPart
end

local function startAutoShootWorker()
	if autoWorkerRunning or not (autoShootEnabled or autoShootTotal) then return end
	autoWorkerRunning = true
	task.spawn(function()
		while autoShootEnabled or autoShootTotal do
			task.wait(0.03)
			if not (autoShootEnabled or autoShootTotal) then break end
			if not hooks.Enabled or estaEnLobby() then
				setAimTarget("Auto", nil)
				continue
			end
			local char = player.Character
			if not char or not char:FindFirstChild("HumanoidRootPart") then
				setAimTarget("Auto", nil)
				continue
			end
			local arma = char:FindFirstChildOfClass("Tool")
			if not arma or not arma:FindFirstChild("Handle") then
				setAimTarget("Auto", nil)
				continue
			end
			if autoShootTotal then
				if esCuchillo(arma) then
					setAimTarget("Auto", nil)
					continue
				end
			elseif not esPistola(arma) then
				setAimTarget("Auto", nil)
				continue
			end
			if estaRecargando(arma) then
				setAimTarget("Auto", nil)
				continue
			end

			local part = pickClosestPart(false, false)
			if part then
				autoFireUntil = os.clock() + 0.35
				setAimTarget("Auto", part)
				pcall(function()
					arma:Activate()
					task.delay(0.05, function()
						if arma.Parent == char then
							arma:Deactivate()
						end
					end)
				end)
				task.wait(0.08)
			else
				setAimTarget("Auto", nil)
			end
		end
		setAimTarget("Auto", nil)
		autoWorkerRunning = false
	end)
end

local function startSilentAimWorker()
	if silentWorkerRunning or not (silentAimManual or silentAimFov) then return end
	silentWorkerRunning = true
	task.spawn(function()
		while silentAimManual or silentAimFov do
			task.wait(0.02)
			if not (silentAimManual or silentAimFov) then break end
			if not hooks.Enabled or estaEnLobby() then
				setAimTarget("Silent", nil)
				continue
			end
			local useFov = silentAimFov and not silentAimManual
			local part = pickClosestPart(useFov or silentAimFov, silentAimFov)

			if silentAimManual and not silentAimFov then
				part = pickClosestPart(false, false)
			elseif silentAimFov then
				part = pickClosestPart(true, true)
			end
			if part then
				setAimTarget("Silent", part)
			else
				setAimTarget("Silent", nil)
			end
		end
		setAimTarget("Silent", nil)
		silentWorkerRunning = false
	end)
end

local function startTriggerWorker()
	if triggerWorkerRunning or not triggerEnabled then return end
	triggerWorkerRunning = true
	task.spawn(function()
		while triggerEnabled do
			task.wait(triggerDelay)
			if not triggerEnabled then break end
			if not hooks.Enabled or estaEnLobby() then
				setAimTarget("Trig", nil)
				continue
			end
			local char = player.Character
			local arma = char and char:FindFirstChildOfClass("Tool")
			if not arma or not esPistola(arma) or estaRecargando(arma) then
				setAimTarget("Trig", nil)
				continue
			end

			local part = pickClosestPart(true, true)
			if part and screenDistToCenter(part.Position) <= math.min(fovRadius, 40) then
				trigUntil = os.clock() + 0.3
				setAimTarget("Trig", part)
				pcall(function()
					arma:Activate()
					task.delay(0.04, function()
						if arma.Parent == char then
							arma:Deactivate()
						end
					end)
				end)
			else
				setAimTarget("Trig", nil)
			end
		end
		setAimTarget("Trig", nil)
		triggerWorkerRunning = false
	end)
end

local function refreshWorkers()
	updateHooks()
	if autoShootEnabled or autoShootTotal then
		startAutoShootWorker()
	end
	if silentAimManual or silentAimFov then
		startSilentAimWorker()
	end
	if triggerEnabled then
		startTriggerWorker()
	end
end

local AimCombat = Aims:SubTab("Combat")

local aimGui = Instance.new("ScreenGui")
aimGui.Name = "ObscuraAimsPOV"
aimGui.ResetOnSpawn = false
aimGui.IgnoreGuiInset = true
aimGui.DisplayOrder = 20
aimGui.Parent = player:WaitForChild("PlayerGui")

local fovCircle = Instance.new("Frame")
fovCircle.Name = "POVCircle"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.Size = UDim2.fromOffset(fovRadius * 2, fovRadius * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = aimGui

Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)

local fovStroke = Instance.new("UIStroke")
fovStroke.Thickness = 1.5
fovStroke.Color = Color3.fromRGB(190, 190, 195)
fovStroke.Transparency = 0.15
fovStroke.Parent = fovCircle

AimCombat:Section({ Title = "General", Icon = "settings" })

AimCombat:Toggle({
	Title = "Team Check",
	Value = true,
	Callback = function(v)
		teamCheck = v == true
	end,
})

AimCombat:Toggle({
	Title = "Wall Check",
	Value = true,
	Callback = function(v)
		wallCheck = v == true
	end,
})

AimCombat:Section({ Title = "Zona de impacto", Icon = "target" })

local zonaLabel = AimCombat:Label({ Title = "Parte actual", Value = targetPartName })

local function setZona(name)
	targetPartName = name
	pcall(function()
		zonaLabel:Set(name)
	end)
end

AimCombat:Button({
	Title = "Cabeza",
	Text = "Usar",
	Callback = function()
		setZona("Cabeza")
		Window:Notify({ Title = "Zona", Content = "Cabeza", Type = "success", Duration = 2 })
	end,
})
AimCombat:Button({
	Title = "Torso",
	Text = "Usar",
	Callback = function()
		setZona("Torso")
		Window:Notify({ Title = "Zona", Content = "Torso", Type = "success", Duration = 2 })
	end,
})
AimCombat:Button({
	Title = "Cuerpo Completo",
	Text = "Usar",
	Callback = function()
		setZona("Cuerpo Completo")
		Window:Notify({ Title = "Zona", Content = "Cuerpo Completo", Type = "success", Duration = 2 })
	end,
})

AimCombat:Section({ Title = "Auto Shoot", Icon = "crosshair" })

AimCombat:Toggle({
	Title = "Auto Shoot (preciso)",
	Value = false,
	Callback = function(v)
		autoShootEnabled = v == true
		if not autoShootEnabled and not autoShootTotal then
			setAimTarget("Auto", nil)
		end
		refreshWorkers()
	end,
})

AimCombat:Toggle({
	Title = "Auto Shoot (total)",
	Value = false,
	Callback = function(v)
		autoShootTotal = v == true
		if not autoShootEnabled and not autoShootTotal then
			setAimTarget("Auto", nil)
		end
		refreshWorkers()
	end,
})

AimCombat:Section({ Title = "Silent Aim", Icon = "focus" })

AimCombat:Toggle({
	Title = "Silent Aim (siempre)",
	Value = false,
	Callback = function(v)
		silentAimManual = v == true
		if not silentAimManual and not silentAimFov then
			setAimTarget("Silent", nil)
		end
		refreshWorkers()
	end,
})

AimCombat:Toggle({
	Title = "Silent Aim (por FOV)",
	Value = false,
	Callback = function(v)
		silentAimFov = v == true
		if not silentAimManual and not silentAimFov then
			setAimTarget("Silent", nil)
		end
		refreshWorkers()
	end,
})

AimCombat:Section({ Title = "POV", Icon = "circle-dot" })

AimCombat:Toggle({
	Title = "Mostrar POV",
	Value = false,
	Callback = function(enabled)
		fovVisible = enabled == true
		fovCircle.Visible = fovVisible
	end,
})

AimCombat:Slider({
	Title = "Radio POV (pixeles)",
	Min = 40,
	Max = 400,
	Value = fovRadius,
	Callback = function(value)
		fovRadius = math.clamp(tonumber(value) or 180, 40, 400)
		fovCircle.Size = UDim2.fromOffset(fovRadius * 2, fovRadius * 2)
	end,
})

AimCombat:Section({ Title = "Triggerbot", Icon = "zap" })

AimCombat:Toggle({
	Title = "Triggerbot",
	Value = false,
	Callback = function(v)
		triggerEnabled = v == true
		if not triggerEnabled then
			setAimTarget("Trig", nil)
		end
		refreshWorkers()
	end,
})

AimCombat:Slider({
	Title = "Delay Triggerbot (s)",
	Min = 0.05,
	Max = 0.4,
	Value = triggerDelay,
	Callback = function(value)
		triggerDelay = math.clamp(tonumber(value) or 0.12, 0.05, 0.4)
	end,
})


AimCombat:Section({ Title = "Hitbox Expander", Icon = "scan" })

local hitboxEnabled = false
local hitboxSize = 14
local hitboxInvisible = true
local hitboxColor = Color3.fromRGB(0, 255, 170)
local hitboxOriginals = setmetatable({}, { __mode = "k" })
local hitboxWorkerRunning = false
local hitboxStepConnection

local function restoreHitbox(part)
	local original = hitboxOriginals[part]
	if not original then return end
	hitboxOriginals[part] = nil
	if part.Parent then
		pcall(function()
			part.Size = original.Size
			part.Transparency = original.Transparency
			part.Color = original.Color
			part.CanCollide = original.CanCollide
			part.Massless = original.Massless
		end)
	end
end

local function clearHitboxes()
	for part in pairs(hitboxOriginals) do
		restoreHitbox(part)
	end
end

local function stopHitboxWorker()
	hitboxEnabled = false
	if hitboxStepConnection then
		hitboxStepConnection:Disconnect()
		hitboxStepConnection = nil
	end
	clearHitboxes()
end

local function startHitboxWorker()
	if hitboxWorkerRunning or not hitboxEnabled then return end
	hitboxWorkerRunning = true

	if hitboxStepConnection then
		hitboxStepConnection:Disconnect()
	end

	hitboxStepConnection = RunService.Stepped:Connect(function()
		for part in pairs(hitboxOriginals) do
			if part.Parent and part.CanCollide then
				part.CanCollide = false
			end
		end
	end)

	task.spawn(function()
		while hitboxEnabled do
			task.wait(0.2)
			if not hitboxEnabled then break end

			local localCharacter = player.Character
			local localHumanoid = localCharacter and localCharacter:FindFirstChildOfClass("Humanoid")
			if estaEnLobby() or not localHumanoid or localHumanoid.Health <= 0 then
				clearHitboxes()
				continue
			end

			for _, targetPlayer in ipairs(Players:GetPlayers()) do
				if targetPlayer ~= player then
					local character = targetPlayer.Character
					local rootPart = character and character:FindFirstChild("HumanoidRootPart")
					local humanoid = character and character:FindFirstChildOfClass("Humanoid")

					if rootPart and humanoid and humanoid.Health > 0 and isEnemy(targetPlayer) then
						if not hitboxOriginals[rootPart] then
							hitboxOriginals[rootPart] = {
								Size = rootPart.Size,
								Transparency = rootPart.Transparency,
								Color = rootPart.Color,
								CanCollide = rootPart.CanCollide,
								Massless = rootPart.Massless,
							}
						end

						local targetSize = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
						local targetTransparency = hitboxInvisible and 1 or 0.6
						pcall(function()
							if rootPart.Size ~= targetSize then
								rootPart.Size = targetSize
							end
							if rootPart.Transparency ~= targetTransparency then
								rootPart.Transparency = targetTransparency
							end
							if rootPart.Color ~= hitboxColor then
								rootPart.Color = hitboxColor
							end
							rootPart.CanCollide = false
						end)
					elseif rootPart then
						restoreHitbox(rootPart)
					end
				end
			end

			for part in pairs(hitboxOriginals) do
				if not part.Parent then
					hitboxOriginals[part] = nil
				end
			end
		end

		hitboxWorkerRunning = false
		if not hitboxEnabled then
			if hitboxStepConnection then
				hitboxStepConnection:Disconnect()
				hitboxStepConnection = nil
			end
			clearHitboxes()
		end
	end)
end

AimCombat:Toggle({
	Title = "Hitbox Expander",
	Value = false,
	Callback = function(enabled)
		hitboxEnabled = enabled == true
		if hitboxEnabled then
			startHitboxWorker()
		else
			stopHitboxWorker()
		end
	end,
})

AimCombat:Slider({
	Title = "Tamaño Hitbox",
	Min = 5,
	Max = 28,
	Value = hitboxSize,
	Callback = function(value)
		hitboxSize = math.clamp(tonumber(value) or 14, 5, 28)
	end,
})

AimCombat:Toggle({
	Title = "Hitbox invisible",
	Value = true,
	Callback = function(enabled)
		hitboxInvisible = enabled == true
	end,
})

Window:OnDestroy(function()
	stopHitboxWorker()
	autoShootEnabled = false
	autoShootTotal = false
	silentAimManual = false
	silentAimFov = false
	triggerEnabled = false
	restoreHooks()
	if aimGui then
		aimGui:Destroy()
	end
	stopInfiniteJump()
	restoreCollisions()
end)

task.spawn(function()
	local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
	gameName:SetText(ok and info.Name or "Not available")
end)

task.spawn(function()
	while not Window.Destroyed do
		playerCount:Set(#Players:GetPlayers() .. "/" .. Players.MaxPlayers)
		localTime:Set(os.date("%I:%M:%S %p"))
		task.wait(1)
	end
end)
