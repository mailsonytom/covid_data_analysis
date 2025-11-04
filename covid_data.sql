-- Select all data from covid deaths

SELECT * FROM coviddeaths;

-- Select all data from covid vaccinations
 
SELECT * FROM covidvaccinations;

-- Select custom columns from coviddeaths

SELECT 
	location, date, total_cases, new_cases, total_deaths, population 
FROM coviddeaths 
ORDER BY 1, 2;
    
--  Total cases vs Total Deaths

SELECT 
	location, date, total_cases, new_cases, total_deaths, 
	(total_deaths/total_cases) * 100  AS DeathPercentage
FROM 
	coviddeaths 
ORDER BY 1, 2;
    
-- Total cases VS Population 
    
SELECT 
	location, date, total_cases, new_cases, population, 
	(total_deaths/population) * 100  AS PercentPopulationInfected
FROM 
	coviddeaths 
ORDER BY 1, 2;    
    
-- Looking at countries with Highest Infection rate compared to Population\

SELECT
	location, population, MAX(total_cases) AS HighestInfectionCount, 
    MAX((total_cases/population)) *100 AS PercentPopulationInfected
FROM 
	coviddeaths
GROUP BY
	location, population
ORDER BY 
	PercentPopulationInfected DESC;
    
-- Showing countries with Highest Death Count Per Population

SELECT
  location,
  MAX(CAST(REPLACE(TRIM(Total_deaths), ',', '') AS UNSIGNED)) AS TotalDeathCount
FROM coviddeaths
WHERE TRIM(Total_deaths) <> ''
GROUP BY location
ORDER BY TotalDeathCount DESC;

-- By Continent

SELECT
  continent,
  MAX(CAST(REPLACE(TRIM(Total_deaths), ',', '') AS UNSIGNED)) AS TotalDeathCount
FROM coviddeaths
WHERE TRIM(Total_deaths) <> ''
GROUP BY continent
ORDER BY TotalDeathCount DESC;

-- Find the population who are vaccinated

SELECT
	dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
FROM coviddeaths dea
JOIN covidvaccinations vac
ON 
	dea.location = vac.location AND dea.date = vac.date;

-- Rolling people vaccinated 

SELECT 
	dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
	SUM(CAST(vac.new_vaccinations AS UNSIGNED)) 
	OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM coviddeaths dea
JOIN covidvaccinations vac
ON 
	dea.location = vac.location AND dea.date = vac.date;
    
-- Using CTE

WITH PopVsVac 
	(continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
AS (
		SELECT 
			dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
			SUM(CAST(vac.new_vaccinations AS UNSIGNED)) 
			OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
		FROM coviddeaths dea
		JOIN covidvaccinations vac
		ON 
			dea.location = vac.location AND dea.date = vac.date
    )
    
SELECT 
	*, (RollingPeopleVaccinated/population) * 100 
    AS vaccinated_percentage
    FROM PopVsVac; 
    
--  TEMP Table

DROP TABLE IF EXISTS PercentPopulationVaccinated;

CREATE TEMPORARY TABLE PercentPopulationVaccinated (
    continent VARCHAR(255),
    location VARCHAR(255),
    date DATETIME,
    population DECIMAL(18,2),
    new_vaccination DECIMAL(18,2),
    RollingPeopleVaccinated DECIMAL(18,2)
);

INSERT INTO PercentPopulationVaccinated
	SELECT 
		dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
		SUM(CAST(vac.new_vaccinations AS UNSIGNED)) 
		OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
	FROM coviddeaths dea
	JOIN covidvaccinations vac
	ON 
		dea.location = vac.location AND dea.date = vac.date;
        
SELECT 
	*, (RollingPeopleVaccinated/population) * 100 
    AS vaccinated_percentage
    FROM PercentPopulationVaccinated; 
    
-- Create view to store data for later visualizations

CREATE VIEW PercentPopulationVaccinated AS
	SELECT 
		dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
		SUM(CAST(vac.new_vaccinations AS UNSIGNED)) 
		OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
	FROM coviddeaths dea
	JOIN covidvaccinations vac
	ON 
		dea.location = vac.location AND dea.date = vac.date;
        
SELECT * FROM PercentPopulationVaccinated;

