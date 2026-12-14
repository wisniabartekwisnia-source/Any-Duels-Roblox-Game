# Kolejka i mecz (Duels.luau)
Wróć: [[GAMEPLAN]]

- Pady: Part z tagiem `QueuePad`. Co 1 s serwer sprawdza, kto stoi na padzie (box nad padem, `HumanoidRootPart`). Dwóch wolnych graczy + wolna arena = mecz.
- Areny: dwa Party z tagiem `ArenaSpawn` i atrybutami `Arena` (nazwa) oraz `Side` (1 albo 2). Bez żadnych tagów serwer stawia szare klocki zastępcze (podłoga, pad, arena testowa).
- `Players.CharacterAutoLoads = false`: serwer sam woła `LoadCharacter` (lobby po wejściu i po śmierci, areny na starcie rundy). Nie włączaj z powrotem autoloadu: wyrywa graczy z areny w trakcie meczu.
- Runda: świeże postacie na spawnach, życie `Duel.hp`, korzeń zakotwiczony przez `Duel.countdown` s (odliczanie na pasku statusu), potem odkotwiczenie i `Combat.opponent` ustawiony ([[Trafienia]]). Runda kończy się śmiercią jednej strony albo po `roundTime`; przy upływie czasu wygrywa wyższe życie, remis = brak punktu.
- Mecz: do `roundsToWin` wygranych (5), maks. `maxRounds` (12), przerwa `betweenRounds`. Wyjście gracza = wygrana drugiego. Nagrody: `Reward.round` za rundę, `Reward.match` za mecz (+1 do `wins`, zob. [[Sklep i dane]]).
- Sprzątanie w `runMatch` jest w `pcall`: po błędzie arena i gracze zawsze się zwalniają.
