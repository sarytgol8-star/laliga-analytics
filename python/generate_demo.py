"""Generate fictional match CSVs without external input."""

import csv
import random
from datetime import date, timedelta
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CLUBS = ("Harbor FC", "Sierra United", "River Athletic", "Valley City",
         "Pine Rovers", "Metro Sporting", "Coastal Town", "Central Wanderers")
COLUMNS = ("Date", "HomeTeam", "AwayTeam", "FTHG", "FTAG", "FTR", "HTHG", "HTAG",
           "HS", "AS", "HST", "AST", "HF", "AF", "HC", "AC", "HY", "AY", "HR", "AR")


def matches(year):
    rng = random.Random(year)
    rotation = list(CLUBS)
    first_leg = []
    for week in range(len(CLUBS) - 1):
        pairs = list(zip(rotation[:4], reversed(rotation[4:])))
        first_leg.append(pairs if week % 2 == 0 else [(b, a) for a, b in pairs])
        rotation.insert(1, rotation.pop())

    start = date(year, 8, 15)
    return_leg = [[(away, home) for home, away in pairs] for pairs in first_leg]
    for week, pairs in enumerate(first_leg + return_leg):
        for home, away in pairs:
            hg, ag = rng.choices(range(5), [3, 5, 4, 2, 1], k=2)
            result = "H" if hg > ag else "A" if ag > hg else "D"
            hst, ast = hg + rng.randrange(5), ag + rng.randrange(5)
            yield (
                (start + timedelta(weeks=week)).strftime("%d/%m/%Y"), home, away,
                hg, ag, result, rng.randint(0, hg), rng.randint(0, ag),
                hst + rng.randint(1, 10), ast + rng.randint(1, 10), hst, ast,
                *[rng.randint(5, 17) for _ in range(2)],
                *[rng.randrange(10) for _ in range(2)],
                *[rng.randrange(5) for _ in range(2)],
                *[int(rng.random() < 0.06) for _ in range(2)],
            )


if __name__ == "__main__":
    for year in (2024, 2025):
        with (ROOT / "data" / f"{year}_{(year + 1) % 100:02}.csv").open(
            "w", encoding="utf-8", newline=""
        ) as file:
            writer = csv.writer(file, lineterminator="\n")
            writer.writerow(COLUMNS)
            writer.writerows(matches(year))
