# Sklep i dane
Wróć: [[GAMEPLAN]]

- Sklep sprzedaje skiny przedmiotów za monety: klucz własności to `"Przedmiot:Skin"` w `owned`, aktualny skin to `equipped[przedmiot]`. Skin z ceną 0 ma każdy.
- `buy`: serwer sprawdza cenę z Config, odejmuje monety, zapisuje własność, zakłada skin. `equip`: tylko posiadany.
- W Studio gracz dostaje minimum 1000 monet (do testów).
- Wyniki idą do klienta przez `Event "state"` ([[Remotes]]) i `leaderstats`.
- Zapis: `Data.luau`, opis w [[Architektura]].
