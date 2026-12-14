-- Obrażenia liczy wyłącznie serwer. Klient mówi tylko "atakuję w tym kierunku".
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Combat = {}
Combat.opponent = {} -- [player] = przeciwnik; wpis istnieje tylko w trakcie rundy

local cooldown = {} -- [player][przedmiot] = os.clock()
local blocking = {}

local function alive(player)
	local char = player and player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and hum.Health > 0 then
		return char, hum, root
	end
	return nil
end
Combat.alive = alive

-- Własne modele: wrzućcie Tool o nazwie przedmiotu do ServerStorage/ItemModels.
function Combat.Give(player, skins)
	for _, name in Config.ItemOrder do
		local models = ServerStorage:FindFirstChild("ItemModels")
		local model = models and models:FindFirstChild(name)
		local tool
		if model then
			tool = model:Clone()
		else
			tool = Instance.new("Tool")
			tool.Name = name
			local handle = Instance.new("Part")
			handle.Name = "Handle"
			handle.Size = Config.Items[name].size
			handle.CanCollide = false
			handle.Massless = true
			handle.Parent = tool
		end
		tool.CanBeDropped = false
		local handle = tool:FindFirstChild("Handle")
		for _, skin in Config.Skins do
			if handle and skin.id == (skins[name] or "zwykly") and not (model and skin.price == 0) then
				handle.Color = skin.color
			end
		end
		tool.Parent = player.Backpack
	end
end

local function hit(attacker, victim, damage)
	if Combat.opponent[attacker] ~= victim then
		return
	end
	local char, hum, root = alive(victim)
	local _, _, from = alive(attacker)
	if not char or not from then
		return
	end
	local tool = char:FindFirstChildOfClass("Tool")
	local item = tool and Config.Items[tool.Name]
	-- blok działa tylko od przodu
	if blocking[victim] and item and item.block and root.CFrame.LookVector:Dot((from.Position - root.Position).Unit) > 0.3 then
		damage *= 1 - item.block
	end
	hum:TakeDamage(damage)
end

local function raycast(a, b, ignore)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = false
	return workspace:Raycast(a, b - a, params)
end

local function melee(player, enemy, item, char, root, dir)
	local enemyChar, _, enemyRoot = alive(enemy)
	if not enemyChar then
		return
	end
	local offset = enemyRoot.Position - root.Position
	if offset.Magnitude > item.range or dir:Dot(offset.Unit) < 0.2 then
		return
	end
	if not raycast(root.Position, enemyRoot.Position, { char, enemyChar }) then -- bez bicia przez ściany
		hit(player, enemy, item.damage)
	end
end

local function throw(player, enemy, item, char, root, dir)
	local part = Instance.new("Part")
	part.Name = "Pocisk"
	part.Size = Vector3.new(0.3, 0.3, 2.5)
	part.Color = Color3.fromRGB(255, 200, 40)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	local pos = root.Position + Vector3.new(0, 1.5, 0)
	part.CFrame = CFrame.lookAt(pos, pos + dir)
	part.Parent = workspace

	local born = os.clock()
	local connection
	connection = RunService.Heartbeat:Connect(function(dt)
		local nextPos = pos + dir * item.speed * dt
		local result = raycast(pos, nextPos, { char, part })
		if result or os.clock() - born > 2 then
			connection:Disconnect()
			part:Destroy()
			if result and enemy.Character and result.Instance:IsDescendantOf(enemy.Character) then
				hit(player, enemy, item.damage)
			end
			return
		end
		pos = nextPos
		part.CFrame = CFrame.lookAt(pos, pos + dir)
	end)
end

function Combat.Start(attack, block)
	attack.OnServerEvent:Connect(function(player, dir)
		local enemy = Combat.opponent[player]
		local char, _, root = alive(player)
		if not enemy or not char or root.Anchored then
			return
		end
		local tool = char:FindFirstChildOfClass("Tool")
		local item = tool and Config.Items[tool.Name]
		if not item or blocking[player] and item.block then
			return
		end
		if typeof(dir) ~= "Vector3" or not (dir.Magnitude > 0.5 and dir.Magnitude < 1.5) then
			return -- odrzuca też NaN
		end
		local used = cooldown[player] or {}
		cooldown[player] = used
		if os.clock() - (used[tool.Name] or 0) < item.cooldown * 0.9 then
			return
		end
		used[tool.Name] = os.clock()
		if item.kind == "melee" then
			melee(player, enemy, item, char, root, dir.Unit)
		else
			throw(player, enemy, item, char, root, dir.Unit)
		end
	end)
	block.OnServerEvent:Connect(function(player, on)
		blocking[player] = on == true or nil
	end)
	Players.PlayerRemoving:Connect(function(player)
		cooldown[player] = nil
		blocking[player] = nil
	end)
end

return Combat
