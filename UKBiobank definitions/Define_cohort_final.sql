DROP TABLE IF EXISTS ukb.cohort;

CREATE TABLE ukb.cohort (
PRIMARY KEY (`eid`))
ENGINE=MyISAM
AS

SELECT
eid,
gender,
dob,
regstartdate,
entrydate,
exitdate,
dod,
indexdate AS asthma_index

FROM ukb.asthma_cohort;

ALTER TABLE ukb.cohort
ADD COLUMN bronch_index DATE DEFAULT NULL,
ADD COLUMN copd_index DATE DEFAULT NULL,
ADD COLUMN indexdate DATE DEFAULT NULL;

INSERT IGNORE INTO ukb.cohort

SELECT
eid,
gender,
dob,
regstartdate,
entrydate,
exitdate,
dod,
NULL,
indexdate AS bronch_index,
NULL,
NULL

FROM ukb.bronch_cohort;

UPDATE ukb.cohort f
JOIN ukb.bronch_cohort b
SET f.bronch_index = b.indexdate
WHERE f.eid = b.eid;

INSERT IGNORE INTO ukb.cohort

SELECT
eid,
gender,
dob,
regstartdate,
entrydate,
exitdate,
dod,
NULL,
NULL,
indexdate AS copd_index,
NULL

FROM ukb.copd_cohort;

UPDATE ukb.cohort f
JOIN ukb.copd_cohort c
SET f.copd_index = c.indexdate
WHERE f.eid = c.eid;

UPDATE ukb.cohort
SET indexdate = asthma_index 
WHERE asthma_index IS NOT NULL
AND (bronch_index IS NULL OR asthma_index <= bronch_index)
AND (copd_index IS NULL OR asthma_index <= copd_index);

UPDATE ukb.cohort
SET indexdate = bronch_index 
WHERE bronch_index IS NOT NULL
AND (asthma_index IS NULL OR bronch_index <= asthma_index)
AND (copd_index IS NULL OR bronch_index <= copd_index);

UPDATE ukb.cohort
SET indexdate = copd_index 
WHERE copd_index IS NOT NULL
AND (asthma_index IS NULL OR copd_index <= asthma_index)
AND (bronch_index IS NULL OR copd_index <= bronch_index);

DROP TABLE IF EXISTS ukb.exclusions;

CREATE TABLE ukb.exclusions (
Primary key (`eid`)
) Engine=MyIsam 

AS 

SELECT * FROM ukb.exclusions_asthma;
 
INSERT IGNORE INTO ukb.exclusions SELECT * FROM ukb.exclusions_copd;
INSERT IGNORE INTO ukb.exclusions SELECT * FROM ukb.exclusions_bronch;

SELECT COUNT(eid) FROM ukb.cohort WHERE eid IN (SELECT eid FROM ukb.exclusions);

# 885

DELETE c FROM ukb.cohort c
JOIN ukb.exclusions e 
ON c.eid = e.eid;

SELECT COUNT(*) FROM ukb.cohort;

# 24,600

# Delete those with less than one year registration at index

INSERT IGNORE INTO ukb.exclusions 
SELECT eid, 6 FROM ukb.cohort 
WHERE DATEDIFF(indexdate, regstartdate) < 365 AND indexdate > regstartdate;

DELETE FROM ukb.cohort WHERE DATEDIFF(indexdate, regstartdate) < 365 AND indexdate > regstartdate;

SELECT COUNT(*) FROM ukb.cohort;
# 22,574

