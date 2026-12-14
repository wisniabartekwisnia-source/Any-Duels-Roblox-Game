# Typowe pułapki
Wróć: [[GAMEPLAN]]

- Zmiana liczby w złym miejscu: zawsze Config, nie kod.
- Serwer ufa tylko własnym obliczeniom. Nie dodawaj zdarzeń, w których klient podaje obrażenia, monety, cel trafienia ([[Remotes]]).
- `root.Anchored` to sygnał "odliczanie": [[Ślizg]] i atak są wtedy zablokowane celowo.
- Remotes powstają w czasie gry. Klient bierze je przez `WaitForChild("Remotes")`; nie dodawaj ich ręcznie w Studio.
- Nie dotykaj `Health.server.luau`.
