CREATE DATABASE BirdSpecies_Labmentix;
USE BirdSpecies_Labmentix;

/*1. Species Diversity & Habitat Analysis
Comparing the two distinct ecosystems (Forests vs Grasslands).*/

-- 1.Calculate Species Richness (Diversity) per Habitat Type
SELECT 
    Habitat_Type, 
    COUNT(DISTINCT Scientific_Name) AS Unique_Species_Count,
    COUNT(*) AS Total_Observations
FROM Cleaned_Bird_Data
GROUP BY Habitat_Type;

-- 2.Identify Top 5 most frequent species in each Habitat
WITH SpeciesRank AS (
    SELECT 
        Habitat_Type, 
        Common_Name, 
        COUNT(*) AS Observation_Count,
        RANK() OVER (PARTITION BY Habitat_Type ORDER BY COUNT(*) DESC) as Rank
    FROM Cleaned_Bird_Data
    GROUP BY Habitat_Type, Common_Name
)
SELECT * FROM SpeciesRank WHERE Rank <= 5;

/*2. Conservation & Policy Support
This supports business use case for Wildlife Conservation and Policy Support by identifying at-risk species.*/

-- 3.Count of At-Risk Species (PIF Watchlist) per Administrative Unit
-- Useful for identifying "Conservation Hotspots"
SELECT 
    Admin_Unit_Code, 
    COUNT(*) AS At_Risk_Observations,
    COUNT(DISTINCT Scientific_Name) AS Unique_At_Risk_Species
FROM Cleaned_Bird_Data
WHERE PIF_Watchlist_Status = 1 -- Assuming bit 1 is True
GROUP BY Admin_Unit_Code
ORDER BY At_Risk_Observations DESC;

--4. List species that are both on the PIF Watchlist and have Regional Stewardship Status
SELECT DISTINCT 
    Common_Name, 
    Scientific_Name, 
    AOU_Code
FROM Cleaned_Bird_Data
WHERE PIF_Watchlist_Status = 1 AND Regional_Stewardship_Status = 1;


/* 3. Temporal & Behavior Analysis
Used to identify the best times for Eco-Tourism or to understand the "Dawn Chorus" effect. */

--5. Monthly Activity Trends (Seasonality)
SELECT 
    Month, 
    COUNT(*) AS Observation_Count
FROM Cleaned_Bird_Data
GROUP BY Month
ORDER BY Month;

-- 6.Behavior: Percentage of Flyovers vs. Stationary observations
-- High flyover rates might indicate transit corridors rather than nesting habitats
SELECT 
    Habitat_Type,
    CAST(SUM(CASE WHEN Flyover_Observed = 1 THEN 1 ELSE 0 END) AS FLOAT) / COUNT(*) * 100 AS Flyover_Percentage
FROM Cleaned_Bird_Data
GROUP BY Habitat_Type;


/* 4. Environmental & Disturbance Impact
Directly addresses how climate and human-related noise affect data quality and bird presence.*/

--7. Average Temperature and Humidity during peak observations
SELECT 
    Common_Name, 
    AVG(Temperature) AS Avg_Temp, 
    AVG(Humidity) AS Avg_Humidity,
    COUNT(*) as Obs_Count
FROM Cleaned_Bird_Data
GROUP BY Common_Name
HAVING COUNT(*) > 100
ORDER BY Avg_Temp DESC;

-- 8.Impact of Disturbance on Observation Counts
-- Helps determine if noise drives birds away or makes them harder to detect
SELECT 
    Disturbance, 
    COUNT(*) AS Total_Observations,
    AVG(CAST(Initial_Three_Min_Cnt AS FLOAT)) AS Avg_Detection_Rate_First_3Min
FROM Cleaned_Bird_Data
GROUP BY Disturbance
ORDER BY Total_Observations DESC;



/*5. Observer Consistency (Data Integrity)
To check for Observer Bias as mentioned in your approach.*/

--9. Check if specific observers are identifying significantly more 'At-Risk' species
SELECT 
    Observer, 
    COUNT(*) AS Total_Obs,
    SUM(CASE WHEN PIF_Watchlist_Status = 1 THEN 1 ELSE 0 END) AS At_Risk_Obs,
    (CAST(SUM(CASE WHEN PIF_Watchlist_Status = 1 THEN 1 ELSE 0 END) AS FLOAT) / COUNT(*)) * 100 AS Percent_At_Risk
FROM Cleaned_Bird_Data
GROUP BY Observer
HAVING COUNT(*) > 50
ORDER BY Percent_At_Risk DESC;


/*6. Spatial Diversity & Site Analysis
This addresses Eco-Tourism and Land Management use cases by identifying exactly which sites are "Biodiversity Hotspots."*/

-- 10: Identify Biodiversity Hotspots (Sites with the most unique species)
-- High-priority for Eco-Tourism development
SELECT TOP 10
    Site_Name, 
    Admin_Unit_Code,
    Habitat_Type,
    COUNT(DISTINCT Scientific_Name) AS Unique_Species_Count
FROM Cleaned_Bird_Data
GROUP BY Site_Name, Admin_Unit_Code, Habitat_Type
ORDER BY Unique_Species_Count DESC;

-- 11: Plot-Level Comparison (Which specific plots attract "At-Risk" birds?)
-- Critical for targeted Habitat Restoration
SELECT TOP 10
    Plot_Name, 
    Habitat_Type,
    COUNT(*) AS At_Risk_Count
FROM Cleaned_Bird_Data
WHERE PIF_Watchlist_Status = 1
GROUP BY Plot_Name, Habitat_Type
ORDER BY At_Risk_Count DESC;


/*7. Advanced Behavioral Insights
This uses the Distance and ID_Method columns to understand how birds interact with the environment.*/

--12: Distance Distribution by Habitat
-- Do birds stay further away in Grasslands vs Forests? (Impacts detectability)
SELECT 
    Habitat_Type, 
    Distance, 
    COUNT(*) AS Observation_Frequency
FROM Cleaned_Bird_Data
GROUP BY Habitat_Type, Distance
ORDER BY Habitat_Type, Observation_Frequency DESC;

--13: Correlation between ID Method and Sex Identification
-- Shows if visual confirmation is necessary to determine bird sex
SELECT 
    ID_Method, 
    Sex, 
    COUNT(*) AS Count
FROM Cleaned_Bird_Data
WHERE Sex IN ('Male', 'Female')
GROUP BY ID_Method, Sex
ORDER BY ID_Method, Count DESC;


/*8. Operational & Reliability Metrics
These queries help validate the Biodiversity Monitoring use case by checking for observation consistency.*/

--14: Impact of Repeated Visits on Species Discovery
-- Does visiting a site multiple times actually reveal more new species?
SELECT 
    Visit, 
    COUNT(DISTINCT Scientific_Name) AS Species_Discovered
FROM Cleaned_Bird_Data
GROUP BY Visit
ORDER BY Visit ASC;

--15: Environmental Activity Window (Temp & Sky Condition)
-- Best conditions for high-volume data collection
SELECT TOP 5
    Sky, 
    CAST(Temperature AS INT) AS Temp_Bucket, -- Rounding temp for grouping
    COUNT(*) AS Total_Observations
FROM Cleaned_Bird_Data
GROUP BY Sky, CAST(Temperature AS INT)
ORDER BY Total_Observations DESC;