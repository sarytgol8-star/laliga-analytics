SELECT * FROM matches
LIMIT 10; -- 10 матчей

SELECT season, COUNT(*) AS total_matches
FROM matches
GROUP BY season    --по сезонам сколько всего матчей
ORDER BY season;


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
--ORDER BY date
--LIMIT 20;   объединение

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
--WHERE season = '2018/19';
--ORDER BY date
--LIMIT 20;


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
WITH team_matches AS (
    SELECT
        season,
        date,
        hometeam AS team,
        awayteam AS opponent,
        fthg AS goals_scored,
        ftag AS goals_conceded,
        CASE
            WHEN ftr = 'H' THEN 3
            WHEN ftr = 'D' THEN 1
            ELSE 0
        END AS points
    FROM matches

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
            WHEN ftr = 'D' THEN 1
            ELSE 0
        END AS points
    FROM matches
),

standings AS (
    SELECT
        season,
        team,
        COUNT(*) AS played,
        SUM(CASE WHEN points = 3 THEN 1 ELSE 0 END) AS wins,
        SUM(CASE WHEN points = 1 THEN 1 ELSE 0 END) AS draws,
        SUM(CASE WHEN points = 0 THEN 1 ELSE 0 END) AS losses,
        SUM(goals_scored) AS goals_for,
        SUM(goals_conceded) AS goals_against,
        SUM(goals_scored - goals_conceded) AS goal_difference,
        SUM(points) AS total_points
    FROM team_matches
    GROUP BY team, season
)

SELECT
    season,
    RANK() OVER (
        PARTITION BY season
        ORDER BY total_points DESC, goal_difference DESC
    ) AS position,
    team,
    played,
    wins,
    draws,
    losses,
    goals_for,
    goals_against,
    goal_difference,
    total_points
FROM standings
ORDER BY season, position;
