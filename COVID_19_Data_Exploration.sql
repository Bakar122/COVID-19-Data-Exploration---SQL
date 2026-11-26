--Data shown

SELECT  *
From CovidDeath
WHERE continent IS NOT NULL;

-- Looking at total cases vs total deaths:

SELECT location, date, total_cases, total_deaths,
ROUND(total_deaths::NUMERIC / NULLIF(total_cases, 0) * 100, 2) AS Death_percentage
FROM CovidDeath
ORDER BY Death_percentage DESC NULLS LAST, location, date;

-- Looking at total cases vs total deaths in the UK:

SELECT location, date, total_cases, total_deaths,
ROUND(total_deaths::NUMERIC / NULLIF(total_cases, 0) * 100, 2) AS Death_percentage
FROM CovidDeath
WHERE location = 'United Kingdom'
ORDER BY Death_percentage DESC NULLS LAST, location, date;

-- Total Cases vs Population
-- -- Shows reported COVID-19 cases as a percentage of the population

SELECT location, date, total_cases,
ROUND(total_cases::NUMERIC / NULLIF(population, 0) * 100, 2) AS PercentPopulationInfected
FROM CovidDeath
WHERE continent IS NOT NULL
ORDER BY PercentPopulationInfected DESC NULLS LAST;

-- Countries with Highest Infection Rate compared to Population

SELECT location, population,
MAX(total_cases) AS HighestInfectionCount,
ROUND(MAX(total_cases::NUMERIC / NULLIF(population, 0)) * 100, 2) AS PercentPopulationInfected
FROM CovidDeath
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC NULLS LAST;

-- Countries with Highest Total Death Count

SELECT location,
MAX(total_deaths) AS TotalDeathCount
FROM CovidDeath
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC NULLS LAST;

-- BREAKING THINGS DOWN BY CONTINENT
-- Showing contintents with the highest death count per population

WITH CountryDeaths AS (
SELECT continent, location,
MAX(total_deaths) AS TotalDeathCount
FROM CovidDeath
WHERE continent IS NOT NULL
GROUP BY continent, location
)

SELECT continent,
SUM(TotalDeathCount) AS TotalDeathCount
FROM CountryDeaths
GROUP BY continent
ORDER BY TotalDeathCount DESC NULLS LAST;

-- GLOBAL NUMBERS

SELECT
SUM(new_cases) AS TotalCases,
SUM(new_deaths) AS TotalDeaths,
ROUND(SUM(new_deaths)::NUMERIC/NULLIF(SUM(new_cases), 0) * 100, 2) AS DeathPercentage
FROM CovidDeath
WHERE continent IS NOT NULL;

-- Total Population vs Vaccinations
-- Shows Percentage Population that has recieved at least one Covid Vaccine

SELECT
    deaths.continent,
    deaths.location,
    deaths.date,
    deaths.population,
    vac.new_vaccinations,

    COALESCE(
        SUM(vac.new_vaccinations) OVER (
            PARTITION BY deaths.location
            ORDER BY deaths.date
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ), 0
    ) AS RollingVaccinationDoses,

    ROUND(
        COALESCE(
            SUM(vac.new_vaccinations) OVER (
                PARTITION BY deaths.location
                ORDER BY deaths.date
                ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
            ), 0
        )::NUMERIC / NULLIF(deaths.population, 0) * 100, 2
    ) AS DosesPer100People

FROM CovidDeath AS deaths
INNER JOIN CovidVac AS vac
    ON deaths.location = vac.location
    AND deaths.date = vac.date
WHERE deaths.continent IS NOT NULL
ORDER BY deaths.location, deaths.date;

-- Using CTE to perform Calculation on Partition By in previous query

WITH PopvsVac AS (
    SELECT
        deaths.continent,
        deaths.location,
        deaths.date,
        deaths.population,
        vac.new_vaccinations,

        COALESCE(
            SUM(vac.new_vaccinations) OVER (
                PARTITION BY deaths.location
                ORDER BY deaths.date
                ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
            ), 0
        ) AS RollingVaccinationDoses

    FROM CovidDeath AS deaths
    INNER JOIN CovidVac AS vac
        ON deaths.location = vac.location
        AND deaths.date = vac.date
    WHERE deaths.continent IS NOT NULL
)

SELECT *,
    ROUND(
        RollingVaccinationDoses::NUMERIC /
        NULLIF(population, 0) * 100, 2
    ) AS DosesPer100People
FROM PopvsVac
ORDER BY location, date;

-- Using Temp Table to perform Calculation on Partition By in previous query

DROP TABLE IF EXISTS pg_temp.VaccinationProgress;

CREATE TEMP TABLE VaccinationProgress (
    Continent VARCHAR(255),
    Location VARCHAR(255),
    Date DATE,
    Population NUMERIC,
    New_vaccinations NUMERIC,
    RollingVaccinationDoses NUMERIC
);

INSERT INTO VaccinationProgress

SELECT
    deaths.continent,
    deaths.location,
    deaths.date,
    deaths.population,
    vac.new_vaccinations,

    COALESCE(
        SUM(vac.new_vaccinations) OVER (
            PARTITION BY deaths.location
            ORDER BY deaths.date
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ), 0
    ) AS RollingVaccinationDoses

FROM CovidDeath AS deaths
INNER JOIN CovidVac AS vac
    ON deaths.location = vac.location
    AND deaths.date = vac.date
WHERE deaths.continent IS NOT NULL;

SELECT *,
    ROUND(
        RollingVaccinationDoses::NUMERIC /
        NULLIF(Population, 0) * 100, 2
    ) AS DosesPer100People
FROM VaccinationProgress
ORDER BY location, date;

-- Creating View to store data for later visualizations

CREATE OR REPLACE VIEW VaccinationProgressView AS

WITH PopvsVac AS (
    SELECT
        deaths.continent,
        deaths.location,
        deaths.date,
        deaths.population,
        vac.new_vaccinations,

        COALESCE(
            SUM(vac.new_vaccinations) OVER (
                PARTITION BY deaths.location
                ORDER BY deaths.date
                ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
            ), 0
        ) AS RollingVaccinationDoses

    FROM CovidDeath AS deaths
    INNER JOIN CovidVac AS vac
        ON deaths.location = vac.location
        AND deaths.date = vac.date
    WHERE deaths.continent IS NOT NULL
)

SELECT *,
    ROUND(
        RollingVaccinationDoses::NUMERIC /
        NULLIF(population, 0) * 100, 2
    ) AS DosesPer100People
FROM PopvsVac;

-- View the results

SELECT *
FROM VaccinationProgressView
ORDER BY location, date;
