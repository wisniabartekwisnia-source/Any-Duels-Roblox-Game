# Remotes
Wróć: [[GAMEPLAN]] · [[Architektura]]

Tworzone w czasie gry przez serwer, nie ma ich w Studio.
- `Attack` (RemoteEvent, klient -> serwer): wektor kierunku ataku. Serwer odrzuca nie-Vector3 i długość spoza (0,5; 1,5).
- `Block` (RemoteEvent, klient -> serwer): true/false, czy trzymam blok.
- `Event` (RemoteEvent, serwer -> klient): `"state"` (nowy stan gracza: monety, wygrane, owned, equipped) i `"status"` (tekst na górze ekranu, pusty = ukryty).
- `Request` (RemoteFunction, klient -> serwer): `"state"`, `"buy"`, `"equip"` + nazwa przedmiotu + id skina. Limit: jedno żądanie na 0,2 s na gracza.

Zasada: klient nigdy nie mówi serwerowi, ile obrażeń ani ile monet. Serwer sam liczy.
