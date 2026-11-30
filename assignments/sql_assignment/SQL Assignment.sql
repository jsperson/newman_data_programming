-- Question 1
-- Write a SQL query that selects all rows from "city" where the country code is "USA" and the district (state) is Illinois. Select only Name, CountryCode, District, and Population.

SELECT c.Name, c.CountryCode, c.District, c.Population
FROM world.dbo.city c
WHERE c.CountryCode = 'USA' AND c.District = 'Illinois'
ORDER BY c.Population DESC;

-- Question 2
-- Write a SQL query that selects all rows from "city" where the country code is "JPN." Select only Name, CountryCode, District, and Population. Only select the cities where the population is less than 93,000.

SELECT c.Name, c.CountryCode, c.District, c.Population
FROM world.dbo.city c
WHERE c.CountryCode = 'JPN'
	AND c.Population < 93000;

-- Question 3
-- Write a SQL query that selects all rows from "country" where the year of indepencence is between 1900 and 1920. Select only Name, Continent, Region, IndepYear, and LocalName.

SELECT c.Name, c.Continent, c.Region, c.IndepYear, c.LocalName
FROM world.dbo.country c
WHERE c.IndepYear BETWEEN 1900 AND 1920;

-- Question 4
-- Write a SQL query that selects all rows from "country" where the population is greater than 10,000,000 and the GNP is greater than 900,000. Select only Name, Continent, Region, Population, GNP, and LocalName.

SELECT c.Name, c.Continent, c.Region, c.Population, c.GNP, c.LocalName
FROM world.dbo.country c
WHERE c.Population > 10000000 AND c.GNP > 900000;

-- Question 5
-- Write a SQL query that selects all rows from "country" where the country name ends in "-land". Select only Name, Continent, Region, Population, GNP, and LocalName. Order the results ascending by population.

SELECT c.Name, c.Continent, c.Region, c.Population, c.GNP, c.LocalName
FROM world.dbo.country c
WHERE c.Name LIKE '%land'
ORDER BY c.Population ASC;

-- Question 6
-- Write a SQL query that selects all rows from "country" where the country name starts with "United". Select only Name, Continent, Region, Population, GNP, and LocalName. Order results descending by GNP.

SELECT c.Name, c.Continent, c.Region, c.Population, c.GNP, c.LocalName
FROM world.dbo.country c
WHERE c.Name LIKE 'United%'
ORDER BY c.GNP DESC;

-- Question 7
-- Write a SQL query that retuns the top 5 most populous cities in India

SELECT TOP 5 *
FROM world.dbo.city c
WHERE c.CountryCode = 'IND'
ORDER BY c.Population DESC;

-- Question 8
-- Write a SQL query that returns all distinct regions in North America.

SELECT DISTINCT c.Region
FROM world.dbo.country c
WHERE c.Continent = 'North America';

-- Question 9
-- Write a SQL query that returns the count of cities in Canada and uses an alias of TotalCities

SELECT COUNT(*) AS TotalCities
FROM world.dbo.city c
WHERE c.CountryCode = 'CAN';

-- Question 10
-- Write a SQL query that returns the life expecancy of European countries from greatest life expectancy to least.

SELECT c.Name, c.LifeExpectancy
FROM world.dbo.country c
WHERE c.Continent = 'Europe'
ORDER BY c.LifeExpectancy DESC;
