-----------------------------------------
-- MGMT 6570 Fall 2026 Data Warehousing Final Project
-- Creating tables to use for furthur analysis
--
-- Mason Wong
-- 662044601
-----------------------------------------

-- Run Create_Pokemon_DB.sql in its entirety before attempting to run this file.  

USE Pokemon
GO;

-- Usage of each Pokemon Type among ALL Teams
WITH Types AS (
	SELECT F.Place, F.Wins, F.Losses, ROUND(CAST(F.Wins AS FLOAT) / (F.Wins + F.Losses), 2) AS WinPercentage,
		P1.Type1 AS P1Type1, P1.Type2 AS P1Type2,
		P2.Type1 AS P2Type1, P2.Type2 AS P2Type2,
		P3.Type1 AS P3Type1, P3.Type2 AS P3Type2,
		P4.Type1 AS P4Type1, P4.Type2 AS P4Type2,
		P5.Type1 AS P5Type1, P5.Type2 AS P5Type2,
		P6.Type1 AS P6Type1, P6.Type2 AS P6Type2
	FROM (((((factTournament F INNER JOIN dimPokemonStats P1 ON F.Pokemon1Name = P1.PokemonFullName)
								INNER JOIN dimPokemonStats P2 ON F.Pokemon2Name = P2.PokemonFullName)
								INNER JOIN dimPokemonStats P3 ON F.Pokemon3Name = P3.PokemonFullName)
								INNER JOIN dimPokemonStats P4 ON F.Pokemon4Name = P4.PokemonFullName)
								INNER JOIN dimPokemonStats P5 ON F.Pokemon5Name = P5.PokemonFullName)
								INNER JOIN dimPokemonStats P6 ON F.Pokemon6Name = P6.PokemonFullName
)
SELECT 
    v.PokemonType AS [Type],
    ROUND(CAST(COUNT(*) AS FLOAT)/50934, 4)*100 AS [Usage Rate]
	-- 8489 Teams * 6 Pokemon per team = 50934 Total Pokemon
	-- Not accounting for the very few NULL Pokemon as it's insignificant
FROM Types
CROSS APPLY ( -- I used AI to figure out how to do these occurrences
    VALUES 
        (Types.P1Type1), (Types.P1Type2),
        (Types.P2Type1), (Types.P2Type2),
        (Types.P3Type1), (Types.P3Type2),
        (Types.P4Type1), (Types.P4Type2),
        (Types.P5Type1), (Types.P5Type2),
        (Types.P6Type1), (Types.P6Type2)
) v(PokemonType)
WHERE v.PokemonType IS NOT NULL
GROUP BY v.PokemonType
ORDER BY [Usage Rate] DESC;

-- Usage of each Pokemon Type in Top Cut
-- For simplicity, Top Cut = Top 16
WITH Types AS (
	SELECT F.Place, F.Wins, F.Losses, ROUND(CAST(F.Wins AS FLOAT) / (F.Wins + F.Losses), 2) AS WinPercentage,
		P1.Type1 AS P1Type1, P1.Type2 AS P1Type2,
		P2.Type1 AS P2Type1, P2.Type2 AS P2Type2,
		P3.Type1 AS P3Type1, P3.Type2 AS P3Type2,
		P4.Type1 AS P4Type1, P4.Type2 AS P4Type2,
		P5.Type1 AS P5Type1, P5.Type2 AS P5Type2,
		P6.Type1 AS P6Type1, P6.Type2 AS P6Type2
	FROM (((((factTournament F INNER JOIN dimPokemonStats P1 ON F.Pokemon1Name = P1.PokemonFullName)
								INNER JOIN dimPokemonStats P2 ON F.Pokemon2Name = P2.PokemonFullName)
								INNER JOIN dimPokemonStats P3 ON F.Pokemon3Name = P3.PokemonFullName)
								INNER JOIN dimPokemonStats P4 ON F.Pokemon4Name = P4.PokemonFullName)
								INNER JOIN dimPokemonStats P5 ON F.Pokemon5Name = P5.PokemonFullName)
								INNER JOIN dimPokemonStats P6 ON F.Pokemon6Name = P6.PokemonFullName
	WHERE F.Place <= 16
)
SELECT 
    v.PokemonType AS [Type],
    ROUND(CAST(COUNT(*) AS FLOAT)/1152, 4)*100 AS [Usage Rate]
	-- 12 Tournaments * 16 Teams * 6 Pokemon per team = 1152 Total Pokemon
FROM Types
CROSS APPLY (
    VALUES 
        (Types.P1Type1), (Types.P1Type2),
        (Types.P2Type1), (Types.P2Type2),
        (Types.P3Type1), (Types.P3Type2),
        (Types.P4Type1), (Types.P4Type2),
        (Types.P5Type1), (Types.P5Type2),
        (Types.P6Type1), (Types.P6Type2)
) v(PokemonType)
WHERE v.PokemonType IS NOT NULL
GROUP BY v.PokemonType
ORDER BY [Usage Rate] DESC;

-- Average stats of each Pokemon among ALL Teams
WITH Stats AS (
	SELECT F.Place, F.Wins, F.Losses, ROUND(CAST(F.Wins AS FLOAT) / (F.Wins + F.Losses), 2) AS WinPercentage,
		P1.Stat_HP AS P1HP, P1.Stat_Atk AS P1Atk, P1.Stat_Def AS P1Def, P1.Stat_SpA AS P1SpA, P1.Stat_SpD AS P1SpD, P1.Stat_Spe AS P1Spe, P1.BST AS P1BST,
		P2.Stat_HP AS P2HP, P2.Stat_Atk AS P2Atk, P2.Stat_Def AS P2Def, P2.Stat_SpA AS P2SpA, P2.Stat_SpD AS P2SpD, P2.Stat_Spe AS P2Spe, P2.BST AS P2BST,
		P3.Stat_HP AS P3HP, P3.Stat_Atk AS P3Atk, P3.Stat_Def AS P3Def, P3.Stat_SpA AS P3SpA, P3.Stat_SpD AS P3SpD, P3.Stat_Spe AS P3Spe, P3.BST AS P3BST,
		P4.Stat_HP AS P4HP, P4.Stat_Atk AS P4Atk, P4.Stat_Def AS P4Def, P4.Stat_SpA AS P4SpA, P4.Stat_SpD AS P4SpD, P4.Stat_Spe AS P4Spe, P4.BST AS P4BST,
		P5.Stat_HP AS P5HP, P5.Stat_Atk AS P5Atk, P5.Stat_Def AS P5Def, P5.Stat_SpA AS P5SpA, P5.Stat_SpD AS P5SpD, P5.Stat_Spe AS P5Spe, P5.BST AS P5BST,
		P6.Stat_HP AS P6HP, P6.Stat_Atk AS P6Atk, P6.Stat_Def AS P6Def, P6.Stat_SpA AS P6SpA, P6.Stat_SpD AS P6SpD, P6.Stat_Spe AS P6Spe, P6.BST AS P6BST
	FROM (((((factTournament F INNER JOIN dimPokemonStats P1 ON F.Pokemon1Name = P1.PokemonFullName)
								INNER JOIN dimPokemonStats P2 ON F.Pokemon2Name = P2.PokemonFullName)
								INNER JOIN dimPokemonStats P3 ON F.Pokemon3Name = P3.PokemonFullName)
								INNER JOIN dimPokemonStats P4 ON F.Pokemon4Name = P4.PokemonFullName)
								INNER JOIN dimPokemonStats P5 ON F.Pokemon5Name = P5.PokemonFullName)
								INNER JOIN dimPokemonStats P6 ON F.Pokemon6Name = P6.PokemonFullName
)
SELECT 
    ROUND(AVG(CAST(p.HP AS FLOAT)), 2)  AS AvgHP,
    ROUND(AVG(CAST(p.Atk AS FLOAT)), 2) AS AvgAtk,
    ROUND(AVG(CAST(p.Def AS FLOAT)), 2) AS AvgDef,
    ROUND(AVG(CAST(p.SpA AS FLOAT)), 2) AS AvgSpA,
    ROUND(AVG(CAST(p.SpD AS FLOAT)), 2) AS AvgSpD,
    ROUND(AVG(CAST(p.Spe AS FLOAT)), 2) AS AvgSpe,
	ROUND(AVG(CAST(p.BST AS FLOAT)), 2) AS AvgBST
FROM Stats s
CROSS APPLY (
    VALUES 
        (s.P1HP, s.P1Atk, s.P1Def, s.P1SpA, s.P1SpD, s.P1Spe, s.P1BST),
        (s.P2HP, s.P2Atk, s.P2Def, s.P2SpA, s.P2SpD, s.P2Spe, s.P2BST),
        (s.P3HP, s.P3Atk, s.P3Def, s.P3SpA, s.P3SpD, s.P3Spe, s.P3BST),
        (s.P4HP, s.P4Atk, s.P4Def, s.P4SpA, s.P4SpD, s.P4Spe, s.P4BST),
        (s.P5HP, s.P5Atk, s.P5Def, s.P5SpA, s.P5SpD, s.P5Spe, s.P5BST),
        (s.P6HP, s.P6Atk, s.P6Def, s.P6SpA, s.P6SpD, s.P6Spe, s.P6BST)
) p(HP, Atk, Def, SpA, SpD, Spe, BST);

-- Average stats of each Pokemon in Top Cut
WITH TopStats AS (
	SELECT F.Place, F.Wins, F.Losses, ROUND(CAST(F.Wins AS FLOAT) / (F.Wins + F.Losses), 2) AS WinPercentage,
		P1.Stat_HP AS P1HP, P1.Stat_Atk AS P1Atk, P1.Stat_Def AS P1Def, P1.Stat_SpA AS P1SpA, P1.Stat_SpD AS P1SpD, P1.Stat_Spe AS P1Spe, P1.BST AS P1BST,
		P2.Stat_HP AS P2HP, P2.Stat_Atk AS P2Atk, P2.Stat_Def AS P2Def, P2.Stat_SpA AS P2SpA, P2.Stat_SpD AS P2SpD, P2.Stat_Spe AS P2Spe, P2.BST AS P2BST,
		P3.Stat_HP AS P3HP, P3.Stat_Atk AS P3Atk, P3.Stat_Def AS P3Def, P3.Stat_SpA AS P3SpA, P3.Stat_SpD AS P3SpD, P3.Stat_Spe AS P3Spe, P3.BST AS P3BST,
		P4.Stat_HP AS P4HP, P4.Stat_Atk AS P4Atk, P4.Stat_Def AS P4Def, P4.Stat_SpA AS P4SpA, P4.Stat_SpD AS P4SpD, P4.Stat_Spe AS P4Spe, P4.BST AS P4BST,
		P5.Stat_HP AS P5HP, P5.Stat_Atk AS P5Atk, P5.Stat_Def AS P5Def, P5.Stat_SpA AS P5SpA, P5.Stat_SpD AS P5SpD, P5.Stat_Spe AS P5Spe, P5.BST AS P5BST,
		P6.Stat_HP AS P6HP, P6.Stat_Atk AS P6Atk, P6.Stat_Def AS P6Def, P6.Stat_SpA AS P6SpA, P6.Stat_SpD AS P6SpD, P6.Stat_Spe AS P6Spe, P6.BST AS P6BST
	FROM (((((factTournament F INNER JOIN dimPokemonStats P1 ON F.Pokemon1Name = P1.PokemonFullName)
								INNER JOIN dimPokemonStats P2 ON F.Pokemon2Name = P2.PokemonFullName)
								INNER JOIN dimPokemonStats P3 ON F.Pokemon3Name = P3.PokemonFullName)
								INNER JOIN dimPokemonStats P4 ON F.Pokemon4Name = P4.PokemonFullName)
								INNER JOIN dimPokemonStats P5 ON F.Pokemon5Name = P5.PokemonFullName)
								INNER JOIN dimPokemonStats P6 ON F.Pokemon6Name = P6.PokemonFullName
	WHERE F.Place <= 16
)
SELECT 
    ROUND(AVG(CAST(p.HP AS FLOAT)), 2)  AS AvgHP,
    ROUND(AVG(CAST(p.Atk AS FLOAT)), 2) AS AvgAtk,
    ROUND(AVG(CAST(p.Def AS FLOAT)), 2) AS AvgDef,
    ROUND(AVG(CAST(p.SpA AS FLOAT)), 2) AS AvgSpA,
    ROUND(AVG(CAST(p.SpD AS FLOAT)), 2) AS AvgSpD,
    ROUND(AVG(CAST(p.Spe AS FLOAT)), 2) AS AvgSpe,
	ROUND(AVG(CAST(p.BST AS FLOAT)), 2) AS AvgBST
FROM TopStats s
CROSS APPLY (
    VALUES 
        (s.P1HP, s.P1Atk, s.P1Def, s.P1SpA, s.P1SpD, s.P1Spe, s.P1BST),
        (s.P2HP, s.P2Atk, s.P2Def, s.P2SpA, s.P2SpD, s.P2Spe, s.P2BST),
        (s.P3HP, s.P3Atk, s.P3Def, s.P3SpA, s.P3SpD, s.P3Spe, s.P3BST),
        (s.P4HP, s.P4Atk, s.P4Def, s.P4SpA, s.P4SpD, s.P4Spe, s.P4BST),
        (s.P5HP, s.P5Atk, s.P5Def, s.P5SpA, s.P5SpD, s.P5Spe, s.P5BST),
        (s.P6HP, s.P6Atk, s.P6Def, s.P6SpA, s.P6SpD, s.P6Spe, s.P6BST)
) p(HP, Atk, Def, SpA, SpD, Spe, BST);

-- Usage of each Pokemon overall
SELECT 
    v.PokemonName AS PokemonName,
    ROUND(CAST(COUNT(*) AS FLOAT)/8489, 4)*100 AS Usage
	-- 8489 because you can only use 1 of each Pokemon species per team
FROM factTournament T
CROSS APPLY (
    VALUES 
		(T.Pokemon1Name),
		(T.Pokemon2Name),
		(T.Pokemon3Name),
		(T.Pokemon4Name),
		(T.Pokemon5Name),
		(T.Pokemon6Name)
) v(PokemonName)
WHERE v.PokemonName IS NOT NULL
GROUP BY v.PokemonName
ORDER BY Usage DESC;

-- Usage of each Pokemon in Top Cut
SELECT 
    v.PokemonName AS PokemonName,
    ROUND(CAST(COUNT(*) AS FLOAT)/192, 4)*100 AS Usage
	-- 8489 because you can only use 1 of each Pokemon species per team
FROM factTournament T
CROSS APPLY (
    VALUES 
		(T.Pokemon1Name),
		(T.Pokemon2Name),
		(T.Pokemon3Name),
		(T.Pokemon4Name),
		(T.Pokemon5Name),
		(T.Pokemon6Name)
) v(PokemonName)
WHERE v.PokemonName IS NOT NULL AND T.Place <= 16
GROUP BY v.PokemonName
ORDER BY Usage DESC;

-- Top 20 Mega Pokemon by Usage
WITH TopMegas AS (
SELECT 
    v.PokemonName AS PokemonName,
    ROUND(CAST(COUNT(*) AS FLOAT)/192, 4)*100 AS Usage
FROM factTournament T
CROSS APPLY (
    VALUES 
		(T.Pokemon1Name),
		(T.Pokemon2Name),
		(T.Pokemon3Name),
		(T.Pokemon4Name),
		(T.Pokemon5Name),
		(T.Pokemon6Name)
) v(PokemonName)
WHERE v.PokemonName IS NOT NULL AND v.PokemonName LIKE 'Mega %' AND T.Place <= 16
GROUP BY v.PokemonName
), AllMegas AS (
SELECT 
    v.PokemonName AS PokemonName,
    ROUND(CAST(COUNT(*) AS FLOAT)/8489, 4)*100 AS Usage
FROM factTournament T
CROSS APPLY (
    VALUES 
		(T.Pokemon1Name),
		(T.Pokemon2Name),
		(T.Pokemon3Name),
		(T.Pokemon4Name),
		(T.Pokemon5Name),
		(T.Pokemon6Name)
) v(PokemonName)
WHERE v.PokemonName IS NOT NULL AND v.PokemonName LIKE 'Mega %'
GROUP BY v.PokemonName
)
SELECT TOP 20 T.PokemonName, A.Usage AS [Overall Usage], T.Usage AS [Top Cut Usage]
FROM TopMegas T INNER JOIN AllMegas A ON T.PokemonName = A.PokemonName
ORDER BY T.Usage DESC, A.Usage DESC

-- Percentage of Pokemon used from each game
WITH Origins AS (
	SELECT
		P1.OriginGame AS P1_OriginGame,
		P2.OriginGame AS P2_OriginGame,
		P3.OriginGame AS P3_OriginGame,
		P4.OriginGame AS P4_OriginGame,
		P5.OriginGame AS P5_OriginGame,
		P6.OriginGame AS P6_OriginGame
	FROM (((((factTournament F INNER JOIN dimPokemonMisc P1 ON F.Pokemon1Name = P1.PokemonFullName)
								INNER JOIN dimPokemonMisc P2 ON F.Pokemon2Name = P2.PokemonFullName)
								INNER JOIN dimPokemonMisc P3 ON F.Pokemon3Name = P3.PokemonFullName)
								INNER JOIN dimPokemonMisc P4 ON F.Pokemon4Name = P4.PokemonFullName)
								INNER JOIN dimPokemonMisc P5 ON F.Pokemon5Name = P5.PokemonFullName)
								INNER JOIN dimPokemonMisc P6 ON F.Pokemon6Name = P6.PokemonFullName
), TopOrigins AS (
	SELECT F.Place, F.Wins, F.Losses, ROUND(CAST(F.Wins AS FLOAT) / (F.Wins + F.Losses), 2) AS WinPercentage,
		P1.OriginGame AS P1_OriginGame,
		P2.OriginGame AS P2_OriginGame,
		P3.OriginGame AS P3_OriginGame,
		P4.OriginGame AS P4_OriginGame,
		P5.OriginGame AS P5_OriginGame,
		P6.OriginGame AS P6_OriginGame
	FROM (((((factTournament F INNER JOIN dimPokemonMisc P1 ON F.Pokemon1Name = P1.PokemonFullName)
								INNER JOIN dimPokemonMisc P2 ON F.Pokemon2Name = P2.PokemonFullName)
								INNER JOIN dimPokemonMisc P3 ON F.Pokemon3Name = P3.PokemonFullName)
								INNER JOIN dimPokemonMisc P4 ON F.Pokemon4Name = P4.PokemonFullName)
								INNER JOIN dimPokemonMisc P5 ON F.Pokemon5Name = P5.PokemonFullName)
								INNER JOIN dimPokemonMisc P6 ON F.Pokemon6Name = P6.PokemonFullName
	WHERE Place <= 16
), AllOrigins AS (
SELECT 
    v.OriginGame AS OriginGame,
    ROUND(CAST(COUNT(*) AS FLOAT)/50934, 4) * 100 AS Usage
FROM Origins O
CROSS APPLY (
    VALUES 
        (O.P1_OriginGame),
		(O.P2_OriginGame),
		(O.P3_OriginGame),
		(O.P4_OriginGame),
		(O.P5_OriginGame),
		(O.P6_OriginGame)
) v(OriginGame)
GROUP BY v.OriginGame
), OriginsTop AS (
SELECT 
    v.OriginGame AS OriginGame,
    ROUND(CAST(COUNT(*) AS FLOAT)/1152, 4) * 100  AS Usage
FROM TopOrigins O
CROSS APPLY (
    VALUES 
        (O.P1_OriginGame),
		(O.P2_OriginGame),
		(O.P3_OriginGame),
		(O.P4_OriginGame),
		(O.P5_OriginGame),
		(O.P6_OriginGame)
) v(OriginGame)
GROUP BY v.OriginGame
)
SELECT T.OriginGame, A.Usage AS [Overall Usage], T.Usage AS [Top Cut Usage]
FROM OriginsTop T INNER JOIN AllOrigins A ON T.OriginGame = A.OriginGame
ORDER BY T.Usage DESC, A.Usage DESC;

-- Frequencies of each egg group overall
WITH AllEggGroups AS (
	SELECT F.Place, F.Wins, F.Losses, ROUND(CAST(F.Wins AS FLOAT) / (F.Wins + F.Losses), 2) AS WinPercentage,
		P1.EggGroup1 AS P1EggGroup1, P1.EggGroup2 AS P1EggGroup2,
		P2.EggGroup1 AS P2EggGroup1, P2.EggGroup2 AS P2EggGroup2,
		P3.EggGroup1 AS P3EggGroup1, P3.EggGroup2 AS P3EggGroup2,
		P4.EggGroup1 AS P4EggGroup1, P4.EggGroup2 AS P4EggGroup2,
		P5.EggGroup1 AS P5EggGroup1, P5.EggGroup2 AS P5EggGroup2,
		P6.EggGroup1 AS P6EggGroup1, P6.EggGroup2 AS P6EggGroup2
	FROM (((((factTournament F INNER JOIN dimPokemonMisc P1 ON F.Pokemon1Name = P1.PokemonFullName)
								INNER JOIN dimPokemonMisc P2 ON F.Pokemon2Name = P2.PokemonFullName)
								INNER JOIN dimPokemonMisc P3 ON F.Pokemon3Name = P3.PokemonFullName)
								INNER JOIN dimPokemonMisc P4 ON F.Pokemon4Name = P4.PokemonFullName)
								INNER JOIN dimPokemonMisc P5 ON F.Pokemon5Name = P5.PokemonFullName)
								INNER JOIN dimPokemonMisc P6 ON F.Pokemon6Name = P6.PokemonFullName
), AllEggs AS (
SELECT 
    v.PokemonEggGroup AS EggGroup,
    ROUND(CAST(COUNT(*) AS FLOAT)/50934, 4) * 100 AS Usage
FROM AllEggGroups
CROSS APPLY (
    VALUES 
        (AllEggGroups.P1EggGroup1), (AllEggGroups.P1EggGroup2),
        (AllEggGroups.P2EggGroup1), (AllEggGroups.P2EggGroup2),
        (AllEggGroups.P3EggGroup1), (AllEggGroups.P3EggGroup2),
        (AllEggGroups.P4EggGroup1), (AllEggGroups.P4EggGroup2),
        (AllEggGroups.P5EggGroup1), (AllEggGroups.P5EggGroup2),
        (AllEggGroups.P6EggGroup1), (AllEggGroups.P6EggGroup2)
	) v(PokemonEggGroup)
WHERE v.PokemonEggGroup IS NOT NULL
GROUP BY v.PokemonEggGroup
), TopEggGroups AS (
	SELECT F.Place, F.Wins, F.Losses, ROUND(CAST(F.Wins AS FLOAT) / (F.Wins + F.Losses), 2) AS WinPercentage,
		P1.EggGroup1 AS P1EggGroup1, P1.EggGroup2 AS P1EggGroup2,
		P2.EggGroup1 AS P2EggGroup1, P2.EggGroup2 AS P2EggGroup2,
		P3.EggGroup1 AS P3EggGroup1, P3.EggGroup2 AS P3EggGroup2,
		P4.EggGroup1 AS P4EggGroup1, P4.EggGroup2 AS P4EggGroup2,
		P5.EggGroup1 AS P5EggGroup1, P5.EggGroup2 AS P5EggGroup2,
		P6.EggGroup1 AS P6EggGroup1, P6.EggGroup2 AS P6EggGroup2
	FROM (((((factTournament F INNER JOIN dimPokemonMisc P1 ON F.Pokemon1Name = P1.PokemonFullName)
								INNER JOIN dimPokemonMisc P2 ON F.Pokemon2Name = P2.PokemonFullName)
								INNER JOIN dimPokemonMisc P3 ON F.Pokemon3Name = P3.PokemonFullName)
								INNER JOIN dimPokemonMisc P4 ON F.Pokemon4Name = P4.PokemonFullName)
								INNER JOIN dimPokemonMisc P5 ON F.Pokemon5Name = P5.PokemonFullName)
								INNER JOIN dimPokemonMisc P6 ON F.Pokemon6Name = P6.PokemonFullName
	WHERE F.Place <= 16
), TopEggs AS (
SELECT 
    v.PokemonEggGroup AS EggGroup,
    ROUND(CAST(COUNT(*) AS FLOAT)/1152, 4) * 100  AS Usage
FROM TopEggGroups
CROSS APPLY (
    VALUES 
        (TopEggGroups.P1EggGroup1), (TopEggGroups.P1EggGroup2),
        (TopEggGroups.P2EggGroup1), (TopEggGroups.P2EggGroup2),
        (TopEggGroups.P3EggGroup1), (TopEggGroups.P3EggGroup2),
        (TopEggGroups.P4EggGroup1), (TopEggGroups.P4EggGroup2),
        (TopEggGroups.P5EggGroup1), (TopEggGroups.P5EggGroup2),
        (TopEggGroups.P6EggGroup1), (TopEggGroups.P6EggGroup2)
	) v(PokemonEggGroup)
WHERE v.PokemonEggGroup IS NOT NULL
GROUP BY v.PokemonEggGroup
) 
SELECT A.EggGroup, A.Usage AS [Overall Usage], T.Usage AS [Top Cut Usage]
FROM  AllEggs A LEFT OUTER JOIN TopEggs T ON T.EggGroup = A.EggGroup
ORDER BY T.Usage DESC, A.Usage DESC;

-- Most common 6-Pokemon team overall
WITH NumberedTeams AS (
    SELECT 
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS TeamID,
        Pokemon1Name, Pokemon2Name, Pokemon3Name, Pokemon4Name, Pokemon5Name, Pokemon6Name
    FROM factTournament
),
CanonicalTeams AS (
    SELECT 
        t.TeamID,
        STRING_AGG(v.Pokemon, ', ') WITHIN GROUP (ORDER BY v.Pokemon) AS TeamComposition
    FROM NumberedTeams t
    CROSS APPLY (
        VALUES (t.Pokemon1Name), (t.Pokemon2Name), (t.Pokemon3Name), (t.Pokemon4Name), (t.Pokemon5Name), (t.Pokemon6Name)
    ) v(Pokemon)
    WHERE v.Pokemon IS NOT NULL
    GROUP BY t.TeamID
)
SELECT 
    TeamComposition,
    COUNT(*) AS TeamCount
FROM CanonicalTeams
GROUP BY TeamComposition
ORDER BY TeamCount DESC;

-- Most common 6-Pokemon team in Top Cut
WITH NumberedTeams AS (
    SELECT 
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS TeamID,
        Pokemon1Name, Pokemon2Name, Pokemon3Name, Pokemon4Name, Pokemon5Name, Pokemon6Name
    FROM factTournament
	WHERE Place <= 16
),
CanonicalTeams AS (
    SELECT 
        t.TeamID,
        STRING_AGG(v.Pokemon, ', ') WITHIN GROUP (ORDER BY v.Pokemon) AS TeamComposition
    FROM NumberedTeams t
    CROSS APPLY (
        VALUES (t.Pokemon1Name), (t.Pokemon2Name), (t.Pokemon3Name), (t.Pokemon4Name), (t.Pokemon5Name), (t.Pokemon6Name)
    ) v(Pokemon)
    WHERE v.Pokemon IS NOT NULL
    GROUP BY t.TeamID
)
SELECT 
    TeamComposition,
    COUNT(*) AS TeamCount
FROM CanonicalTeams
GROUP BY TeamComposition
ORDER BY TeamCount DESC;

-- Players by overall wins/losses, etc that have placed 4th or better in any tournament
SELECT T.PlayerID, P.PlayerName, P.PlayerCountry, 
	SUM(T.Wins) AS Wins, SUM(T.Losses) AS Losses, SUM(T.Wins) + SUM(T.Losses) AS TotalGames,
	ROUND(CAST(SUM(T.Wins) AS FLOAT) / (SUM(T.Wins) + SUM(T.Losses)), 2) AS WinPercentage
FROM factTournament T INNER JOIN dimPlayers P ON T.PlayerID = P.PlayerID
WHERE T.Place <= 4
GROUP BY T.PlayerID, P.PlayerName, P.PlayerCountry
ORDER BY WinPercentage DESC, TotalGames DESC, Wins DESC, Losses;

-- Viewing player 2080 (Joseph Ugarte)'s tournament finishes this season
SELECT *
FROM factTournament
WHERE PlayerID = 2080

-- Viewing the types that are on each team
WITH Teams AS (
    SELECT 
        P1.Type1 AS P1Type1, P1.Type2 AS P1Type2,
		P2.Type1 AS P2Type1, P2.Type2 AS P2Type2,
		P3.Type1 AS P3Type1, P3.Type2 AS P3Type2,
		P4.Type1 AS P4Type1, P4.Type2 AS P4Type2,
		P5.Type1 AS P5Type1, P5.Type2 AS P5Type2,
		P6.Type1 AS P6Type1, P6.Type2 AS P6Type2
	FROM (((((factTournament F INNER JOIN dimPokemonStats P1 ON F.Pokemon1Name = P1.PokemonFullName)
								INNER JOIN dimPokemonStats P2 ON F.Pokemon2Name = P2.PokemonFullName)
								INNER JOIN dimPokemonStats P3 ON F.Pokemon3Name = P3.PokemonFullName)
								INNER JOIN dimPokemonStats P4 ON F.Pokemon4Name = P4.PokemonFullName)
								INNER JOIN dimPokemonStats P5 ON F.Pokemon5Name = P5.PokemonFullName)
								INNER JOIN dimPokemonStats P6 ON F.Pokemon6Name = P6.PokemonFullName
)
SELECT 
    D.TeamTypes, COUNT(*) AS Frequency
FROM Teams T
CROSS APPLY (
    SELECT STRING_AGG(u.PokemonType, ', ') WITHIN GROUP (ORDER BY u.PokemonType) AS TeamTypes
    FROM (
        SELECT DISTINCT v.PokemonType
        FROM (
            VALUES 
                (t.P1Type1), (t.P1Type2),
                (t.P2Type1), (t.P2Type2),
                (t.P3Type1), (t.P3Type2),
                (t.P4Type1), (t.P4Type2),
                (t.P5Type1), (t.P5Type2),
                (t.P6Type1), (t.P6Type2)
        ) v(PokemonType)
        WHERE v.PokemonType IS NOT NULL
    ) u
) D
GROUP BY D.TeamTypes
ORDER BY Frequency DESC;

-- Viewing the types that are on top teams
WITH Teams AS (
    SELECT 
        P1.Type1 AS P1Type1, P1.Type2 AS P1Type2,
		P2.Type1 AS P2Type1, P2.Type2 AS P2Type2,
		P3.Type1 AS P3Type1, P3.Type2 AS P3Type2,
		P4.Type1 AS P4Type1, P4.Type2 AS P4Type2,
		P5.Type1 AS P5Type1, P5.Type2 AS P5Type2,
		P6.Type1 AS P6Type1, P6.Type2 AS P6Type2
	FROM (((((factTournament F INNER JOIN dimPokemonStats P1 ON F.Pokemon1Name = P1.PokemonFullName)
								INNER JOIN dimPokemonStats P2 ON F.Pokemon2Name = P2.PokemonFullName)
								INNER JOIN dimPokemonStats P3 ON F.Pokemon3Name = P3.PokemonFullName)
								INNER JOIN dimPokemonStats P4 ON F.Pokemon4Name = P4.PokemonFullName)
								INNER JOIN dimPokemonStats P5 ON F.Pokemon5Name = P5.PokemonFullName)
								INNER JOIN dimPokemonStats P6 ON F.Pokemon6Name = P6.PokemonFullName
	WHERE F.Place <= 16
)
SELECT 
    D.TeamTypes, COUNT(*) AS Frequency
FROM Teams T
CROSS APPLY (
    SELECT STRING_AGG(u.PokemonType, ', ') WITHIN GROUP (ORDER BY u.PokemonType) AS TeamTypes
    FROM (
        SELECT DISTINCT v.PokemonType
        FROM (
            VALUES 
                (t.P1Type1), (t.P1Type2),
                (t.P2Type1), (t.P2Type2),
                (t.P3Type1), (t.P3Type2),
                (t.P4Type1), (t.P4Type2),
                (t.P5Type1), (t.P5Type2),
                (t.P6Type1), (t.P6Type2)
        ) v(PokemonType)
        WHERE v.PokemonType IS NOT NULL
    ) u
) D
GROUP BY D.TeamTypes
ORDER BY Frequency DESC;

-- Win % and Usage Rates of Pokemon that have been on a top 4 finishing team
SELECT
    p.PokemonFullName,
	ROUND(CAST(SUM(t.Wins) AS FLOAT)/(SUM(t.Wins) + Sum(t.Losses)), 4) * 100 AS [Average Win Percentage],
	ROUND(CAST(COUNT(*) AS FLOAT)/8489, 4)*100 AS [Usage Rate]
FROM dimPokemonStats p INNER JOIN factTournament t
    ON p.PokemonFullName IN (
        t.Pokemon1Name, t.Pokemon2Name, t.Pokemon3Name,
        t.Pokemon4Name, t.Pokemon5Name, t.Pokemon6Name
    )
GROUP BY p.PokemonFullName
HAVING MIN(t.Place) <= 4
ORDER BY [Average Win Percentage], [Usage Rate], SUM(t.Wins) + SUM(t.Losses) DESC;

-- Usage rates of Pokemon with over 50% win rate
WITH PokemonWinRates AS (
	SELECT
		p.PokemonFullName, 
		ROUND(CAST(SUM(t.Wins) AS FLOAT)/(SUM(t.Wins) + Sum(t.Losses)), 4) * 100 AS [Average Win Percentage]
	FROM dimPokemonStats p INNER JOIN factTournament t
		ON p.PokemonFullName IN (
			t.Pokemon1Name, t.Pokemon2Name, t.Pokemon3Name,
			t.Pokemon4Name, t.Pokemon5Name, t.Pokemon6Name
		)
	GROUP BY p.PokemonFullName
), TopWinRates AS (
	SELECT *
	FROM PokemonWinRates
	WHERE [Average Win Percentage] > 50
), TopUsage AS (
	SELECT
		r.PokemonFullName, 
		ROUND(CAST(COUNT(*) AS FLOAT)/192, 4) * 100 AS [Top Cut Usage], 
		MAX(r.[Average Win Percentage]) AS [Win Pct]
	FROM TopWinRates r INNER JOIN factTournament t
		ON r.PokemonFullName IN (
			t.Pokemon1Name, t.Pokemon2Name, t.Pokemon3Name,
			t.Pokemon4Name, t.Pokemon5Name, t.Pokemon6Name
		)
	WHERE t.Place <= 16
	GROUP BY r.PokemonFullName
), AllUsage AS (
	SELECT
		r.PokemonFullName, 
		ROUND(CAST(COUNT(*) AS FLOAT)/8489, 4) * 100 AS [Overall Usage], 
		MAX(r.[Average Win Percentage]) AS [Win Pct]
	FROM TopWinRates r INNER JOIN factTournament t
		ON r.PokemonFullName IN (
			t.Pokemon1Name, t.Pokemon2Name, t.Pokemon3Name,
			t.Pokemon4Name, t.Pokemon5Name, t.Pokemon6Name
		)
	GROUP BY r.PokemonFullName
)
SELECT T.PokemonFullName, A.[Overall Usage], T.[Top Cut Usage], T.[Win Pct]
FROM TopUsage T INNER JOIN AllUsage A ON T.PokemonFullName = A.PokemonFullName
ORDER BY T.[Win Pct] DESC, T.[Top Cut Usage] DESC;