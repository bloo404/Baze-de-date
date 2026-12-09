DROP TABLE IF EXISTS Sponsorizari;
DROP TABLE IF EXISTS Tributuri;
DROP TABLE IF EXISTS Sponsori;
DROP TABLE IF EXISTS Districte;
GO

CREATE TABLE Districte (
    IdDistrict INT IDENTITY(1,1) PRIMARY KEY,
    Nume       NVARCHAR(50) NOT NULL UNIQUE,
    Industrie  NVARCHAR(50) NOT NULL
);

CREATE TABLE Tributuri (
    IdTribut   INT IDENTITY(1,1) PRIMARY KEY,
    Nume       NVARCHAR(50) NOT NULL,
    Prenume    NVARCHAR(50) NOT NULL,
    Varsta     INT NOT NULL CHECK (Varsta BETWEEN 12 AND 18),
    IdDistrict INT NOT NULL,
    CONSTRAINT FK_Tributuri_Districte FOREIGN KEY (IdDistrict) REFERENCES Districte(IdDistrict)
);

CREATE TABLE Sponsori (
    IdSponsor INT IDENTITY(1,1) PRIMARY KEY,
    Nume      NVARCHAR(100) NOT NULL,
    Avere     DECIMAL(12,2) NOT NULL CHECK (Avere > 0)
);

-- Relatie many-to-many: un sponsor sustine mai multi Tributuri, un tribut are mai multi sponsori.
-- Cheia primara compusa garanteaza o singura linie pe pereche (sponsor, tribut)
CREATE TABLE Sponsorizari (
    IdSponsor INT NOT NULL,
    IdTribut  INT NOT NULL,
    Suma      DECIMAL(12,2) NOT NULL CHECK (Suma > 0),
    CONSTRAINT PK_Sponsorizari PRIMARY KEY (IdSponsor, IdTribut),
    CONSTRAINT FK_Sponsorizari_Sponsori FOREIGN KEY (IdSponsor) REFERENCES Sponsori(IdSponsor),
    CONSTRAINT FK_Sponsorizari_Tributuri  FOREIGN KEY (IdTribut)  REFERENCES Tributuri(IdTribut)
);
GO

-- Date de test
INSERT INTO Districte (Nume, Industrie) VALUES
    (N'Districtul 1',  N'Lux'),
    (N'Districtul 11', N'Agricultura'),
    (N'Districtul 12', N'Minerit');

INSERT INTO Tributuri (Nume, Prenume, Varsta, IdDistrict) VALUES
    (N'Abernathy', N'Haymitch', 16, 3),
    (N'Everdeen',  N'Katniss',  16, 3),
    (N'Rue',       N'Mica',     12, 2),
    (N'Cashmere',  N'Glimmer',  18, 1);

INSERT INTO Sponsori (Nume, Avere) VALUES
    (N'Casa Aurului',   900000.00),
    (N'Doamna Alba',    250000.00),
    (N'Domnul Cristal', 400000.00);

INSERT INTO Sponsorizari (IdSponsor, IdTribut, Suma) VALUES
    (1, 1, 1000.00),
    (2, 2,  300.00),
    (3, 4,  800.00);
GO

-- cerinta 2
-- Adauga o sponsorizare, daca sponsorul sustine deja tributul,
-- suma primita se aduna la cea existenta
CREATE OR ALTER PROCEDURE sp_AdaugaSponsorizare
    @IdSponsor INT,
    @IdTribut  INT,
    @Suma      DECIMAL(12,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Sponsorizari
               WHERE IdSponsor = @IdSponsor AND IdTribut = @IdTribut)
    BEGIN
        UPDATE Sponsorizari
        SET Suma = Suma + @Suma
        WHERE IdSponsor = @IdSponsor AND IdTribut = @IdTribut;
    END
    ELSE
    BEGIN
        INSERT INTO Sponsorizari (IdSponsor, IdTribut, Suma)
        VALUES (@IdSponsor, @IdTribut, @Suma);
    END
END
GO

-- Teste
EXEC sp_AdaugaSponsorizare @IdSponsor = 1, @IdTribut = 1, @Suma = 500;   -- exista: suma devine 1500
EXEC sp_AdaugaSponsorizare @IdSponsor = 3, @IdTribut = 2, @Suma = 200;   -- pereche noua: INSERT
SELECT * FROM Sponsorizari;
GO

-- cerinta 3
-- Primeste numele unui district, returneaza sponsorizarile Tributurilor din district
CREATE OR ALTER FUNCTION fn_SponsorizariDistrict (@NumeDistrict NVARCHAR(50))
RETURNS TABLE
AS
RETURN
(
    SELECT
        d.Nume                    AS District,
        t.Nume                    AS NumeTribut,
        t.Prenume                 AS PrenumeTribut,
        sp.Nume                   AS Sponsor,
        s.Suma                    AS Suma
    FROM Districte d
    INNER JOIN Tributuri       t  ON t.IdDistrict = d.IdDistrict
    INNER JOIN Sponsorizari  s  ON s.IdTribut   = t.IdTribut
    INNER JOIN Sponsori      sp ON sp.IdSponsor = s.IdSponsor
    WHERE d.Nume = @NumeDistrict
);
GO

SELECT * FROM dbo.fn_SponsorizariDistrict(N'Districtul 12');
GO
