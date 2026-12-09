-- creare si populare
DROP TABLE IF EXISTS FinalizariMisiuni;
DROP TABLE IF EXISTS Misiuni;
DROP TABLE IF EXISTS Personaje;
DROP TABLE IF EXISTS Zone;
GO

CREATE TABLE Zone (
    IdZona INT IDENTITY(1,1) PRIMARY KEY,
    Nume   NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Personaje (
    IdPersonaj INT IDENTITY(1,1) PRIMARY KEY,
    Nume       NVARCHAR(50) NOT NULL,
    Porecla    NVARCHAR(50) NULL
);

CREATE TABLE Misiuni (
    IdMisiune  INT IDENTITY(1,1) PRIMARY KEY,
    Titlu      NVARCHAR(100) NOT NULL,
    Recompensa DECIMAL(12,2) NOT NULL CHECK (Recompensa > 0),
    IdZona     INT NOT NULL,
    CONSTRAINT FK_Misiuni_Zone FOREIGN KEY (IdZona) REFERENCES Zone(IdZona)
);

CREATE TABLE FinalizariMisiuni (
    IdPersonaj   INT NOT NULL,
    IdMisiune    INT NOT NULL,
    TimpSecunde  INT NOT NULL CHECK (TimpSecunde > 0),
    CONSTRAINT PK_FinalizariMisiuni PRIMARY KEY (IdPersonaj, IdMisiune),
    CONSTRAINT FK_Fin_Personaje FOREIGN KEY (IdPersonaj) REFERENCES Personaje(IdPersonaj),
    CONSTRAINT FK_Fin_Misiuni   FOREIGN KEY (IdMisiune)  REFERENCES Misiuni(IdMisiune)
);
GO

-- Date de test
INSERT INTO Zone (Nume) VALUES
    (N'Vice City'), (N'Leonida Keys'), (N'Grassrivers'), (N'Ambrosia');

INSERT INTO Personaje (Nume, Porecla) VALUES
    (N'Lucia', NULL),
    (N'Jason', NULL),
    (N'Cal',   N'Cal Hampton');

INSERT INTO Misiuni (Titlu, Recompensa, IdZona) VALUES
    (N'Evadarea de la ora zero',  5000.00, 2),
    (N'Marfa din port',           8000.00, 1),
    (N'Oaspetele din mlastina',  12000.00, 3),
    (N'Ultima livrare',           3000.00, 4);

INSERT INTO FinalizariMisiuni (IdPersonaj, IdMisiune, TimpSecunde) VALUES
    (1, 1, 600), (2, 1, 640), (3, 1, 700),   -- misiunea 1: finalizata de toate personajele
    (1, 2, 900), (2, 2, 950),                -- misiunea 2: Lucia si Jason
    (1, 3, 1200);                            -- misiunea 3: doar Lucia
GO

-- 2
-- Salveaza timpul unui personaj la o misiune
-- daca a finalizat deja misiunea, timpul se actualizeaza
CREATE OR ALTER PROCEDURE sp_SalveazaTimp
    @IdPersonaj  INT,
    @IdMisiune   INT,
    @TimpSecunde INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM FinalizariMisiuni
               WHERE IdPersonaj = @IdPersonaj AND IdMisiune = @IdMisiune)
    BEGIN
        UPDATE FinalizariMisiuni
        SET TimpSecunde = @TimpSecunde
        WHERE IdPersonaj = @IdPersonaj AND IdMisiune = @IdMisiune;
    END
    ELSE
    BEGIN
        INSERT INTO FinalizariMisiuni (IdPersonaj, IdMisiune, TimpSecunde)
        VALUES (@IdPersonaj, @IdMisiune, @TimpSecunde);
    END
END
GO

-- 3
-- titlurile misiunilor finalizate de TOATE personajele
-- ideea: numaram personajele distincte care au finalizat misiunea si comparam cu numarul total de personaje.
CREATE OR ALTER VIEW vw_MisiuniFinalizateDeToti AS
SELECT m.Titlu
FROM Misiuni m
INNER JOIN FinalizariMisiuni f ON f.IdMisiune = m.IdMisiune
GROUP BY m.IdMisiune, m.Titlu
HAVING COUNT(DISTINCT f.IdPersonaj) = (SELECT COUNT(*) FROM Personaje);
GO

-- Teste
SELECT * FROM vw_MisiuniFinalizateDeToti; -- doar "Evadarea de la ora zero"

EXEC sp_SalveazaTimp @IdPersonaj = 3, @IdMisiune = 2, @TimpSecunde = 1000;   -- INSERT: Cal termina misiunea 2
EXEC sp_SalveazaTimp @IdPersonaj = 1, @IdMisiune = 1, @TimpSecunde = 580;    -- UPDATE: Lucia isi imbunatateste timpul

SELECT * FROM vw_MisiuniFinalizateDeToti; -- acum apar si "Marfa din port"
GO
