local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Data)
local Combat = require(script.Combat)
local Duels = require(script.Duels)

local remotes = Instance.new("Folder")
remotes.Name = "AnyDuelsRemotes"
local function remote(class, name)
	local r = Instance.new(class)
	r.Name = name
	r.Parent = remotes
	return r
end
local request = remote("RemoteFunction", "Request") -- sklep
local event = remote("RemoteEvent", "Event") -- serwer -> klient
local attack = remote("RemoteEvent", "Attack")
local block = remote("RemoteEvent", "Block")
remotes.Parent = ReplicatedStorage

local function state(player)
	local d = Data.Get(player)
	return d and { coins = d.coins, wins = d.wins, owned = d.owned, equipped = d.equipped }
end

local function sync(player)
	local stats = player:FindFirstChild("leaderstats")
	local d = Data.Get(player)
	if stats and d then
		stats.Wygrane.Value = d.wins
		event:FireClient(player, "state", state(player))
	end
end

Data.Loaded:Connect(function(player, d)
	if game:GetService("RunService"):IsStudio() and d.coins < 1000 then
		d.coins = 1000 -- na odwal: monety do testów sklepu w Studio
	end
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local wins = Instance.new("IntValue")
	wins.Name = "Wygrane"
	wins.Parent = stats
	stats.Parent = player
	sync(player)
end)

-- Admin: wpisz na czacie "/monety 500" (bez liczby = 1000).
local function isAdmin(player)
	return game:GetService("RunService"):IsStudio() or player.UserId == game.CreatorId or table.find(Config.Admins, player.UserId) ~= nil
end
local function onChat(player, message)
	local amount = message:match("^/monety%s*(%d*)$")
	local d = Data.Get(player)
	if amount and d and isAdmin(player) then
		d.coins += tonumber(amount) or 1000
		sync(player)
	end
end
Players.PlayerAdded:Connect(function(player)
	player.Chatted:Connect(function(message)
		onChat(player, message)
	end)
end)
for _, player in Players:GetPlayers() do
	player.Chatted:Connect(function(message)
		onChat(player, message)
	end)
end

local function findSkin(id)
	for _, skin in Config.Skins do
		if skin.id == id then
			return skin
		end
	end
	return nil
end

local lastRequest = {}
request.OnServerInvoke = function(player, action, item, skinId)
	local d = Data.Get(player)
	if not d then
		return nil
	end
	if action == "state" then
		return state(player)
	end
	if os.clock() - (lastRequest[player] or 0) < 0.2 then
		return state(player)
	end
	lastRequest[player] = os.clock()

	local skin = findSkin(skinId)
	if type(item) ~= "string" or not Config.Items[item] or not skin then
		return state(player)
	end
	local key = item .. ":" .. skin.id
	local owned = skin.price == 0 or d.owned[key]
	if action == "buy" and not owned and d.coins >= skin.price then
		d.coins -= skin.price
		d.owned[key] = true
		d.equipped[item] = skin.id
	elseif action == "equip" and owned then
		d.equipped[item] = skin.id
	end
	-- na odwal: kolor od razu na trzymanym/schowanym przedmiocie, bez czekania na rundę
	for _, where in { player.Character, player:FindFirstChild("Backpack") } do
		local tool = where and where:FindFirstChild(item)
		local handle = tool and tool:FindFirstChild("Handle")
		if handle and handle:IsA("BasePart") then
			handle.Color = findSkin(d.equipped[item] or "zwykly").color
		end
	end
	return state(player)
end

Players.PlayerRemoving:Connect(function(player)
	lastRequest[player] = nil
end)

Combat.Start(attack, block)
Duels.Start(event, Combat, Data, sync)
Data.Start()
