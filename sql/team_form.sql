WITH team_matches AS (   --CTE-промежуточные расчеты
      SELECT
    season,
    date,
    hometeam AS team,
    awayteam AS opponent,
    fthg AS goals_scored,
    ftag AS goals_conceded,
    CASE
        WHEN ftr = 'H' THEN 3
        WHEN ftr = 'D' THEN 1 --очки домашних команд
        ELSE 0
    END AS points
FROM matches
--WHERE season = '2018/19'
UNION ALL

SELECT
    season,
    date,
    awayteam AS team,
    hometeam AS opponent,
    ftag AS goals_scored,
    fthg AS goals_conceded,
    CASE
        WHEN ftr = 'A' THEN 3
        WHEN ftr = 'D' THEN 1 --очки гостевых команд
        ELSE 0
    END AS points
FROM matches
--WHERE season = '2018/19'
)
SELECT
    season,
    team,
    date,
    opponent,
    points,
    ROW_NUMBER() OVER (
        PARTITION BY season, team
        ORDER BY date DESC
    ) AS match_number
FROM team_matches
WHERE team = 'Barcelona'
    AND season = '2025/26'
ORDER BY match_number;