-- 1. Arsenal points and goals per game, home v away
WITH team AS (
  SELECT season, HomeTeam AS team, 'Home' AS venue, FTHG AS gf, FTAG AS ga,
         CASE FTR WHEN 'H' THEN 3 WHEN 'D' THEN 1 ELSE 0 END AS points FROM matches
  UNION ALL
  SELECT season, AwayTeam, 'Away', FTAG, FTHG,
         CASE FTR WHEN 'A' THEN 3 WHEN 'D' THEN 1 ELSE 0 END FROM matches
)
SELECT season, venue, COUNT(*) AS games,
       ROUND(AVG(points), 2) AS points_per_game,
       ROUND(AVG(gf), 2) AS scored, ROUND(AVG(ga), 2) AS conceded
FROM team WHERE team = 'Arsenal'
GROUP BY season, venue ORDER BY season, venue;

-- 2. Arsenal's home advantage against the league average
WITH team AS (
  SELECT season, HomeTeam AS team, 1 AS home,
         CASE FTR WHEN 'H' THEN 3 WHEN 'D' THEN 1 ELSE 0 END AS points FROM matches
  UNION ALL
  SELECT season, AwayTeam, 0,
         CASE FTR WHEN 'A' THEN 3 WHEN 'D' THEN 1 ELSE 0 END FROM matches
)
SELECT season,
  ROUND(AVG(CASE WHEN team='Arsenal' AND home=1 THEN points END)
      - AVG(CASE WHEN team='Arsenal' AND home=0 THEN points END), 2) AS arsenal_gap,
  ROUND(AVG(CASE WHEN home=1 THEN points END)
      - AVG(CASE WHEN home=0 THEN points END), 2) AS league_gap
FROM team GROUP BY season ORDER BY season;

-- 3. Ten-season totals
WITH a AS (
  SELECT 'Home' AS venue, CASE FTR WHEN 'H' THEN 3 WHEN 'D' THEN 1 ELSE 0 END AS points,
         HTR = 'A' AS behind_ht, FTR FROM matches WHERE HomeTeam='Arsenal'
  UNION ALL
  SELECT 'Away', CASE FTR WHEN 'A' THEN 3 WHEN 'D' THEN 1 ELSE 0 END,
         HTR = 'H', FTR FROM matches WHERE AwayTeam='Arsenal'
)
SELECT venue, COUNT(*) AS games, ROUND(AVG(points),2) AS points_per_game,
       SUM(behind_ht) AS behind_at_half_time,
       SUM(behind_ht AND ((venue='Home' AND FTR='H') OR (venue='Away' AND FTR='A'))) AS comeback_wins
FROM a GROUP BY venue;
