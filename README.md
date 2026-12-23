# wa-ev-population-sql-analysis
Exploratory SQL analysis of 304,000+ registered electric vehicles in Washington State using Letos.

Project Overview

An exploratory SQL analysis of over 304,000 registered electric vehicles in Washington State using public data from the Washington State Department of Licensing (data.wa.gov). The project examines regional adoption patterns across the Puget Sound tri-county area (King, Snohomish, and Pierce counties), year-over-year fleet growth, and battery range progression across vehicle makes and models.
• Tools Used: SQLite, SQLiteStudio
• Dataset: Electric Vehicle Population Data (data.wa.gov) (~304,258 records)
• Key SQL Concepts: Common Table Expressions (CTEs), Chained CTEs, Window Functions (RANK(), LAG()), Conditional Aggregation (CASE WHEN), Type Casting (CAST), HAVING, and Scalar Subqueries

Data Cleaning & Quality Checks

Before running analytical queries, the raw CSV dataset was audited for schema and reporting anomalies:
• Header & Schema Verification: Verified proper header mapping during CSV ingestion and used explicit CAST(... AS INTEGER) conversions on numeric text columns ("Model Year", "Electric Range") to prevent lexicographical sorting errors.
• Unreported Range Filtering (Electric Range = 0): Washington State stopped requiring automakers to report electric range values for most newly certified models after 2020, populating missing fields with 0. Queries evaluating driving range explicitly filter CAST("Electric Range" AS INTEGER) > 0 and isolate Battery Electric Vehicles (BEVs) from Plug-in Hybrids (PHEVs) to avoid downward bias.
• Timeline Scoping (2008–2026): Year-over-year adoption queries exclude pre-2008 legacy compliance/collector vehicles and incomplete early-release 2027 model-year registrations to ensure accurate annual comparisons.

Analytical Questions & SQL Techniques

1. BEV Electric Range Progression by Model Year
	• Question: How has average Battery Electric Vehicle (BEV) driving range improved across model years when excluding unreported 0 values?
	• Techniques: CAST, AVG(), ROUND(), WHERE filtering, GROUP BY
2. Puget Sound County Market Share (King vs. Snohomish)
	• Question: How does the split between Battery Electric Vehicles (BEVs) and Plug-in Hybrids (PHEVs) compare between King and Snohomish counties?
	• Techniques: CTE (WITH), conditional aggregation (SUM(CASE WHEN ...)), floating-point percentage calculation
3. Top 3 Most Popular EV Models by County
	• Question: Which three EV makes and models lead registrations across King, Snohomish, and Pierce counties?
	• Techniques: Chained CTEs, RANK() OVER (PARTITION BY County ORDER BY total_vehicles DESC)
4. Year-over-Year EV Adoption Growth (2008–2026)
	• Question: How has annual EV registration volume grown year-over-year since modern mass-market EVs launched?
	• Techniques: CTE, LAG() OVER (ORDER BY model_year) for prior-year comparison and net unit change
5. Above-Average Range EV Models
	• Question: Which specific Make and Model combinations exceed the statewide average electric range across all BEVs?
	• Techniques: Scalar CTE benchmark, GROUP BY, HAVING with scalar subquery

Key Takeaways

• High Regional Brand Concentration: The top three EV models are identical across King, Snohomish, and Pierce counties, highlighting strong regional market concentration regardless of county population size.
• Data Hygiene Drives Accurate Trends: Filtering out post-2020 unreported zeros (Electric Range = 0) and separating PHEVs from BEVs reveals a consistent upward trajectory in battery range that raw averages otherwise obscure.
