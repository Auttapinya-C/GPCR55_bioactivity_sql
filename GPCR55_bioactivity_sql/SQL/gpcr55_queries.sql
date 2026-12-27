-- GPCR55 Bioactivity SQL project 

-- Q1: Overview of data with first 10 record
SELECT *
FROM gpcr55_raw
LIMIT 10

-- Q2: Select specified column: id of molecule in ChemBL dataset, standard type, standard value, standard units
SELECT "Molecule ChEMBL ID", "Standard Type", "Standard Value", "Standard Units"
FROM gpcr55_raw

-- Q3: Number of records
SELECT count(*) as total_records
FROM gpcr55_raw

-- Q4: Unique bioactivity
SELECT DISTINCT "Molecule ChEMBL ID"
FROM gpcr55_raw

-- Q5: Select only IC50
SELECT *
FROM gpcr55_raw
WHERE "Standard Type" = 'IC50'

-- Q6: Count records of each standard type and show the largest first
SELECT "Standard Type", count(*) as count
FROM gpcr55_raw
GROUP BY "Standard Type"
ORDER BY count DESC

-- Q7: Count records of each standard units in different standard type
SELECT "Standard Type", "Standard Units", count(*) as count
FROM gpcr55_raw
GROUP BY "Standard Units", "Standard Type"

-- Q8: Show the null records in stabdard_value
SELECT "Standard Value", count(*) as count
FROM gpcr55_raw
WHERE "Standard Value" IS NULL

-- Q9: Identify the molecule that has more than 1 record
SELECT "Molecule ChEMBL ID", count(*) as count
FROM gpcr55_raw
WHERE "Standard Type" = 'IC50'
  AND "Standard Units" = 'nM'
  AND "Standard Value" IS NOT NULL
GROUP BY "Molecule ChEMBL ID"
HAVING count > 1

-- Q10: Minimum, maximum, and average of IC50 standard value but only with standard units (nM)
SELECT min("Standard Value") as min_value, 
            max("Standard Value") as max_value, 
            avg("Standard Value") as avg_value
FROM gpcr55_raw
WHERE "Standard Type" = 'IC50' AND "Standard Units" = 'nM'

-- Q11: Select only IC50, standard unit is nM, and non-null standrad value
SELECT *
FROM gpcr55_raw
WHERE "Standard Type" = 'IC50' AND "Standard Units" = 'nM' AND "Standard Value" IS NOT NULL

-- Q12: Create new column name 'activity_category' to classify the row by standard_value
SELECT "Molecule ChEMBL ID", 
	CASE when "Standard Value" < 100 THEN 'High potency'
            	when "Standard Value" >= 100 and "Standard Value" <= 1000 THEN 'Moderate potency'
	ELSE 'Low potency' END as activity_category
FROM gpcr55_raw
WHERE "Standard Type" = 'IC50' AND "Standard Units" = 'nM' AND "Standard Value" IS not null

-- Q13: Count only unique compound
SELECT Count(DISTINCT "Molecule ChEMBL ID") as count_unique_compound
FROM gpcr55_raw
WHERE "Standard Type" = 'IC50' AND "Standard Units" = 'nM' AND "Standard Value" IS not null

-- Q14: Compare the records before and after filtering
SELECT 
    (SELECT Count(DISTINCT "Molecule ChEMBL ID") FROM gpcr55_raw) as total_unique_compounds,
    Count(DISTINCT "Molecule ChEMBL ID") as filtered_unique_compounds
FROM gpcr55_raw
WHERE "Standard Type" = 'IC50' AND "Standard Units" = 'nM' AND "Standard Value" IS NOT NULL

-- Q15: Create new table 'gpcr55_ic50_cleaned_nm' containing only IC50 bioactivity, nM unit, non-null standard value, and selecting the maximum standard value for each unique molecule ID
CREATE TABLE gpcr55_ic50_cleaned_nm AS
SELECT
    "Molecule ChEMBL ID",
    "Standard Type",
    "Standard Units",
    MAX("Standard Value") as "Standard Value"
FROM gpcr55_raw
WHERE "Standard Type" = 'IC50'
  AND "Standard Units" = 'nM'
  AND "Standard Value" IS NOT NULL
GROUP BY "Molecule ChEMBL ID"

-- Verification: new table keep only one row for one compound
# Try to access the CHEMBL1310336 which has many records in raw data
--- gpcr55_raw table---
SELECT "Molecule ChEMBL ID", "Standard Type", "Standard Units", "Standard Value"
FROM gpcr55_raw 
WHERE "Molecule ChEMBL ID" = 'CHEMBL1310336'

--- gpcr55_ic50_cleaned_nm table ---
SELECT * 
FROM gpcr55_ic50_cleaned_nm 
WHERE "Molecule ChEMBL ID" = 'CHEMBL1310336'

# Identify whether each compound that has more than one rows
SELECT "Molecule ChEMBL ID", COUNT(*)
FROM gpcr55_ic50_cleaned_nm
GROUP BY "Molecule ChEMBL ID"
HAVING COUNT(*) > 1