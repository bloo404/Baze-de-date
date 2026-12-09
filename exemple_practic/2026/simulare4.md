Model 4: Project Hail Mary
Context

Sunteți inginer de date pe nava Hail Mary. Singurul calculator a căzut, iar baza de date cu experimentele s-a pierdut. Fără ea, nu mai puteți salva Pământul. Trebuie să o reconstruiți.

Descrierea bazei de date

Baza de date conține entitățile Specii (IdSpecie, Denumire, Descriere), Personaje (IdPersonaj, Nume, IdSpecie), Planete (IdPlaneta, Nume, DistantaAniLumina), Experimente (IdExperiment, Titlu, IdPlaneta) și Rezultate (IdPersonaj, IdExperiment, Valoare).

O specie include mai multe personaje, dar fiecare personaj aparține unei singure specii. O planetă găzduiește mai multe experimente, dar fiecare experiment se desfășoară pe o singură planetă. Un personaj poate lua parte la mai multe experimente, iar un experiment poate fi făcut de mai multe personaje. Legătura dintre ele este tabelul Rezultate. Un personaj are un singur rezultat pentru fiecare experiment.

Constrangeri:
- DistantaAniLumina >= 0

Cerințe
1. Scrieți un script SQL care creează un model relațional pentru a reprezenta datele. Populati tabelele cu cel putin 2 intrari. (4p)
2. Creați o procedură stocată care primește un personaj, un experiment și o valoare și salvează rezultatul. Dacă personajul are deja un rezultat pentru experimentul respectiv, valoarea se actualizează. (3p)
3. Creați o funcție care primește ca parametru numele unei planete și afișează numele planetei, titlul experimentului, numele personajului, denumirea speciei și valoarea rezultatului pentru fiecare experiment de pe acea planetă. (2p)

1p oficiu