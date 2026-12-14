-- Kolejka na padach i mecz 1v1.
-- Tagi w Studio (Properties -> Tags): "QueuePad" (dowolny Part), "ArenaSpawn" z atrybutami
-- Arena (tekst, np. "kuchnia") i Side (liczba 1 lub 2). Bez nich serwer stawia zastępcze klocki.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Duels = {}
local busyPlayers, busyArenas = {}, {}
local event, Combat, Data, sync

local function placeholder(name, size, position, color)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.Parent = workspace
	return part
end

local function buildPlaceholders()
	if #CollectionService:GetTagged("QueuePad") == 0 then
		placeholder("Podloga", Vector3.new(120, 2, 120), Vector3.new(0, -1, 0), Color3.fromRGB(90, 90, 100))
		local spawn = Instance.new("SpawnLocation")
		spawn.Anchored = true
		spawn.Size = Vector3.new(8, 1, 8)
		spawn.Position = Vector3.new(0, 0.5, 0)
		spawn.Parent = workspace
		local pad = placeholder("QueuePad", Vector3.new(12, 0.4, 12), Vector3.new(0, 0.2, -30), Color3.fromRGB(80, 200, 255))
		CollectionService:AddTag(pad, "QueuePad")
	end
	if #CollectionService:GetTagged("ArenaSpawn") == 0 then
		placeholder("Arena", Vector3.new(90, 2, 60), Vector3.new(0, 99, 300), Color3.fromRGB(170, 140, 100))
		placeholder("Oslona", Vector3.new(4, 10, 20), Vector3.new(0, 105, 300), Color3.fromRGB(120, 90, 60))
		for side, x in { -35, 35 } do
			local mark = placeholder("ArenaSpawn", Vector3.new(6, 0.4, 6), Vector3.new(x, 100.2, 300), Color3.fromRGB(255, 90, 90))
			mark:SetAttribute("Arena", "test")
			mark:SetAttribute("Side", side)
			CollectionService:AddTag(mark, "ArenaSpawn")
		end
	end
end

local function freeArena()
	local arenas = {}
	for _, part in CollectionService:GetTagged("ArenaSpawn") do
		local name, side = part:GetAttribute("Arena"), part:GetAttribute("Side")
		if name and (side == 1 or side == 2) then
			arenas[name] = arenas[name] or {}
			arenas[name][side] = part
		end
	end
	for name, spawns in arenas do
		if not busyArenas[name] and spawns[1] and spawns[2] then
			return name, spawns
		end
	end
	return nil
end

local function tell(players, text)
	for _, p in players do
		if p.Parent then
			event:FireClient(p, "status", text)
		end
	end
end

local function prepare(player, spawnPart, faceTo)
	if not player.Parent then
		return false
	end
	local ok = pcall(player.LoadCharacter, player)
	local char = player.Character
	local root = ok and char and char:WaitForChild("HumanoidRootPart", 5)
	local hum = root and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return false
	end
	hum.MaxHealth = Config.Duel.hp
	hum.Health = Config.Duel.hp
	task.wait() -- pozwól Roblox ustawić postać, zanim ją przeniesiemy
	local pos = spawnPart.Position + Vector3.new(0, 4, 0)
	char:PivotTo(CFrame.lookAt(pos, Vector3.new(faceTo.X, pos.Y, faceTo.Z)))
	root.Anchored = true
	local d = Data.Get(player)
	Combat.Give(player, d and d.equipped or {})
	return true
end

-- Zwraca zwycięzcę rundy (1, 2) albo nil (remis).
local function round(players, spawns, score)
	for i, player in players do
		if not prepare(player, spawns[i], spawns[3 - i].Position) then
			return if player.Parent then nil else 3 - i
		end
	end
	for t = Config.Duel.countdown, 1, -1 do
		tell(players, `{score[1]} : {score[2]}   Start za {t}`)
		task.wait(1)
	end
	for i, player in players do
		local _, _, root = Combat.alive(player)
		if root then
			root.Anchored = false
		end
		Combat.opponent[player] = players[3 - i]
	end
	tell(players, `{score[1]} : {score[2]}   Walka!`)

	local ends = os.clock() + Config.Duel.roundTime
	local winner
	while true do
		task.wait(0.1)
		local _, hum1 = Combat.alive(players[1])
		local _, hum2 = Combat.alive(players[2])
		if not hum1 or not hum2 then
			winner = if hum1 then 1 elseif hum2 then 2 else nil
			break
		end
		if os.clock() > ends then
			if hum1.Health ~= hum2.Health then
				winner = if hum1.Health > hum2.Health then 1 else 2
			end
			break
		end
	end
	for _, player in players do
		Combat.opponent[player] = nil
	end
	return winner
end

local function reward(player, coins, win)
	local d = Data.Get(player)
	if d then
		d.coins += coins
		d.wins += win and 1 or 0
		sync(player)
	end
end

local function match(players, arena, spawns)
	local score = { 0, 0 }
	for _ = 1, Config.Duel.maxRounds do
		local winner = round(players, spawns, score)
		if winner then
			score[winner] += 1
			reward(players[winner], Config.Reward.round)
		end
		tell(players, `{score[1]} : {score[2]}`)
		if not players[1].Parent or not players[2].Parent or math.max(score[1], score[2]) >= Config.Duel.roundsToWin then
			break
		end
		task.wait(Config.Duel.betweenRounds)
	end

	local winner
	if not players[1].Parent then
		winner = players[2]
	elseif not players[2].Parent then
		winner = players[1]
	elseif score[1] ~= score[2] then
		winner = players[if score[1] > score[2] then 1 else 2]
	end
	if winner and winner.Parent then
		reward(winner, Config.Reward.match, true)
	end
	tell(players, winner and `Wygrywa {winner.DisplayName}!` or "Remis!")
	task.wait(3)
end

-- Sprzątanie działa także po błędzie w meczu, żeby arena i gracze nie zostali zablokowani.
local function runMatch(players, arena, spawns)
	local ok, err = pcall(match, players, arena, spawns)
	if not ok then
		warn("[Duels] błąd meczu:", err)
	end
	busyArenas[arena] = nil
	for _, player in players do
		Combat.opponent[player] = nil
		busyPlayers[player] = nil
		if player.Parent then
			tell({ player }, "")
			pcall(player.LoadCharacter, player) -- powrót do lobby
		end
	end
end

-- Sami odradzamy graczy, żeby automat Roblox nie wyrwał nikogo z areny w trakcie meczu.
local function manageRespawn(player)
	player.CharacterAdded:Connect(function(char)
		local hum = char:WaitForChild("Humanoid", 5)
		if hum then
			hum.Died:Connect(function()
				if busyPlayers[player] then
					return
				end
				task.wait(Players.RespawnTime)
				if player.Parent and player.Character == char and not busyPlayers[player] then
					player:LoadCharacter()
				end
			end)
		end
	end)
	player:LoadCharacter()
end

local function playersOn(pad)
	local found = {}
	local size = Vector3.new(pad.Size.X, 8, pad.Size.Z)
	for _, part in workspace:GetPartBoundsInBox(pad.CFrame * CFrame.new(0, 4, 0), size) do
		local player = Players:GetPlayerFromCharacter(part.Parent)
		if player and part.Name == "HumanoidRootPart" and Combat.alive(player) and not busyPlayers[player] then
			table.insert(found, player)
		end
	end
	return found
end

function Duels.Start(eventRemote, combat, data, syncFn)
	event, Combat, Data, sync = eventRemote, combat, data, syncFn
	buildPlaceholders()
	Players.CharacterAutoLoads = false
	Players.PlayerAdded:Connect(manageRespawn)
	for _, player in Players:GetPlayers() do
		task.spawn(manageRespawn, player)
	end
	task.spawn(function()
		while true do
			task.wait(1)
			for _, pad in CollectionService:GetTagged("QueuePad") do
				local found = playersOn(pad)
				if #found >= 2 then
					local arena, spawns = freeArena()
					if arena then
						local players = { found[1], found[2] }
						busyArenas[arena] = true
						busyPlayers[players[1]], busyPlayers[players[2]] = true, true
						task.spawn(runMatch, players, arena, spawns)
					else
						tell(found, "Wszystkie areny zajęte")
					end
				end
			end
		end
	end)
end

return Duels
