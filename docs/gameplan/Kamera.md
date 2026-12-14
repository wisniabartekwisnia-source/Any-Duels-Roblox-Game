# Kamera
Wróć: [[GAMEPLAN]]

`BindToRenderStep("SlideCamera")` tuż po kamerze Roblox. Co klatkę wygładza: FOV = bazowe + (prędkość pozioma - 16) * 10/16 (tylko powyżej chodu), przechył 5° w [[Ślizg|ślizgu]], `CameraOffset.Y` = -3 w ślizgu. Nie zakłada własnej kamery. Dźwięku ślizgu na razie nie ma.
