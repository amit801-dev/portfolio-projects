select *
from portfolio_project.coviddeaths
order by 3,4

--select *
--from portfolio_project.covidvaccinations
--order by 3,4
SELECT location,
       date,
       total_cases,
       new_cases,
       total_deaths,
       population
FROM portfolio_project.coviddeaths
ORDER BY 1,2;
-- looking at total case vs total deaths
-- shows likehood of dying if you contract covid in your contry
SELECT location,
       date,
       total_cases,
       total_deaths,(total_deaths/total_cases)* 100 as  deathpercentage
FROM portfolio_project.coviddeaths
where location like "%india%"
order by 1,2
-- looking at total cases vs population

SELECT location,
       date,
       total_cases,
       total_deaths,
       population,(total_cases / population)* 100
FROM portfolio_project.coviddeaths
where location like "%states%"
ORDER BY 1,2;

-- looking at country with highest infection rate compared to population

SELECT location,
       population,
       MAX(total_cases) AS `Highest Infection Count`,
       MAX((total_cases / population)) * 100 AS `Percentage Population Infected`
FROM portfolio_project.coviddeaths
GROUP BY location, population
ORDER BY `Percentage Population Infected` DESC;

-- showing countries with highest  death count per population

SELECT location,
       population,
       MAX(CAST(total_deaths AS UNSIGNED)) AS TotalDeathCount
FROM portfolio_project.coviddeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY TotalDeathCount DESC;

-- let's break things down by continent
-- showing  contintents with the highest death count per population

SELECT continent,
       MAX(CAST(total_deaths AS UNSIGNED)) AS TotalDeathCount
FROM portfolio_project.coviddeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;





---- Global numbers

SELECT
    date,
    SUM(new_cases) AS total_cases,
    SUM(new_deaths) AS total_deaths,
    SUM(new_deaths) / SUM(new_cases) * 100 AS DeathPercentage
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY date;


SELECT *
FROM portfolio_project.coviddeaths dea
JOIN portfolio_project.covidvaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date;
    
    
    
    --- looking at total   population vs vaccinations
    SELECT
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(vac.new_vaccinations)
        OVER (
            PARTITION BY dea.location
            ORDER BY dea.location, dea.date
        ) AS RollingPeopleVaccinated
FROM portfolio_project.coviddeaths dea
JOIN portfolio_project.covidvaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL; 


--- use cte
WITH PopvsVac AS
(
    SELECT
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,
        SUM(CAST(vac.new_vaccinations AS SIGNED))
            OVER (
                PARTITION BY dea.location
                ORDER BY dea.location, dea.date
            ) AS RollingPeopleVaccinated
    FROM portfolio_project.coviddeaths dea
    JOIN portfolio_project.covidvaccinations vac
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)

SELECT *,
       (RollingPeopleVaccinated / population) * 100 AS PercentVaccinated
FROM PopvsVac;


--temp table

CREATE TEMPORARY TABLE PercentPopulationVaccinated
(
    Continent VARCHAR(255),
    Location VARCHAR(255),
    Date DATETIME,
    Population NUMERIC,
    New_Vaccinations NUMERIC,
    RollingPeopleVaccinated NUMERIC
);









CREATE TABLE PercentPopulationVaccinated (
    continent VARCHAR(255),
    location VARCHAR(255),
    date DATE,
    population BIGINT,
    new_vaccinations BIGINT,
    RollingPeopleVaccinated BIGINT
);


DROP TEMPORARY TABLE IF EXISTS PercentPopulationVaccinated;

CREATE TEMPORARY TABLE PercentPopulationVaccinated (
    continent VARCHAR(255),
    location VARCHAR(255),
    date DATE,
    population BIGINT,
    new_vaccinations BIGINT,
    RollingPeopleVaccinated BIGINT
);

INSERT INTO PercentPopulationVaccinated
SELECT
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CAST(vac.new_vaccinations AS SIGNED))
        OVER (
            PARTITION BY dea.location
            ORDER BY dea.date
        ) AS RollingPeopleVaccinated
FROM portfolio_project.coviddeaths dea
JOIN portfolio_project.covidvaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT *
FROM portfolio_project.covidvaccinations
WHERE new_vaccinations = ''; 
INSERT INTO PercentPopulationVaccinated
SELECT
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(
        CAST(NULLIF(vac.new_vaccinations, '') AS SIGNED)
    ) OVER (
        PARTITION BY dea.location
        ORDER BY dea.date
    ) AS RollingPeopleVaccinated
FROM portfolio_project.coviddeaths dea
JOIN portfolio_project.covidvaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;


INSERT INTO PercentPopulationVaccinated
SELECT
    dea.continent,
    dea.location,
    STR_TO_DATE(dea.date, '%d-%m-%Y'),
    dea.population,
    vac.new_vaccinations,
    SUM(
        CAST(NULLIF(vac.new_vaccinations, '') AS SIGNED)
    ) OVER (
        PARTITION BY dea.location
        ORDER BY STR_TO_DATE(dea.date, '%d-%m-%Y')
    ) AS RollingPeopleVaccinated
FROM portfolio_project.coviddeaths dea
JOIN portfolio_project.covidvaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

DESCRIBE PercentPopulationVaccinated;
SELECT date
FROM portfolio_project.coviddeaths
LIMIT 5;