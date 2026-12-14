# Any Duels: referencja mechanik (z analizy szablonu)

Opis zachowania i liczb spisany własnymi słowami po przeczytaniu szablonu .rbxl. To notatka do strojenia, nie wzór do kopiowania: kodu, nazw skryptów, struktury, map ani assetów z szablonu nie przepisujemy. Własne rozwiązania zostają własne, tu bierzemy tylko "jak to się zachowuje i jakie to liczby".

Jednostki: studsy (stud), sekundy. Postać Roblox ma ok. 5 studów wysokości.

## Ruch
- Chód: 16. Sprint daje +50% (czyli 24).
- Sprint działa po przytrzymaniu klawisza (jest też opcja automatycznego sprintu). Kucanie ucina sprint i odwrotnie. Kucanie to połowa prędkości.
- Zamrożony gracz (odliczanie, finał) ma prędkość 0 i nie może sprintować ani się ślizgać.
- Niektóre przedmioty zmieniają prędkość chodu mnożnikiem: pięści 1,05, nóż 1,1, cięższa broń 0,9 do 1,0.
- Ślizg: wymaga bycia na ziemi i ruchu (opcjonalnie "łatwy ślizg": sprint + kierunek + ziemia = ślizg bez osobnego klawisza). Zablokowany, gdy przedmioty są zablokowane (odliczanie).
  - Prędkość startowa to 3x chód (48), liniowo spada do 1x chód (16) w ciągu 1 s. Ślizg trwa max 1 s (czas liczy się od momentu, gdy gracz jest na ziemi; spadek z wysokości go przedłuża).
  - Kierunek: ostatni kierunek ruchu przy starcie, postać się do niego obraca. Na pochyłościach ślizg idzie po stoku (kąt >45° od pionu).
  - Po zakończeniu przerwa 0,25 s, potem znów można. Jeśli sprint jest nadal wciśnięty, wraca od razu.
  - Skok ze ślizgu: pęd około 60% prędkości plus lekki podskok (ok. połowa siły skoku), jakby wyrzut do przodu.
- Podwójny skok istnieje tylko jako właściwość niektórych przedmiotów (domyślnie wyłączony); prędkość podwójnego skoku to chód razy ok. 1 poziomo i 1,1 siły skoku pionowo.

## Życie i trafienia
- Życie: 150 (w własnej grze było 100).
- Obrażenia od samego siebie: zero.
- Zasięg trafień po stronie serwera: maks. 400 studów dla promienia (strzały). Walka wręcz liczona w stożku przed głową, nie w prostej linii do środka.
- Wręcz (domyślnie): stożek 90°, zasięg 6, maks. 1 cel na uderzenie, trafienie ograniczone przez ściany.
- Serwer przyjmuje zdarzenie tylko jeśli minął ok. 80% czasu odnowienia (tolerancja na lag).
- Cios z tyłu (nóż, silny atak) = obrażenia krytyczne 150, czyli zabija z pełnego życia. Warunek: atakujący jest po tylnej stronie celu (kąt względem kierunku patrzenia celu ponad ok. 107°).
- Ogień/lawa na mapie: ogień zadaje 15 co 0,5 s osobom stojącym w nim; lawa zabija od razu. Wypadnięcie poza mapę zabija.

## Przedmioty wręcz (referencyjne wartości)
| Rola | Obrażenia | Przerwa | Zasięg | Uwagi |
|---|---|---|---|---|
| Pięści | 30 | 0,35 s | 6 | szybkie, czas dobycia 0,55 s |
| Nóż (lekki atak) | 40 | 0,6 s | 6 | dobycie 0,45 s |
| Nóż (silny atak) | 40 | 1,25 s | 7 | cios od tyłu 150; jest krótki zryw do przodu |
| Piła/ostrze średnie | 45 do 60 | 0,6 do 0,7 s | 6 | |
| Młot ciężki | 75 | 1,0 s | 8 | plus uderzenie obszarowe 50, promień 24, przerwa 6 s |
Czas dobycia (zanim można atakować po wyjęciu) mieści się w 0,45 do 1,3 s zależnie od broni.

## Broń dystansowa (na potrzeby pocisków)
- Domyślna prędkość pocisku: 300 studów/s, strzały liczone po stronie serwera, maks. zasięg 400.
- Rzut przedmiotem (np. włócznia, 3 sztuki): 25 obrażeń, krytyk 50, przerwa 1 s.

## Przebieg meczu (pojedynek)
1. Kolejka: gracze stają w kolejce 1v1 (bez dużej poczekalni), trafiają do wolnej areny.
2. Głosowanie na mapę: 12 s, skraca się do 1,5 s, gdy wszyscy zagłosują. Mapa losowana "losami": każdy głos to bilet, brak głosów lub los "losowa" = dowolna mapa z puli. Po wyborze 2,25 s przerwy.
3. Runda:
   - odliczanie: 10 s w pierwszej rundzie, 4 s w kolejnych (gracze zamrożeni, w trakcie można zmienić przedmiot),
   - walka: do 120 s,
   - po rundzie 4 s pokazu wyniku, potem następna runda.
4. Kto zostanie z żywymi graczami, wygrywa rundę. Po upływie czasu wygrywa strona z większą liczbą żywych (przy remisie nikt nie dostaje punktu).
5. Mecz kończy się, gdy ktoś ma 5 wygranych rund. Gdy przeciwnik wyjdzie, wygrywa się mecz.
6. Ekran końcowy około 25 s (przycisk wyjścia wcześniej), potem powrót do lobby.
7. "Match point": gdy komuś brakuje jednej rundy, to jest sygnalizowane osobnym komunikatem przy starcie rundy.

## Sklep i waluty
- Dzienny sklep odświeża się o 00:00 UTC, ma 4 pozycje wybierane losowo na dany dzień (ten sam dzień = te same pozycje).
- Odświeżenie ręczne za klucze: koszt rośnie podwajaniem, 3 · 2^n kluczy z limitem 24.
- Przykładowe ceny dziennego sklepu (emotki): pospolita 50, rzadka 75, legendarna 100 kluczy.
- Waluty w oryginale: klucze (broń/zawartość), "chwała" (stałe oferty: 250 / 500 / 1000 / 2000 za kolejne kategorie), bilety na skiny.
- W oryginale kupuje się też za Robux (produkty z ID przypiętymi do gry).

## Mapy i areny (1v1)
- Odległość między dwoma punktami startu w pojedynku: zwykle 120 do 270 studów (najczęściej 120 do 200); najmniejsza mapa ok. 110.
- Spawn obu stron jest na tej samej wysokości (różnica 0 do 4 studów, w jednej mapie 11).
- Każda mapa ma niewidzialne bariery: strefa zabijająca na dole/po bokach, plus niewidoczne ściany ograniczające widok. Ma też osobny punkt do spektatora i osobną scenę zwycięzcy.
- Mapy zawierają dużo osłon, wielopoziomowych przejść i zróżnicowanych wysokości. Wymiary pasów przejścia nie dają się wiarygodnie wyciągnąć z samego pliku (obrócone modele, siatki), więc przyjmujemy zasadę: przejście min. 8 studów szerokości (zmieści się dwóch graczy i ślizg), przeszkody do przeskoczenia 3 do 4 studów wysokości, sufity nad ścieżką min. 12.

## Ujawnione luki w zrozumieniu
- Liczby dotyczące szerokości przejść i dokładnych wymiarów aren to oszacowanie, nie pomiar.
- Dokładne wartości trafień w głowę (mnożnik) nie są potrzebne w grze wręcz, pominięte.
