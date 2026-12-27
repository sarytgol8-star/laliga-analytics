import pandas as pd
import json
from pathlib import Path

data_path = Path(__file__).resolve().parent.parent / "data"

columns = [
    "Date", "HomeTeam", "AwayTeam",
    "FTHG", "FTAG", "FTR",
    "HTHG", "HTAG",
    "HS", "AS", "HST", "AST",
    "HF", "AF", "HC", "AC",
    "HY", "AY", "HR", "AR"
]

all_seasons = []

for file in sorted(data_path.glob("????_??.csv")):
    df = pd.read_csv(file, usecols=columns)

    df["Season"] = file.stem.replace("_", "/")

    all_seasons.append(df)

laliga = pd.concat(all_seasons, ignore_index=True)

laliga["Date"] = pd.to_datetime(
    laliga["Date"], dayfirst=True, errors="coerce"
)

print(laliga.head())

print(laliga.shape)

print(laliga.groupby("Season").size())

print(laliga.isnull().sum())

print("Дубликаты матчей:", laliga.duplicated(
    subset=["Season", "HomeTeam", "AwayTeam"]
).sum())
laliga.columns = laliga.columns.str.lower()

laliga = laliga.sort_values("date")

laliga.to_csv(
    data_path / "laliga_clean.csv",
    index=False,
    encoding="utf-8"
)

# Keep the offline dashboard in sync with the same prepared match rows.
fields = ["date", "season", "hometeam", "awayteam", "fthg", "ftag"]
dashboard_data = laliga[fields].assign(date=laliga["date"].dt.strftime("%Y-%m-%d"))
data_json = json.dumps(dashboard_data.to_dict("records"), separators=(",", ":"))
(data_path.parent / "dashboard" / "matches.js").write_text(
    f"const matches = {data_json};\n", encoding="utf-8"
)

print("Файл успешно сохранён")
