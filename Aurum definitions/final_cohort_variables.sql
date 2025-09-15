# Add variables to main cohort table +/- 6 months from index date


ALTER TABLE aurum_final.cohort ADD COLUMN age DECIMAL(4,1) DEFAULT NULL AFTER patid;

UPDATE aurum_final.cohort SET age = (DATEDIFF(indexdate, dob))/365;

ALTER TABLE aurum_final.cohort ADD COLUMN age_death_cprd DECIMAL(4,1) DEFAULT NULL AFTER age;

UPDATE aurum_final.cohort SET age_death_cprd = (DATEDIFF(cprd_ddate, dob))/365;

ALTER TABLE aurum_final.cohort ADD COLUMN bmi DECIMAL(8,3) DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.bmi = (
	SELECT v.value
	FROM aurum_final.bmi v
	WHERE v.patid = c.patid
	AND ABS(DATEDIFF(v.obsdate, c.indexdate)) <= 365*2
	ORDER BY ABS(DATEDIFF(v.obsdate, c.indexdate)) ASC
	LIMIT 1
);

ALTER TABLE aurum_final.cohort ADD COLUMN weight DECIMAL(8,3) DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.weight = (
	SELECT v.value
	FROM aurum_final.weight v
	WHERE v.patid = c.patid
	AND ABS(DATEDIFF(v.obsdate, c.indexdate)) <= 365*2
	ORDER BY ABS(DATEDIFF(v.obsdate, c.indexdate)) ASC
	LIMIT 1
);


ALTER TABLE aurum_final.cohort
ADD COLUMN height DECIMAL(8,3) DEFAULT NULL;

UPDATE aurum_final.cohort c
JOIN aurum_final.median_height h
SET c.height = h.median
WHERE c.patid = h.patid; 

ALTER TABLE aurum_final.cohort ADD COLUMN bmi_calc DECIMAL(8,3) DEFAULT NULL AFTER bmi;

UPDATE aurum_final.cohort
SET bmi_calc = ((weight/height)/height)*10000
WHERE weight IS NOT NULL AND height IS NOT NULL;

ALTER TABLE aurum_final.cohort ADD COLUMN bmi_final DECIMAL(8,3) DEFAULT NULL AFTER bmi_calc;

UPDATE aurum_final.cohort SET bmi_final = bmi WHERE bmi_calc IS NULL AND bmi IS NOT NULL;

UPDATE aurum_final.cohort SET bmi_final = bmi_calc 
WHERE bmi IS NULL AND bmi_calc BETWEEN 12 and 100;

UPDATE aurum_final.cohort SET bmi_final = bmi WHERE ABS(bmi_calc - bmi) < 0.5 
AND bmi IS NOT NULL AND bmi_calc IS NOT NULL;

UPDATE aurum_final.cohort SET bmi_final = LEAST(bmi, bmi_calc) WHERE ABS(bmi_calc - bmi) >= 0.5 
AND bmi IS NOT NULL AND bmi_calc BETWEEN 12 and 100;

ALTER TABLE aurum_final.cohort DROP COLUMN bmi;
ALTER TABLE aurum_final.cohort DROP COLUMN bmi_calc;
ALTER TABLE aurum_final.cohort DROP COLUMN weight;
ALTER TABLE aurum_final.cohort RENAME COLUMN bmi_final TO bmi;

ALTER TABLE aurum_final.cohort
ADD COLUMN fev1 DECIMAL(7,3) DEFAULT NULL,
ADD COLUMN fev1_percent_pred DECIMAL(7,3) DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.fev1 = (
	SELECT MAX(f.value)
	FROM aurum_final.fev1 f
	WHERE c.patid = f.patid
	AND ABS(DATEDIFF(f.obsdate, c.indexdate)) <= 365*2
); 

UPDATE aurum_final.cohort c
SET c.fev1_percent_pred = (
	SELECT MAX(f.value)
	FROM aurum_final.fev1_percent_pred f
	WHERE c.patid = f.patid
	AND ABS(DATEDIFF(f.obsdate, c.indexdate)) <= 365*2
); 

ALTER TABLE aurum_final.cohort ADD COLUMN fev1_pred DECIMAL(7,3) DEFAULT NULL AFTER fev1;

UPDATE aurum_final.cohort
SET fev1_pred = (0.043*height - 0.029*age - 2.49)*1000
WHERE height IS NOT NULL and gender = 1;

UPDATE aurum_final.cohort
SET fev1_pred = (0.0466*height - 0.026*age - 3.28)*1000
WHERE height IS NOT NULL and gender = 2;

ALTER TABLE aurum_final.cohort ADD COLUMN fev1_percent_calc DECIMAL(7,3) DEFAULT NULL AFTER fev1_pred;

UPDATE aurum_final.cohort
SET fev1_percent_calc = 100*(fev1/fev1_pred)
WHERE fev1 IS NOT NULL and fev1_pred IS NOT NULL;

UPDATE aurum_final.cohort
SET fev1 = fev1_percent_pred
WHERE fev1_percent_pred <7 AND fev1 IS NULL;

UPDATE aurum_final.cohort
SET fev1_percent_pred = NULL
WHERE fev1_percent_pred <7;

UPDATE aurum_final.cohort
SET fev1_percent_pred = NULL
WHERE fev1_percent_pred >200;

UPDATE aurum_final.cohort
SET fev1_percent_calc = NULL
WHERE fev1_percent_calc >200;

ALTER TABLE aurum_final.cohort ADD COLUMN fev1_per_final DECIMAL(7,3) DEFAULT NULL AFTER fev1_percent_calc;

UPDATE aurum_final.cohort SET fev1_per_final = fev1_percent_pred 
WHERE fev1_percent_calc IS NULL
AND fev1_percent_pred BETWEEN 10 AND 200;

UPDATE aurum_final.cohort SET fev1_per_final = fev1_percent_calc 
WHERE fev1_percent_pred IS NULL 
AND fev1_percent_calc BETWEEN 10 AND 200;

UPDATE aurum_final.cohort SET fev1_per_final = fev1_percent_calc 
WHERE ABS(fev1_percent_calc - fev1_percent_pred) < 20
AND fev1_percent_calc IS NOT NULL AND fev1_percent_calc BETWEEN 10 AND 200;


UPDATE aurum_final.cohort SET fev1_per_final = GREATEST(fev1_percent_pred, fev1_percent_calc) 
WHERE ABS(fev1_percent_calc - fev1_percent_pred) >= 20
AND fev1_percent_calc IS NOT NULL AND fev1_percent_pred IS NOT NULL;

UPDATE aurum_final.cohort SET fev1_per_final = fev1_percent_pred
WHERE fev1_per_final > 130 AND fev1_percent_pred < 110;

UPDATE aurum_final.cohort SET fev1_per_final = fev1_percent_calc
WHERE fev1_per_final > 130 AND fev1_percent_calc < 110;

ALTER TABLE aurum_final.cohort DROP COLUMN fev1_percent_pred;
ALTER TABLE aurum_final.cohort DROP COLUMN fev1_percent_calc;
ALTER TABLE aurum_final.cohort DROP COLUMN fev1;
ALTER TABLE aurum_final.cohort DROP COLUMN fev1_pred;
ALTER TABLE aurum_final.cohort DROP COLUMN height;
ALTER TABLE aurum_final.cohort RENAME COLUMN fev1_per_final TO fev1_per_pred;

ALTER TABLE aurum_final.cohort
ADD COLUMN eos_count DECIMAL(7,3) DEFAULT NULL,
ADD COLUMN neut_count DECIMAL(7,3) DEFAULT NULL;

UPDATE aurum_final.cohort c
JOIN aurum_final.median_eos_2y e
SET c.eos_count = e.median_eos
WHERE c.patid = e.patid; 

UPDATE aurum_final.cohort c
JOIN aurum_final.median_neut_2y n
SET c.neut_count = n.median_neut
WHERE c.patid = n.patid; 

ALTER TABLE aurum_final.cohort ADD COLUMN asthma_p DATE DEFAULT NULL AFTER neut_count;

UPDATE aurum_final.cohort c
SET c.asthma_p = (
	SELECT MIN(s.obsdate)
	FROM aurum_asthma.asthma_diag s
	WHERE c.patid = s.patid
	AND s.obsdate < DATE_ADD(c.dob, INTERVAL 18 YEAR)
); 

ALTER TABLE aurum_final.cohort ADD COLUMN asthma_hx DATE DEFAULT NULL AFTER asthma_p;

UPDATE aurum_final.cohort c
SET c.asthma_hx = (
	SELECT MIN(s.obsdate)
	FROM aurum_asthma.asthma_diag s
	WHERE c.patid = s.patid
	AND s.obsdate < indexdate
); 

ALTER TABLE aurum_final.cohort ADD COLUMN smoke_curr_date DATE DEFAULT NULL;
ALTER TABLE aurum_final.cohort ADD COLUMN smoke_ex_date DATE DEFAULT NULL;
ALTER TABLE aurum_final.cohort ADD COLUMN smoking INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.smoke_curr_date = (
	SELECT s.obsdate
	FROM aurum_final.cur_smoker s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) >= -365
    ORDER BY DATEDIFF(c.indexdate, s.obsdate) ASC
    LIMIT 1
); 

UPDATE aurum_final.cohort c
SET c.smoke_ex_date = (
	SELECT s.obsdate
	FROM aurum_final.ex_smoker s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) >= -365
    ORDER BY DATEDIFF(c.indexdate, s.obsdate) ASC
    LIMIT 1
); 

UPDATE aurum_final.cohort c
SET c.smoking = 1 
WHERE smoke_curr_date IS NOT NULL
AND (DATEDIFF(smoke_ex_date, smoke_curr_date) <= 0
OR smoke_ex_date IS NULL);

UPDATE aurum_final.cohort c
SET c.smoking = 2
WHERE smoke_ex_date IS NOT NULL 
AND (DATEDIFF(smoke_ex_date, smoke_curr_date) > 0
OR smoke_curr_date IS NULL);

ALTER TABLE aurum_final.cohort ADD COLUMN af INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.af = (
	SELECT 1
	FROM aurum_final.af s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN angina INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.angina = (
	SELECT 1
	FROM aurum_final.angina s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN anxiety INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.anxiety = (
	SELECT 1
	FROM aurum_final.anxiety s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN atopy INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.atopy = (
	SELECT COUNT(*)
	FROM aurum_final.atopy s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    AND DATEDIFF(s.obsdate, c.dob) > 14*365
); 

ALTER TABLE aurum_final.cohort ADD COLUMN depression INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.depression = (
	SELECT 1
	FROM aurum_final.depression s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN diabetes_date DATE DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.diabetes_date = (
	SELECT s.obsdate
	FROM aurum_final.diabetes s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    ORDER BY s.obsdate ASC
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN diabetes_years DECIMAL(4,1);

UPDATE aurum_final.cohort 
SET diabetes_years = DATEDIFF(indexdate, diabetes_date)/365
WHERE diabetes_date IS NOT NULL; 

ALTER TABLE aurum_final.cohort ADD COLUMN gord INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.gord = (
	SELECT 1
	FROM aurum_final.gord s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN hayfever INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.hayfever = (
	SELECT COUNT(*)
	FROM aurum_final.hayfever s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    AND DATEDIFF(s.obsdate, c.dob) > 14*365
); 

UPDATE aurum_final.cohort SET atopy = atopy+hayfever;

ALTER TABLE aurum_final.cohort DROP COLUMN hayfever;

ALTER TABLE aurum_final.cohort ADD COLUMN hf INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.hf = (
	SELECT 1
	FROM aurum_final.hf s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN hyperlipid INT DEFAULT NULL AFTER hf;

UPDATE aurum_final.cohort c
SET c.hyperlipid = (
	SELECT 1
	FROM aurum_final.hyperlipid s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN hypertension INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.hypertension = (
	SELECT 1
	FROM aurum_final.hypertension s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN mi INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.mi = (
	SELECT 1
	FROM aurum_final.mi s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN unstable_angina INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.unstable_angina = (
	SELECT 1
	FROM aurum_final.unstable_angina s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.obsdate) > 0
    LIMIT 1
); 

ALTER TABLE aurum_final.cohort ADD COLUMN ihd INT DEFAULT NULL;

UPDATE aurum_final.cohort
SET ihd = 1 WHERE (angina =1 OR mi = 1 OR unstable_angina = 1);

# Count prescriptions +/- 6 months (to not overlap with covid)


ALTER TABLE aurum_final.cohort ADD COLUMN ics INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.ics = (
	SELECT COUNT(*)
	FROM aurum_final.ics s
	WHERE c.patid = s.patid
	AND ABS(DATEDIFF(c.indexdate, s.issuedate)) <= 183
); 

ALTER TABLE aurum_final.cohort ADD COLUMN laba INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.laba = (
	SELECT COUNT(*)
	FROM aurum_final.laba s
	WHERE c.patid = s.patid
	AND ABS(DATEDIFF(c.indexdate, s.issuedate)) <= 183
); 

ALTER TABLE aurum_final.cohort ADD COLUMN lama INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.lama = (
	SELECT COUNT(*)
	FROM aurum_final.lama s
	WHERE c.patid = s.patid
	AND ABS(DATEDIFF(c.indexdate, s.issuedate)) <= 183
); 

ALTER TABLE aurum_final.cohort ADD COLUMN ltra INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.ltra = (
	SELECT COUNT(*)
	FROM aurum_final.lrta s
	WHERE c.patid = s.patid
	AND ABS(DATEDIFF(c.indexdate, s.issuedate)) <= 183
); 

ALTER TABLE aurum_final.cohort ADD COLUMN saba INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.saba = (
	SELECT COUNT(*)
	FROM aurum_final.saba s
	WHERE c.patid = s.patid
	AND ABS(DATEDIFF(c.indexdate, s.issuedate)) <= 183
); 

ALTER TABLE aurum_final.cohort ADD COLUMN sama INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.sama = (
	SELECT COUNT(*)
	FROM aurum_final.sama s
	WHERE c.patid = s.patid
	AND ABS(DATEDIFF(c.indexdate, s.issuedate)) <= 183
); 

ALTER TABLE aurum_final.cohort ADD COLUMN pdi INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.pdi = (
	SELECT COUNT(*)
	FROM aurum_final.theo s
	WHERE c.patid = s.patid
	AND ABS(DATEDIFF(c.indexdate, s.issuedate)) <= 183
); 

# Influenza vaccine in past year or following year.

ALTER TABLE aurum_final.cohort ADD COLUMN flu INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.flu = (
	SELECT 1
	FROM aurum_final.influenza s
	WHERE c.patid = s.patid
	AND ABS(DATEDIFF(c.indexdate, s.issuedate)) <= 365
    LIMIT 1
); 

# Pneumococcus vaccine in past 10 years or following year.

ALTER TABLE aurum_final.cohort ADD COLUMN pneumo INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.pneumo = (
	SELECT 1
	FROM aurum_final.pneumo s
	WHERE c.patid = s.patid
	AND DATEDIFF(c.indexdate, s.issuedate) <= 365*10
    AND DATEDIFF(c.indexdate, s.issuedate) > -365
    LIMIT 1
); 

# AE in different ways.

ALTER TABLE aurum_final.cohort ADD COLUMN ae_gp INT DEFAULT NULL;

UPDATE aurum_final.cohort c
SET c.ae_gp = (
	SELECT COUNT(*)
	FROM aurum_final.ae_gp_cohort s
	WHERE c.patid = s.patid
); 


SELECT COUNT(*) FROM aurum_final.cohort 
WHERE fev1_per_pred IS NOT NULL AND eos_count IS NOT NULL AND neut_count IS NOT NULL AND bmi IS NOT NULL;
#284,782 remain

SELECT COUNT(*) FROM aurum_final.cohort
WHERE eos_count IS NOT NULL AND neut_count IS NOT NULL AND bmi IS NOT NULL;
# 642,388 remain