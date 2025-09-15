# Very convoluted way to get the median value1
# Taken from technicalmarketingguide/blog/how-to-calculate-median-per-group-with-mysql/

# First add dob to table so that we can restrict height value1s 

ALTER TABLE ukb.height_gp ADD COLUMN dob DATE DEFAULT NULL;

UPDATE ukb.height_gp h
JOIN ukb.cohort c
SET h.dob = c.dob
WHERE c.eid = h.eid;


SET @row_number:=0;
SET @median_group:=0;

DROP TABLE IF EXISTS ukb.median_height;

CREATE TABLE ukb.median_height AS (

SELECT median_group, AVG(value1) AS median
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = eid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= eid AS median_group,
        eid,
        value1,
        (SELECT
			COUNT(*)
            FROM 
				ukb.height_gp
            WHERE
				a.eid = eid) AS total_of_group
		FROM (
			SELECT 
				eid, value1
            FROM
				ukb.height_gp
			WHERE DATEDIFF(event_dt, dob) >= 18*365
			ORDER BY eid, value1) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
);

ALTER TABLE ukb.median_height
RENAME COLUMN median_group TO eid;