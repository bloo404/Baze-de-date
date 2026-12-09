Model 2: GTA VI
Context

Sunteți dezvoltator la un studio de jocuri. Înainte de lansarea jocului, serverul cu clasamentul misiunilor s-a stricat și a pierdut toate datele. Trebuie să reconstruiți baza de date.

Descrierea bazei de date

Baza de date conține entitățile Zone (IdZona, Nume), Personaje (IdPersonaj, Nume, Porecla), Misiuni (IdMisiune, Titlu, Recompensa, IdZona) și FinalizariMisiuni (IdPersonaj, IdMisiune, TimpSecunde).

O zonă conține mai multe misiuni, dar fiecare misiune se desfășoară într-o singură zonă. Un personaj poate finaliza mai multe misiuni, iar o misiune poate fi finalizată de mai multe personaje. Legătura dintre ele este tabelul FinalizariMisiuni. Un personaj poate finaliza o misiune o singură dată și se reține timpul în secunde.

Constrangeri:
- Recompensa unei misiuni trebuie sa fie > 0. 
- Timpul finalizarii unei misiuni trebuie sa fie > 0.

Cerințe
1. Scrieți un script SQL care creează un model relațional pentru a reprezenta datele. Populati tabelele cu cel putin 3 intrari. (4p)
2. Creați o procedură stocată care primește un personaj, o misiune și un timp în secunde și salvează finalizarea misiunii. Dacă personajul a finalizat deja misiunea, timpul se actualizează. (3p)
3. Creați un view care afișează titlurile misiunilor finalizate de toate personajele. (2p)

1p oficiu