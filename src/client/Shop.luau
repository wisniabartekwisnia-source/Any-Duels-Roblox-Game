-- HUD (monety, stan meczu) i prosty sklep ze skinami. Wygląd do podmiany później.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Shop = {}

local function make(class, props, parent)
	local object = Instance.new(class)
	if object:IsA("GuiObject") then
		object.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
		object.BorderSizePixel = 0
	end
	if object:IsA("TextLabel") or object:IsA("TextButton") then
		object.TextColor3 = Color3.new(1, 1, 1)
		object.Font = Enum.Font.GothamBold
		object.TextSize = 18
	end
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end

function Shop.Start(remotes)
	local gui = make("ScreenGui", { Name = "Hud", ResetOnSpawn = false }, Players.LocalPlayer:WaitForChild("PlayerGui"))
	local status = make("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(360, 40), Visible = false,
	}, gui)
	local open = make("TextButton", { Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(160, 44) }, gui)
	local list = make("ScrollingFrame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(320, 320), Visible = false,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
	}, gui)
	-- na odwal: przycisk działa od razu, nawet gdy coś niżej się wysypie
	open.Text = "Sklep"
	open.Activated:Connect(function()
		list.Visible = not list.Visible
	end)
	make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)

	local state
	local buttons = {}

	local function render()
		if not state then
			return
		end
		open.Text = `Sklep  ({state.coins} monet)`
		for _, b in buttons do
			local key = b.item .. ":" .. b.skin.id
			local owned = b.skin.price == 0 or state.owned[key]
			local used = (state.equipped[b.item] or "zwykly") == b.skin.id
			local info = used and "założony" or owned and "załóż" or `{b.skin.price} monet`
			b.button.Text = `{b.item} {b.skin.name}: {info}`
		end
	end

	local function update(new)
		if new then
			state = new
			render()
		end
	end

	for _, item in Config.ItemOrder do
		for _, skin in Config.Skins do
			local button = make("TextButton", {
				Size = UDim2.new(1, -12, 0, 32), LayoutOrder = #buttons, Text = `{item} {skin.name}`,
				BackgroundColor3 = Color3.fromRGB(60, 60, 80),
			}, list)
			table.insert(buttons, { item = item, skin = skin, button = button })
			button.Activated:Connect(function()
				if not state then
					return
				end
				local owned = skin.price == 0 or state.owned[item .. ":" .. skin.id]
				update(remotes.Request:InvokeServer(owned and "equip" or "buy", item, skin.id))
			end)
		end
	end

	remotes.Event.OnClientEvent:Connect(function(kind, value)
		if kind == "state" then
			update(value)
		elseif kind == "status" then
			status.Text = value
			status.Visible = value ~= ""
		end
	end)
	task.spawn(function()
		update(remotes.Request:InvokeServer("state"))
	end)
end

return Shop
