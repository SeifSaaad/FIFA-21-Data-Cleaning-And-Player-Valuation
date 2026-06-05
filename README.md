# FIFA 21 Data Cleaning & Player Valuation Analysis (MySQL)

A MySQL data cleaning and exploratory analysis project built on the [FIFA 21 messy dataset](https://www.kaggle.com/datasets/yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring) from Kaggle.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Dataset Setup](#dataset-setup)
- [Data Cleaning](#data-cleaning)
- [Exploratory Data Analysis](#exploratory-data-analysis)
- [Key Findings](#key-findings)
- [Files](#files)
- [Tools Used](#tools-used)

---

## Project Overview

The goal of this project is to demonstrate a structured data analyst workflow:

1. **Import** a messy, real-world dataset into MySQL
2. **Explore** the data to discover quality issues (whitespace, nulls, duplicates, inconsistent formats)
3. **Clean** the data using SQL transformations
4. **Analyze** the cleaned data to extract football insights

---

## Dataset Setup

### Why Not Use MySQL's Table Data Import Wizard?

The FIFA 21 CSV file contains **multiline fields** (club names with embedded newline characters like `\n\n\n\nFC Barcelona`). This causes MySQL Workbench's Table Data Import Wizard to throw:

```
Unhandled exception: Could not determine delimiter
```

### How to Import (Python Script)

Instead, use the Python script to import the data directly via `pandas` and `sqlalchemy`:

**1. Install the required packages:**

```bash
pip install pandas sqlalchemy pymysql
```

**2. Create the database in MySQL Workbench:**

```sql
CREATE DATABASE IF NOT EXISTS fifa21_project;
```

**3. Edit `import_data.py`** update the connection string with your MySQL credentials:

```python
engine = create_engine('mysql+pymysql://root:YOUR_PASSWORD@localhost:3306/fifa21_project')
```

**4. Run the script:**

```bash
python import_data.py
```

This imports the raw CSV into a table called `raw_fifa21` with all 18,979 rows and 77 columns.

---

## Data Cleaning

### Approach

I followed an **explore-first** methodology, running diagnostic queries to discover issues before writing any UPDATE statements. This ensures every cleaning step is justified by actual findings.

### Data Exploration (What I Found)

| Check | What I Looked For | Finding |
|---|---|---|
| Whitespace & Newlines | Hidden `\n` and `\r` characters | Club names had embedded newlines from scraping |
| Special Characters | Non-standard characters in names/clubs | Accented characters (é, ñ, ü, ö) present in player and club names |
| Nulls & Empty Values | Blank fields across key columns | 2,595 empty values in the `hits` column |
| Duplicates | Same player ID appearing more than once | No duplicates found |
| Financial Formats | `€`, `M`, `K` mixed into value/wage columns | All financial columns stored as text with currency symbols |
| Height & Weight | Mixed measurement units | Heights in both `cm` and `feet'inches"`, weights in both `kg` and `lbs` |
| Star Ratings | `★` character in rating columns | `w_f`, `sm`, and `ir` had stars mixed with numbers (e.g., `4 ★`) |
| Contract Formats | Multiple contract representations | 3 formats: `2004 ~ 2021`, `Jun 30, 2021 On Loan`, `Free` |
| Hits Column | K notation | Values like `1.9K` and `8.1k` mixed with regular numbers |

### Cleaning Steps Performed

| Step | Transformation | SQL Technique |
|---|---|---|
| 1. Standardize column names | Renamed all 77 columns from original CSV headers (`LongName`, `W/F`, `↓OVA`, `Release Clause`) to clean `snake_case` | `ALTER TABLE ... CHANGE COLUMN` |
| 2. Remove newlines & whitespace | Stripped `\n`, `\r` and trimmed all text columns | `TRIM()`, `REPLACE()`, `CHAR(10)` |
| 3. Handle empty values | Replaced blank `hits` values with `0` | `UPDATE ... SET ... WHERE` |
| 4. Check for duplicates | Verified no duplicate player IDs exist | `GROUP BY ... HAVING COUNT(*) > 1` |
| 5. Convert financials | Removed `€`, converted `M` → ×1,000,000 and `K` → ×1,000 | `REPLACE()`, `CASE`, `CAST()` |
| 6. Standardize height | Converted `5'9"` → `175` cm and stripped `cm` suffix | `SUBSTRING_INDEX()`, `ROUND()` |
| 7. Standardize weight | Converted `168lbs` → `76` kg and stripped `kg` suffix | `REPLACE()`, `CAST()`, math |
| 8. Parse contracts | Split into `contract_start`, `contract_end`, `contract_type` | `SUBSTRING_INDEX()`, `ALTER TABLE ADD COLUMN` |
| 9. Remove stars | Stripped `★` from `w_f`, `sm`, `ir` columns | `TRIM()`, `REPLACE()` |
| 10. Clean hits | Converted `1.9K` → `1900`, handled both `K` and `k` | `CASE`, `REPLACE()`, `ROUND()` |
| 11. Convert dates | Changed `Jul 1, 2004` text → `2004-07-01` DATE type | `STR_TO_DATE()`, `MODIFY COLUMN` |
| 12. Cast data types | Converted all cleaned columns from TEXT to proper INT/DECIMAL | `ALTER TABLE ... MODIFY COLUMN` |
| 13. Create clean table | Copied final cleaned data into `fifa21_cleaned` table | `CREATE TABLE ... AS SELECT` |

---

## Exploratory Data Analysis

7 analytical queries across player valuation, club performance, positional pay, loyalty, and market efficiency.

---

### Query 1: Hidden Gems Young, High-Potential, Low-Cost Players

Players under 23 with potential > 85 but market value under €10M.

**Insight:** T. Almada (19, POT 89, €8M) and R. Cherki (16, POT 88, €3.2M) stand out as the best value prospects. Borussia Dortmund appears multiple times with young talents like F. Wirtz, J. Bellingham, and G. Reyna.

**SQL Used:** `WHERE` with multiple conditions, `AND`, `ORDER BY` (multi-column sort), `LIMIT`

---

### Query 2: Clubs With A Promising Future

Which clubs have the most young high-potential players?

**Insight:** Sporting CP leads with 7 high-potential youngsters (avg age 19.6, avg POT 86.9). Borussia Dortmund follows with 6 players and the highest average potential (88.8) confirming their reputation as a youth development powerhouse.

**SQL Used:** `GROUP BY`, `COUNT(*)`, `ROUND()`, `AVG()`, `ORDER BY` aggregate result

---

### Query 3: Top 10 Clubs by Average Overall Rating

Strongest squads with at least 15 players.

**Insight:** FC Bayern München dominates with the highest average overall rating (81.5) and highest average squad value (~€41M per player). Real Madrid ranks 2nd in overall but has the highest average potential (85.0), suggesting an aging but still elite squad.

**SQL Used:** `GROUP BY`, `HAVING COUNT(*) >= 15` (filter groups after aggregation), `AVG()`, `ROUND()`

---

### Query 4: Highest-Paid Player Per Position

Who earns the most at each position? Uses `RANK() OVER (PARTITION BY)`.

**Insight:** L. Messi (RW, €560K/week) earns nearly 1.5× more than the next highest-paid player K. De Bruyne (CAM, €370K). Real Madrid dominates the list with 6 of the 15 highest-paid positions (Benzema, Hazard, Casemiro, Kroos, Ramos, Carvajal).

**SQL Used:** `RANK() OVER (PARTITION BY ... ORDER BY ...)` (window function), subquery with alias `AS ranked`

---

### Query 5: Most Valuable Player Per Position

Who has the highest market value at each position?

**Insight:** K. Mbappé (ST, €185.5M) is the most valuable player in the entire dataset, followed by Neymar Jr (LW, €132M) and K. De Bruyne (CAM, €129M). Liverpool has the most representation with 4 players across different positions (Salah, Alexander-Arnold, Van Dijk, Robertson).

**SQL Used:** `RANK() OVER (PARTITION BY ... ORDER BY ...)` (window function reused for a different metric value instead of wage)

---

### Query 6: Club Loyalty Players at the Same Club for 10+ Years

Which players have stayed loyal to their club the longest?

**Insight:** H. Sogahata of Kashima Antlers holds the record at 28 years with the same club. The loyalty list is dominated by players from Asian leagues (Japan, South Korea, China) and lower English divisions, suggesting these leagues have lower player turnover than Europe's top leagues.

**SQL Used:** `TIMESTAMPDIFF(YEAR, joined, CURDATE())` (date arithmetic), filtering on a calculated field in `WHERE`

---

### Query 7: Most Underpaid Players High Value, Low Wage

Players valued over €30M but on disproportionately low wages.

**Insight:** V. Tsygankov (Dynamo Kyiv, value-to-wage ratio of 34,000×) is the most underpaid player in the dataset valued at €34M but earning just €1K/week. The top underpaid players are overwhelmingly from clubs outside the top 5 European leagues (Dynamo Kyiv, AZ Alkmaar, SL Benfica), highlighting the massive wage gap between leagues.

**SQL Used:** `ROUND(value / wage, 0)` (calculated column), division with aliasing `AS value_to_wage_ratio`

---

## Key Findings

1. **Borussia Dortmund is the best talent factory** They appear in both the Hidden Gems list (Wirtz, Bellingham, Reyna) and the Promising Clubs rankings with the highest average potential (88.8).

2. **Massive wage inequality exists between leagues** Players at Eastern European and Portuguese clubs can be valued at €30M+ while earning under €20K/week, creating value-to-wage ratios over 2,000×. Top league players rarely exceed a 10× ratio.

3. **Real Madrid dominates spending** They hold 6 of the 15 highest-paid positions and rank 2nd in overall squad rating, but their high average age suggests a squad in transition.

4. **Club loyalty lives outside Europe's top 5** The longest-serving players are almost exclusively from Asian leagues and lower divisions, where transfer market activity is significantly lower.

5. **K. Mbappé is the most valuable player at 21** At €185.5M, he's worth €53.5M more than Neymar, the next most valuable player, despite being 12 years younger.

---

## Files

| File | Description |
|---|---|
| `import_data.py` | Python script to import the CSV into MySQL (bypasses wizard errors) |
| `1_data_cleaning.sql` | Database setup, data exploration checks, and all cleaning transformations |
| `2_eda_queries.sql` | 7 analytical queries for exploratory data analysis |

---

## Tools Used

- **MySQL** Database and SQL queries (MySQL Workbench)
- **Python** Data import via pandas + sqlalchemy
- **Kaggle** [FIFA 21 messy dataset](https://www.kaggle.com/datasets/yagunnersya/fifa-21-messy-raw-dataset-for-cleaning-exploring)
