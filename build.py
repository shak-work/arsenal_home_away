"""Combine season files, run quality checks, run the SQL, draw the charts."""
import glob, sqlite3
import pandas as pd
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

frames = []
for path in sorted(glob.glob("data/season-*.csv")):
    code = path[-8:-4]
    df = pd.read_csv(path)
    df["season"] = f"20{code[:2]}/{code[2:]}"
    frames.append(df)
matches = pd.concat(frames, ignore_index=True)

assert (matches.groupby("season").size() == 380).all(), "season without 380 matches"
assert not matches.duplicated(["season", "HomeTeam", "AwayTeam"]).any(), "duplicates"
assert not matches[["FTHG", "FTAG", "FTR", "HTR"]].isna().any().any(), "missing values"
exp = matches.apply(lambda r: "H" if r.FTHG > r.FTAG else "A" if r.FTHG < r.FTAG else "D", axis=1)
assert (exp == matches.FTR).all(), "result does not match score"
matches.to_csv("matches_clean.csv", index=False)

con = sqlite3.connect(":memory:")
matches.to_sql("matches", con, index=False)
results = {}
for i, q in enumerate(open("sql/analysis.sql").read().split(";")):
    if "SELECT" in q:
        results[i] = pd.read_sql(q, con)
        print(results[i].to_string(index=False), "\n")

by = results[0].pivot(index="season", columns="venue", values="points_per_game")
ax = by[["Home", "Away"]].plot.bar(figsize=(10, 5), color=["#EF0107", "#9C824A"])
ax.set_title("Arsenal points per game, home v away"); ax.set_xlabel("")
plt.xticks(rotation=45); plt.tight_layout(); plt.savefig("charts/home_v_away.png", dpi=150)
gap = results[1]
plt.figure(figsize=(10, 4))
plt.bar(gap.season, gap.league_gap, color="#999999", label="League average")
plt.plot(gap.season, gap.arsenal_gap, "o-", color="#EF0107", label="Arsenal")
plt.axhline(0, color="black", lw=.8); plt.title("Home advantage (home minus away points per game)")
plt.legend(); plt.xticks(rotation=45); plt.tight_layout(); plt.savefig("charts/home_advantage.png", dpi=150)
