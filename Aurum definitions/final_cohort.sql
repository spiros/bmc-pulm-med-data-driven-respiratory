DROP TABLE IF EXISTS aurum_final.cohort;

CREATE TABLE aurum_final.cohort (
PRIMARY KEY (`patid`))
ENGINE=MyISAM
AS

SELECT
patid,
gender,
dob,
regstartdate,
entrydate,
exitdate,
lcd,
cprd_ddate,
indexdate AS asthma_index

FROM aurum_asthma.asthma_cohort;

ALTER TABLE aurum_final.cohort
ADD COLUMN bronch_index DATE DEFAULT NULL,
ADD COLUMN copd_index DATE DEFAULT NULL,
ADD COLUMN indexdate DATE DEFAULT NULL;

INSERT IGNORE INTO aurum_final.cohort

SELECT
patid,
gender,
dob,
regstartdate,
entrydate,
exitdate,
lcd,
cprd_ddate,
NULL,
indexdate AS bronch_index,
NULL,
NULL

FROM aurum_bronch.bronch_cohort;

UPDATE aurum_final.cohort f
JOIN aurum_bronch.bronch_cohort b
SET f.bronch_index = b.indexdate
WHERE f.patid = b.patid;

INSERT IGNORE INTO aurum_final.cohort

SELECT
patid,
gender,
dob,
regstartdate,
entrydate,
exitdate,
lcd,
cprd_ddate,
NULL,
NULL,
indexdate AS copd_index,
NULL

FROM aurum_copd.copd_cohort;

UPDATE aurum_final.cohort f
JOIN aurum_copd.copd_cohort c
SET f.copd_index = c.indexdate
WHERE f.patid = c.patid;

UPDATE aurum_final.cohort
SET indexdate = asthma_index 
WHERE asthma_index IS NOT NULL
AND (bronch_index IS NULL OR asthma_index <= bronch_index)
AND (copd_index IS NULL OR asthma_index <= copd_index);

UPDATE aurum_final.cohort
SET indexdate = bronch_index 
WHERE bronch_index IS NOT NULL
AND (asthma_index IS NULL OR bronch_index <= asthma_index)
AND (copd_index IS NULL OR bronch_index <= copd_index);

UPDATE aurum_final.cohort
SET indexdate = copd_index 
WHERE copd_index IS NOT NULL
AND (asthma_index IS NULL OR copd_index <= asthma_index)
AND (bronch_index IS NULL OR copd_index <= bronch_index);

DROP TABLE IF EXISTS aurum_final.exclusions;

CREATE TABLE aurum_final.exclusions (
Primary key (`patid`)
) Engine=MyIsam 

AS 

SELECT * FROM aurum_asthma.exclusions;
 
INSERT IGNORE INTO aurum_final.exclusions SELECT * FROM aurum_copd.exclusions;
INSERT IGNORE INTO aurum_final.exclusions SELECT * FROM aurum_bronch.exclusions;

SELECT COUNT(patid) FROM aurum_final.cohort WHERE patid IN (SELECT patid FROM aurum_final.exclusions);

# 83,509

DELETE c FROM aurum_final.cohort c
JOIN aurum_final.exclusions e 
ON c.patid = e.patid;

SELECT COUNT(*) FROM aurum_final.cohort;

# 1,367,136 patients

# Delete those with less than one year registration at index

INSERT IGNORE INTO aurum_final.exclusions 
SELECT patid, 6 FROM aurum_final.cohort 
WHERE DATEDIFF(indexdate, regstartdate) < 365 AND indexdate > regstartdate;

DELETE FROM aurum_final.cohort WHERE DATEDIFF(indexdate, regstartdate) < 365 AND indexdate > regstartdate;

SELECT COUNT(*) FROM aurum_final.cohort;
# 1,142,671

