# Trafienia (Combat.luau)
Wróć: [[GAMEPLAN]]

- Klient po `Tool.Activated` sprawdza lokalny cooldown (`Config.Items[x].cooldown`), wysyła kierunek przez `Attack` ([[Remotes]]), odtwarza animację.
- Serwer: musi być przeciwnik z `Combat.opponent[player]` (wpis istnieje tylko w trakcie rundy, zob. [[Kolejka i mecz]]), postać nie zakotwiczona, w ręku Tool z `Config.Items`, nie blokujesz patelnią, serwerowy cooldown (90% wartości z Config, tolerancja na lag).
- `melee`: cel w zasięgu `range` i w stożku przed graczem (dot >= 0,2), promień od gracza do celu nie może trafić w ścianę. Obrażenia przez `hit`.
- `throw`: pocisk (Part, ruch co klatkę, raycast o długość kroku), prędkość `speed`, żyje do 2 s, trafia tylko postać przeciwnika.
- `hit`: tylko w przeciwnika; blok patelnią (F) tnie obrażenia o `block` (80%), ale tylko z przodu (dot > 0,3).
- Skiny to na razie kolory `Handle`; własny model Toola z `ServerStorage/ItemModels/<nazwa>` ma pierwszeństwo przed zastępczym klockiem. Zob. [[Sklep i dane]].
