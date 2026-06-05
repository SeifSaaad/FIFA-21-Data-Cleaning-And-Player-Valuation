-- Create the database
CREATE DATABASE IF NOT EXISTS fifa21_project;
USE fifa21_project;

-- use the python script to import the data --

-- Create a staging table
CREATE TABLE fifa21_staging AS
SELECT * FROM fifa21_raw;

-- confirm row count
SELECT COUNT(*) AS total_rows FROM fifa21_staging;


-- Standardize column names
ALTER TABLE fifa21_staging
    CHANGE COLUMN `ID` id TEXT,
    CHANGE COLUMN `Name` name TEXT,
    CHANGE COLUMN `LongName` long_name TEXT,
    CHANGE COLUMN `photoUrl` photo_url TEXT,
    CHANGE COLUMN `playerUrl` player_url TEXT,
    CHANGE COLUMN `Nationality` nationality TEXT,
    CHANGE COLUMN `Age` age TEXT,
    CHANGE COLUMN `↓OVA` ova TEXT,
    CHANGE COLUMN `POT` pot TEXT,
    CHANGE COLUMN `Club` club TEXT,
    CHANGE COLUMN `Contract` contract TEXT,
    CHANGE COLUMN `Positions` positions TEXT,
    CHANGE COLUMN `Height` height TEXT,
    CHANGE COLUMN `Weight` weight TEXT,
    CHANGE COLUMN `Preferred Foot` preferred_foot TEXT,
    CHANGE COLUMN `BOV` bov TEXT,
    CHANGE COLUMN `Best Position` best_position TEXT,
    CHANGE COLUMN `Joined` joined TEXT,
    CHANGE COLUMN `Loan Date End` loan_date_end TEXT,
    CHANGE COLUMN `Value` value TEXT,
    CHANGE COLUMN `Wage` wage TEXT,
    CHANGE COLUMN `Release Clause` release_clause TEXT,
    CHANGE COLUMN `Attacking` attacking TEXT,
    CHANGE COLUMN `Crossing` crossing TEXT,
    CHANGE COLUMN `Finishing` finishing TEXT,
    CHANGE COLUMN `Heading Accuracy` heading_accuracy TEXT,
    CHANGE COLUMN `Short Passing` short_passing TEXT,
    CHANGE COLUMN `Volleys` volleys TEXT,
    CHANGE COLUMN `Skill` skill TEXT,
    CHANGE COLUMN `Dribbling` dribbling TEXT,
    CHANGE COLUMN `Curve` curve TEXT,
    CHANGE COLUMN `FK Accuracy` fk_accuracy TEXT,
    CHANGE COLUMN `Long Passing` long_passing TEXT,
    CHANGE COLUMN `Ball Control` ball_control TEXT,
    CHANGE COLUMN `Movement` movement TEXT,
    CHANGE COLUMN `Acceleration` acceleration TEXT,
    CHANGE COLUMN `Sprint Speed` sprint_speed TEXT,
    CHANGE COLUMN `Agility` agility TEXT,
    CHANGE COLUMN `Reactions` reactions TEXT,
    CHANGE COLUMN `Balance` balance TEXT,
    CHANGE COLUMN `Power` power TEXT,
    CHANGE COLUMN `Shot Power` shot_power TEXT,
    CHANGE COLUMN `Jumping` jumping TEXT,
    CHANGE COLUMN `Stamina` stamina TEXT,
    CHANGE COLUMN `Strength` strength TEXT,
    CHANGE COLUMN `Long Shots` long_shots TEXT,
    CHANGE COLUMN `Mentality` mentality TEXT,
    CHANGE COLUMN `Aggression` aggression TEXT,
    CHANGE COLUMN `Interceptions` interceptions TEXT,
    CHANGE COLUMN `Positioning` positioning TEXT,
    CHANGE COLUMN `Vision` vision TEXT,
    CHANGE COLUMN `Penalties` penalties TEXT,
    CHANGE COLUMN `Composure` composure TEXT,
    CHANGE COLUMN `Defending` defending TEXT,
    CHANGE COLUMN `Marking` marking TEXT,
    CHANGE COLUMN `Standing Tackle` standing_tackle TEXT,
    CHANGE COLUMN `Sliding Tackle` sliding_tackle TEXT,
    CHANGE COLUMN `Goalkeeping` goalkeeping TEXT,
    CHANGE COLUMN `GK Diving` gk_diving TEXT,
    CHANGE COLUMN `GK Handling` gk_handling TEXT,
    CHANGE COLUMN `GK Kicking` gk_kicking TEXT,
    CHANGE COLUMN `GK Positioning` gk_positioning TEXT,
    CHANGE COLUMN `GK Reflexes` gk_reflexes TEXT,
    CHANGE COLUMN `Total Stats` total_stats TEXT,
    CHANGE COLUMN `Base Stats` base_stats TEXT,
    CHANGE COLUMN `W/F` w_f TEXT,
    CHANGE COLUMN `SM` sm TEXT,
    CHANGE COLUMN `A/W` a_w TEXT,
    CHANGE COLUMN `D/W` d_w TEXT,
    CHANGE COLUMN `IR` ir TEXT,
    CHANGE COLUMN `PAC` pac TEXT,
    CHANGE COLUMN `SHO` sho TEXT,
    CHANGE COLUMN `PAS` pas TEXT,
    CHANGE COLUMN `DRI` dri TEXT,
    CHANGE COLUMN `DEF` def TEXT,
    CHANGE COLUMN `PHY` phy TEXT,
    CHANGE COLUMN `Hits` hits TEXT;


-- Data Exploration --

-- Look for newline characters & extra whitespace
SELECT club, LENGTH(club) AS raw_length, LENGTH(TRIM(club)) AS trimmed_length
FROM fifa21_staging
WHERE club <> TRIM(club)
   OR club LIKE '%\n%'
   OR club LIKE '%\r%'
LIMIT 10;

-- Same check on name and long_name
SELECT name, long_name
FROM fifa21_staging
WHERE name <> TRIM(name)
   OR long_name <> TRIM(long_name)
LIMIT 10;


-- Special characters in names and clubs
-- Check what kind of special characters exist
SELECT name, long_name, club
FROM fifa21_staging
WHERE name REGEXP '[^a-zA-Z0-9 .\\-]'
   OR long_name REGEXP '[^a-zA-Z0-9 .\\-]'
   OR club REGEXP '[^a-zA-Z0-9 .\\-]';


-- NULL and empty values
SELECT
    SUM(CASE WHEN name IS NULL OR name = '' THEN 1 ELSE 0 END) AS name_empty,
    SUM(CASE WHEN club IS NULL OR club = '' THEN 1 ELSE 0 END) AS club_empty,
    SUM(CASE WHEN nationality IS NULL OR nationality = '' THEN 1 ELSE 0 END) AS nationality_empty,
    SUM(CASE WHEN value IS NULL OR value = '' THEN 1 ELSE 0 END) AS value_empty,
    SUM(CASE WHEN wage IS NULL OR wage = '' THEN 1 ELSE 0 END) AS wage_empty,
    SUM(CASE WHEN release_clause IS NULL OR release_clause = '' THEN 1 ELSE 0 END) AS release_clause_empty,
    SUM(CASE WHEN contract IS NULL OR contract = '' THEN 1 ELSE 0 END) AS contract_empty,
    SUM(CASE WHEN hits IS NULL OR hits = '' THEN 1 ELSE 0 END) AS hits_empty
FROM fifa21_staging;

-- 2595 hits_empty


-- Duplicate rows
SELECT id, name, COUNT(*) AS cnt
FROM fifa21_staging
GROUP BY id, name
HAVING COUNT(*) > 1;

-- no duplicates


-- Inconsistent formats in financial columns
SELECT value, wage, release_clause
FROM fifa21_staging
LIMIT 10;

-- What formats exist in height?
SELECT
    CASE
        WHEN height LIKE '%cm' THEN 'cm format'
        WHEN height LIKE '%''%' THEN 'feet/inches format'
        ELSE 'other'
    END AS height_format,
    COUNT(*) AS cnt
FROM fifa21_staging
GROUP BY height_format;

-- What formats exist in weight?
SELECT
    CASE
        WHEN weight LIKE '%kg' THEN 'kg format'
        WHEN weight LIKE '%lbs' THEN 'lbs format'
        ELSE 'other'
    END AS weight_format,
    COUNT(*) AS cnt
FROM fifa21_staging
GROUP BY weight_format;


-- Star characters in rating columns
SELECT DISTINCT w_f FROM fifa21_staging;
SELECT DISTINCT sm FROM fifa21_staging;
SELECT DISTINCT ir FROM fifa21_staging;


-- Contract column formats
SELECT
    CASE
        WHEN contract LIKE '%~%' THEN 'Normal (year ~ year)'
        WHEN contract LIKE '%On Loan%' THEN 'On Loan'
        WHEN contract = 'Free' THEN 'Free Agent'
        ELSE 'Other'
    END AS contract_format,
    COUNT(*) AS cnt
FROM fifa21_staging
GROUP BY contract_format;


-- Hits column (K notation)
SELECT hits
FROM fifa21_staging
WHERE hits LIKE '%K' OR hits LIKE '%k'
LIMIT 10;


-- Data Cleaning --

-- Remove newline characters & trim whitespace
UPDATE fifa21_staging
SET club = TRIM(REPLACE(REPLACE(club, CHAR(10), ''), CHAR(13), '')),
    name = TRIM(REPLACE(REPLACE(name, CHAR(10), ''), CHAR(13), '')),
    long_name = TRIM(REPLACE(REPLACE(long_name, CHAR(10), ''), CHAR(13), '')),
    nationality = TRIM(REPLACE(REPLACE(nationality, CHAR(10), ''), CHAR(13), ''));

-- should return 0 rows
SELECT club FROM fifa21_staging WHERE club LIKE '%\n%' LIMIT 5;


-- Handle NULL and empty values
UPDATE fifa21_staging SET hits = '0' WHERE hits IS NULL OR hits = '';


-- Remove duplicate rows (if any)
-- If no duplicates were found, keep this comment to show you checked.
-- (If Check 4 DID return results, uncomment and run the DELETE below)

-- DELETE t1 FROM fifa21_staging t1
-- INNER JOIN fifa21_staging t2
-- WHERE t1.id = t2.id
--   AND t1.name = t2.name
--   AND t1.ROWID > t2.ROWID;


-- Convert value, wage, and release_clause to numbers
-- Before: "€103.5M"  →  After: 103500000
-- Before: "€560K"    →  After: 560000

-- Strip the € sign first
UPDATE fifa21_staging SET value = REPLACE(value, '€', '');
UPDATE fifa21_staging SET wage = REPLACE(wage, '€', '');
UPDATE fifa21_staging SET release_clause = REPLACE(release_clause, '€', '');

-- Convert M and K to actual numbers
UPDATE fifa21_staging
SET value = CASE
    WHEN value LIKE '%M' THEN
        CAST(REPLACE(value, 'M', '') AS DECIMAL(15,2)) * 1000000
    WHEN value LIKE '%K' THEN
        CAST(REPLACE(value, 'K', '') AS DECIMAL(15,2)) * 1000
    WHEN value <> '' AND value <> '0' THEN
        value
    ELSE '0'
END;

UPDATE fifa21_staging
SET wage = CASE
    WHEN wage LIKE '%M' THEN
        CAST(REPLACE(wage, 'M', '') AS DECIMAL(15,2)) * 1000000
    WHEN wage LIKE '%K' THEN
        CAST(REPLACE(wage, 'K', '') AS DECIMAL(15,2)) * 1000
    WHEN wage <> '' AND wage <> '0' THEN
        wage
    ELSE '0'
END;

UPDATE fifa21_staging
SET release_clause = CASE
    WHEN release_clause LIKE '%M' THEN
        CAST(REPLACE(release_clause, 'M', '') AS DECIMAL(15,2)) * 1000000
    WHEN release_clause LIKE '%K' THEN
        CAST(REPLACE(release_clause, 'K', '') AS DECIMAL(15,2)) * 1000
    WHEN release_clause <> '' AND release_clause <> '0' THEN
        release_clause
    ELSE '0'
END;


-- Standardize height to cm and weight to kg
-- Before: "5'9""   →  After: 175
-- Before: "168lbs" →  After: 76

-- Convert all heights to cm
UPDATE fifa21_staging
SET height = CASE
    WHEN height LIKE '%cm' THEN
        REPLACE(height, 'cm', '')
    WHEN height LIKE '%''%' THEN
        -- feet'inches" → cm: (feet × 30.48) + (inches × 2.54)
        ROUND(
            CAST(SUBSTRING_INDEX(height, '''', 1) AS DECIMAL(5,2)) * 30.48
            + CAST(REPLACE(SUBSTRING_INDEX(height, '''', -1), '"', '') AS DECIMAL(5,2)) * 2.54
        )
    ELSE height
END;

-- Convert all weights to kg
UPDATE fifa21_staging
SET weight = CASE
    WHEN weight LIKE '%kg' THEN
        REPLACE(weight, 'kg', '')
    WHEN weight LIKE '%lbs' THEN
        ROUND(CAST(REPLACE(weight, 'lbs', '') AS DECIMAL(10,2)) * 0.453592)
    ELSE weight
END;


-- Parse the contract column
-- 3 formats exist: "2004 ~ 2021", "Jun 30, 2021 On Loan", "Free"

-- Add new columns for the parsed data
ALTER TABLE fifa21_staging
ADD COLUMN contract_start VARCHAR(50),
ADD COLUMN contract_end VARCHAR(50),
ADD COLUMN contract_type VARCHAR(20);

-- Normal contracts: split on '~'
UPDATE fifa21_staging
SET contract_start = TRIM(SUBSTRING_INDEX(contract, '~', 1)),
    contract_end   = TRIM(SUBSTRING_INDEX(contract, '~', -1)),
    contract_type  = 'Contract'
WHERE contract LIKE '%~%';

-- Loan players
UPDATE fifa21_staging
SET contract_type  = 'Loan',
    contract_end   = TRIM(REPLACE(contract, 'On Loan', ''))
WHERE contract LIKE '%On Loan%';

-- Free agents
UPDATE fifa21_staging
SET contract_type = 'Free'
WHERE contract = 'Free';


-- Remove star characters from w_f, sm, and ir
-- Before: "4 ★"  →  After: "4"
UPDATE fifa21_staging
SET w_f = TRIM(REPLACE(w_f, '★', '')),
    sm  = TRIM(REPLACE(sm, '★', '')),
    ir  = TRIM(REPLACE(ir, '★', ''));


-- Clean the hits column (K notation)
-- Before: "1.9K"  →  After: 1900
-- Before: "8.1k"  →  After: 8100
UPDATE fifa21_staging
SET hits = CASE
    WHEN hits LIKE '%K' OR hits LIKE '%k' THEN
        ROUND(CAST(REPLACE(REPLACE(hits, 'K', ''), 'k', '') AS DECIMAL(10,2)) * 1000)
    ELSE hits
END;


-- Convert joined to a proper date
-- Before: "Jul 1, 2004"  →  After: 2004-07-01
UPDATE fifa21_staging
SET joined = STR_TO_DATE(joined, '%b %d, %Y');

ALTER TABLE fifa21_staging
MODIFY COLUMN joined DATE;


-- Cast all cleaned columns to proper data types
ALTER TABLE fifa21_staging
    MODIFY COLUMN age INT,
    MODIFY COLUMN ova INT,
    MODIFY COLUMN pot INT,
    MODIFY COLUMN bov INT,
    MODIFY COLUMN height INT,
    MODIFY COLUMN weight INT,
    MODIFY COLUMN value DECIMAL(15,2),
    MODIFY COLUMN wage DECIMAL(15,2),
    MODIFY COLUMN release_clause DECIMAL(15,2),
    MODIFY COLUMN w_f INT,
    MODIFY COLUMN sm INT,
    MODIFY COLUMN ir INT,
    MODIFY COLUMN hits INT,
    MODIFY COLUMN total_stats INT,
    MODIFY COLUMN base_stats INT;


-- Create the final cleaned table --
CREATE TABLE fifa21_cleaned AS
SELECT *
FROM fifa21_staging;

-- Verify the cleaned table
SELECT COUNT(*) AS total_rows FROM fifa21_cleaned;
SELECT * FROM fifa21_cleaned LIMIT 10;