-- Sterowanie i UI. Shift = sprint, C = ślizg, F = blok patelnią, 1-3 = przedmioty.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Shop = require(script.Shop)
local remotes = ReplicatedStorage:WaitForChild("AnyDuelsRemotes")
local player = Players.LocalPlayer
local mouse = player:GetMouse()
local Move = Config.Move

local hum, root
local tracks = {}
local sprinting = false
local slide -- { dir, t, velocity, attachment }
local slideJump = false
local lastSlide = 0

local function play(name, on)
	local track = tracks[name]
	if not track and Config.Anim[name] ~= "" and hum then
		local animation = Instance.new("Animation")
		animation.AnimationId = Config.Anim[name]
		local ok, loaded = pcall(function()
			return hum:FindFirstChildOfClass("Animator"):LoadAnimation(animation)
		end)
		track = ok and loaded or nil
		tracks[name] = track
	end
	if track then
		if on == false then
			track:Stop()
		else
			track:Play()
		end
	end
end

local function baseSpeed()
	return sprinting and Move.sprint or Move.walk
end

local function stopSlide()
	if not slide then
		return
	end
	slide.velocity:Destroy()
	slide.attachment:Destroy()
	slide = nil
	lastSlide = os.clock()
	hum.AutoRotate = true
	hum.WalkSpeed = baseSpeed()
	play("Slide", false)
end

local function startSlide()
	if slide or not root or root.Anchored or os.clock() - lastSlide < Move.slideCooldown then
		return
	end
	if hum.FloorMaterial == Enum.Material.Air then
		return
	end
	-- kierunek ustalany na starcie; w miejscu ślizg idzie tam, gdzie patrzysz
	local dir = hum.MoveDirection
	if dir.Magnitude < 0.1 then
		local look = root.CFrame.LookVector
		dir = Vector3.new(look.X, 0, look.Z)
	end
	local attachment = Instance.new("Attachment")
	attachment.Parent = root
	local velocity = Instance.new("LinearVelocity")
	velocity.Attachment0 = attachment
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	velocity.PrimaryTangentAxis = Vector3.xAxis
	velocity.SecondaryTangentAxis = Vector3.zAxis
	velocity.MaxForce = 1e5
	velocity.Parent = root
	slide = { dir = dir.Unit, start = os.clock(), y = root.Position.Y, f = 0, velocity = velocity, attachment = attachment }
	hum.AutoRotate = false
	hum.WalkSpeed = 0
	play("Slide")
end

RunService.Heartbeat:Connect(function(dt)
	if not slide then
		return
	end
	local now = os.clock()
	local y = root.Position.Y
	if y < slide.y - 1 then
		slide.start = now -- spadek (zjazd, krawędź) przedłuża ślizg
		slide.y = y
	else
		slide.y = math.max(slide.y, y)
	end
	if hum.FloorMaterial ~= Enum.Material.Air then
		slide.f = math.min((now - slide.start) / Move.slideTime, 1) -- w powietrzu prędkość się nie zmienia
	end
	local speed = Move.slideSpeed + (Move.slideEndSpeed - Move.slideSpeed) * slide.f
	slide.velocity.PlaneVelocity = Vector2.new(slide.dir.X, slide.dir.Z) * speed
	root.CFrame = root.CFrame:Lerp(CFrame.lookAt(root.Position, root.Position + slide.dir), 0.25)
	if now - slide.start >= Move.slideTime then
		stopSlide()
	end
end)

-- Kamera: obniża się (ślizg -3), FOV rośnie o 10° na każde 16 studów/s ponad chód, przechył 5° w ślizgu.
local camera = workspace.CurrentCamera
local baseFov = camera.FieldOfView
local fovAdd, roll, camY = 0, 0, 0
RunService:BindToRenderStep("SlideCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not hum or not root then
		return
	end
	local k = math.min(1, dt * 10)
	local v = root.AssemblyLinearVelocity
	local speed = Vector3.new(v.X, 0, v.Z).Magnitude
	fovAdd += (math.max(0, speed - Move.walk) * 10 / Move.walk - fovAdd) * k
	roll += ((slide and math.rad(5) or 0) - roll) * k
	camY += ((slide and -3 or 0) - camY) * k
	hum.CameraOffset = Vector3.new(0, camY, 0)
	camera.FieldOfView = baseFov + fovAdd
	camera.CFrame *= CFrame.Angles(0, 0, -roll)
end)

local function onCharacter(char)
	slide, slideJump, tracks = nil, false, {}
	hum = char:WaitForChild("Humanoid")
	root = char:WaitForChild("HumanoidRootPart")
	hum.WalkSpeed = baseSpeed()

	hum.StateChanged:Connect(function(_, new)
		if new == Enum.HumanoidStateType.Jumping and slide then
			-- skok ze ślizgu zachowuje pęd aż do lądowania
			local speed = slide.velocity.PlaneVelocity.Magnitude
			stopSlide()
			slideJump = true
			hum.WalkSpeed = math.max(baseSpeed(), speed * 0.6)
		elseif new == Enum.HumanoidStateType.Landed and slideJump then
			slideJump = false
			hum.WalkSpeed = baseSpeed()
		end
	end)

	char.ChildAdded:Connect(function(tool)
		if not tool:IsA("Tool") or not Config.Items[tool.Name] or tool:GetAttribute("Bound") then
			return
		end
		tool:SetAttribute("Bound", true)
		local ready = 0
		tool.Activated:Connect(function()
			local head = char:FindFirstChild("Head")
			if head and os.clock() >= ready then
				ready = os.clock() + Config.Items[tool.Name].cooldown
				remotes.Attack:FireServer((mouse.Hit.Position - head.Position).Unit)
				play(tool.Name)
			end
		end)
	end)
end

player.CharacterAdded:Connect(onCharacter)
if player.Character then
	task.spawn(onCharacter, player.Character)
end

local function bind(name, label, handler, ...)
	ContextActionService:BindAction(name, function(_, inputState)
		handler(inputState == Enum.UserInputState.Begin)
		return Enum.ContextActionResult.Pass
	end, true, ...)
	ContextActionService:SetTitle(name, label)
end

bind("Sprint", "Sprint", function(down)
	sprinting = down
	if hum and not slideJump and not slide then
		hum.WalkSpeed = baseSpeed()
	end
end, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)

bind("Slide", "Ślizg", function(down)
	if down then
		startSlide()
	end
end, Enum.KeyCode.C, Enum.KeyCode.ButtonB)

bind("Block", "Blok", function(down)
	remotes.Block:FireServer(down)
	play("Block", down)
end, Enum.KeyCode.F, Enum.KeyCode.ButtonL2)

Shop.Start(remotes)
