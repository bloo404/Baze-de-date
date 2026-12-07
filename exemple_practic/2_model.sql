CREATE DATABASE Triolingo;
GO

USE Triolingo;
GO

-- ==============================================================================
-- 1. Crearea modelului relațional (și popularea cu date pentru testare)
-- ==============================================================================

CREATE TABLE Abonamente (
    ID INT PRIMARY KEY IDENTITY(1,1),
    Tip VARCHAR(50) NOT NULL -- ex: 'Free', 'Super'
);

CREATE TABLE Utilizatori (
    ID INT PRIMARY KEY IDENTITY(1,1),
    Nume VARCHAR(100) NOT NULL,
    Prenume VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    ID_Abonament INT FOREIGN KEY REFERENCES Abonamente(ID)
);

CREATE TABLE Cursuri (
    ID INT PRIMARY KEY IDENTITY(1,1),
    Denumire VARCHAR(100) NOT NULL
);

CREATE TABLE Lectii (
    ID INT PRIMARY KEY IDENTITY(1,1),
    Titlu VARCHAR(200) NOT NULL,
    Puncte_XP INT NOT NULL CHECK (Puncte_XP > 0),
    ID_Curs INT FOREIGN KEY REFERENCES Cursuri(ID)
);

CREATE TABLE Finalizari (
    ID INT PRIMARY KEY IDENTITY(1,1),
    ID_Utilizator INT FOREIGN KEY REFERENCES Utilizatori(ID),
    ID_Lectie INT FOREIGN KEY REFERENCES Lectii(ID),
    Data_Ora DATETIME DEFAULT GETDATE(),
    -- Constrângere pentru a ne asigura că o lecție e finalizată o singură dată de un user
    UNIQUE(ID_Utilizator, ID_Lectie) 
);
GO

-- Popularea tabelelor cu date de test
INSERT INTO Abonamente (Tip) VALUES ('Free'), ('Super');

INSERT INTO Utilizatori (Nume, Prenume, Email, ID_Abonament) VALUES
('Popescu', 'Ion', 'ion@email.com', 1),
('Ionescu', 'Maria', 'maria@email.com', 2),
('Vasile', 'Ana', 'ana@email.com', 2),
('Radu', 'Mihai', 'mihai@email.com', 1);

INSERT INTO Cursuri (Denumire) VALUES ('Spaniolă'), ('Franceză'), ('Japoneză');

INSERT INTO Lectii (Titlu, Puncte_XP, ID_Curs) VALUES
('Introducere: Hola!', 10, 1),
('Mâncarea în spaniolă', 15, 1),
('Bonjour!', 10, 2),
('Alfabetul Hiragana', 20, 3);

INSERT INTO Finalizari (ID_Utilizator, ID_Lectie, Data_Ora) VALUES
(1, 1, '2023-11-20 20:15:00'),
(1, 2, '2023-11-20 21:05:00'),
(2, 3, '2023-11-20 22:30:00'),
(3, 4, '2023-11-20 23:45:00'),
(4, 1, '2023-11-20 19:00:00'); -- Înainte de ora 20:00 (nu va apărea în view)
GO

-- ==============================================================================
-- 2. Procedura stocată pentru înregistrarea finalizării unei lecții
-- ==============================================================================

CREATE OR ALTER PROCEDURE USP_Finalizare_Lectie (
    @ID_Utilizator INT,
    @ID_Lectie INT
)
AS
BEGIN
    -- Verificăm dacă utilizatorul a finalizat deja lecția
    IF EXISTS (SELECT 1 FROM Finalizari WHERE ID_Utilizator = @ID_Utilizator AND ID_Lectie = @ID_Lectie)
    BEGIN
        DECLARE @Nume VARCHAR(100), @Prenume VARCHAR(100), @Titlu VARCHAR(200);
        
        -- Extragem numele și titlul pentru mesajul de eroare
        SELECT @Nume = Nume, @Prenume = Prenume FROM Utilizatori WHERE ID = @ID_Utilizator;
        SELECT @Titlu = Titlu FROM Lectii WHERE ID = @ID_Lectie;
        
        PRINT 'Bufnița e supărată: ' + ISNULL(@Nume, '') + ' ' + ISNULL(@Prenume, '') + ' a făcut deja lecția ' + ISNULL(@Titlu, '');
        RETURN 1;
    END

    -- Dacă nu a finalizat-o, înregistrăm lecția
    INSERT INTO Finalizari (ID_Utilizator, ID_Lectie, Data_Ora)
    VALUES (@ID_Utilizator, @ID_Lectie, GETDATE());

    RETURN 0;
END
GO

-- ==============================================================================
-- 3. View pentru calculul numărului de lecții finalizate între 20:00 și 24:00
-- ==============================================================================

CREATE OR ALTER VIEW VW_Lectii_Salvare_Streak AS
SELECT 
    DATEPART(HOUR, Data_Ora) AS Ora,
    COUNT(*) AS Numar_Lectii_Finalizate
FROM 
    Finalizari
WHERE 
    DATEPART(HOUR, Data_Ora) BETWEEN 20 AND 23 -- Acoperă orele 20:xx, 21:xx, 22:xx și 23:xx
GROUP BY 
    DATEPART(HOUR, Data_Ora);
GO

-- ==============================================================================
-- TESTARE PROCEDURA ȘI VIEW
-- ==============================================================================

DECLARE @Cod_Retur INT;

-- 1. Test SUCCES: Ion Popescu (1) termină o lecție nouă (3)
EXEC @Cod_Retur = USP_Finalizare_Lectie @ID_Utilizator = 1, @ID_Lectie = 3;
SELECT @Cod_Retur AS [Cod_Retur_Succes];

-- 2. Test EROARE: Ion Popescu (1) încearcă să refacă lecția (1)
EXEC @Cod_Retur = USP_Finalizare_Lectie @ID_Utilizator = 1, @ID_Lectie = 1;
SELECT @Cod_Retur AS [Cod_Retur_Eroare];

-- 3. Afișare view
SELECT * FROM VW_Lectii_Salvare_Streak
ORDER BY Ora;
GO