# Arsenal: are we really better at home?

**Question:** How much better are Arsenal at home, and has that changed?

**Data:** 3,800 Premier League matches, 2016/17 to 2025/26, from https://github.com/datasets/football-datasets (originally football-data.co.uk).

**Tools:** Python (pandas, matplotlib) and SQL (SQLite).

## Method
1. Combined 10 season files and added a `season` column.
2. Checked for 380 matches per season, duplicate fixtures, missing results and scores that disagree with results.
3. Queried home v away points and goals, the league average and half-time deficits (`sql/analysis.sql`).

## Findings
1. Arsenal averaged 2.21 points per game at home and 1.61 away. That gap (0.60) is bigger than the league average (about 0.38).
2. The gap has narrowed: about 0.81 in 2016/17 to 2020/21, and 0.39 in the five seasons since. Away points per game rose from 1.31 to 1.91.
3. When behind at half-time, Arsenal won 6 of 28 home games and 3 of 50 away games.

![Home v away](charts/home_v_away.png)
![Home advantage](charts/home_advantage.png)

## Limitations
- League matches only.
- No adjustment for opponent strength or injuries, so this shows *what* changed, not *why*.
- 2020/21 was heavily affected by empty stadiums.
- Small samples for comebacks.

## Run it
`pip install pandas matplotlib` then `python build.py`

*Built with AI assistance.*
