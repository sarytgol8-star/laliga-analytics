CREATE OR REPLACE VIEW laliga_h2h AS
SELECT
    season,
    date,
    hometeam,
    awayteam,
    fthg,
    ftag,
    LEAST(hometeam, awayteam) || ' vs ' ||
    GREATEST(hometeam, awayteam) AS team_pair,
    CASE
        WHEN ftr = 'H' THEN hometeam
        WHEN ftr = 'A' THEN awayteam
        ELSE 'Draw'
    END AS winner
FROM matches
WHERE ftr IN ('H', 'D', 'A');
SELECT *
FROM laliga_h2h
ORDER BY date DESC;