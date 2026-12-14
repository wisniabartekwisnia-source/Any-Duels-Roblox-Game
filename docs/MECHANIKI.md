# Any Duels: mechaniki (wersja 1)

Wzorem jest gatunek duelowych gier w stylu Rivals. Kod, liczby, nazwy i zasoby są własne.

## Przebieg gry
Lobby -> dwóch graczy staje na padzie -> wolna arena -> rundy -> ekran wyniku -> powrót do lobby.

- Runda: świeże postacie, 4 s odliczania (stoisz w miejscu), walka do śmierci albo 120 s (wtedy wygrywa więcej życia).
- Mecz: do 5 wygranych rund (maks. 12 rund). Wyjście przeciwnika = wygrana.
- Nagrody: 10 monet za rundę, 50 za mecz. Sklep: skiny za monety.

## Ruch
- Sprint (Shift): 24.
- Ślizg (C): tylko w ruchu i na ziemi, start 48, spada do 16 w 1 s, przerwa 0,25 s.
- Skok ze ślizgu zachowuje pęd do lądowania.

## Przedmioty
| Przedmiot | Rola | Obrażenia | Przerwa |
|---|---|---|---|
| Widelec | szybkie dźgnięcia | 30 | 0,35 s |
| Patelnia | mocny cios, blok (F) z przodu -80% | 75 | 1 s |
| Ołówek | rzut na dystans | 25 | 1 s |

Życie 150. Liczby zmienia się w `src/shared/Config.luau`, punkt odniesienia to `docs/REFERENCE.md`.

## Co podpinacie w Studio
- Pad kolejki: dowolny Part z tagiem `QueuePad`.
- Start na arenie: dwa Party z tagiem `ArenaSpawn`, atrybuty `Arena` (tekst) i `Side` (1 lub 2). Kolejna arena = kolejna nazwa.
- Lobby: zwykły `SpawnLocation`. Areny bez SpawnLocation.
- Modele przedmiotów: `ServerStorage/ItemModels`, Tool o nazwie `Widelec`, `Patelnia`, `Olowek`, z częścią `Handle`.
- Animacje: ID w `Config.Anim`.

Dopóki nic nie jest otagowane, gra stawia szare klocki zastępcze.

## Jeszcze nie ma
Zakupów za Robux, drużyn 2v2+, głosowania na mapy, rankingu.
