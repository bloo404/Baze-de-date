IF DB_ID(N'simulari') IS NULL CREATE DATABASE simulari;
GO
USE simulari;
GO

DROP FUNCTION  IF EXISTS fn_RezultatePlaneta;
DROP PROCEDURE IF EXISTS sp_SalveazaRezultat;
DROP TABLE     IF EXISTS Rezultate;
DROP TABLE     IF EXISTS Experimente;
DROP TABLE     IF EXISTS Planete;
DROP TABLE     IF EXISTS Personaje;
DROP TABLE     IF EXISTS Specii;
GO

CREATE TABLE Specii (
    IdSpecie  INT IDENTITY(1,1) PRIMARY KEY,
    Denumire  NVARCHAR(50)  NOT NULL UNIQUE,
    Descriere NVARCHAR(200) NULL
);
GO

CREATE TABLE Personaje (
    IdPersonaj INT IDENTITY(1,1) PRIMARY KEY,
    Nume       NVARCHAR(50) NOT NULL,
    IdSpecie   INT NOT NULL,
    CONSTRAINT FK_Personaje_Specii FOREIGN KEY (IdSpecie) REFERENCES Specii(IdSpecie)
);
GO

CREATE TABLE Planete (
    IdPlaneta         INT IDENTITY(1,1) PRIMARY KEY,
    Nume              NVARCHAR(50) NOT NULL UNIQUE,
    DistantaAniLumina DECIMAL(8,2) NOT NULL CHECK (DistantaAniLumina >= 0)
);
GO

CREATE TABLE Experimente (
    IdExperiment INT IDENTITY(1,1) PRIMARY KEY,
    Titlu        NVARCHAR(100) NOT NULL,
    IdPlaneta    INT NOT NULL,
    CONSTRAINT FK_Experimente_Planete FOREIGN KEY (IdPlaneta) REFERENCES Planete(IdPlaneta)
);
GO

CREATE TABLE Rezultate (
    IdPersonaj   INT NOT NULL,
    IdExperiment INT NOT NULL,
    Valoare      DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_Rezultate PRIMARY KEY (IdPersonaj, IdExperiment),
    CONSTRAINT FK_Rezultate_Personaje   FOREIGN KEY (IdPersonaj)   REFERENCES Personaje(IdPersonaj),
    CONSTRAINT FK_Rezultate_Experimente FOREIGN KEY (IdExperiment) REFERENCES Experimente(IdExperiment)
);
GO

-- Date de test
INSERT INTO Specii (Denumire, Descriere) VALUES
    (N'Om',      N'Locuitor al Pamantului'),
    (N'Eridian', N'Extraterestru din sistemul 40 Eridani');

INSERT INTO Personaje (Nume, IdSpecie) VALUES
    (N'Ryland Grace', 1),
    (N'Rocky',        2);

INSERT INTO Planete (Nume, DistantaAniLumina) VALUES
    (N'Pamant',      0.00),
    (N'Tau Ceti',   11.90),
    (N'40 Eridani', 16.30);

INSERT INTO Experimente (Titlu, IdPlaneta) VALUES
    (N'Masurarea energiei astrofagului', 2),
    (N'Testul de rezistenta Taumoeba',   2),
    (N'Analiza atmosferei',              3),
    (N'Calibrarea instrumentelor',       1);

INSERT INTO Rezultate (IdPersonaj, IdExperiment, Valoare) VALUES
    (1, 1, 87.50),
    (2, 1, 91.20),
    (1, 3, 42.00);
GO

-- 2
-- Salveaza rezultatul unui personaj la un experiment, daca exista deja
-- un rezultat pentru acea pereche, valoarea se actualizeaza
CREATE PROCEDURE sp_SalveazaRezultat
    @IdPersonaj   INT,
    @IdExperiment INT,
    @Valoare      DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Rezultate
               WHERE IdPersonaj = @IdPersonaj AND IdExperiment = @IdExperiment)
    BEGIN
        UPDATE Rezultate
        SET Valoare = @Valoare
        WHERE IdPersonaj = @IdPersonaj AND IdExperiment = @IdExperiment;
    END
    ELSE
    BEGIN
        INSERT INTO Rezultate (IdPersonaj, IdExperiment, Valoare)
        VALUES (@IdPersonaj, @IdExperiment, @Valoare);
    END
END
GO

-- 3
-- Primeste numele unei planete, returneaza experimentele de pe acea planeta
-- cu personajul, specia acestuia si valoarea rezultatului
CREATE FUNCTION fn_RezultatePlaneta (@NumePlaneta NVARCHAR(50))
RETURNS TABLE
AS
RETURN
(
    SELECT
        pl.Nume     AS Planeta,
        e.Titlu     AS Experiment,
        p.Nume      AS Personaj,
        s.Denumire  AS Specie,
        r.Valoare   AS Valoare
    FROM Planete pl
    INNER JOIN Experimente e ON e.IdPlaneta    = pl.IdPlaneta
    INNER JOIN Rezultate   r ON r.IdExperiment = e.IdExperiment
    INNER JOIN Personaje   p ON p.IdPersonaj   = r.IdPersonaj
    INNER JOIN Specii      s ON s.IdSpecie     = p.IdSpecie
    WHERE pl.Nume = @NumePlaneta
);
GO

EXEC sp_SalveazaRezultat @IdPersonaj = 1, @IdExperiment = 1, @Valoare = 88.00;   -- UPDATE
EXEC sp_SalveazaRezultat @IdPersonaj = 2, @IdExperiment = 2, @Valoare = 15.75;   -- INSERT

SELECT * FROM Rezultate;
SELECT * FROM dbo.fn_RezultatePlaneta(N'Tau Ceti');
GO
