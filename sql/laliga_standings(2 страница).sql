
CREATE OR REPLACE VIEW laliga_standings AS

WITH team_matches AS (

    -- Home matches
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
        END AS points,
        CASE
            WHEN ftr = 'H' THEN 'W'
            WHEN ftr = 'D' THEN 'D'
            ELSE 'L'
        END AS result
    FROM matches

    UNION ALL

    -- Away matches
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
        END AS points,
        CASE
            WHEN ftr = 'A' THEN 'W'
            WHEN ftr = 'D' THEN 'D'
            ELSE 'L'
        END AS result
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
    GROUP BY season, team
),

last_matches AS (
    SELECT
        season,
        team,
        result,
        date,
        opponent,

        ROW_NUMBER() OVER (
            PARTITION BY season, team
            ORDER BY date DESC, opponent DESC
        ) AS rn

    FROM team_matches
),

team_form AS (
    SELECT
        season,
        team,

        STRING_AGG(
            result,
            '-' ORDER BY date ASC, opponent ASC
        ) AS form

    FROM last_matches
    WHERE rn <= 5
    GROUP BY season, team
)

SELECT
    s.season,

    ROW_NUMBER() OVER (
        PARTITION BY s.season
        ORDER BY
            s.total_points DESC,
            s.goal_difference DESC,
            s.goals_for DESC,
            s.team ASC
    ) AS position,

    s.team,
    s.played,
    s.wins,
    s.draws,
    s.losses,
    s.goals_for,
    s.goals_against,
    s.goal_difference,
    s.total_points,
    COALESCE(f.form, '-') AS form

FROM standings s

LEFT JOIN team_form f
    ON s.season = f.season
    AND s.team = f.team;

SELECT *
FROM laliga_standings
--WHERE season = '2023/24'
ORDER BY position;