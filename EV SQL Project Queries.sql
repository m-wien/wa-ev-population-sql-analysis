-- ============================================================================
-- Washington State Electric Vehicle Population Analysis (SQLite)
-- Dataset: Electric Vehicle Population Data (data.wa.gov, ~304,258 records)
-- ============================================================================

-- Query 1: Average BEV electric range by model year
-- Cleaning note: Cast Electric Range from TEXT to INTEGER and exclude 0s
-- (Washington stopped requiring range reporting for most new models after 2020)
SELECT 
    "Model Year",
    COUNT(*) AS vehicle_count,
    ROUND(AVG(CAST("Electric Range" AS INTEGER)), 1) AS avg_bev_range
FROM ev_population
WHERE "Electric Vehicle Type" = 'Battery Electric Vehicle (BEV)'
  AND CAST("Electric Range" AS INTEGER) > 0
GROUP BY "Model Year"
ORDER BY "Model Year" ASC;


-- Query 2: Puget Sound county market share (King vs. Snohomish)
-- Compares Battery Electric (BEV) vs. Plug-in Hybrid (PHEV) share within each county
WITH county_counts AS (
    SELECT 
        County, 
        COUNT(*) AS total_vehicles,
        SUM(CASE WHEN "Electric Vehicle Type" = 'Battery Electric Vehicle (BEV)' THEN 1 ELSE 0 END) AS bev_count,
        SUM(CASE WHEN "Electric Vehicle Type" = 'Plug-in Hybrid Electric Vehicle (PHEV)' THEN 1 ELSE 0 END) AS phev_count
    FROM ev_population
    WHERE County IN ('Snohomish', 'King')
    GROUP BY County
)
SELECT 
    County,
    total_vehicles,
    bev_count,
    phev_count,
    ROUND(100.0 * bev_count / total_vehicles, 1) AS bev_pct,
    ROUND(100.0 * phev_count / total_vehicles, 1) AS phev_pct
FROM county_counts
ORDER BY total_vehicles DESC;


-- Query 3: Top 3 most popular EV models per Puget Sound county
-- Uses chained CTEs and RANK() partitioned by County
WITH model_counts AS (
    SELECT 
        County, 
        Make, 
        Model, 
        COUNT(*) AS total_vehicles
    FROM ev_population
    WHERE County IN ('Snohomish', 'King', 'Pierce')
    GROUP BY County, Make, Model
),
ranked_models AS (
    SELECT 
        County, 
        Make, 
        Model, 
        total_vehicles,
        RANK() OVER (
            PARTITION BY County
            ORDER BY total_vehicles DESC
        ) AS county_rank
    FROM model_counts
)
SELECT 
    County,
    county_rank,
    Make,
    Model,
    total_vehicles
FROM ranked_models
WHERE county_rank <= 3
ORDER BY County ASC, county_rank ASC;


-- Query 4: Year-over-year EV adoption growth (2008-2026)
-- Excludes pre-2008 legacy compliance EVs and incomplete 2027 model-year data
WITH yearly_ev AS (
    SELECT
        CAST("Model Year" AS INTEGER) AS model_year, 
        COUNT(*) AS yearly_count
    FROM ev_population
    WHERE CAST("Model Year" AS INTEGER) BETWEEN 2008 AND 2026
    GROUP BY model_year
)
SELECT 
    model_year, 
    yearly_count,
    LAG(yearly_count) OVER (ORDER BY model_year) AS prev_year_count,
    yearly_count - LAG(yearly_count) OVER (ORDER BY model_year) AS yoy_change
FROM yearly_ev
ORDER BY model_year ASC;


-- Query 5: Above-average electric range BEV models
-- Benchmarks each Make and Model against the statewide BEV average using HAVING
WITH statewide_range_avg AS (
    SELECT AVG(CAST("Electric Range" AS INTEGER)) AS overall_avg_range
    FROM ev_population
    WHERE "Electric Vehicle Type" = 'Battery Electric Vehicle (BEV)'
      AND CAST("Electric Range" AS INTEGER) > 0
)
SELECT 
    Make, 
    Model, 
    COUNT(*) AS vehicle_count,
    ROUND(AVG(CAST("Electric Range" AS INTEGER)), 1) AS avg_model_range
FROM ev_population
WHERE "Electric Vehicle Type" = 'Battery Electric Vehicle (BEV)'
  AND CAST("Electric Range" AS INTEGER) > 0
GROUP BY Make, Model
HAVING AVG(CAST("Electric Range" AS INTEGER)) > (SELECT overall_avg_range FROM statewide_range_avg)
ORDER BY avg_model_range DESC;