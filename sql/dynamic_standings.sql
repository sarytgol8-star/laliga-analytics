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
)
SELECT
    season,
    date,
    team,
    opponent,
    points,

    ROW_NUMBER() OVER (
        PARTITION BY season, team
        ORDER BY date
    ) AS match_number,

    SUM(points) OVER (
        PARTITION BY season, team
        ORDER BY date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_points  --накопительные очки

FROM team_matches
WHERE team = 'Harbor FC'
    AND season = '2025/26'
ORDER BY date;
