IF DB_ID(N'simulari') IS NULL CREATE DATABASE simulari;
GO
USE simulari;
GO

DROP FUNCTION  IF EXISTS fn_CadouriOras;
DROP PROCEDURE IF EXISTS sp_AdaugaLivrare;
DROP TABLE     IF EXISTS Livrari;
DROP TABLE     IF EXISTS Cadouri;
DROP TABLE     IF EXISTS Copii;
DROP TABLE     IF EXISTS Orase;
GO

CREATE TABLE Orase (
    IdOras INT IDENTITY(1,1) PRIMARY KEY,
    Nume   NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE Copii (
    IdCopil INT IDENTITY(1,1) PRIMARY KEY,
    Nume    NVARCHAR(50) NOT NULL,
    Prenume NVARCHAR(50) NOT NULL,
    Varsta  INT NOT NULL CHECK (Varsta BETWEEN 1 AND 14),
    IdOras  INT NOT NULL,
    CONSTRAINT FK_Copii_Orase FOREIGN KEY (IdOras) REFERENCES Orase(IdOras)
);
GO

CREATE TABLE Cadouri (
    IdCadou  INT IDENTITY(1,1) PRIMARY KEY,
    Denumire NVARCHAR(100) NOT NULL UNIQUE,
    Pret     DECIMAL(8,2)  NOT NULL CHECK (Pret > 0)
);
GO

CREATE TABLE Livrari (
    IdCopil   INT NOT NULL,
    IdCadou   INT NOT NULL,
    Cantitate INT NOT NULL CHECK (Cantitate > 0),
    CONSTRAINT PK_Livrari PRIMARY KEY (IdCopil, IdCadou),
    CONSTRAINT FK_Livrari_Copii   FOREIGN KEY (IdCopil) REFERENCES Copii(IdCopil),
    CONSTRAINT FK_Livrari_Cadouri FOREIGN KEY (IdCadou) REFERENCES Cadouri(IdCadou)
);
GO

-- Date de test
INSERT INTO Orase (Nume) VALUES
    (N'Cluj-Napoca'), (N'Floresti'), (N'Huedin');

INSERT INTO Copii (Nume, Prenume, Varsta, IdOras) VALUES
    (N'Popescu', N'Andrei', 7, 1),
    (N'Ionescu', N'Maria',  5, 1),
    (N'Vlad',    N'Tudor',  9, 2),
    (N'Marin',   N'Ioana',  6, 3);

INSERT INTO Cadouri (Denumire, Pret) VALUES
    (N'Ciocolata',        8.50),
    (N'Mandarine (kg)',  12.00),
    (N'Carte de colorat',20.00),
    (N'Jucarie de plus', 45.00);

INSERT INTO Livrari (IdCopil, IdCadou, Cantitate) VALUES
    (1, 1, 3),
    (1, 2, 2),
    (2, 1, 2),
    (3, 3, 1);
GO

--2
-- Adauga un cadou pentru un copil, daca a primit deja cadoul respectiv,
-- cantitatea primita se aduna la cea existenta.
CREATE PROCEDURE sp_AdaugaLivrare
    @IdCopil   INT,
    @IdCadou   INT,
    @Cantitate INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Livrari
               WHERE IdCopil = @IdCopil AND IdCadou = @IdCadou)
    BEGIN
        UPDATE Livrari
        SET Cantitate = Cantitate + @Cantitate
        WHERE IdCopil = @IdCopil AND IdCadou = @IdCadou;
    END
    ELSE
    BEGIN
        INSERT INTO Livrari (IdCopil, IdCadou, Cantitate)
        VALUES (@IdCopil, @IdCadou, @Cantitate);
    END
END
GO

-- 3
-- Primeste numele unui oras, returneaza copiii din oras, cadourile primite,
-- cantitatea si valoarea (cantitate x pret)
CREATE FUNCTION fn_CadouriOras (@NumeOras NVARCHAR(50))
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.Nume                  AS Oras,
        c.Nume                  AS NumeCopil,
        c.Prenume               AS PrenumeCopil,
        d.Denumire              AS Cadou,
        l.Cantitate             AS Cantitate,
        l.Cantitate * d.Pret    AS Valoare
    FROM Orase o
    INNER JOIN Copii   c ON c.IdOras  = o.IdOras
    INNER JOIN Livrari l ON l.IdCopil = c.IdCopil
    INNER JOIN Cadouri d ON d.IdCadou = l.IdCadou
    WHERE o.Nume = @NumeOras
);
GO

EXEC sp_AdaugaLivrare @IdCopil = 1, @IdCadou = 1, @Cantitate = 2;   -- exista: ciocolata 3 -> 5 (UPDATE)
EXEC sp_AdaugaLivrare @IdCopil = 2, @IdCadou = 3, @Cantitate = 1;   -- pereche noua (INSERT)

SELECT * FROM Livrari;
SELECT * FROM dbo.fn_CadouriOras(N'Cluj-Napoca');
GO
