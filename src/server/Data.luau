-- Profile graczy: wczytanie z blokadą sesji, autozapis, zapis przy wyjściu i zamknięciu serwera.
-- Gdy DataStore jest niedostępny (Studio bez "Enable Studio Access to API Services"), gra działa bez zapisu.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local Data = {}

local STORE_NAME = "AnyDuels_Profiles_v1"
local LOCK_TIMEOUT = 600
local AUTOSAVE = 90

local store
local profiles = {}
local loaded = Instance.new("BindableEvent")
Data.Loaded = loaded.Event
Data.BeforeSave = nil :: ((Player, any) -> ())?

Data.Template = {
	coins = 0,
	wins = 0,
	owned = {}, -- ["Przedmiot:Skin"] = true
	equipped = {}, -- [Przedmiot] = Skin
}

local function deepCopy(t)
	if type(t) ~= "table" then
		return t
	end
	local c = {}
	for k, v in t do
		c[k] = deepCopy(v)
	end
	return c
end

local function reconcile(data, template)
	for k, v in template do
		if data[k] == nil then
			data[k] = deepCopy(v)
		elseif type(v) == "table" and type(data[k]) == "table" then
			reconcile(data[k], v)
		end
	end
end

local function key(player)
	return "u_" .. player.UserId
end

local function accessError(err)
	err = tostring(err)
	return err:find("403") or err:find("publish") or err:find("API") or err:find("not allowed")
end

local function load(player)
	if not store then
		return nil, "nostore"
	end
	for attempt = 1, 5 do
		local acquired, result = false, nil
		local ok, err = pcall(function()
			store:UpdateAsync(key(player), function(old)
				old = old or {}
				local lock = old.lock
				if lock and lock.job ~= game.JobId and os.time() - (lock.t or 0) < LOCK_TIMEOUT and attempt < 5 then
					return nil
				end
				old.lock = { job = game.JobId, t = os.time() }
				acquired, result = true, old.data
				return old
			end)
		end)
		if not player.Parent then
			return nil, "left"
		end
		if ok and acquired then
			return result or {}, nil
		elseif not ok then
			warn("[Data] wczytanie nieudane", player.Name, err)
			if accessError(err) then
				return nil, "nostore"
			end
		end
		task.wait(3)
	end
	return nil, "failed"
end

local function save(player, profile, release): boolean
	if profile.sessionOnly or not store then
		return true -- nic do zapisania (Studio bez API / sesja bez zapisu)
	end
	if Data.BeforeSave then
		Data.BeforeSave(player, profile.data)
	end
	profile.data.lastSeen = os.time()
	local snapshot = deepCopy(profile.data)
	for _ = 1, 3 do
		local ok, err = pcall(function()
			store:UpdateAsync(key(player), function(old)
				old = old or {}
				if old.lock and old.lock.job ~= game.JobId and os.time() - (old.lock.t or 0) < LOCK_TIMEOUT then
					return nil -- inna sesja przejęła profil, nie nadpisujemy
				end
				old.data = snapshot
				old.lock = if release then nil else { job = game.JobId, t = os.time() }
				return old
			end)
		end)
		if ok then
			return true
		end
		warn("[Data] zapis nieudany", player.Name, err)
		task.wait(1)
	end
	return false
end

-- Natychmiastowy zapis (np. po zakupie za Robux). true = zapisane albo nie ma czego zapisywać.
function Data.Save(player): boolean
	local p = profiles[player]
	return p ~= nil and save(player, p, false)
end

function Data.Get(player)
	local p = profiles[player]
	return p and p.data
end

function Data.SessionOnly(player)
	local p = profiles[player]
	return p == nil or p.sessionOnly
end

local function onAdded(player)
	local raw, status = load(player)
	if not player.Parent or status == "left" then
		return
	end
	if status == "failed" then
		player:Kick("Nie udało się wczytać zapisu. Wejdź ponownie za minutę.")
		return
	end
	local data = raw or {}
	reconcile(data, Data.Template)
	profiles[player] = { data = data, sessionOnly = status == "nostore" }
	loaded:Fire(player, data)
end

function Data.Start()
	local ok, err = pcall(function()
		-- na odwal: w Studio bez zapisu, żeby wczytywanie nie wisiało na DataStore
		if not game:GetService("RunService"):IsStudio() then
			store = DataStoreService:GetDataStore(STORE_NAME)
		end
	end)
	if not ok then
		warn("[Data] brak DataStore, gra bez zapisu:", err)
	end
	Players.PlayerAdded:Connect(onAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onAdded, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		local profile = profiles[player]
		if profile then
			save(player, profile, true)
			profiles[player] = nil
		end
	end)
	task.spawn(function()
		while true do
			task.wait(AUTOSAVE)
			for player, profile in profiles do
				task.spawn(save, player, profile, false)
			end
		end
	end)
	game:BindToClose(function()
		local pending = 0
		for player, profile in profiles do
			pending += 1
			task.spawn(function()
				save(player, profile, true)
				pending -= 1
			end)
		end
		local t = os.clock()
		while pending > 0 and os.clock() - t < 25 do
			task.wait(0.1)
		end
	end)
end

return Data
