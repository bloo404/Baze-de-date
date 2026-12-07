# Model 2: Triolingo, pinguinul poliglot

## Descriere
Sunteți inginer de date la o aplicație de învățat limbi străine, iar un script de curățare a șters din greșeală toată baza de date. Pinguinul poliglot a aflat și nu e deloc mulțumit, pentru că toate seriile de zile consecutive (streak-urile) au dispărut. Trebuie să refaceți baza de date.

**Utilizatorii** (nume, prenume, email) se înscriu la **cursuri** de limbi străine (denumire, de exemplu „Spaniolă“). Fiecare curs conține mai multe **lecții** (titlu, puncte XP). O **finalizare** de lecție reține utilizatorul, lecția și data și ora finalizării (se va folosi un tip de dată pentru timp). Un utilizator poate finaliza aceeași lecție o singură dată. Fiecare utilizator are un nivel de **abonament** (Free sau Super), reținut într-un tabel separat.

## Cerințe
1. Scrieți un script SQL care creează un model relațional pentru a reprezenta și stoca datele.
2. Scrieți o procedură stocată care înregistrează finalizarea unei lecții de către un utilizator. Utilizatorul și lecția vor fi parametrii procedurii. Dacă utilizatorul a finalizat deja lecția, se va afișa „Bufnița e supărată: [NUME] [PRENUME] a făcut deja lecția [TITLU]“ și se va returna codul de eroare 1.
3. Creați un view care calculează numărul de lecții finalizate în fiecare oră dintre 20:00 și 24:00, adică exact când se salvează streak-urile în ultimul moment.
Puteți folosi funcția DATEPART(HOUR, [valoare]).

1 - 3.5 puncte
2 - 3 p
3 - 2 p

oficiu 1 p
prezentare 0.5 p
