
# Match gender coding in aurum

UPDATE ukb.cohort
SET gender = 2 WHERE gender = 0;


ALTER TABLE ukb.cohort 
ADD COLUMN cod CHAR(5) DEFAULT NULL AFTER dod;

UPDATE ukb.cohort c
JOIN ukb.death d
SET c.cod = d.cod
WHERE c.eid = d.eid;

ALTER TABLE ukb.cohort 
ADD COLUMN age_death DECIMAL(3,1) DEFAULT NULL AFTER cod;

UPDATE ukb.cohort c
JOIN ukb.death d
SET c.age_death = d.age_death
WHERE c.eid = d.eid;

ALTER TABLE ukb.cohort ADD COLUMN age DECIMAL(4,1) DEFAULT NULL AFTER eid;
UPDATE ukb.cohort SET age = (DATEDIFF(indexdate, dob))/365;

# Add variables to main cohort table +/- 6 months from index date

ALTER TABLE ukb.cohort ADD COLUMN bmi DECIMAL(8,3) DEFAULT NULL;

UPDATE ukb.cohort c
SET c.bmi = (
	SELECT v.value1
	FROM ukb.bmi_gp v
	WHERE v.eid = c.eid
	AND ABS(DATEDIFF(v.event_dt, c.indexdate)) <= 365*2
	ORDER BY ABS(DATEDIFF(v.event_dt, c.indexdate)) ASC
	LIMIT 1
);

ALTER TABLE ukb.cohort ADD COLUMN weight DECIMAL(8,3) DEFAULT NULL;

UPDATE ukb.cohort c
SET c.weight = (
	SELECT v.value1
	FROM ukb.weight_gp v
	WHERE v.eid = c.eid
	AND ABS(DATEDIFF(v.event_dt, c.indexdate)) <= 365*2
	ORDER BY ABS(DATEDIFF(v.event_dt, c.indexdate)) ASC
	LIMIT 1
);

ALTER TABLE ukb.cohort
ADD COLUMN height DECIMAL(8,3) DEFAULT NULL;

UPDATE ukb.cohort c
JOIN ukb.median_height h
SET c.height = h.median
WHERE c.eid = h.eid; 

ALTER TABLE ukb.cohort ADD COLUMN bmi_calc DECIMAL(8,3) DEFAULT NULL AFTER bmi;

UPDATE ukb.cohort
SET bmi_calc = ((weight/height)/height)*10000
WHERE weight IS NOT NULL AND height IS NOT NULL;

ALTER TABLE ukb.cohort ADD COLUMN bmi_final DECIMAL(8,3) DEFAULT NULL AFTER bmi_calc;

UPDATE ukb.cohort SET bmi_final = bmi WHERE bmi_calc IS NULL AND bmi IS NOT NULL;

UPDATE ukb.cohort SET bmi_final = bmi_calc 
WHERE bmi IS NULL AND bmi_calc BETWEEN 12 and 100;

UPDATE ukb.cohort SET bmi_final = bmi WHERE ABS(bmi_calc - bmi) < 0.5 
AND bmi IS NOT NULL AND bmi_calc IS NOT NULL;

UPDATE ukb.cohort SET bmi_final = LEAST(bmi, bmi_calc) WHERE ABS(bmi_calc - bmi) >= 0.5 
AND bmi IS NOT NULL AND bmi_calc BETWEEN 12 and 100;

ALTER TABLE ukb.cohort DROP COLUMN bmi;
ALTER TABLE ukb.cohort DROP COLUMN bmi_calc;
ALTER TABLE ukb.cohort DROP COLUMN weight;
ALTER TABLE ukb.cohort RENAME COLUMN bmi_final TO bmi;


ALTER TABLE ukb.cohort
ADD COLUMN fev1 DECIMAL(7,3) DEFAULT NULL,
ADD COLUMN fev1_percent_pred DECIMAL(7,3) DEFAULT NULL;

UPDATE ukb.cohort c
SET c.fev1 = (
	SELECT MAX(f.value1)
	FROM ukb.fev1_gp f
	WHERE c.eid = f.eid
	AND ABS(DATEDIFF(f.event_dt, c.indexdate)) <= 365*2
); 

UPDATE ukb.cohort c
SET c.fev1_percent_pred = (
	SELECT MAX(f.value1)
	FROM ukb.fev1_per_pred_gp f
	WHERE c.eid = f.eid
	AND ABS(DATEDIFF(f.event_dt, c.indexdate)) <= 365*2
); 


ALTER TABLE ukb.cohort ADD COLUMN fev1_pred DECIMAL(7,3) DEFAULT NULL AFTER fev1;

UPDATE ukb.cohort
SET fev1_pred = (0.043*height - 0.029*age - 2.49)*1000
WHERE height IS NOT NULL and gender = 1;

UPDATE ukb.cohort
SET fev1_pred = (0.0466*height - 0.026*age - 3.28)*1000
WHERE height IS NOT NULL and gender = 2;

ALTER TABLE ukb.cohort ADD COLUMN fev1_percent_calc DECIMAL(7,3) DEFAULT NULL AFTER fev1_pred;

UPDATE ukb.cohort
SET fev1_percent_calc = 100*(fev1/fev1_pred)
WHERE fev1 IS NOT NULL and fev1_pred IS NOT NULL;

UPDATE ukb.cohort
SET fev1 = fev1_percent_pred
WHERE fev1_percent_pred <7 AND fev1 IS NULL;

UPDATE ukb.cohort
SET fev1_percent_pred = NULL
WHERE fev1_percent_pred <7;

UPDATE ukb.cohort
SET fev1_percent_pred = NULL
WHERE fev1_percent_pred >200;

UPDATE ukb.cohort
SET fev1_percent_calc = NULL
WHERE fev1_percent_calc >200;

ALTER TABLE ukb.cohort ADD COLUMN fev1_per_final DECIMAL(7,3) DEFAULT NULL AFTER fev1_percent_calc;

UPDATE ukb.cohort SET fev1_per_final = fev1_percent_pred 
WHERE fev1_percent_calc IS NULL
AND fev1_percent_pred BETWEEN 10 AND 200;

UPDATE ukb.cohort SET fev1_per_final = fev1_percent_calc 
WHERE fev1_percent_pred IS NULL 
AND fev1_percent_calc BETWEEN 10 AND 200;

UPDATE ukb.cohort SET fev1_per_final = fev1_percent_calc 
WHERE ABS(fev1_percent_calc - fev1_percent_pred) < 20
AND fev1_percent_calc IS NOT NULL AND fev1_percent_calc BETWEEN 10 AND 200;


UPDATE ukb.cohort SET fev1_per_final = GREATEST(fev1_percent_pred, fev1_percent_calc) 
WHERE ABS(fev1_percent_calc - fev1_percent_pred) >= 20
AND fev1_percent_calc IS NOT NULL AND fev1_percent_pred IS NOT NULL;

UPDATE ukb.cohort SET fev1_per_final = fev1_percent_pred
WHERE fev1_per_final > 130 AND fev1_percent_pred < 110;

UPDATE ukb.cohort SET fev1_per_final = fev1_percent_calc
WHERE fev1_per_final > 130 AND fev1_percent_calc < 110;

ALTER TABLE ukb.cohort DROP COLUMN fev1_percent_pred;
ALTER TABLE ukb.cohort DROP COLUMN fev1_percent_calc;
ALTER TABLE ukb.cohort DROP COLUMN fev1;
ALTER TABLE ukb.cohort DROP COLUMN fev1_pred;
ALTER TABLE ukb.cohort DROP COLUMN height;
ALTER TABLE ukb.cohort RENAME COLUMN fev1_per_final TO fev1_per_pred;

ALTER TABLE ukb.cohort
ADD COLUMN eos_count DECIMAL(7,3) DEFAULT NULL,
ADD COLUMN neut_count DECIMAL(7,3) DEFAULT NULL;

UPDATE ukb.cohort c
JOIN ukb.median_eos_2y e
SET c.eos_count = e.median_eos
WHERE c.eid = e.eid; 

UPDATE ukb.cohort c
JOIN ukb.median_neut_2y n
SET c.neut_count = n.median_neut
WHERE c.eid = n.eid; 

ALTER TABLE ukb.cohort ADD COLUMN asthma_p DATE DEFAULT NULL AFTER neut_count;

UPDATE ukb.cohort c
SET c.asthma_p = (
	SELECT MIN(s.event_dt)
	FROM ukb.asthma_gp s
	WHERE c.eid = s.eid
	AND s.event_dt < DATE_ADD(c.dob, INTERVAL 18 YEAR)
); 

ALTER TABLE ukb.cohort ADD COLUMN asthma_hx DATE DEFAULT NULL AFTER asthma_p;

UPDATE ukb.cohort c
SET c.asthma_hx = (
	SELECT MIN(s.event_dt)
	FROM ukb.asthma_gp s
	WHERE c.eid = s.eid
	AND s.event_dt < indexdate
); 

ALTER TABLE ukb.cohort ADD COLUMN smoke_curr_date DATE DEFAULT NULL;
ALTER TABLE ukb.cohort ADD COLUMN smoke_ex_date DATE DEFAULT NULL;
ALTER TABLE ukb.cohort ADD COLUMN smoking INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.smoke_curr_date = (
	SELECT s.event_dt
	FROM ukb.smoking_curr_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) >= -365
    ORDER BY DATEDIFF(c.indexdate, s.event_dt) ASC
    LIMIT 1
); 

UPDATE ukb.cohort c
SET c.smoke_ex_date = (
	SELECT s.event_dt
	FROM ukb.smoking_ex_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) >= -365
    ORDER BY DATEDIFF(c.indexdate, s.event_dt) ASC
    LIMIT 1
); 

UPDATE ukb.cohort c
SET c.smoking = 1 
WHERE smoke_curr_date IS NOT NULL
AND (DATEDIFF(smoke_ex_date, smoke_curr_date) <= 0
OR smoke_ex_date IS NULL);

UPDATE ukb.cohort c
SET c.smoking = 2
WHERE smoke_ex_date IS NOT NULL 
AND (DATEDIFF(smoke_ex_date, smoke_curr_date) > 0
OR smoke_curr_date IS NULL);

ALTER TABLE ukb.cohort ADD COLUMN af INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.af = (
	SELECT 1
	FROM ukb.af_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    LIMIT 1
); 

ALTER TABLE ukb.cohort ADD COLUMN angina INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.angina = (
	SELECT 1
	FROM ukb.angina_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    LIMIT 1
); 

ALTER TABLE ukb.cohort ADD COLUMN anxiety INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.anxiety = (
	SELECT 1
	FROM ukb.anxiety_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    LIMIT 1
); 


ALTER TABLE ukb.cohort ADD COLUMN atopy INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.atopy = (
	SELECT COUNT(*)
	FROM ukb.atopy_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    AND DATEDIFF(s.event_dt, c.dob) > 14*365
); 


ALTER TABLE ukb.cohort ADD COLUMN depression INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.depression = (
	SELECT 1
	FROM ukb.depression_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    LIMIT 1
); 

ALTER TABLE ukb.cohort ADD COLUMN diabetes_date DATE DEFAULT NULL;

UPDATE ukb.cohort c
SET c.diabetes_date = (
	SELECT s.event_dt
	FROM ukb.diabetes_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    ORDER BY s.event_dt ASC
    LIMIT 1
); 

ALTER TABLE ukb.cohort ADD COLUMN diabetes_years DECIMAL(4,1);

UPDATE ukb.cohort 
SET diabetes_years = DATEDIFF(indexdate, diabetes_date)/365
WHERE diabetes_date IS NOT NULL; 


ALTER TABLE ukb.cohort ADD COLUMN gord INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.gord = (
	SELECT 1
	FROM ukb.gord_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    LIMIT 1
); 


ALTER TABLE ukb.cohort ADD COLUMN hf INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.hf = (
	SELECT 1
	FROM ukb.hf_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    LIMIT 1
); 

ALTER TABLE ukb.cohort ADD COLUMN hyperlipid INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.hyperlipid = (
	SELECT 1
	FROM ukb.hyperlipid_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    LIMIT 1
); 

ALTER TABLE ukb.cohort ADD COLUMN hypertension INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.hypertension = (
	SELECT 1
	FROM ukb.hypertension_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    LIMIT 1
); 

ALTER TABLE ukb.cohort ADD COLUMN mi INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.mi = (
	SELECT 1
	FROM ukb.mi_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.event_dt) > 0
    LIMIT 1
); 

ALTER TABLE ukb.cohort ADD COLUMN ihd INT DEFAULT NULL;

UPDATE ukb.cohort
SET ihd = 1 WHERE (angina =1 OR mi = 1);

# Count prescriptions

ALTER TABLE ukb.cohort ADD COLUMN ics INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.ics = (
	SELECT COUNT(*)
	FROM ukb.ics_gp s
	WHERE c.eid = s.eid
	AND ABS(DATEDIFF(c.indexdate, s.issue_date)) <= 365
); 

ALTER TABLE ukb.cohort ADD COLUMN laba INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.laba = (
	SELECT COUNT(*)
	FROM ukb.laba_gp s
	WHERE c.eid = s.eid
	AND ABS(DATEDIFF(c.indexdate, s.issue_date)) <= 365
); 

ALTER TABLE ukb.cohort ADD COLUMN lama INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.lama = (
	SELECT COUNT(*)
	FROM ukb.lama_gp s
	WHERE c.eid = s.eid
	AND ABS(DATEDIFF(c.indexdate, s.issue_date)) <= 365
); 

ALTER TABLE ukb.cohort ADD COLUMN ltra INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.ltra = (
	SELECT COUNT(*)
	FROM ukb.ltra_gp s
	WHERE c.eid = s.eid
	AND ABS(DATEDIFF(c.indexdate, s.issue_date)) <= 365
); 

ALTER TABLE ukb.cohort ADD COLUMN saba INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.saba = (
	SELECT COUNT(*)
	FROM ukb.saba_gp s
	WHERE c.eid = s.eid
	AND ABS(DATEDIFF(c.indexdate, s.issue_date)) <= 365
); 

ALTER TABLE ukb.cohort ADD COLUMN sama INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.sama = (
	SELECT COUNT(*)
	FROM ukb.sama_gp s
	WHERE c.eid = s.eid
	AND ABS(DATEDIFF(c.indexdate, s.issue_date)) <= 365
); 

ALTER TABLE ukb.cohort ADD COLUMN pdi INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.pdi = (
	SELECT COUNT(*)
	FROM ukb.pdi_gp s
	WHERE c.eid = s.eid
	AND ABS(DATEDIFF(c.indexdate, s.issue_date)) <= 365
); 

# Influenza vaccine in past year or following year.

ALTER TABLE ukb.cohort ADD COLUMN flu INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.flu = (
	SELECT 1
	FROM ukb.flu_gp s
	WHERE c.eid = s.eid
	AND ABS(DATEDIFF(c.indexdate, s.issue_date)) <= 365
    LIMIT 1
); 

# Pneumococcus vaccine in past 10 years or following year.

ALTER TABLE ukb.cohort ADD COLUMN pneumo INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.pneumo = (
	SELECT 1
	FROM ukb.pneumo_gp s
	WHERE c.eid = s.eid
	AND DATEDIFF(c.indexdate, s.issue_date) <= 365*10
    AND DATEDIFF(c.indexdate, s.issue_date) > -365
    LIMIT 1
); 

# AE in different ways.

ALTER TABLE ukb.cohort ADD COLUMN ae_gp INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.ae_gp = (
	SELECT COUNT(*)
	FROM ukb.ae_gp_cohort s
	WHERE c.eid = s.eid
); 

ALTER TABLE ukb.cohort ADD COLUMN ae_hosp INT DEFAULT NULL;

UPDATE ukb.cohort c
SET c.ae_hosp = (
	SELECT COUNT(*)
	FROM ukb.resp_AE_admit s
	WHERE c.eid = s.eid
	AND s.epistart > c.indexdate
    AND s.epistart < exitdate
); 

SELECT COUNT(*) FROM ukb.cohort 
WHERE fev1_per_pred IS NOT NULL 
AND eos_count IS NOT NULL 
AND neut_count IS NOT NULL 
AND bmi IS NOT NULL;
# 2457 remain

SELECT COUNT(*) FROM ukb.cohort 
WHERE eos_count IS NOT NULL AND neut_count IS NOT  NULL AND bmi IS NOT NULL;
# 10894 remain