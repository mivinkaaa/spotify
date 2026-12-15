DROP DATABASE IF EXISTS lab2;
CREATE DATABASE lab2;
USE lab2;

-- 1.  «Комп'ютерна фірма»
CREATE TABLE Product (
    maker VARCHAR(10), 
    model VARCHAR(50) PRIMARY KEY, 
    type VARCHAR(50)
);

CREATE TABLE PC (
    code INT PRIMARY KEY, 
    model VARCHAR(50), 
    speed SMALLINT, 
    ram SMALLINT, 
    hd REAL, 
    cd VARCHAR(10), 
    price DECIMAL(10,2),
    FOREIGN KEY (model) REFERENCES Product(model) ON DELETE CASCADE
);

CREATE TABLE Laptop (
    code INT PRIMARY KEY, 
    model VARCHAR(50), 
    speed SMALLINT, 
    ram SMALLINT, 
    hd REAL, 
    price DECIMAL(10,2), 
    screen TINYINT,
    FOREIGN KEY (model) REFERENCES Product(model) ON DELETE CASCADE
);

CREATE TABLE Printer (
    code INT PRIMARY KEY, 
    model VARCHAR(50), 
    color CHAR(1), 
    type VARCHAR(10), 
    price DECIMAL(10,2),
    FOREIGN KEY (model) REFERENCES Product(model) ON DELETE CASCADE
);

-- «Комп'ютерна фірма»
INSERT INTO Product VALUES 
('B','1121','PC'), ('A','1232','PC'), ('A','1233','PC'), ('E','1260','PC'), 
('A','1276','Printer'), ('D','1288','Printer'), ('A','1298','Laptop'), 
('C','1321','Laptop'), ('A','1401','Printer'), ('A','1408','Printer'), 
('D','1433','Printer'), ('E','1434','Printer'), ('B','1750','Laptop'), 
('A','1752','Laptop'), ('E','2111','PC'), ('E','2112','PC');

INSERT INTO PC VALUES 
(1,'1232',500,64,5,'12x',600), (2,'1121',750,128,14,'40x',850), 
(3,'1233',500,64,5,'12x',600), (4,'1121',600,128,14,'40x',850), 
(5,'1121',600,128,8,'40x',850), (6,'1233',750,128,20,'50x',950), 
(7,'1232',500,32,10,'12x',400), (8,'1232',450,64,8,'24x',350), 
(9,'1232',450,32,10,'24x',350), (10,'1260',500,32,10,'12x',350), 
(11,'1233',900,128,40,'40x',980);

INSERT INTO Laptop VALUES 
(1,'1298',350,32,4,700,11), (2,'1321',500,64,8,970,12), 
(3,'1750',750,128,12,1200,14), (4,'1298',600,64,10,1050,15), 
(5,'1752',750,128,10,1150,14), (6,'1298',450,64,10,950,12);

INSERT INTO Printer VALUES 
(1,'1276','n','Laser',400), (2,'1433','y','Jet',270), 
(3,'1434','y','Jet',290), (4,'1401','n','Matrix',150), 
(5,'1408','n','Matrix',270), (6,'1288','n','Laser',400);

-- 2.  «Кораблі»
CREATE TABLE Classes (
    class VARCHAR(50) PRIMARY KEY, 
    type VARCHAR(2), 
    country VARCHAR(20), 
    numGuns TINYINT, 
    bore REAL, 
    displacement INT
);

CREATE TABLE Ships (
    name VARCHAR(50) PRIMARY KEY, 
    class VARCHAR(50), 
    launched SMALLINT,
    FOREIGN KEY (class) REFERENCES Classes(class) ON DELETE CASCADE
);

CREATE TABLE Battles (
    name VARCHAR(20) PRIMARY KEY, 
    date DATETIME
);

CREATE TABLE Outcomes (
    ship VARCHAR(50), 
    battle VARCHAR(20), 
    result VARCHAR(10), 
    PRIMARY KEY (ship, battle),
    FOREIGN KEY (battle) REFERENCES Battles(name) ON DELETE CASCADE
);

--  «Кораблі»
INSERT INTO Classes VALUES 
('Bismarck','bb','Germany',8,15,42000), ('Iowa','bb','USA',9,16,46000), 
('Kongo','bc','Japan',8,14,32000), ('North Carolina','bb','USA',12,16,37000), 
('Renown','bc','Gt.Britain',6,15,32000), ('Revenge','bb','Gt.Britain',8,15,29000), 
('Tennessee','bb','USA',12,14,32000), ('Yamato','bb','Japan',9,18,65000);

INSERT INTO Ships VALUES 
('California','Tennessee',1921), ('Haruna','Kongo',1916), ('Hiei','Kongo',1914), 
('Iowa','Iowa',1943), ('Kirishima','Kongo',1915), ('Kongo','Kongo',1913), 
('Missouri','Iowa',1944), ('Musashi','Yamato',1942), ('New Jersey','Iowa',1943), 
('North Carolina','North Carolina',1941), ('Ramillies','Revenge',1917), 
('Renown','Renown',1916), ('Repulse','Renown',1916), ('Resolution','Renown',1916), 
('Revenge','Revenge',1916), ('Royal Oak','Revenge',1916), ('Royal Sovereign','Revenge',1916), 
('South Dakota','North Carolina',1941), ('Tennessee','Tennessee',1920), 
('Washington','North Carolina',1941), ('Wisconsin','Iowa',1944), ('Yamato','Yamato',1941);

INSERT INTO Battles VALUES 
('#Cuba62a','1962-10-20'), ('#Cuba62b','1962-10-25'), ('Guadalcanal','1942-11-15'), 
('North Atlantic','1941-05-25'), ('North Cape','1943-12-26'), ('Surigao Strait','1944-10-25');

INSERT INTO Outcomes VALUES 
('Bismarck','North Atlantic','sunk'), ('California','Guadalcanal','damaged'), 
('California','Surigao Strait','OK'), ('Duke of York','North Cape','OK'), 
('Fuso','Surigao Strait','sunk'), ('Hood','North Atlantic','sunk'), 
('King George V','North Atlantic','OK'), ('Kirishima','Guadalcanal','sunk'), 
('Prince of Wales','North Atlantic','damaged'), ('Rodney','North Atlantic','OK'), 
('Scharnhorst','North Cape','sunk'), ('South Dakota','Guadalcanal','damaged'), 
('Tennessee','Surigao Strait','OK'), ('Washington','Guadalcanal','OK'), 
('West Virginia','Surigao Strait','OK'), ('Yamashiro','Surigao Strait','sunk');

-- 3.  «Аеропорт»
CREATE TABLE Company (
    ID_comp INT PRIMARY KEY, 
    name VARCHAR(10)
);

CREATE TABLE Trip (
    trip_no INT PRIMARY KEY, 
    ID_comp INT, 
    plane VARCHAR(10), 
    town_from VARCHAR(25), 
    town_to VARCHAR(25), 
    time_out DATETIME, 
    time_in DATETIME,
    FOREIGN KEY (ID_comp) REFERENCES Company(ID_comp) ON DELETE CASCADE
);

CREATE TABLE Passenger (
    ID_psg INT PRIMARY KEY, 
    name VARCHAR(20)
);

CREATE TABLE Pass_in_trip (
    trip_no INT, 
    date DATETIME, 
    ID_psg INT, 
    place VARCHAR(10), 
    PRIMARY KEY (trip_no, date, ID_psg),
    FOREIGN KEY (trip_no) REFERENCES Trip(trip_no) ON DELETE CASCADE,
    FOREIGN KEY (ID_psg) REFERENCES Passenger(ID_psg) ON DELETE CASCADE
);

-- «Аеропорт»
INSERT INTO Company VALUES 
(1,'Don_avia'), (2,'Aeroflot'), (3,'Dale_avia'), (4,'air_France'), (5,'British AW');

INSERT INTO Trip VALUES 
(1100,4,'Boeing','Rostov','Paris','1900-01-01 14:30:00','1900-01-01 17:50:00'), 
(1101,4,'Boeing','Paris','Rostov','1900-01-01 08:12:00','1900-01-01 11:45:00'), 
(1123,3,'TU-154','Rostov','Vladivostok','1900-01-01 16:20:00','1900-01-01 03:40:00'), 
(1124,3,'TU-154','Vladivostok','Rostov','1900-01-01 09:00:00','1900-01-01 19:50:00'), 
(1145,2,'IL-86','Moscow','Rostov','1900-01-01 09:35:00','1900-01-01 11:23:00'), 
(1146,2,'IL-86','Rostov','Moscow','1900-01-01 17:55:00','1900-01-01 20:01:00'), 
(1181,1,'TU-134','Rostov','Moscow','1900-01-01 06:12:00','1900-01-01 08:01:00'), 
(1182,1,'TU-134','Moscow','Rostov','1900-01-01 12:35:00','1900-01-01 14:30:00'), 
(1187,1,'TU-134','Rostov','Moscow','1900-01-01 15:42:00','1900-01-01 17:39:00'), 
(1188,1,'TU-134','Moscow','Rostov','1900-01-01 22:50:00','1900-01-01 00:48:00');

INSERT INTO Passenger VALUES 
(1,'Bruce Willis'), (2,'George Clooney'), (3,'Kevin Costner'), 
(4,'Donald Sutherland'), (5,'Jennifer Lopez'), (6,'Ray Liotta'), 
(7,'Samuel L. Jackson'), (8,'Nikole Kidman'), (9,'Alan Rickman'), (10,'Kurt Russell');

INSERT INTO Pass_in_trip VALUES 
(1100,'2003-04-29',1,'1a'), (1123,'2003-04-05',3,'2a'), 
(1123,'2003-04-08',1,'4c'), (1123,'2003-04-08',6,'4b'), 
(1124,'2003-04-02',2,'2d'), (1145,'2003-04-05',3,'2c'), 
(1145,'2003-04-25',5,'1d'), (1181,'2003-04-01',1,'1a'), 
(1181,'2003-04-01',6,'1b'), (1181,'2003-04-01',8,'3c');