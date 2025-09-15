DROP TABLE IF EXISTS aurum_final.cohort_5yr;

CREATE TABLE aurum_final.cohort_5yr (
PRIMARY KEY (`patid`))
ENGINE=MyISAM
AS

SELECT
patid,
age,
gender,
dob,
regstartdate,
entrydate,
exitdate,
lcd,
cprd_ddate,
asthma_index,
bronch_index,
copd_index,
indexdate,
DATE_ADD(indexdate, INTERVAL 5 YEAR) as date_5yr

FROM aurum_final.cohort

WHERE (DATEDIFF(exitdate, indexdate) >= 5*365 OR exitdate IS NULL)
AND DATEDIFF(lcd, indexdate) >= 5*365;

