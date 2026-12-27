import pandas as pd
from pathlib import Path

# Путь к папке с данными
data_path = Path(__file__).resolve().parent.parent / "data"

# Load the first fictional season.
df = pd.read_csv(data_path / "2024_25.csv")

# Первые 10 строк
print(df.head(10))

# Количество строк и столбцов
print("Размер таблицы:", df.shape)

# Названия столбцов
print(df.columns.tolist())

# Информация о типах данных
df.info()

# Проверка пропусков
print("Пропуски:")
print(df.isnull().sum().to_string())

# Проверка дубликатов
print("Дубликаты:", df.duplicated().sum())

# Количество уникальных команд
teams = pd.concat([df["HomeTeam"], df["AwayTeam"]])
print("Количество команд:", teams.nunique())

# Список команд
print(teams.unique())
