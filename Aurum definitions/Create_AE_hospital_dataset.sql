-- New exacerbations table where the patients belong to the linked cohort and the exacerbations are between index date and exit or deathdate. 

-- Keep only complete cases for simplicity

DROP TABLE IF EXISTS aurum_final.ae_hosp_linked_cohort;

CREATE TABLE aurum_final.ae_hosp_linked_cohort AS

SELECT
	a.patid,
    c.indexdate,
    exitdate,
    a.epistart,
    a.epiend
FROM
	hes.resp_AE_admit a
JOIN
	aurum_final.cohort_linked c
ON
	a.patid = c.patid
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

CREATE INDEX patid on aurum_final.ae_hosp_linked_cohort(patid);

CREATE INDEX patid_epistart on aurum_final.ae_hosp_linked_cohort(patid, epistart);

-- Create an episode variable ranking the exacerbations

DROP TABLE IF EXISTS aurum_final.ranked_episodes_hosp;

CREATE TABLE aurum_final.ranked_episodes_hosp AS

SELECT 
	a.patid, 
    MIN(a.indexdate) as indexdate, 
    MIN(a.exitdate) as exitdate, 
    a.epistart, 
    MIN(a.epiend) as epiend, 
    1 as status, 
    count(*) as episode 
FROM 
	aurum_final.ae_hosp_linked_cohort a
JOIN 
	aurum_final.ae_hosp_linked_cohort b 
ON 
	a.patid = b.patid 
AND 
	a.epistart >= b.epistart
GROUP BY 
	a.patid, a.epistart;

CREATE INDEX patid_epistart on aurum_final.ranked_episodes_hosp(patid, epistart);

-- Add patients that never had an exacerbation and the underlying cause of death was anything but respiratory.

INSERT INTO aurum_final.ranked_episodes_hosp

SELECT
	patid,
    indexdate,
    exitdate,
    exitdate as epistart,
    exitdate as epiend,
    0 as status,
    1 as episode
FROM
	aurum_final.cohort_linked
WHERE
	ae_hosp_hes = 0
AND
	((cod NOT LIKE "%J%") OR (cod IS NULL))
AND 
	bmi IS NOT NULL 
AND 
	eos_count IS NOT NULL 
AND 
	neut_count IS NOT NULL;

-- Then add patients that never had an exacerbation but died from a respiratory underlying cause (complete cases)

INSERT INTO aurum_final.ranked_episodes_hosp

SELECT
	patid,
    indexdate,
    exitdate,
    exitdate as epistart,
    exitdate as epiend,
    1 as status,
    1 as episode
FROM 
	aurum_final.cohort_linked
WHERE
	ae_hosp_hes = 0
AND
	cod LIKE "%J%"
AND 
	bmi IS NOT NULL 
AND 
	eos_count IS NOT NULL 
AND 
	neut_count IS NOT NULL ;

-- Add the final (+1) episode for those that died of resp causes and had at least one non-fatal AECOPD    

INSERT INTO aurum_final.ranked_episodes_hosp

SELECT
	r.patid,
    MAX(r.indexdate) as indexdate,
    MAX(r.exitdate) as exitdate,
    MAX(r.exitdate) as epistart,
    MAX(r.exitdate) as epiend,
    1 as status,
    MAX(r.episode)+1 as episode
FROM 
	aurum_final.cohort_linked c
JOIN
	aurum_final.ranked_episodes_hosp r
ON
	c.patid = r.patid
WHERE
	c.cod LIKE "%J%"
GROUP BY
	r.patid;
    
-- Delete the extra episodes in case there was already an exacerbation code present on the day of death:

DELETE 
	a 
FROM 
	aurum_final.ranked_episodes_hosp a 
JOIN 
	aurum_final.ranked_episodes_hosp b 
ON 
	a.patid = b.patid 
AND 
	a.epistart = b.epistart 
WHERE 
	a.episode > b.episode;
