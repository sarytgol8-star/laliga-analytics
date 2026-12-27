# LaLiga Analytics

A football analytics portfolio demo built with Python, PostgreSQL, and a browser dashboard. The demo uses eight fictional clubs and 112 generated matches across two seasons.

## Explore the dashboard

**[Open the interactive dashboard](https://sarytgol8-star.github.io/DK/?view=laliga&lang=en)**

Download or clone this repository and open [dashboard/index.html](dashboard/index.html) in your browser. The dashboard works offline and offers four views:

| View | What it shows |
| --- | --- |
| Season progression | League position, cumulative wins, and points after each round. |
| League standings | Season table, goals, points, and the last five results. |
| Team comparison | Points per match, win rate, results, and goals. |
| Head-to-head | Results and goal totals for a selected pair of clubs. |

## Dashboard screenshots

### Season progression

[![League position, cumulative wins, and points after each round](docs/screenshots/progression.png)](https://sarytgol8-star.github.io/DK/?view=laliga&lang=en&section=progression)

### League standings

[![League table for eight fictional clubs](docs/screenshots/standings.png)](https://sarytgol8-star.github.io/DK/?view=laliga&lang=en&section=standings)

### Team comparison

[![Points per match, win rate, results, and goals by club](docs/screenshots/comparison.png)](https://sarytgol8-star.github.io/DK/?view=laliga&lang=en&section=comparison)

### Head-to-head

[![Match results and goal totals for two fictional clubs](docs/screenshots/head-to-head.png)](https://sarytgol8-star.github.io/DK/?view=laliga&lang=en&section=head-to-head)

## Reproduce the demo

Install the requirements and run the scripts from the repository root.

```powershell
python -m pip install -r requirements.txt
python python/generate_demo.py
python python/analysis.py
python python/data_preparation.py
```

The generator creates two deterministic season CSVs without external input. The preparation script combines them into [data/laliga_clean.csv](data/laliga_clean.csv) and refreshes the browser dashboard data.

## SQL and Power BI

Load the prepared CSV into a PostgreSQL table named `matches`. Use a date column for `date`, text columns for `hometeam`, `awayteam`, `ftr`, and `season`, and integer columns for scores and match statistics. The [SQL folder](sql/) contains queries for standings, team form, season progression, and head-to-head analysis.

In Power BI Desktop, choose **Get data → Text/CSV** and select `data/laliga_clean.csv`. You can also load the PostgreSQL views into Power BI.

## Data sources

The original analysis used [Football-Data.co.uk's Spain data](https://www.football-data.co.uk/spainm.php). The public demo ships with synthetic data. See [Football-Data's fair data usage policy](https://football-data.co.uk/contact.php) for its source files.
