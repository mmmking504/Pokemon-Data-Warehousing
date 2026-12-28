-----------------------------------------
--MGMT 6570 Fall 2026 Data Warehousing Final Project
-- Creating Data Warehouse
--
-- Mason Wong
-- 662044601
-----------------------------------------

USE Pokemon
GO

---
-- Drop Existing Tables
---

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'factTournament') AND type in (N'U'))
DROP TABLE factTournament
GO

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'dimPokemonMisc') AND type in (N'U'))
DROP TABLE dimPokemonMisc
GO

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'dimPokemonStats') AND type in (N'U'))
DROP TABLE dimPokemonStats
GO

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'dimPlayers') AND type in (N'U'))
DROP TABLE dimPlayers
GO

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'dimTournament') AND type in (N'U'))
DROP TABLE dimTournament
GO

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'dimDate') AND type in (N'U'))
DROP TABLE dimDate
GO

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'PokemonStaging') AND type in (N'U'))
DROP TABLE PokemonStaging
GO

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'TournamentStaging') AND type in (N'U'))
DROP TABLE TournamentStaging
GO

---
-- Create Tournament Staging
---
CREATE TABLE TournamentStaging(
	TournamentName varchar(60),
	TournamentCity varchar(20),
	TournamentCountry varchar(20),
	StartDate DATE NOT NULL,
	EndDate DATE NOT NULL,
	Participants int,
	Place varchar(10),
	PlayerName varchar(40),
	PlayerCountry varchar(2),
	Record varchar(10),
	Pokemon1 varchar(40),
	Pokemon2 varchar(40),
	Pokemon3 varchar(40),
	Pokemon4 varchar(40),
	Pokemon5 varchar(40),
	Pokemon6 varchar(40)
)

-- load the data
-- Tournament dataset is taken from https://vgchistory.com/tournaments
-- For this dataset specifically I only used Tournaments in the Regulation M-C Format in the 2027 Season
-- You can grab csv's by clicking on each tournament and downloading all the submitted teams
-- I added in the tournament information manually from the data on the website

bulk insert TournamentStaging
from 'C:\Data\Pokemon\Tournament_placements.csv'
with (format = 'csv', firstrow = 2)

SELECT COUNT(*)
FROM TournamentStaging
-- 8469 Rows

--=======================
--	Data Quality (Tournament)
--=======================

-------------------------------------------
--	Tournament Name
--
--	Distinct Tournament Names
SELECT DISTINCT TournamentName, TournamentCity, TournamentCountry, StartDate, EndDate, Participants
FROM TournamentStaging
-- 12 in total
-------------------------------------------

-------------------------------------------
--	Tournament City
--
--	Distinct Tournament Cities
SELECT DISTINCT TournamentCity
FROM TournamentStaging
-- 12 in total
-------------------------------------------

-------------------------------------------
--	Tournament Country
--
--	Distinct Tournament Countries
SELECT DISTINCT TournamentCountry
FROM TournamentStaging
-- 8 in total, some occurred in the same country
-------------------------------------------

-------------------------------------------
--	Tournament Start Date
--
--	Distinct Tournament Start Dates
SELECT DISTINCT StartDate
FROM TournamentStaging
-- 11 in total (Brisbane & Frankfurt started on the same day)
-------------------------------------------

-------------------------------------------
--	Tournament End Date
--
--	Distinct Tournament End Dates
SELECT DISTINCT EndDate
FROM TournamentStaging
-- 11 in total (Brisbane & Frankfurt ended on the same day)
-------------------------------------------

-- Tournament's Start Date can't be earlier than its End Date
SELECT *
FROM TournamentStaging
WHERE StartDate > EndDate
-- 0 in total

-------------------------------------------
--	Tournament Participants
--
--	Distinct Tournament Participants
SELECT DISTINCT Participants
FROM TournamentStaging
-- 12 in total
-------------------------------------------

-------------------------------------------
--	Player Names
--
--	Check for null PokemonNames
SELECT *
FROM TournamentStaging
WHERE PlayerName IS NULL
-- 0 in total
-------------------------------------------

-------------------------------------------
--	Player Countries
--
--	Check for null countries
SELECT *
FROM TournamentStaging
WHERE PlayerCountry IS NULL
-- 0 in total
-------------------------------------------

-------------------------------------------
--	Record
-- Check for nulls
SELECT *
FROM TournamentStaging
WHERE Record IS NULL
-- 2 in total
-- The website doesn't have data for these players so we will drop these rows
BEGIN TRAN
DELETE FROM TournamentStaging
WHERE Record IS NULL;
COMMIT TRAN
-- Re-checking for nulls
SELECT *
FROM TournamentStaging
WHERE Record IS NULL
-- 0 in total
-- Records formatted as Wins-Losses
SELECT DISTINCT Record
FROM TournamentStaging
WHERE Record NOT LIKE '[0-9]-[0-9]'
AND Record NOT LIKE '1[0-9]-[0-9]'
-- 0 in total
-------------------------------------------

-------------------------------------------
--	Pokemon
--
--	Check for null pokemon
SELECT *
FROM TournamentStaging
WHERE Pokemon1 IS NULL
OR Pokemon2 IS NULL
OR Pokemon3 IS NULL
OR Pokemon4 IS NULL
OR Pokemon5 IS NULL
OR Pokemon6 IS NULL
-- 7 in total
-- According to the website the data is from, this is accurate.  
-- We can keep this most likely if it doesn't mess up anything
-------------------------------------------

-------------------------------------------
--	Create and load dimDate table 
-------------------------------------------

CREATE TABLE [dbo].[dimDate] (
   [DateID] [int] NOT NULL,
   [Date] [date] NOT NULL,
   [Day] [tinyint] NOT NULL,
   [DaySuffix] [char](2) NOT NULL,
   [Weekday] [tinyint] NOT NULL,
   [WeekDayName] [varchar](10) NOT NULL,
   [WeekDayName_Short] [char](3) NOT NULL,
   [WeekDayName_FirstLetter] [char](1) NOT NULL,
   [DOWInMonth] [tinyint] NOT NULL,
   [DayOfYear] [smallint] NOT NULL,
   [WeekOfMonth] [tinyint] NOT NULL,
   [WeekOfYear] [tinyint] NOT NULL,
   [Month] [tinyint] NOT NULL,
   [MonthName] [varchar](10) NOT NULL,
   [MonthName_Short] [char](3) NOT NULL,
   [MonthName_FirstLetter] [char](1) NOT NULL,
   [Quarter] [tinyint] NOT NULL,
   [QuarterName] [varchar](6) NOT NULL,
   [Year] [int] NOT NULL,
   [MMYYYY] [char](6) NOT NULL,
   [MonthYear] [char](7) NOT NULL,
   IsWeekend BIT NOT NULL,
   IsHoliday BIT NOT NULL,
   HolidayName VARCHAR(20) NULL,
   SpecialDays VARCHAR(20) NULL,
   CurrentYear SMALLINT NULL,
   CurrentQuater SMALLINT NULL,
   CurrentMonth SMALLINT NULL,
   CurrentWeek SMALLINT NULL,
   CurrentDay SMALLINT NULL,
   PRIMARY KEY CLUSTERED ([DateID] ASC)
   )

-- load dimDate table

SET NOCOUNT ON

TRUNCATE TABLE dimDate

SELECT MIN(StartDate) FROM TournamentStaging -- 9/18/2026
SELECT MAX(EndDate) FROM TournamentStaging -- 12/6/2026

DECLARE @CurrentDate DATE = '2026-09-18'
DECLARE @EndDate DATE = '2026-12-06'

WHILE @CurrentDate <= @EndDate
BEGIN
   INSERT INTO [dbo].[dimDate] (
      [DateID],
      [Date],
      [Day],
      [DaySuffix],
      [Weekday],
      [WeekDayName],
      [WeekDayName_Short],
      [WeekDayName_FirstLetter],
      [DOWInMonth],
      [DayOfYear],
      [WeekOfMonth],
      [WeekOfYear],
      [Month],
      [MonthName],
      [MonthName_Short],
      [MonthName_FirstLetter],
      [Quarter],
      [QuarterName],
      [Year],
      [MMYYYY],
      [MonthYear],
      [IsWeekend],
      [IsHoliday]
      )
   SELECT DateID = YEAR(@CurrentDate) * 10000 + MONTH(@CurrentDate) * 100 + DAY(@CurrentDate),
      DATE = @CurrentDate,
      Day = DAY(@CurrentDate),
      [DaySuffix] = CASE
         WHEN DAY(@CurrentDate) = 1
            OR DAY(@CurrentDate) = 21
            OR DAY(@CurrentDate) = 31
            THEN 'st'
         WHEN DAY(@CurrentDate) = 2
            OR DAY(@CurrentDate) = 22
            THEN 'nd'
         WHEN DAY(@CurrentDate) = 3
            OR DAY(@CurrentDate) = 23
            THEN 'rd'
         ELSE 'th'
         END,
      WEEKDAY = DATEPART(dw, @CurrentDate),
      WeekDayName = DATENAME(dw, @CurrentDate),
      WeekDayName_Short = UPPER(LEFT(DATENAME(dw, @CurrentDate), 3)),
      WeekDayName_FirstLetter = LEFT(DATENAME(dw, @CurrentDate), 1),
      [DOWInMonth] = DAY(@CurrentDate),
      [DayOfYear] = DATENAME(dy, @CurrentDate),
      [WeekOfMonth] = DATEPART(WEEK, @CurrentDate) - DATEPART(WEEK, DATEADD(MM, DATEDIFF(MM, 0, @CurrentDate), 0)) + 1,
      [WeekOfYear] = DATEPART(wk, @CurrentDate),
      [Month] = MONTH(@CurrentDate),
      [MonthName] = DATENAME(mm, @CurrentDate),
      [MonthName_Short] = UPPER(LEFT(DATENAME(mm, @CurrentDate), 3)),
      [MonthName_FirstLetter] = LEFT(DATENAME(mm, @CurrentDate), 1),
      [Quarter] = DATEPART(q, @CurrentDate),
      [QuarterName] = CASE
         WHEN DATENAME(qq, @CurrentDate) = 1
            THEN 'First'
         WHEN DATENAME(qq, @CurrentDate) = 2
            THEN 'second'
         WHEN DATENAME(qq, @CurrentDate) = 3
            THEN 'third'
         WHEN DATENAME(qq, @CurrentDate) = 4
            THEN 'fourth'
         END,
      [Year] = YEAR(@CurrentDate),
      [MMYYYY] = RIGHT('0' + CAST(MONTH(@CurrentDate) AS VARCHAR(2)), 2) + CAST(YEAR(@CurrentDate) AS VARCHAR(4)),
      [MonthYear] = CAST(YEAR(@CurrentDate) AS VARCHAR(4)) + UPPER(LEFT(DATENAME(mm, @CurrentDate), 3)),
      [IsWeekend] = CASE
         WHEN DATENAME(dw, @CurrentDate) = 'Sunday'
            OR DATENAME(dw, @CurrentDate) = 'Saturday'
            THEN 1
         ELSE 0
         END,
      [IsHoliday] = 0

   SET @CurrentDate = DATEADD(DD, 1, @CurrentDate)
END

--Update Holiday information
UPDATE dimDate
SET [IsHoliday] = 1,
   [HolidayName] = 'Christmas'
WHERE [Month] = 12
   AND [DAY] = 25

UPDATE dimDate
SET SpecialDays = 'Valentines Day'
WHERE [Month] = 2
   AND [DAY] = 14

--Update current date information
UPDATE dimDate
SET CurrentYear = DATEDIFF(yy, GETDATE(), DATE),
   CurrentQuater = DATEDIFF(q, GETDATE(), DATE),
   CurrentMonth = DATEDIFF(m, GETDATE(), DATE),
   CurrentWeek = DATEDIFF(ww, GETDATE(), DATE),
   CurrentDay = DATEDIFF(dd, GETDATE(), DATE)

SELECT *
FROM dimDate

-------------------------------------------
--	Create and load dimTournaments table 
--	These are the fields and the datatypes
	-- TournamentID int (PK)
	-- TournamentName varchar(60),
	-- TournamentCity varchar(20),
	-- TournamentCountry varchar(20),
	-- StartDateID int,
	-- EndDateID int,
	-- Participants int,
-------------------------------------------

CREATE TABLE dimTournament(
	TournamentID INT IDENTITY(1,1),
		CONSTRAINT PK_dimTournament PRIMARY KEY CLUSTERED (TournamentID),
	TournamentName varchar(60),
	TournamentCity varchar(20),
	TournamentCountry varchar(20),
	StartDateID int,
        CONSTRAINT FK_dimDateStart FOREIGN KEY (StartDateID)
		REFERENCES dimDate(DateID),
	EndDateID int,
        CONSTRAINT FK_dimDateEnd FOREIGN KEY (StartDateID)
		REFERENCES dimDate(DateID),
	Participants int,
)
-------------------------------------------
--	Load the dimTournament table from TournamentStaging

INSERT INTO dimTournament
	SELECT DISTINCT TournamentName, TournamentCity, TournamentCountry, 
    CAST(YEAR(StartDate) AS int) * 10000 + CAST(MONTH(StartDate) AS int) * 100 + CAST(DAY(StartDate) AS int),
    CAST(YEAR(EndDate) AS int) * 10000 + CAST(MONTH(EndDate) AS int) * 100 + CAST(DAY(EndDate) AS int),
    Participants
	FROM TournamentStaging

SELECT *
FROM dimTournament

-------------------------------------------
--	Create and load dimPlayers table 
--	These are the fields and the datatypes
	-- PlayerID int (PK)
	-- PlayerName varchar(50)
	-- PlayerCountry varchar(2)
-------------------------------------------

CREATE TABLE dimPlayers(
	PlayerID INT IDENTITY(1,1),
		CONSTRAINT PK_dimPlayers PRIMARY KEY CLUSTERED (PlayerID),
	PlayerName varchar(60),
	PlayerCountry varchar(2)
)

-------------------------------------------
--	Load the dimPlayers table from TournamentStaging

INSERT INTO dimPlayers
	SELECT DISTINCT PlayerName, PlayerCountry
	FROM TournamentStaging

SELECT *
FROM dimPlayers

---
-- Create Pokemon Staging
---
CREATE TABLE PokemonStaging(
    PokemonID int,
    PokedexNumber int,
    PokemonName varchar(20),
    AlternateName varchar(30),
    OriginalID int,
    Height_m float,
    Weight_kg float,
    Type1 varchar(10),
    Type2 varchar(10),
    Ability1 varchar(20),
    Ability2 varchar(20),
    HiddenAbility varchar(20),
    MaleRatio float,
    FemaleRatio float,
    BaseHappiness int,
    OriginGame varchar(20),
    Stat_HP int,
    Stat_Atk int,
    Stat_Def int,
    Stat_SpA int,
    Stat_SpD int,
    Stat_Spe int,
    BST int,
    CatchRate int,
    ExpGroup varchar(15),
    EggGroup1 varchar(20),
    EggGroup2 varchar(20),
    EggCycles int
)

-- load the Pokemon data
-- Pokemon dataset is from https://app.gigasheet.com/spreadsheet/pokemon-database-csv/6ad555ee_2922_43ff_b8dc_9cfe98876262
-- Some columns removed due to irrelevance
-- Some data pre-cleaned (for instance, removing the double quotes)
-- Added more rows (for the newer Pokemon not in the dataset) using data from https://pokemondb.net/

bulk insert PokemonStaging
from 'C:\Data\Pokemon\Pokemon_Data.csv'
with (format = 'csv', firstrow = 2)

SELECT COUNT(*)
FROM PokemonStaging
-- 1422 Rows

--=======================
--	Data Quality (Pokemon)
--=======================

-------------------------------------------
--	Checking for nulls
-- Some nulls are okay and explained below:  
    -- AlternateName:   Pokemon has no alternate form
    -- OriginalID:   null if is base form
    -- Type2:   Pokemon can be only 1 type
    -- Ability2:   Pokemon can have only 1 ability
    -- HiddenAbility:   Pokemon don't all have hidden abilities
    -- BaseHappiness:   Some data was not available (new Champions megas)
    -- EggGroup2:   Some Pokemon are only in 1 egg group

SELECT *
FROM PokemonStaging
WHERE PokemonID IS NULL
    OR PokedexNumber IS NULL
    OR PokemonName IS NULL
    OR Height_m IS NULL
    OR Weight_kg IS NULL
    OR Type1 IS NULL
    OR Ability1 IS NULL
    OR MaleRatio IS NULL
    OR FemaleRatio IS NULL
    OR OriginGame IS NULL
    OR Stat_HP IS NULL
    OR Stat_Atk IS NULL
    OR Stat_Def IS NULL
    OR Stat_SpA IS NULL
    OR Stat_SpD IS NULL
    OR Stat_Spe IS NULL
    OR BST IS NULL
    OR CatchRate IS NULL
    OR ExpGroup IS NULL
    OR EggGroup1 IS NULL
    OR EggCycles IS NULL
-- 0 in total

--Making sure BST = sum of other stats
SELECT *
FROM PokemonStaging
WHERE (Stat_HP + Stat_Atk + Stat_Def + Stat_SpA + Stat_SpD + Stat_Spe) != BST
-- 0 in total
-------------------------------------------

-------------------------------------------
--	Create and load dimPokemonStats table 
--	These are the fields and the datatypes
	-- PokemonID int (PK)
	-- PokemonFullName varchar(50)
	-- Type1 varchar(10)
    -- Type2 varchar(10)
    -- Ability1 varchar(20)
    -- Ability2 varchar(20)
    -- HiddenAbilitiy varchar(20)
    -- Stat_HP int
    -- Stat_Atk int
    -- Stat_Def int
    -- Stat_SpA int
    -- Stat_SpD int
    -- Stat_Spe int
    -- BST int
-------------------------------------------
CREATE TABLE dimPokemonStats(
    PokemonFullName varchar(50),
        CONSTRAINT PK_dimPokemonStats PRIMARY KEY CLUSTERED (PokemonFullName),
    Type1 varchar(10),
    Type2 varchar(10),
    Ability1 varchar(20),
    Ability2 varchar(20),
    HiddenAbility varchar(20),
    Stat_HP int,
    Stat_Atk int,
    Stat_Def int,
    Stat_SpA int,
    Stat_SpD int,
    Stat_Spe int,
    BST int,
)

-------------------------------------------
--	Load the dimPokemonStats table from PokemonStaging
INSERT INTO dimPokemonStats
	SELECT DISTINCT CASE 
        WHEN AlternateName = 'Gigantamax'               THEN   PokemonName + '-Gmax'
        WHEN AlternateName = 'Mega'                     THEN   'Mega ' + PokemonName
        WHEN AlternateName = 'Mega X'                   THEN   'Mega ' + PokemonName + ' X'
        WHEN AlternateName = 'Mega Y'                   THEN   'Mega ' + PokemonName + ' Y'
        WHEN AlternateName = 'Mega Z'                   THEN   'Mega ' + PokemonName + ' Z'
        WHEN AlternateName = 'Alola'                    THEN   'Alolan ' + PokemonName
        WHEN AlternateName = 'Hisui'                    THEN   'Hisuian ' + PokemonName
        WHEN AlternateName = 'Galar'                    THEN   'Galarian ' + PokemonName
        WHEN AlternateName = 'Paldea'                   THEN   'Paldean ' + PokemonName
        WHEN AlternateName = 'Ash'                      THEN   'Ash-' + PokemonName
        WHEN AlternateName = 'Paldean Aqua Breed'       THEN   'Paldean ' + PokemonName + ' Aqua Breed'
        WHEN AlternateName = 'Paldean Blaze Breed'      THEN   'Paldean ' + PokemonName + ' Blaze Breed'
        WHEN AlternateName = 'Paldean Combat Breed'     THEN   'Paldean ' + PokemonName + ' Combat Breed'
        WHEN AlternateName = 'Primal'                   THEN   'Primal ' + PokemonName
        WHEN AlternateName = 'East Sea'                 THEN   PokemonName + '-East'
        WHEN AlternateName = 'Galar Zen'                THEN   'Galarian ' + PokemonName + '-Zen'
        WHEN AlternateName = 'Small Size'               THEN   PokemonName + '-Small'
        WHEN AlternateName = 'Large Size'               THEN   PokemonName + '-Large'
        WHEN AlternateName = 'Super Size'               THEN   PokemonName + '-Super'
        WHEN AlternateName = 'School'                   THEN   PokemonName + '-Schooling'
        WHEN AlternateName = 'Original Color'           THEN   PokemonName + '-Original'
        WHEN AlternateName = 'Low Key'                  THEN   PokemonName + '-Low-Key'
        WHEN AlternateName = 'Low Key Gigantamax'       THEN   PokemonName + '-Low-Key-Gmax'
        WHEN AlternateName = 'Rapid Strike'             THEN   PokemonName + '-Rapid-Strike'
        WHEN AlternateName = 'Rapid Strike Gigantamax'  THEN   PokemonName + '-Rapid-Strike-Gmax'
        WHEN AlternateName = 'Ice Rider'                THEN   PokemonName + '-Ice'
        WHEN AlternateName = 'Shadow Rider'             THEN   PokemonName + '-Shadow'
        WHEN AlternateName = 'Family of Three'          THEN   PokemonName + '-Four'
        WHEN AlternateName = 'Droppy'                   THEN   PokemonName + '-Droopy'
        WHEN AlternateName = 'Wellspring Mask'          THEN   PokemonName + '-Wellspring'
        WHEN AlternateName = 'Hearthflame Mask'         THEN   PokemonName + '-Hearthflame'
        WHEN AlternateName = 'Cornerstone Mask'         THEN   PokemonName + '-Cornerstone'
        WHEN AlternateName = 'Dawn Wings'               THEN   PokemonName + '-Dawn'
        WHEN AlternateName = 'Dusk Wings'               THEN   PokemonName + '-Dusk'
        -- Colors
        WHEN AlternateName LIKE 'Red %'                 THEN   PokemonName + '-Red'
        WHEN AlternateName LIKE 'Orange %'              THEN   PokemonName + '-Orange'
        WHEN AlternateName LIKE 'Yellow %'              THEN   PokemonName + '-Yellow'
        WHEN AlternateName LIKE 'Green %'               THEN   PokemonName + '-Green'
        WHEN AlternateName LIKE 'Blue %'                THEN   PokemonName + '-Blue'
        WHEN AlternateName LIKE 'Indigo %'              THEN   PokemonName + '-Indigo'
        WHEN AlternateName LIKE 'Violet %'              THEN   PokemonName + '-Violet'
        WHEN AlternateName LIKE 'White %'               THEN   PokemonName + '-White'
        WHEN AlternateName LIKE '% Pattern'             THEN   PokemonName + '-' + 
            LEFT(AlternateName, CHARINDEX(' Pattern', AlternateName) - 1)
        --Other Misc
        WHEN AlternateName = 'Female'                   THEN   'Female ' + PokemonName
        WHEN AlternateName IS NOT NULL                  THEN PokemonName + '-' + AlternateName
        ELSE PokemonName END,
    Type1, Type2, Ability1, Ability2, HiddenAbility, 
    Stat_HP, Stat_Atk, Stat_Def, Stat_SpA, Stat_SpD, Stat_Spe, BST
    FROM PokemonStaging

-------------------------------------------
--	Create and load dimPokemonMisc table 
--	These are the fields and the datatypes
	-- PokemonFullName varchar(50) (PK)
    -- PokedexNumber int,
    -- OriginalID int,
    -- Height_m float,
    -- Weight_kg float,
    -- MaleRatio float,
    -- FemaleRatio float,
    -- BaseHappiness int,
    -- OriginGame varchar(20),
    -- CatchRate int,
    -- ExpGroup varchar(15),
    -- EggGroup1 varchar(20),
    -- EggGroup2 varchar(20),
    -- EggCycles int
-------------------------------------------
CREATE TABLE dimPokemonMisc(
    PokemonFullName varchar(50),
        CONSTRAINT FK_dimPokemonStats FOREIGN KEY (PokemonFullName)
		REFERENCES dimPokemonStats(PokemonFullName),
    PokedexNumber int,
    OriginalID int,
    Height_m float,
    Weight_kg float,
    MaleRatio float,
    FemaleRatio float,
    BaseHappiness int,
    OriginGame varchar(20),
    CatchRate int,
    ExpGroup varchar(15),
    EggGroup1 varchar(20),
    EggGroup2 varchar(20),
    EggCycles int
)

-------------------------------------------
--	Load the dimPokemonMisc table from PokemonStaging
INSERT INTO dimPokemonMisc
	SELECT DISTINCT CASE 
        WHEN AlternateName = 'Gigantamax'               THEN   PokemonName + '-Gmax'
        WHEN AlternateName = 'Mega'                     THEN   'Mega ' + PokemonName
        WHEN AlternateName = 'Mega X'                   THEN   'Mega ' + PokemonName + ' X'
        WHEN AlternateName = 'Mega Y'                   THEN   'Mega ' + PokemonName + ' Y'
        WHEN AlternateName = 'Mega Z'                   THEN   'Mega ' + PokemonName + ' Z'
        WHEN AlternateName = 'Alola'                    THEN   'Alolan ' + PokemonName
        WHEN AlternateName = 'Hisui'                    THEN   'Hisuian ' + PokemonName
        WHEN AlternateName = 'Galar'                    THEN   'Galarian ' + PokemonName
        WHEN AlternateName = 'Paldea'                   THEN   'Paldean ' + PokemonName
        WHEN AlternateName = 'Ash'                      THEN   'Ash-' + PokemonName
        WHEN AlternateName = 'Paldean Aqua Breed'       THEN   'Paldean ' + PokemonName + ' Aqua Breed'
        WHEN AlternateName = 'Paldean Blaze Breed'      THEN   'Paldean ' + PokemonName + ' Blaze Breed'
        WHEN AlternateName = 'Paldean Combat Breed'     THEN   'Paldean ' + PokemonName + ' Combat Breed'
        WHEN AlternateName = 'Primal'                   THEN   'Primal ' + PokemonName
        WHEN AlternateName = 'East Sea'                 THEN   PokemonName + '-East'
        WHEN AlternateName = 'Galar Zen'                THEN   'Galarian ' + PokemonName + '-Zen'
        WHEN AlternateName = 'Small Size'               THEN   PokemonName + '-Small'
        WHEN AlternateName = 'Large Size'               THEN   PokemonName + '-Large'
        WHEN AlternateName = 'Super Size'               THEN   PokemonName + '-Super'
        WHEN AlternateName = 'School'                   THEN   PokemonName + '-Schooling'
        WHEN AlternateName = 'Original Color'           THEN   PokemonName + '-Original'
        WHEN AlternateName = 'Low Key'                  THEN   PokemonName + '-Low-Key'
        WHEN AlternateName = 'Low Key Gigantamax'       THEN   PokemonName + '-Low-Key-Gmax'
        WHEN AlternateName = 'Rapid Strike'             THEN   PokemonName + '-Rapid-Strike'
        WHEN AlternateName = 'Rapid Strike Gigantamax'  THEN   PokemonName + '-Rapid-Strike-Gmax'
        WHEN AlternateName = 'Ice Rider'                THEN   PokemonName + '-Ice'
        WHEN AlternateName = 'Shadow Rider'             THEN   PokemonName + '-Shadow'
        WHEN AlternateName = 'Family of Three'          THEN   PokemonName + '-Four'
        WHEN AlternateName = 'Droppy'                   THEN   PokemonName + '-Droopy'
        WHEN AlternateName = 'Wellspring Mask'          THEN   PokemonName + '-Wellspring'
        WHEN AlternateName = 'Hearthflame Mask'         THEN   PokemonName + '-Hearthflame'
        WHEN AlternateName = 'Cornerstone Mask'         THEN   PokemonName + '-Cornerstone'
        WHEN AlternateName = 'Dawn Wings'               THEN   PokemonName + '-Dawn'
        WHEN AlternateName = 'Dusk Wings'               THEN   PokemonName + '-Dusk'
        -- Colors
        WHEN AlternateName LIKE 'Red %'                 THEN   PokemonName + '-Red'
        WHEN AlternateName LIKE 'Orange %'              THEN   PokemonName + '-Orange'
        WHEN AlternateName LIKE 'Yellow %'              THEN   PokemonName + '-Yellow'
        WHEN AlternateName LIKE 'Green %'               THEN   PokemonName + '-Green'
        WHEN AlternateName LIKE 'Blue %'                THEN   PokemonName + '-Blue'
        WHEN AlternateName LIKE 'Indigo %'              THEN   PokemonName + '-Indigo'
        WHEN AlternateName LIKE 'Violet %'              THEN   PokemonName + '-Violet'
        WHEN AlternateName LIKE 'White %'               THEN   PokemonName + '-White'
        WHEN AlternateName LIKE '% Pattern'             THEN   PokemonName + '-' + 
            LEFT(AlternateName, CHARINDEX(' Pattern', AlternateName) - 1)
        --Other Misc
        WHEN AlternateName = 'Female'                   THEN   'Female ' + PokemonName
        WHEN AlternateName IS NOT NULL                  THEN PokemonName + '-' + AlternateName
        ELSE PokemonName END,
    PokedexNumber, OriginalID, 
    Height_m, Weight_kg, MaleRatio, FemaleRatio, BaseHappiness, OriginGame,
    CatchRate, ExpGroup, EggGroup1, EggGroup2, EggCycles
    FROM PokemonStaging

SELECT * FROM dimPokemonMisc
SELECT * FROM dimPokemonStats


SELECT COUNT(*) FROM dimPokemonMisc
SELECT COUNT(*) FROM dimPokemonStats
-- both are 1382

SELECT *
FROM dimPokemonMisc M LEFT OUTER JOIN dimPokemonStats S ON M.PokemonFullName = S.PokemonFullName

--=============================================
--	Create and Load factTournament table
--	Create foreign keys to link the dimension tables
    --TournamentName, TournamentCity, TournamentCountry, StartDate, EndDate, Participants: FK to dimTournaments table
    --Place: Keep as is
	--PlayerName, PlayerCountry: FK to dimPlayers table
	--Record:  Split into Wins and Losses by '-'
	--Pokemon1Name, Pokemon2Name, Pokemon3Name, Pokemon4Name, Pokemon5Name, Pokemon6Name:  FKs to dimPokemonStats & dimPokemonMisc
--=============================================

CREATE TABLE factTournament(
	TournamentID int,
		CONSTRAINT FK_dimTournaments FOREIGN KEY (TournamentID)
		REFERENCES dimTournament(TournamentID),
	Place int,
    PlayerID int,
    	CONSTRAINT FK_dimPlayers FOREIGN KEY (PlayerID)
		REFERENCES dimPlayers(PlayerID),
    Wins int,
    Losses int,
	Pokemon1Name varchar(50),
		CONSTRAINT FK_dimPokemon1 FOREIGN KEY (Pokemon1Name)
		REFERENCES dimPokemonStats(PokemonFullName),
    Pokemon2Name varchar(50),
		CONSTRAINT FK_dimPokemon2 FOREIGN KEY (Pokemon2Name)
		REFERENCES dimPokemonStats(PokemonFullName),
    Pokemon3Name varchar(50),
		CONSTRAINT FK_dimPokemon3 FOREIGN KEY (Pokemon3Name)
		REFERENCES dimPokemonStats(PokemonFullName),
    Pokemon4Name varchar(50),
		CONSTRAINT FK_dimPokemon4 FOREIGN KEY (Pokemon4Name)
		REFERENCES dimPokemonStats(PokemonFullName),
    Pokemon5Name varchar(50),
		CONSTRAINT FK_dimPokemon5 FOREIGN KEY (Pokemon5Name)
		REFERENCES dimPokemonStats(PokemonFullName),
    Pokemon6Name varchar(50),
		CONSTRAINT FK_dimPokemon6 FOREIGN KEY (Pokemon6Name)
		REFERENCES dimPokemonStats(PokemonFullName)
)

INSERT INTO factTournament
SELECT CASE 
        WHEN TournamentName = 'Baltimore Pokemon VGC Regional Championships 2027'           THEN 1
        WHEN TournamentName = 'Brisbane Regionals 2027'                                     THEN 2
        WHEN TournamentName = 'Buenos Aires Special Event 2027'                             THEN 3
        WHEN TournamentName = 'Frankfurt Regionals 2027'                                    THEN 4
        WHEN TournamentName = 'Gdansk Regionals 2027'                                       THEN 5
        WHEN TournamentName = 'Las Vegas Regionals 2027'                                    THEN 6
        WHEN TournamentName = 'Latin America Pokemon VGC International Championships 2027'  THEN 7
        WHEN TournamentName = 'Louisville Regionals 2027'                                   THEN 8
        WHEN TournamentName = 'Nice Regionals 2027'                                         THEN 9
        WHEN TournamentName = 'Puebla Regionals 2027'                                       THEN 10
        WHEN TournamentName = 'Recife Regionals 2027'                                       THEN 11
        WHEN TournamentName = 'Stuttgart Pokemon VGC Regional Championships 2027'           THEN 12
        ELSE 0 END,
    Place, P.PlayerID,
    CAST(LEFT(Record, CHARINDEX('-', Record) - 1) AS INT), -- Wins, before the '-'
    CAST(RIGHT(Record, LEN(Record) - CHARINDEX('-', Record)) AS INT), -- Losses, after the '-'
    TRIM(Pokemon1), TRIM(Pokemon2), TRIM(Pokemon3), TRIM(Pokemon4), TRIM(Pokemon5), TRIM(Pokemon6) -- Leading spaces in data
FROM TournamentStaging T LEFT OUTER JOIN dimPlayers P ON T.PlayerName = P.PlayerName

SELECT * FROM factTournament