# Ślizg
Wróć: [[GAMEPLAN]]

Klawisz C (pad: B). Funkcje `startSlide`, `stopSlide` i pętla Heartbeat w `init.client.luau`.
- Start: tylko na ziemi, nie gdy postać jest zakotwiczona (odliczanie), nie w przerwie `Move.slideCooldown` (0,25 s) od poprzedniego. Kierunek = kierunek ruchu, a gdy stoisz, kierunek patrzenia. Kierunek ustalany RAZ, bez sterowania w trakcie.
- Ruch: `LinearVelocity` (tryb płaszczyzny, więc grawitacja działa normalnie). Prędkość pozioma liniowo od `slideSpeed` (48) do `slideEndSpeed` (16) w `slideTime` (1 s). Prędkość spada tylko, gdy stoisz na ziemi (w powietrzu zostaje).
- Zegar: kończy się po 1 s od `slide.start`. Gdy w jednej klatce spadniesz o ponad 1 stud poniżej najwyższego punktu, `start` się restartuje (zjazd i krawędź przedłużają ślizg).
- W trakcie: `AutoRotate = false`, `WalkSpeed = 0`, postać płynnie obraca się w stronę ruchu.
- Koniec: czas, skok, śmierć/respawn. Puszczenie klawisza NIE przerywa. Po końcu `WalkSpeed` wraca do `baseSpeed()` ([[Sprint]], jeśli Shift trzymany).
- Skok ze ślizgu: `StateChanged -> Jumping`; zatrzymuje ślizg, `slideJump = true`, WalkSpeed = max(baza, 60% prędkości ślizgu) do lądowania (`Landed`), potem baza.

Zobacz też: [[Kamera]]
