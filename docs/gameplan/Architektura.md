# Architektura (Rojo)
Wróć: [[GAMEPLAN]]

`default.project.json` mapuje:
| Folder | Miejsce w grze | Uwagi |
|---|---|---|
| `src/shared` | ReplicatedStorage/Shared | `Config.luau`, widoczny dla klienta i serwera |
| `src/server` | ServerScriptService/Server | `init.server.luau` to skrypt główny, reszta to moduły |
| `src/client` | StarterPlayer/StarterPlayerScripts/Client | `init.client.luau` to skrypt główny, `Shop.luau` moduł |
| `src/character/Health.server.luau` | StarterCharacterScripts/Health | pusty skrypt, wyłącza regenerację życia Roblox. Nie usuwać |

Uruchomienie: w tym folderze `rojo serve`, w Studio wtyczka Rojo, Connect. Mapa, pady i modele są w Studio, kod w repo.

## Pliki
- `src/shared/Config.luau`: wszystkie liczby, kolejność przedmiotów (klawisze 1-4), lista skinów, ID animacji (`Anim`, puste = bez animacji).
- `src/server/init.server.luau`: tworzy folder `ReplicatedStorage/Remotes` (patrz [[Remotes]]), liczy stan gracza dla klienta (`state`, `sync`), obsługuje zakup i zakładanie skinów, tworzy `leaderstats` (Wygrane), uruchamia moduły (`Combat.Start`, `Duels.Start`, `Data.Start`).
- `src/server/Data.luau`: profile graczy w DataStore (blokada sesji, autozapis co 90 s, zapis przy wyjściu i zamknięciu serwera). W Studio DataStore jest wyłączony celowo (gra działa bez zapisu). Szablon danych: `coins`, `wins`, `owned`, `equipped`. Zob. [[Sklep i dane]].
- `src/server/Duels.luau`: [[Kolejka i mecz]].
- `src/server/Combat.luau`: [[Trafienia]]. Całą logikę trafień liczy serwer.
- `src/client/init.client.luau`: sterowanie ([[Sprint]], [[Ślizg]], blok, atak), [[Kamera]]. Jeden duży plik, bo to jedna całość.
- `src/client/Shop.luau`: HUD (status meczu u góry, przycisk Sklep) i okno sklepu.
