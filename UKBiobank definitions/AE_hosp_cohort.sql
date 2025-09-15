-- New exacerbations table where the patients belong to the linked cohort and the exacerbations are between index date and exit or deathdate. 

-- Keep only complete cases for simplicity

DROP TABLE IF EXISTS ukb.ae_hosp_cohort;

CREATE TABLE ukb.ae_hosp_cohort AS

SELECT
	a.eid,
    c.indexdate,
    exitdate,
    a.epistart,
    a.epiend
FROM
	ukb.resp_AE_admit a
JOIN
	ukb.cohort c
ON
	a.eid = c.eid
WHERE
	a.epistart > c.indexdate
AND
	a.epistart <= exitdate
AND 
	c.bmi IS NOT NULL 
AND 
	c.eos_count IS NOT NULL 
AND 
	c.neut_count IS NOT NULL;

CREATE INDEX eid on ukb.ae_hosp_cohort(eid);

CREATE INDEX eid_epistart on ukb.ae_hosp_cohort(eid, epistart);

-- Create an episode variable ranking the exacerbations

DROP TABLE IF EXISTS ukb.ranked_episodes_hosp;

CREATE TABLE ukb.ranked_episodes_hosp AS

SELECT 
	a.eid, 
    MIN(a.indexdate) as indexdate, 
    MIN(a.exitdate) as exitdate, 
    a.epistart, 
    MIN(a.epiend) as epiend, 
    1 as status, 
    count(*) as episode 
FROM 
	ukb.ae_hosp_cohort a
JOIN 
	ukb.ae_hosp_cohort b 
ON 
	a.eid = b.eid 
AND 
	a.epistart >= b.epistart
GROUP BY 
	a.eid, a.epistart;

CREATE INDEX eid_epistart on ukb.ranked_episodes_hosp(eid, epistart);

-- Add patients that never had an exacerbation and the underlying cause of death was anything but respiratory.

INSERT INTO ukb.ranked_episodes_hosp

SELECT
	eid,
    indexdate,
    exitdate,
    exitdate as epistart,
    exitdate as epiend,
    0 as status,
    1 as episode
FROM
	ukb.cohort
WHERE
	ae_hosp = 0
AND
	((cod NOT LIKE "%J%") OR (cod IS NULL))
AND 
	bmi IS NOT NULL 
AND 
	eos_count IS NOT NULL 
AND 
	neut_count IS NOT NULL;

-- Then add patients that never had an exacerbation but died from a respiratory underlying cause (complete cases)

INSERT INTO ukb.ranked_episodes_hosp

SELECT
	eid,
    indexdate,
    exitdate,
    exitdate as epistart,
    exitdate as epiend,
    1 as status,
    1 as episode
FROM 
	ukb.cohort
WHERE
	ae_hosp = 0
AND
	cod LIKE "%J%"
AND 
	bmi IS NOT NULL 
AND 
	eos_count IS NOT NULL 
AND 
	neut_count IS NOT NULL ;

-- Add the final (+1) episode for those that died of resp causes and had at least one non-fatal AECOPD    

INSERT INTO ukb.ranked_episodes_hosp

SELECT
	r.eid,
    MAX(r.indexdate) as indexdate,
    MAX(r.exitdate) as exitdate,
    MAX(r.exitdate) as epistart,
    MAX(r.exitdate) as epiend,
    1 as status,
    MAX(r.episode)+1 as episode
FROM 
	ukb.cohort c
JOIN
	ukb.ranked_episodes_hosp r
ON
	c.eid = r.eid
WHERE
	c.cod LIKE "%J%"
GROUP BY
	r.eid;
    
-- Delete the extra episodes in case there was already an exacerbation code present on the day of death:

DELETE 
	a 
FROM 
	ukb.ranked_episodes_hosp a 
JOIN 
	ukb.ranked_episodes_hosp b 
ON 
	a.eid = b.eid 
AND 
	a.epistart = b.epistart 
WHERE 
	a.episode > b.episode;
