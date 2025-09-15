
DROP TABLE IF EXISTS ukb.eos_cohort;

CREATE TABLE ukb.eos_cohort(
KEY (`eid`))
ENGINE=MyISAM  

AS

select e.eid, e.event_dt, e.value1 as eos, c.indexdate
from ukb.eos_gp e JOIN ukb.cohort c 
ON e.eid = c.eid;

DELETE FROM ukb.eos_cohort WHERE eos > 1.5;

# Very convoluted way to get the median value1
# Taken from technicalmarketingguide/blog/how-to-calculate-median-per-group-with-mysql/


SET @row_number:=0;
SET @median_group:='';

DROP TABLE IF EXISTS ukb.median_eos_6m;

CREATE TABLE ukb.median_eos_6m
ENGINE=MyISAM  

AS

SELECT median_group, AVG(eos) AS median_eos
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = eid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= eid AS median_group,
        eid,
        eos,
        (SELECT
			COUNT(*)
            FROM 
				ukb.eos_cohort
            WHERE
				a.eid = eid
			AND ABS(DATEDIFF(event_dt, indexdate)) <= 183
            ) AS total_of_group
		FROM (
			SELECT 
				eid, eos
            FROM
				ukb.eos_cohort
			WHERE ABS(DATEDIFF(event_dt, indexdate)) <= 183
			ORDER BY eid, eos) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
;

ALTER TABLE ukb.median_eos_6m
RENAME COLUMN median_group TO eid;

SET @row_number:=0;
SET @median_group:=0;

DROP TABLE IF EXISTS ukb.median_eos_1y;

CREATE TABLE ukb.median_eos_1y
ENGINE=MyISAM  

AS


SELECT median_group, AVG(eos) AS median_eos
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = eid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= eid AS median_group,
        eid,
        eos,
        (SELECT
			COUNT(*)
            FROM 
				ukb.eos_cohort
           WHERE
				a.eid = eid
			AND ABS(DATEDIFF(event_dt, indexdate)) <= 365
            ) AS total_of_group
		FROM (
			SELECT 
				eid, eos
            FROM
				ukb.eos_cohort
			WHERE ABS(DATEDIFF(event_dt, indexdate)) <= 365
			ORDER BY eid, eos) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
;

ALTER TABLE ukb.median_eos_1y
RENAME COLUMN median_group TO eid;

SET @row_number:=0;
SET @median_group:=0;

DROP TABLE IF EXISTS ukb.median_eos_2y;

CREATE TABLE ukb.median_eos_2y
ENGINE=MyISAM  

AS


SELECT median_group, AVG(eos) AS median_eos
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = eid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= eid AS median_group,
        eid,
        eos,
        (SELECT
			COUNT(*)
            FROM 
				ukb.eos_cohort
            WHERE
				a.eid = eid
			AND ABS(DATEDIFF(event_dt, indexdate)) <= 2*365
            ) AS total_of_group
		FROM (
			SELECT 
				eid, eos
            FROM
				ukb.eos_cohort
			WHERE ABS(DATEDIFF(event_dt, indexdate)) <= 2*365
			ORDER BY eid, eos) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
;

ALTER TABLE ukb.median_eos_2y
RENAME COLUMN median_group TO eid;

DROP TABLE IF EXISTS ukb.neut_cohort;

CREATE TABLE ukb.neut_cohort(
KEY (`eid`))
ENGINE=MyISAM  

AS

select e.eid, e.event_dt, e.value1 as neut, c.indexdate
from ukb.neut_gp e JOIN ukb.cohort c 
ON e.eid = c.eid;

DELETE FROM ukb.neut_cohort WHERE neut >= 20;

# Very convoluted way to get the median value1
# Taken from technicalmarketingguide/blog/how-to-calculate-median-per-group-with-mysql/


SET @row_number:=0;
SET @median_group:='';

DROP TABLE IF EXISTS ukb.median_neut_6m;

CREATE TABLE ukb.median_neut_6m
ENGINE=MyISAM  

AS

SELECT median_group, AVG(neut) AS median_neut
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = eid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= eid AS median_group,
        eid,
        neut,
        (SELECT
			COUNT(*)
            FROM 
				ukb.neut_cohort
            WHERE
				a.eid = eid
			AND ABS(DATEDIFF(event_dt, indexdate)) <= 183
            ) AS total_of_group
		FROM (
			SELECT 
				eid, neut
            FROM
				ukb.neut_cohort
			WHERE ABS(DATEDIFF(event_dt, indexdate)) <= 183
			ORDER BY eid, neut) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
;

ALTER TABLE ukb.median_neut_6m
RENAME COLUMN median_group TO eid;

SET @row_number:=0;
SET @median_group:=0;

DROP TABLE IF EXISTS ukb.median_neut_1y;

CREATE TABLE ukb.median_neut_1y
ENGINE=MyISAM  

AS


SELECT median_group, AVG(neut) AS median_neut
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = eid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= eid AS median_group,
        eid,
        neut,
        (SELECT
			COUNT(*)
            FROM 
				ukb.neut_cohort
           WHERE
				a.eid = eid
			AND ABS(DATEDIFF(event_dt, indexdate)) <= 365
            ) AS total_of_group
		FROM (
			SELECT 
				eid, neut
            FROM
				ukb.neut_cohort
			WHERE ABS(DATEDIFF(event_dt, indexdate)) <= 365
			ORDER BY eid, neut) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
;

ALTER TABLE ukb.median_neut_1y
RENAME COLUMN median_group TO eid;

SET @row_number:=0;
SET @median_group:=0;

DROP TABLE IF EXISTS ukb.median_neut_2y;

CREATE TABLE ukb.median_neut_2y
ENGINE=MyISAM  

AS


SELECT median_group, AVG(neut) AS median_neut
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = eid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= eid AS median_group,
        eid,
        neut,
        (SELECT
			COUNT(*)
            FROM 
				ukb.neut_cohort
            WHERE
				a.eid = eid
			AND ABS(DATEDIFF(event_dt, indexdate)) <= 2*365
            ) AS total_of_group
		FROM (
			SELECT 
				eid, neut
            FROM
				ukb.neut_cohort
			WHERE ABS(DATEDIFF(event_dt, indexdate)) <= 2*365
			ORDER BY eid, neut) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
;

ALTER TABLE ukb.median_neut_2y
RENAME COLUMN median_group TO eid;