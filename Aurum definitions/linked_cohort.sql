DROP TABLE IF EXISTS aurum_final.cohort_linked;

CREATE TABLE aurum_final.cohort_linked (
PRIMARY KEY (`patid`))
ENGINE=MyISAM
AS

SELECT
a.*

FROM aurum_final.cohort a
JOIN hes.linkage_eligibility h

ON h.patid = a. patid

WHERE h.hes_apc_e = 1 AND h.ons_death_e = 1 AND h.hes_ae_e = 1;

ALTER TABLE aurum_final.cohort_linked ADD COLUMN ons_dod DATE DEFAULT NULL AFTER cprd_ddate;

UPDATE aurum_final.cohort_linked c
JOIN hes.death_ons d
SET c.ons_dod = d.dod
WHERE c.patid = d.patid;

ALTER TABLE aurum_final.cohort_linked ADD COLUMN cod CHAR(5) DEFAULT NULL AFTER ons_dod;

UPDATE aurum_final.cohort_linked c
JOIN hes.death_ons d
SET c.cod = d.cause
WHERE c.patid = d.patid;

ALTER TABLE aurum_final.cohort_linked ADD COLUMN ae_hosp_hes INT DEFAULT NULL AFTER ae_gp;

UPDATE aurum_final.cohort_linked c
SET c.ae_hosp_hes = (
	SELECT COUNT(*)
	FROM hes.resp_AE_admit s
	WHERE c.patid = s.patid
	AND s.epistart > c.indexdate
    AND s.epiend < exitdate
); 

ALTER TABLE aurum_final.cohort_linked ADD COLUMN ed_attend_hes INT DEFAULT NULL AFTER ae_hosp_hes;

UPDATE aurum_final.cohort_linked c
SET c.ed_attend_hes = (
	SELECT COUNT(*)
	FROM hes.resp_ED_attend s
	WHERE c.patid = s.patid
	AND s.arrivaldate > c.indexdate
    AND s.arrivaldate < exitdate
); 

ALTER TABLE aurum_final.cohort_linked ADD COLUMN alled_attend_hes INT DEFAULT NULL AFTER ed_attend_hes;

UPDATE aurum_final.cohort_linked c
SET c.all_ed_attend_hes = (
	SELECT COUNT(*)
	FROM hes.allmed_ED_attend s
	WHERE c.patid = s.patid
	AND s.arrivaldate > c.indexdate
    AND s.arrivaldate < exitdate
); 