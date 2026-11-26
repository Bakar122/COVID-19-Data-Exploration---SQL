# COVID-19 Data Exploration | PostgreSQL

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-SQL-336791)
![Data Analysis](https://img.shields.io/badge/Data-Analysis-blue)
![EDA](https://img.shields.io/badge/Exploratory-Data%20Analysis-purple)
![Domain](https://img.shields.io/badge/Domain-Public%20Health-teal)

## Project Overview

This project presents an exploratory data analysis of global COVID-19 cases, reported deaths and vaccination activity using PostgreSQL.

Two historical datasets were analysed to investigate geographical differences, population-adjusted case counts, reported mortality and vaccination progress between January 2020 and April 2021.

The project demonstrates the application of SQL to real-world analytical problems, combining data aggregation, relational joins, common table expressions, window functions and reusable database objects to generate meaningful insights.

## Key Findings at a Glance

| Metric | Result |
|---|---:|
| Reported global cases | 150,574,977 |
| Reported global deaths | 3,180,206 |
| Reported case fatality ratio | 2.11% |
| Countries and territories analysed | 210 |
| Records per source dataset | 85,171 |
| Combined source records | 170,342 |
| Reporting period | January 2020 – April 2021 |

These figures reflect the historical dataset and should not be interpreted as current COVID-19 statistics.

## Business and Analytical Context

During a global public health crisis, decision-makers require reliable and accessible information to understand geographical differences in disease burden, monitor emerging trends and evaluate vaccination activity.

This project explores how relational databases and SQL can support evidence-based reporting by transforming large volumes of raw public health data into structured analytical outputs.

The analytical techniques demonstrated are transferable to commercial reporting, financial analysis, operational performance monitoring and business intelligence.

## Project Objectives

- Explore global COVID-19 cases and reported deaths.
- Calculate reported case fatality ratios.
- Examine COVID-19 statistics specifically for the United Kingdom.
- Compare cumulative reported cases relative to population size.
- Identify countries with the highest reported death counts.
- Aggregate reported deaths at continental level.
- Calculate historical global case and death totals.
- Analyse cumulative vaccination doses by country.
- Calculate recorded vaccination doses administered per 100 people.
- Develop reusable SQL queries and database views.
- Support reproducibility through database setup documentation.

## Tools and Technologies

| Tool / Technique | Application |
|---|---|
| PostgreSQL | Relational database management |
| SQL | Data querying, transformation and analysis |
| pgAdmin | Database management and query development |
| Aggregate Functions | Calculating totals and geographical summaries |
| INNER JOIN | Combining deaths and vaccination datasets |
| Common Table Expressions | Structuring multi-stage calculations |
| Window Functions | Calculating cumulative vaccination activity |
| Temporary Tables | Storing intermediate analytical results |
| SQL Views | Creating reusable analytical outputs |
| NULLIF and COALESCE | Managing division by zero and missing values |
| Numeric Casting | Improving calculation accuracy |
| CSV | Source data storage and import |

## Dataset Overview

The project uses two complementary historical COVID-19 datasets.

| Attribute | Description |
|---|---|
| Reporting period | 1 January 2020 – 30 April 2021 |
| Deaths dataset | 85,171 records |
| Vaccinations dataset | 85,171 records |
| Combined source records | 170,342 |
| Deaths dataset columns | 26 |
| Vaccinations dataset columns | 37 |
| Geographical coverage | Global |
| Data granularity | Location and date |
| Database platform | PostgreSQL |

### COVID-19 Deaths Dataset

Key analytical fields include:

| Field | Description |
|---|---|
| location | Country, territory or geographical aggregation |
| continent | Geographical continent |
| date | Reporting date |
| population | Population estimate |
| total_cases | Cumulative reported COVID-19 cases |
| new_cases | Newly reported cases |
| total_deaths | Cumulative reported COVID-19 deaths |
| new_deaths | Newly reported deaths |

### COVID-19 Vaccinations Dataset

Key analytical fields include:

| Field | Description |
|---|---|
| location | Country or geographical location |
| date | Reporting date |
| total_vaccinations | Cumulative vaccination doses |
| people_vaccinated | Individuals receiving at least one dose |
| people_fully_vaccinated | Individuals completing the initial vaccination protocol |
| new_vaccinations | Newly recorded vaccination doses |
| population_density | Population density |
| median_age | Median population age |
| life_expectancy | Estimated life expectancy |

## Database Structure

The project uses two relational tables:

- `CovidDeath` – deaths, cases and population information.
- `CovidVac` – vaccination and demographic information.

The datasets are joined using location and reporting date.

```sql
FROM CovidDeath AS deaths
INNER JOIN CovidVac AS vac
    ON deaths.location = vac.location
    AND deaths.date = vac.date
```

Both source datasets were checked for duplicate location-date combinations, with no duplicates identified.

This supports the use of location and date as the combined analytical join key.

## Analytical Methodology

### 1. Data Profiling and Preparation

The source datasets were examined to understand their structure, geographical coverage, reporting period and relevant analytical fields.

Country-level and territory-level records were distinguished from aggregate geographical records using continent-based filtering where appropriate.

```sql
WHERE continent IS NOT NULL
```

This reduces the risk of double-counting global and continental aggregates when calculating country-based totals.

### 2. Reported Case Fatality Analysis

The relationship between cumulative reported cases and cumulative reported deaths was examined using percentage calculations.

```sql
ROUND(
    total_deaths::NUMERIC /
    NULLIF(total_cases, 0) * 100, 2
) AS Death_percentage
```

Numeric casting prevents integer division, while NULLIF protects against division-by-zero errors.

The final result is rounded to two decimal places.

### 3. Population-Adjusted Case Analysis

Reported COVID-19 cases were compared against population estimates to enable more meaningful comparisons between geographical locations of different sizes.

```sql
ROUND(
    total_cases::NUMERIC /
    NULLIF(population, 0) * 100, 2
) AS PercentPopulationInfected
```

This metric represents reported cumulative cases relative to population, rather than the proportion of unique individuals infected.

### 4. Geographical Death Count Analysis

Aggregate functions and GROUP BY statements were used to identify countries with the highest cumulative reported death counts.

A common table expression was then used to calculate country-level maximum death counts before aggregating them by continent.

This approach avoids incorrectly treating the largest individual country's death count as the total for an entire continent.

### 5. Global Case and Death Analysis

Global reported cases and deaths were calculated using country-level daily records.

```sql
SELECT
    SUM(new_cases) AS TotalCases,
    SUM(new_deaths) AS TotalDeaths,
    ROUND(
        SUM(new_deaths)::NUMERIC /
        NULLIF(SUM(new_cases), 0) * 100, 2
    ) AS DeathPercentage
FROM CovidDeath
WHERE continent IS NOT NULL;
```

### 6. Vaccination Progress Analysis

Window functions were used to calculate cumulative recorded vaccination doses for each location.

```sql
SUM(vac.new_vaccinations) OVER (
    PARTITION BY deaths.location
    ORDER BY deaths.date
    ROWS BETWEEN UNBOUNDED PRECEDING
    AND CURRENT ROW
)
```

The resulting cumulative dose count was compared with population estimates to calculate recorded doses administered per 100 people.

This approach demonstrates time-series aggregation and population-adjusted analysis.

### 7. Common Table Expressions

CTEs were used to separate intermediate calculations from final analytical outputs.

This improves query readability and supports more structured analytical development.

### 8. Temporary Tables

A temporary table named `VaccinationProgress` was created to demonstrate how intermediate vaccination calculations can be stored and queried within a database session.

### 9. Reusable SQL Views

A database view named `VaccinationProgressView` was developed to provide a reusable analytical output containing:

- Geographical location.
- Reporting date.
- Population.
- Newly recorded vaccination doses.
- Cumulative recorded vaccination doses.
- Recorded doses administered per 100 people.

The view provides a foundation for future reporting and dashboard integration.

## Key Analytical Findings

### Global COVID-19 Overview

The country-level daily records contained approximately 150.57 million reported cases and 3.18 million reported deaths during the historical reporting period.

The aggregate reported case fatality ratio was approximately 2.11%.

This ratio describes reported deaths relative to reported cases and should not be interpreted as the infection fatality rate.

### Countries with the Highest Reported Death Counts

| Rank | Country | Maximum Reported Death Count |
|---:|---|---:|
| 1 | United States | 576,232 |
| 2 | Brazil | 403,781 |
| 3 | Mexico | 216,907 |
| 4 | India | 211,853 |
| 5 | United Kingdom | 127,775 |

**Analytical implication:** Absolute death counts highlight the scale of reported disease burden but should be interpreted alongside population size, reporting practices and demographic characteristics.

### Continental Death Count Analysis

| Continent | Aggregated Maximum Country Death Counts |
|---|---:|
| Europe | 1,016,750 |
| North America | 847,942 |
| South America | 672,415 |
| Asia | 520,286 |
| Africa | 121,784 |
| Oceania | 1,046 |

Europe recorded the highest aggregated death count using the country-level maximum approach.

These figures may differ from final cumulative totals where historical records have been revised.

### United Kingdom Analysis

As of 30 April 2021:

| Metric | Result |
|---|---:|
| Reported cumulative cases | 4,432,246 |
| Reported cumulative deaths | 127,775 |
| Reported case fatality ratio | 2.88% |
| Reported cases relative to population | 6.53% |

**Analytical implication:** Country-specific filtering enables focused reporting and comparison against wider geographical trends.

However, these figures do not independently establish the effectiveness of public health policies.

### Vaccination Activity

The vaccination analysis provides a framework for monitoring cumulative recorded vaccination doses over time.

Population-adjusted calculations enable comparisons between locations of different sizes, while reusable SQL views support further reporting.

Vaccination doses per 100 people may exceed 100 because individuals can receive multiple doses.

## Evidence-Based Recommendations

| Analytical Finding | Recommended Action |
|---|---|
| Significant geographical differences in reported deaths | Supplement absolute counts with population-adjusted mortality metrics |
| Different population sizes across countries | Use normalised indicators for more meaningful comparisons |
| Variation in reported case fatality ratios | Investigate differences in testing, reporting and population characteristics |
| Changing vaccination activity over time | Develop time-series dashboards to monitor vaccination progress |
| Multiple geographical reporting levels | Maintain consistent filtering to prevent aggregate double-counting |
| Repeated analytical calculations | Use reusable SQL views to standardise reporting outputs |

These recommendations focus on improving analytical reporting and interpretation rather than prescribing medical interventions.

## Data Quality and Analytical Controls

The project incorporates several techniques to improve analytical reliability:

- Numeric casting to prevent integer division.
- NULLIF to prevent division-by-zero errors.
- COALESCE to handle null cumulative vaccination calculations.
- Geographical filtering to reduce aggregate double-counting.
- Multi-column joins using location and reporting date.
- Explicit window function ordering.
- Consistent percentage rounding.
- Structured intermediate calculations using CTEs.

## Analytical Limitations

- The dataset is historical and ends on 30 April 2021.
- Reported COVID-19 cases may underestimate actual infections.
- Cumulative reported cases can include reinfections.
- Reporting standards and testing availability differ between countries.
- Missing vaccination records may cause cumulative recorded doses to understate actual vaccination activity.
- Vaccination doses are not equivalent to unique vaccinated individuals.
- Reported case fatality ratios are not equivalent to infection fatality rates.
- Maximum cumulative values may differ from final reported values following retrospective revisions.
- Observed relationships do not establish causation.

## Opportunities for Further Analysis

Potential extensions include:

- Population-adjusted mortality analysis.
- Daily and weekly case trend analysis.
- Seven-day rolling averages.
- Vaccination coverage using unique vaccinated individuals.
- Comparison of vaccination progress across countries.
- Time-lag analysis between reported cases and deaths.
- Demographic and socioeconomic analysis.
- Power BI dashboard integration.
- Automated reporting through database views.

## Repository Structure

| File | Description |
|---|---|
| [COVID_19_Data_Exploration.sql](COVID_19_Data_Exploration.sql) | Complete SQL exploratory analysis |
| [Database_Setup.sql](Database_Setup.sql) | PostgreSQL table creation and data import instructions |
| [CovidDeaths.xlsx.csv](CovidDeaths.xlsx.csv) | Historical cases, deaths and population dataset |
| [CovidVaccinations.csv](CovidVaccinations.csv) | Historical vaccination and demographic dataset |
| README.md | Project documentation and analytical findings |

## How to Reproduce the Analysis

1. Download the SQL scripts and CSV datasets.
2. Create a new PostgreSQL database.
3. Open and execute `Database_Setup.sql`.
4. Import `CovidDeaths.xlsx.csv` into the `CovidDeath` table.
5. Import `CovidVaccinations.csv` into the `CovidVac` table.
6. Ensure CSV headers are enabled and the date format is interpreted as day/month/year.
7. Open `COVID_19_Data_Exploration.sql`.
8. Execute the analytical queries.
9. Query `VaccinationProgressView` to access the reusable vaccination analysis.

## Validation Status

The SQL scripts have been reviewed for calculation accuracy, syntax and analytical consistency.

Headline findings were independently calculated from the supplied CSV datasets.

The revised SQL scripts and database setup have not yet been execution-tested together in PostgreSQL.

## Skills Demonstrated

### Technical Skills

- Relational database management
- SQL query development
- Data aggregation
- Relational joins
- Common table expressions
- Window functions
- Temporary tables
- Database views
- Numeric data transformations
- Null value handling
- Exploratory data analysis
- Time-series analysis

### Analytical Skills

- Data quality assessment
- Geographical performance comparisons
- KPI development
- Population-adjusted analysis
- Trend identification
- Analytical problem-solving
- Interpretation of quantitative findings
- Reproducible analytical documentation
- Critical evaluation of data limitations

## Conclusion

This project demonstrates how PostgreSQL can transform large historical datasets into structured, meaningful analytical outputs.

By combining relational queries, aggregate calculations, window functions and reusable database objects, the analysis provides a practical example of how SQL supports evidence-based reporting and decision-making.

The technical and analytical methods demonstrated are transferable to commercial analytics, financial reporting, management information, operational analysis and business intelligence.

## Data Source and Acknowledgements

The historical COVID-19 datasets originate from the Our World in Data COVID-19 data collection.

Original data source:
https://ourworldindata.org/coronavirus

The project was completed for educational purposes, SQL skills development and professional portfolio demonstration.

The analytical queries were subsequently reviewed and refined to improve calculation accuracy, analytical interpretation and reproducibility.
