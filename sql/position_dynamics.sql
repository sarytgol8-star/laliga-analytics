WITH team_matches AS (
    -- Домашние матчи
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
    WHERE season = '2025/26'

    UNION ALL

    -- Гостевые матчи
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
    WHERE season = '2025/26'
),

team_progress AS (
    SELECT
        season,
        date,
        team,

        ROW_NUMBER() OVER (
            PARTITION BY season, team
            ORDER BY date, opponent
        ) AS matches_played,

        SUM(points) OVER (
            PARTITION BY season, team
            ORDER BY date, opponent
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS total_points,

        SUM(goals_scored) OVER (
            PARTITION BY season, team
            ORDER BY date, opponent
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS goals_for,

        SUM(goals_conceded) OVER (
            PARTITION BY season, team
            ORDER BY date, opponent
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS goals_against

    FROM team_matches
),

ranked_progress AS (
    SELECT
        season,
        date,
        matches_played,
        team,
        total_points,
        goals_for,
        goals_against,
        goals_for - goals_against AS goal_difference,


	    ROW_NUMBER() OVER (
    PARTITION BY season, matches_played
    ORDER BY
        total_points DESC,
        goals_for - goals_against DESC,
        goals_for DESC,
        team ASC
) AS position

    FROM team_progress
)

SELECT *
FROM ranked_progress
ORDER BY matches_played, position;