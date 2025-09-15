# Very convoluted way to get the median value
# Taken from technicalmarketingguide/blog/how-to-calculate-median-per-group-with-mysql/

# First add dob to table so that we can restrict height values 

ALTER TABLE aurum_final.height ADD COLUMN dob DATE DEFAULT NULL;

UPDATE aurum_final.height h
JOIN aurum_final.cohort_test c
SET h.dob = c.dob
WHERE c.patid = h.patid;


SET @row_number:=0;
SET @median_group:=0;

DROP TABLE IF EXISTS aurum_final.median_height;

CREATE TABLE aurum_final.median_height AS (

SELECT median_group, AVG(value) AS median
FROM (
	SELECT
		@row_number:=CASE
			WHEN @median_group = patid THEN @row_number +1
            ELSE 1
		END AS count_of_group,
        @median_group:= patid AS median_group,
        patid,
        value,
        (SELECT
			COUNT(*)
            FROM 
				aurum_final.height
            WHERE
				a.patid = patid) AS total_of_group
		FROM (
			SELECT 
				patid, value
            FROM
				aurum_final.height
			WHERE DATEDIFF(obsdate, dob) >= 18*365
			ORDER BY patid, value) AS a) AS b
		WHERE count_of_group BETWEEN total_of_group / 2.0 AND
        total_of_group / 2.0 + 1
        GROUP BY median_group
);

ALTER TABLE aurum_final.median_height
RENAME COLUMN median_group TO patid;