Model 3: Warren Buffett
Context

Sunteți programator la o firmă de investiții din Omaha. Înainte de scrisoarea anuală către acționari, baza de date cu portofoliul s-a șters în urma unei actualizări greșite. Trebuie să o reconstruiți.

Descrierea bazei de date

Baza de date conține entitățile Sectoare (IdSector, Denumire, Descriere), Companii (IdCompanie, Denumire, Simbol, IdSector), Manageri (IdManager, Nume, Prenume, Rol) și Pozitii (IdManager, IdCompanie, NrActiuni, PretMediu).

Un sector conține mai multe companii, dar fiecare companie aparține unui singur sector. Un manager poate deține acțiuni la mai multe companii, iar o companie poate avea acționari dintre mai mulți manageri. Legătura dintre ei este tabelul Pozitii. Pentru fiecare pereche manager–companie există o singură poziție, cu numărul de acțiuni deținute și prețul mediu de achiziție.

Constrangeri:
- Pret mediu > 0
- NrActiuni  > 0

Cerințe
1. Scrieți un script SQL care creează un model relațional pentru a reprezenta datele. Populati tabelele cu cel putin 3 intrari. (4p)
2. Creați o procedură stocată care primește un manager, o companie, un număr de acțiuni și un preț și înregistrează achiziția. Dacă managerul deține deja acțiuni la compania respectivă, numărul de acțiuni crește, iar prețul mediu se recalculează ca medie ponderată. (3p)
3. Creați un view care afișează pentru fiecare sector denumirea, numărul de companii și numărul total de acțiuni deținute. Sectoarele fără companii sau fără poziții apar cu valoarea 0. (2p)

1p oficiu