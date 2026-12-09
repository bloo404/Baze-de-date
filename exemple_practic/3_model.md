# Model 3: Instalatorul de la Compania de Apă

## Descriere
Sunteți administrator de baze de date la Compania de Apă „Picătura Sănătoasă“. După o pană de curent la server, baza de date cu intervențiile s-a corupt complet. Între timp, telefoanele sună încontinuu cu „curge apa de la vecinul de sus!“ și „s-a înecat peștele de 30 de ani” ;) Trebuie să refaceți baza de date.

**Instalatorii** (nume, prenume, telefon) execută intervenții la **clienți** (nume, prenume, adresă). O **intervenție** are un tip de avarie (denumire, de exemplu „țeavă spartă“ sau „robinet care picură“), o dată și o oră de începere (se va folosi un tip de dată pentru timp) și un instalator responsabil. În timpul unei intervenții se pot folosi mai multe **piese** (denumire, preț), în cantități diferite. Un instalator nu poate avea două intervenții la aceeași dată și oră.

## Cerințe
1. Scrieți un script SQL care creează un model relațional pentru a reprezenta și stoca datele. 
2. Scrieți o procedură stocată care programează o intervenție. Instalatorul, clientul, tipul de avarie și data cu ora vor fi parametrii procedurii. Dacă instalatorul are deja o intervenție programată la aceeași dată și oră, se va afișa „Instalatorul [NUME] [PRENUME] este deja în alt subsol, plin de apă, la ora respectivă“ și se va returna codul de eroare 1.
3. Creați un view care afișează pentru fiecare instalator valoarea totală a pieselor folosite (cantitate × preț), inclusiv pentru instalatorii care nu au folosit nicio piesă (probabil au strâns doar cu mâna).

1 - 4 puncte
2 - 3 p
3 - 2 p

oficiu 1 p