-- New exacerbations table where the patients belong to the linked cohort and the exacerbations are between index date and exit or deathdate. 

-- Keep only complete cases for simplicity

DROP TABLE IF EXISTS aurum_final.allmed_attend_linked_cohort;

CREATE TABLE aurum_final.allmed_attend_linked_cohort AS

SELECT
	a.patid,
    c.indexdate,
    exitdate,
    a.arrivaldate
FROM
	hes.allmed_ED_attend a
JOIN
	aurum_final.cohort_linked c
ON
	a.patid = c.patid
WHERE
	a.arrivaldate > c.indexdate
AND 
	c.bmi IS NOT NULL 
AND 
	c.eos_count IS NOT NULL 
AND 
	c.neut_count IS NOT NULL;

CREATE INDEX patid on aurum_final.allmed_attend_linked_cohort(patid);

CREATE INDEX patid_arrive on aurum_final.allmed_attend_linked_cohort(patid, arrivaldate);

-- Create an episode variable ranking the exacerbations

DROP TABLE IF EXISTS aurum_final.allmed_ranked_ED;

CREATE TABLE aurum_final.allmed_ranked_ED AS

SELECT 
	a.patid, 
    MIN(a.indexdate) as indexdate, 
    MIN(a.exitdate) as exitdate, 
    a.arrivaldate, 
    1 as status, 
    count(*) as episode 
FROM 
	aurum_final.allmed_attend_linked_cohort a
JOIN 
	aurum_final.allmed_attend_linked_cohort b 
ON 
	a.patid = b.patid 
AND 
	a.arrivaldate >= b.arrivaldate
GROUP BY 
	a.patid, a.arrivaldate;

CREATE INDEX patid_arrivaldate on aurum_final.allmed_ranked_ED(patid, arrivaldate);

-- Add patients that never attended ED

INSERT INTO aurum_final.allmed_ranked_ED

SELECT
	patid,
    indexdate,
    exitdate,
    exitdate as arrivaldate,
    0 as status,
    1 as episode
FROM
	aurum_final.cohort_linked
WHERE
	alled_attend_hes = 0
    
AND 
	bmi IS NOT NULL 
AND 
	eos_count IS NOT NULL 
AND 
	neut_count IS NOT NULL;

