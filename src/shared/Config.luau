-- Wszystkie liczby do strojenia w jednym miejscu. Punkt odniesienia: docs/REFERENCE.md.
return {
	Move = {
		walk = 16,
		sprint = 24,
		slideSpeed = 48,
		slideEndSpeed = 16,
		slideTime = 1,
		slideCooldown = 0.25,
	},
	Duel = { roundsToWin = 5, maxRounds = 12, countdown = 4, betweenRounds = 4, roundTime = 120, hp = 150 },
	Reward = { round = 10, match = 50 }, -- monety
	Admins = {}, -- UserId adminów (twórca gry jest adminem zawsze), np. { 12345678 }
	-- Kolejność = klawisze 1, 2, 3, 4.
	ItemOrder = { "Widelec", "Patelnia", "Olowek", "Nozyczki" },
	Items = {
		Widelec = { kind = "melee", damage = 30, range = 6, cooldown = 0.35, size = Vector3.new(0.4, 3, 0.2) },
		Patelnia = { kind = "melee", damage = 75, range = 8, cooldown = 1, block = 0.8, size = Vector3.new(2, 2, 0.4) },
		Olowek = { kind = "throw", damage = 25, speed = 180, cooldown = 1, size = Vector3.new(0.3, 3, 0.3) },
		Nozyczki = { kind = "melee", damage = 40, range = 6, cooldown = 0.6, size = Vector3.new(0.6, 2, 0.2) },
	},
	-- Skiny to na razie same kolory; price 0 = darmowy, na start każdy ma "zwykly".
	Skins = {
		{ id = "zwykly", name = "Zwykły", price = 0, color = Color3.fromRGB(150, 150, 160) },
		{ id = "zloty", name = "Złoty", price = 300, color = Color3.fromRGB(255, 200, 40) },
		{ id = "neon", name = "Neonowy", price = 800, color = Color3.fromRGB(60, 255, 200) },
	},
	-- Wklejcie tu ID własnych animacji ("rbxassetid://123"). Puste = gra działa bez animacji.
	Anim = { Slide = "", Block = "", Widelec = "", Patelnia = "", Olowek = "", Nozyczki = "" },
}
