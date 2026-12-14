-- MySQL 8. Lancer avec un compte administrateur sur le poste de démonstration.
CREATE DATABASE IF NOT EXISTS msm_location_demo CHARACTER SET utf8mb4;
USE msm_location_demo;
CREATE TABLE IF NOT EXISTS categorie (
 id INT PRIMARY KEY AUTO_INCREMENT, libelle VARCHAR(80) UNIQUE NOT NULL,
 tarif DECIMAL(10,2) NOT NULL CHECK (tarif>0), photo VARCHAR(80)
);
CREATE TABLE IF NOT EXISTS client (
 id INT PRIMARY KEY AUTO_INCREMENT, prenom VARCHAR(80) NOT NULL, nom VARCHAR(80) NOT NULL,
 email VARCHAR(120) UNIQUE NOT NULL, telephone VARCHAR(30) NOT NULL,
 adresse VARCHAR(160) NOT NULL, permis VARCHAR(50) UNIQUE NOT NULL
);
CREATE TABLE IF NOT EXISTS vehicule (
 id INT PRIMARY KEY AUTO_INCREMENT, immatriculation VARCHAR(30) UNIQUE NOT NULL,
 marque VARCHAR(80) NOT NULL, modele VARCHAR(80) NOT NULL, annee INT NOT NULL,
 categorie_id INT NOT NULL, statut ENUM('DISPONIBLE','MAINTENANCE') NOT NULL,
 FOREIGN KEY (categorie_id) REFERENCES categorie(id)
);
CREATE TABLE IF NOT EXISTS utilisateur (
 id INT PRIMARY KEY AUTO_INCREMENT, login VARCHAR(60) UNIQUE NOT NULL, empreinte VARCHAR(100) NOT NULL,
 role ENUM('ADMIN','CLIENT') NOT NULL, client_id INT UNIQUE,
 FOREIGN KEY (client_id) REFERENCES client(id),
 CHECK ((role='CLIENT' AND client_id IS NOT NULL) OR (role='ADMIN' AND client_id IS NULL))
);
CREATE TABLE IF NOT EXISTS location_auto (
 id INT PRIMARY KEY AUTO_INCREMENT, client_id INT NOT NULL, vehicule_id INT NOT NULL,
 debut DATE NOT NULL, fin DATE NOT NULL, tarif DECIMAL(10,2) NOT NULL,
 montant DECIMAL(18,2) GENERATED ALWAYS AS ((DATEDIFF(fin,debut)+1)*tarif) STORED,
 statut ENUM('RESERVEE','EN_COURS','TERMINEE','ANNULEE') NOT NULL,
 FOREIGN KEY (client_id) REFERENCES client(id), FOREIGN KEY (vehicule_id) REFERENCES vehicule(id),
 CHECK (fin>=debut), INDEX (vehicule_id,debut,fin)
);
INSERT IGNORE INTO categorie VALUES
(1,'4x4',650,'4fois4.jpeg'),
(2,'Break',350,'break.jpeg'),
(3,'Coupé',500,'coupe.jpeg'),
(4,'Crossover',450,'crossover.jpeg'),
(5,'Fourgonnette',320,'fourgonnette.jpeg'),
(6,'Hybride',400,'hybrique.jpeg'),
(7,'Monospace',380,'monospace.jpeg'),
(8,'Pick-up',550,'pinck-up.jpeg'),
(9,'Sportive',900,'sportive.jpeg'),
(10,'Utilitaire',300,'utilitaire.jpeg');
INSERT IGNORE INTO vehicule VALUES
(1,'DEMO-101','Toyota','Prado',2024,1,'DISPONIBLE'),
(2,'DEMO-102','Volvo','V60',2024,2,'DISPONIBLE'),
(3,'DEMO-103','BMW','420i',2024,3,'DISPONIBLE'),
(4,'DEMO-104','Renault','Captur',2024,4,'DISPONIBLE'),
(5,'DEMO-105','Renault','Kangoo',2024,5,'DISPONIBLE'),
(6,'DEMO-106','Toyota','Prius',2024,6,'DISPONIBLE'),
(7,'DEMO-107','Renault','Scénic',2024,7,'DISPONIBLE'),
(8,'DEMO-108','Ford','Ranger',2024,8,'DISPONIBLE'),
(9,'DEMO-109','Porsche','911',2024,9,'DISPONIBLE'),
(10,'DEMO-110','Fiat','Ducato',2024,10,'DISPONIBLE');
INSERT IGNORE INTO client VALUES (1,'Lina','Exemple','lina@example.org','0600000000','Rabat','DEMO-01');
INSERT IGNORE INTO utilisateur VALUES
(1,'admin','$2a$10$5MfHjNohGyP8vVZ4monefezy02KAvi6zRHfwcCRHpffDb4veWfzwC','ADMIN',NULL),
(2,'client','$2a$10$agianjp116NEjHumhq.YUu2KhbELdBq6HPnUS9TBGlUKojO2vBpla','CLIENT',1);
CREATE USER IF NOT EXISTS 'msm_local'@'localhost' IDENTIFIED BY 'Msm-Local!826';
GRANT SELECT, INSERT, UPDATE, DELETE ON msm_location_demo.* TO 'msm_local'@'localhost';
