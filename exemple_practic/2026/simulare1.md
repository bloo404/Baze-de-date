Model 1: Hunger Games
Context

Sunteți dezvoltator la Capitoliu. Cu o zi înainte de ceremonia de deschidere, sponsorii vor să trimită ajutoare tributurilor, dar sistemul de evidență nu mai există. Trebuie să îl reconstruiți.

Descrierea bazei de date

Baza de date conține entitățile Districte (IdDistrict, Nume, Industrie), Tributuri (IdTribut, Nume, Prenume, Varsta, IdDistrict), Sponsori (IdSponsor, Nume, Avere) și Sponsorizari (IdSponsor, IdTribut, Suma).

Un district are mai multe tributuri, dar fiecare tribut aparține unui singur district. Un sponsor poate sprijini mai multe tributuri, iar un tribut poate fi sprijinit de mai mulți sponsori. Legătura dintre ei este tabelul Sponsorizari. Un sponsor are o singură înregistrare pentru fiecare tribut pe care îl sprijină, în care se reține suma totală oferită.

Constrangeri:
- Varsta tributurilor este intre 12 si 18 ani. 
- Sponsorii trebuie sa aiba avere > 0.

Cerințe
1. Scrieți un script SQL care creează un model relațional pentru a reprezenta datele. Populati tabelele cu cel putin 3 intrari. (4p)
2. Creați o procedură stocată care primește un sponsor, un tribut și o sumă și adaugă sponsorizarea. Dacă sponsorul sprijină deja tributul, suma primită se adaugă la suma existentă. (3p)
3. Creați o funcție care primește ca parametru numele unui district și afișează numele districtului, numele și prenumele tributului, numele sponsorului și suma ~pentru toate~ fiecărui tribut ~sponsorizările tributurilor~ din acel district. (2p)

1p oficiu