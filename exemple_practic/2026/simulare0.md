Model: Moș Nicolae
Context

Sunteți dezvoltator în Atelierul lui Moș Nicolae. În noaptea de 5 spre 6 decembrie, un spiriduș a vărsat ceaiul pe server și toată baza de date cu livrările de cadouri s-a șters. Copiii verifică ghetuțele, iar Moșul nu mai știe cine ce a primit. Trebuie să reconstruiți baza de date.

Descrierea bazei de date

Baza de date conține entitățile Orase (IdOras, Nume), Copii (IdCopil, Nume, Prenume, Varsta, IdOras), Cadouri (IdCadou, Denumire, Pret) și Livrari (IdCopil, IdCadou, Cantitate).

Un oraș are mai mulți copii, dar fiecare copil locuiește într-un singur oraș. Un copil poate primi mai multe cadouri, iar un cadou poate fi primit de mai mulți copii. Legătura dintre ei este tabelul Livrari. Pentru fiecare pereche copil–cadou există o singură înregistrare, în care se reține cantitatea totală primită.

Constrangeri:
- (optional, toti suntem copiii cuiva) Varsta < 18
- Pret > 0
- Cantitate > 0

Cerințe
1. Scrieți un script SQL care creează un model relațional pentru a reprezenta datele. Populati tabelele cu cel putin 3 intrari. (4p)
2. Creați o procedură stocată care primește un copil, un cadou și o cantitate și înregistrează livrarea. Dacă copilul a primit deja cadoul respectiv, cantitatea primită se adaugă la cea existentă. (3p)
3. Creați o funcție care primește ca parametru numele unui oraș și afișează numele orașului, numele și prenumele copilului, denumirea cadoului, cantitatea și valoarea (cantitate × preț) pentru toate livrările către copiii din orașul respectiv. (2p)

1p oficiu