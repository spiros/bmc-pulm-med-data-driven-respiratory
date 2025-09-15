# First merge the neutrophils and neutrophils tables. 
# This way we can check the values so we are sure percentages and countds dont mix up
DROP TABLE IF EXISTS aurum_final.neut_cohort;

CREATE TABLE aurum_final.neut_cohort(
KEY (`patid`))
ENGINE=MyISAM  

AS

select e.patid, e.obsdate, e.value as neut, e.numunitid, c.indexdate
from aurum_final.neutrophils e JOIN aurum_final.cohort_test c 
ON e.patid = c.patid;

DELETE FROM aurum_final.neut_cohort WHERE neut >= 20;

# Very convoluted way to get the median value
# Taken from technicalmarketingguide/blog/how-to-calculate-median-per-group-with-mysql/


SET @row_number:=0;
SET @median_group:='';

DROP TABLE IF EXISTS aurum_final.median_neut_6m;

CREATE TABLE aurum_final.median_neut_6m
ENGINE=MyISAM  

AS

SELECT median_group, AVG(neut) AS median_neut
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = patid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= patid AS median_group,
        patid,
        neut,
        (SELECT
			COUNT(*)
            FROM 
				aurum_final.neut_cohort
            WHERE
				a.patid = patid
			AND ABS(DATEDIFF(obsdate, indexdate)) <= 183
            ) AS total_of_group
		FROM (
			SELECT 
				patid, neut
            FROM
				aurum_final.neut_cohort
			WHERE ABS(DATEDIFF(obsdate, indexdate)) <= 183
			ORDER BY patid, neut) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
;

ALTER TABLE aurum_final.median_neut_6m
RENAME COLUMN median_group TO patid;

SET @row_number:=0;
SET @median_group:=0;

DROP TABLE IF EXISTS aurum_final.median_neut_1y;

CREATE TABLE aurum_final.median_neut_1y
ENGINE=MyISAM  

AS


SELECT median_group, AVG(neut) AS median_neut
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = patid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= patid AS median_group,
        patid,
        neut,
        (SELECT
			COUNT(*)
            FROM 
				aurum_final.neut_cohort
           WHERE
				a.patid = patid
			AND ABS(DATEDIFF(obsdate, indexdate)) <= 365
            ) AS total_of_group
		FROM (
			SELECT 
				patid, neut
            FROM
				aurum_final.neut_cohort
			WHERE ABS(DATEDIFF(obsdate, indexdate)) <= 365
			ORDER BY patid, neut) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
;

ALTER TABLE aurum_final.median_neut_1y
RENAME COLUMN median_group TO patid;

SET @row_number:=0;
SET @median_group:=0;

DROP TABLE IF EXISTS aurum_final.median_neut_2y;

CREATE TABLE aurum_final.median_neut_2y
ENGINE=MyISAM  

AS


SELECT median_group, AVG(neut) AS median_neut
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = patid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= patid AS median_group,
        patid,
        neut,
        (SELECT
			COUNT(*)
            FROM 
				aurum_final.neut_cohort
            WHERE
				a.patid = patid
			AND ABS(DATEDIFF(obsdate, indexdate)) <= 2*365
            ) AS total_of_group
		FROM (
			SELECT 
				patid, neut
            FROM
				aurum_final.neut_cohort
			WHERE ABS(DATEDIFF(obsdate, indexdate)) <= 2*365
			ORDER BY patid, neut) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
;

ALTER TABLE aurum_final.median_neut_2y
RENAME COLUMN median_group TO patid;