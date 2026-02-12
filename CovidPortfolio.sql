SELECT * 
FROM PortofolioCovid..CovidDeaths
ORDER by 3,4

--SELECT * 
--FROM PortofolioCovid..CovidVaccination$
--ORDER by 3,4

-- Select Data that we are going to be using

Select Location, date, total_cases, new_cases,total_deaths, population
FROM PortofolioCovid..CovidDeaths
Order by 1,2


-- Total cases vs Total Deaths
Select Location, date, total_cases,total_deaths,
(total_deaths/NULLIF(total_cases,0))*100 as DeathPercentage
FROM PortofolioCovid..CovidDeaths
WHERE location like '%Indo%'
Order by 1,2


-- Total cases vs Population
--Shows what percentage of population got covid
Select Location, date,population, total_cases,
(total_deaths/population)*100 as DeathPercentage
FROM PortofolioCovid..CovidDeaths
WHERE location like '%Indo%'
AND continent is not null
Order by 1,2


-- Shows Countries with highest infection rate compared to population

Select Location,population,MAX(total_cases) as HighestInfectionCount,
(MAX(total_cases)/population)*100 as PercentagePopulationInfected
FROM PortofolioCovid..CovidDeaths
Group By Location, population
Order by PercentagePopulationInfected Desc


-- BREAK FOR EACH CONTINENT

Select continent,Max(Total_deaths) as TotalDeathCount
FROM PortofolioCovid..CovidDeaths
where continent is not null
Group By continent
Order by TotalDeathCount Desc




-- Showing Countries with highest Count Per Population

Select Location,Max(Total_deaths) as TotalDeathCount
FROM PortofolioCovid..CovidDeaths
WHERE continent is not null
Group By location
Order by TotalDeathCount Desc

--Showing continent with the highest death count per population
Select continent,Max(Total_deaths) as TotalDeathCount
FROM PortofolioCovid..CovidDeaths
where continent is not null
Group By continent
Order by TotalDeathCount Desc

-- GLOBAL NUMBERS
Select SUM(new_cases)as TotalCases,SUM(new_deaths) as TotalDeaths , SUM(new_deaths)/NULLIF(SUM(new_cases),0)*100 as DeathPercentage
--total_cases,total_deaths,(total_deaths/NULLIF(total_cases,0))*100 as DeathPercentage
FROM PortofolioCovid..CovidDeaths
where continent is not null
--Group by date
Order by 1,2


--Total Population VS Vaccinations

SELECT dea.continent, dea.location, dea.date,dea.population,vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as float)) OVER (Partition by dea.location Order by dea.location,
dea.date) as RollingPeopleVaccinated
FROM PortofolioCovid..CovidDeaths dea
JOIN PortofolioCovid..CovidVaccination vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null
ORDER By 1,2,3

--using CTE

with PopulationVsVac (Continent, Location, Date, Population,New_Vaccinations, RollingPeopleVaccinated)
as
(
SELECT dea.continent, dea.location, dea.date,dea.population,vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as float)) OVER (Partition by dea.location Order by dea.location,
dea.date) as RollingPeopleVaccinated
FROM PortofolioCovid..CovidDeaths dea
JOIN PortofolioCovid..CovidVaccination vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null
)
Select  *,(RollingPeopleVaccinated/Population)*100
From PopulationVsVac

--TEMP Table

DROP Table  If exists #PercentageNewVaccinated
CREATE Table #PercentageNewVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_Vaccinations numeric,
RollingPeopleVaccinated numeric
)


Insert INTO #PercentageNewVaccinated
SELECT dea.continent, dea.location, dea.date,dea.population,
    TRY_CONVERT(numeric(18,2), vac.new_vaccinations) AS new_vaccinations,
    SUM(TRY_CONVERT(numeric(18,2), vac.new_vaccinations)) 
        OVER (PARTITION BY dea.location 
              ORDER BY dea.date) AS RollingPeopleVaccinated
FROM PortofolioCovid..CovidDeaths dea
JOIN PortofolioCovid..CovidVaccination vac
	ON dea.location = vac.location
	AND dea.date = vac.date
--WHERE dea.continent is not null

Select  *,(RollingPeopleVaccinated/Population)*100
From #PercentageNewVaccinated


-- Creating View to Store Data for Later Visualizations

Create View PercentageNewVaccinated as
SELECT dea.continent, dea.location, dea.date,dea.population,vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as float)) OVER (Partition by dea.location Order by dea.location,
dea.date) as RollingPeopleVaccinated
FROM PortofolioCovid..CovidDeaths dea
JOIN PortofolioCovid..CovidVaccination vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null
--ORDER By 1,2,3


SELECT * 
FROM PercentageNewVaccinated