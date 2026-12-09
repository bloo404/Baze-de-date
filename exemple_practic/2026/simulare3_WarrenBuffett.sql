USE simulari;
GO

DROP VIEW      IF EXISTS vw_SituatieSectoare;
DROP PROCEDURE IF EXISTS sp_CumparaActiuni;
DROP TABLE     IF EXISTS Pozitii;
DROP TABLE     IF EXISTS Manageri;
DROP TABLE     IF EXISTS Companii;
DROP TABLE     IF EXISTS Sectoare;
GO

CREATE TABLE Sectoare (
    IdSector  INT IDENTITY(1,1) PRIMARY KEY,
    Denumire  NVARCHAR(50)  NOT NULL UNIQUE,
    Descriere NVARCHAR(200) NULL
);
GO

CREATE TABLE Companii (
    IdCompanie INT IDENTITY(1,1) PRIMARY KEY,
    Denumire   NVARCHAR(100) NOT NULL,
    Simbol     VARCHAR(10)   NOT NULL UNIQUE,
    IdSector   INT NOT NULL,
    CONSTRAINT FK_Companii_Sectoare FOREIGN KEY (IdSector) REFERENCES Sectoare(IdSector)
);
GO

CREATE TABLE Manageri (
    IdManager INT IDENTITY(1,1) PRIMARY KEY,
    Nume      NVARCHAR(50) NOT NULL,
    Prenume   NVARCHAR(50) NOT NULL,
    Rol       NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE Pozitii (
    IdManager  INT NOT NULL,
    IdCompanie INT NOT NULL,
    NrActiuni  INT NOT NULL CHECK (NrActiuni > 0),
    PretMediu  DECIMAL(10,2) NOT NULL CHECK (PretMediu > 0),
    CONSTRAINT PK_Pozitii PRIMARY KEY (IdManager, IdCompanie),
    CONSTRAINT FK_Pozitii_Manageri FOREIGN KEY (IdManager)  REFERENCES Manageri(IdManager),
    CONSTRAINT FK_Pozitii_Companii FOREIGN KEY (IdCompanie) REFERENCES Companii(IdCompanie)
);
GO

-- Date de test
INSERT INTO Sectoare (Denumire, Descriere) VALUES
    (N'Tehnologie',       N'Software si hardware'),
    (N'Bunuri de consum', N'Bauturi si produse de larg consum'),
    (N'Financiar',        N'Banci si carti de credit'),
    (N'Energie',          N'Petrol si gaze'),
    (N'Sanatate',         N'Farmaceutice');       -- sector fara companii

INSERT INTO Companii (Denumire, Simbol, IdSector) VALUES
    (N'Apple',            'AAPL', 1),
    (N'Coca-Cola',        'KO',   2),
    (N'American Express', 'AXP',  3),
    (N'Chevron',          'CVX',  4);

INSERT INTO Manageri (Nume, Prenume, Rol) VALUES
    (N'Buffett',  N'Warren', N'Presedinte'),
    (N'Combs',    N'Todd',   N'Manager portofoliu'),
    (N'Weschler', N'Ted',    N'Manager portofoliu');

INSERT INTO Pozitii (IdManager, IdCompanie, NrActiuni, PretMediu) VALUES
    (1, 1, 1000, 100.00),
    (1, 2,  500,  40.00),
    (2, 3,  200, 150.00);
GO

-- 2
-- Un manager cumpara actiuni, daca are deja pozitie la acea companie, numarul de actiuni creste, iar pretul mediu se recalculeaza (medie ponderata)
-- Altfel, se adauga o pozitie noua
CREATE PROCEDURE sp_CumparaActiuni
    @IdManager  INT,
    @IdCompanie INT,
    @NrActiuni  INT,
    @Pret       DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Pozitii
               WHERE IdManager = @IdManager AND IdCompanie = @IdCompanie)
    BEGIN
        -- In UPDATE, partea dreapta foloseste valorile vechi ale coloanelor
        UPDATE Pozitii
        SET PretMediu = (NrActiuni * PretMediu + @NrActiuni * @Pret) / (NrActiuni + @NrActiuni),
            NrActiuni = NrActiuni + @NrActiuni
        WHERE IdManager = @IdManager AND IdCompanie = @IdCompanie;
    END
    ELSE
    BEGIN
        INSERT INTO Pozitii (IdManager, IdCompanie, NrActiuni, PretMediu)
        VALUES (@IdManager, @IdCompanie, @NrActiuni, @Pret);
    END
END
GO

-- 3
-- Pentru fiecare sector: numarul de companii si numarul total de actiuni
-- detinute; sectoarele fara companii/pozitii apar cu 0
CREATE VIEW vw_SituatieSectoare AS
SELECT
    s.Denumire                    AS Sector,
    COUNT(DISTINCT c.IdCompanie)  AS NrCompanii,
    ISNULL(SUM(p.NrActiuni), 0)   AS TotalActiuni
FROM Sectoare s
LEFT JOIN Companii c ON c.IdSector   = s.IdSector
LEFT JOIN Pozitii  p ON p.IdCompanie = c.IdCompanie
GROUP BY s.IdSector, s.Denumire;
GO

EXEC sp_CumparaActiuni @IdManager = 1, @IdCompanie = 1, @NrActiuni = 1000, @Pret = 200.00;
-- Buffett la Apple: 2000 actiuni, pret mediu 150.00 (UPDATE)
EXEC sp_CumparaActiuni @IdManager = 3, @IdCompanie = 4, @NrActiuni = 300, @Pret = 160.00;
-- pozitie noua (INSERT)

SELECT * FROM Pozitii;
SELECT * FROM vw_SituatieSectoare;
GO
