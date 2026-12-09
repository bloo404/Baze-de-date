CREATE DATABASE PicaturaSanatoasa;
GO

USE PicaturaSanatoasa;
GO

CREATE TABLE Instalatori (
    ID INT PRIMARY KEY IDENTITY(1,1),
    Nume VARCHAR(100),
    Prenume VARCHAR(100),
    Telefon VARCHAR(15)
);

CREATE TABLE Clienti (
    ID INT PRIMARY KEY IDENTITY(1,1),
    Nume VARCHAR(100),
    Prenume VARCHAR(100),
    Adresa VARCHAR(255)
);

CREATE TABLE TipuriAvarii (
    ID INT PRIMARY KEY IDENTITY(1,1),
    Denumire VARCHAR(100)
);

CREATE TABLE Interventii (
    ID INT PRIMARY KEY IDENTITY(1,1),
    ID_Instalator INT FOREIGN KEY REFERENCES Instalatori(ID),
    ID_Client INT FOREIGN KEY REFERENCES Clienti(ID),
    ID_TipAvarie INT FOREIGN KEY REFERENCES TipuriAvarii(ID),
    Data_Ora DATETIME,
    UNIQUE(ID_Instalator, Data_Ora)
);

CREATE TABLE PieseFolosite (
    ID INT PRIMARY KEY IDENTITY(1,1),
    ID_Interventie INT FOREIGN KEY REFERENCES Interventii(ID),
    Denumire VARCHAR(100),
    Pret DECIMAL(10, 2),
    Cantitate INT
);
GO

INSERT INTO Instalatori (Nume, Prenume, Telefon) VALUES
('Dorel', 'Meseriasul', '0711111111'),
('Mario', 'Instalatorul', '0722222222'),
('Luigi', 'Fratele', '0733333333'),
('Gheorghe', 'Teava', '0744444444'),
('Vasile', 'Robinet', '0755555555');

INSERT INTO Clienti (Nume, Prenume, Adresa) VALUES
('Popescu', 'Ion', 'Str. Primaverii 1'),
('Ionescu', 'Maria', 'Str. Toamnei 2'),
('Vasilescu', 'Andrei', 'Str. Iernii 3'),
('Georgescu', 'Elena', 'Str. Verii 4'),
('Marin', 'Alexandru', 'Str. Florilor 5');

INSERT INTO TipuriAvarii (Denumire) VALUES
('Teava sparta'),
('Robinet care picura'),
('Inundatie subsol'),
('Infundare scurgere'),
('Inlocuire apometru');

INSERT INTO Interventii (ID_Instalator, ID_Client, ID_TipAvarie, Data_Ora) VALUES
(1, 1, 1, '2023-11-20 08:00:00'),
(2, 2, 2, '2023-11-20 09:30:00'),
(3, 3, 3, '2023-11-20 11:00:00'),
(4, 4, 4, '2023-11-21 14:00:00'),
(1, 5, 5, '2023-11-21 15:30:00');

INSERT INTO PieseFolosite (ID_Interventie, Denumire, Pret, Cantitate) VALUES
(1, 'Teava PVC 1m', 25.50, 2),
(1, 'Adeziv PVC', 15.00, 1),
(2, 'Garnitura cauciuc', 2.00, 5),
(4, 'Solutie desfundat', 35.00, 1),
(5, 'Apometru', 120.00, 1);
GO

CREATE OR ALTER PROCEDURE USP_Programeaza_Interventie (
    @ID_Instalator INT,
    @ID_Client INT,
    @ID_TipAvarie INT,
    @Data_Ora DATETIME
)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Interventii WHERE ID_Instalator = @ID_Instalator AND Data_Ora = @Data_Ora)
    BEGIN
        DECLARE @Nume VARCHAR(100), @Prenume VARCHAR(100);
        
        SELECT @Nume = Nume, @Prenume = Prenume 
        FROM Instalatori 
        WHERE ID = @ID_Instalator;
        
        PRINT 'Instalatorul ' + ISNULL(@Nume, '') + ' ' + ISNULL(@Prenume, '') + ' este deja în alt subsol, plin de apă, la ora respectivă';
        RETURN 1;
    END

    INSERT INTO Interventii (ID_Instalator, ID_Client, ID_TipAvarie, Data_Ora)
    VALUES (@ID_Instalator, @ID_Client, @ID_TipAvarie, @Data_Ora);

    RETURN 0;
END
GO

CREATE OR ALTER VIEW VW_Valoare_Piese_Instalatori AS
SELECT 
    I.Nume,
    I.Prenume,
    ISNULL(SUM(PF.Cantitate * PF.Pret), 0) AS Valoare_Totala_Piese
FROM 
    Instalatori I
LEFT JOIN 
    Interventii Intv ON I.ID = Intv.ID_Instalator
LEFT JOIN 
    PieseFolosite PF ON Intv.ID = PF.ID_Interventie
GROUP BY 
    I.ID, I.Nume, I.Prenume;
GO