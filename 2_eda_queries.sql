USE fifa21_project;

-- Hidden Gems (Young, High-Potential, Low-Cost Players)
-- Find players under 23 with high potential but still affordable
SELECT name, age, club, nationality, ova, pot, value, wage
FROM fifa21_cleaned
WHERE age < 23
  AND pot > 85
  AND value < 10000000
ORDER BY pot DESC, value ASC
LIMIT 15;

-- Clubs That has A Promising Future (Less Age, High Potential)
SELECT club,
       COUNT(*) AS num_players,
       ROUND(AVG(age), 1) AS avg_age,
       ROUND(AVG(pot), 1) AS avg_potential
FROM fifa21_cleaned
WHERE age < 23
  AND pot > 85
GROUP BY club
ORDER BY num_players DESC
LIMIT 10;

-- Top 10 Clubs by Average Overall Rating
-- Which clubs have the strongest squads on average? (min 15 players)
SELECT club,
       COUNT(*) AS num_players,
       ROUND(AVG(ova), 1) AS avg_overall,
       ROUND(AVG(pot), 1) AS avg_potential,
       ROUND(AVG(value), 1) AS avg_value
FROM fifa21_cleaned
GROUP BY club
HAVING COUNT(*) >= 15
ORDER BY avg_overall DESC
LIMIT 10;

-- Highest-Paid Player Per Position
-- Who earns the most at each position?
SELECT best_position, name, club, wage, ova
FROM (
    SELECT best_position, name, club, wage, ova,
           RANK() OVER (PARTITION BY best_position ORDER BY wage DESC) AS rn
    FROM fifa21_cleaned
) AS ranked
WHERE rn = 1
ORDER BY wage DESC;

-- Most Valuable Player Per Position
SELECT best_position, name, club, value, ova
FROM (
    SELECT best_position, name, club, value, ova,
           RANK() OVER (PARTITION BY best_position ORDER BY value DESC) AS rn
    FROM fifa21_cleaned
) AS ranked
WHERE rn = 1
ORDER BY value DESC;

-- Club Loyalty (Players at the Same Club for 10+ Years)
-- Which players have been at their club the longest?
SELECT name, club, joined, age, ova,
       TIMESTAMPDIFF(YEAR, joined, CURDATE()) AS years_at_club
FROM fifa21_cleaned
WHERE joined IS NOT NULL
  AND TIMESTAMPDIFF(YEAR, joined, CURDATE()) >= 10
ORDER BY years_at_club DESC
LIMIT 20;


-- Most Underpaid Players (High Value, Low Wage)
-- Which players are highly valuable but still on low wages?
SELECT name, club, best_position, age,
       value, wage,
       ROUND(value /wage, 0) AS value_to_wage_ratio
FROM fifa21_cleaned
WHERE value > 30000000
  AND wage > 0
ORDER BY value_to_wage_ratio DESC
LIMIT 15;
       