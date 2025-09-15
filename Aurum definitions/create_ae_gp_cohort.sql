DROP TABLE IF EXISTS aurum_final.ae_gp_cohort;

CREATE TABLE aurum_final.ae_gp_cohort (
PRIMARY KEY (`patid`, `obsdate`),
KEY (`patid`))
ENGINE=MyISAM
AS

SELECT
a.patid,
a.obsdate,
c.indexdate,
c.exitdate,
a.breathless,
a.cough,
a.sputum,
a.abx,
a.ocs,
a.ltri,
a.ae_code

FROM aurum_final.cohort c
JOIN aurum_final.ae_gp a

ON a.patid = c.patid

WHERE a.obsdate > c.indexdate

AND a.obsdate < c.exitdate;

DROP TABLE IF EXISTS aurum_final.ranked_episodes_gp;

CREATE TABLE aurum_final.ranked_episodes_gp (
PRIMARY KEY (`patid`, `obsdate`))
ENGINE=MyISAM
AS

SELECT

a.patid,
MIN(a.indexdate) AS indexdate,
MIN(a.exitdate) AS exitdate,
a.obsdate,
1 AS ae_status,
COUNT(*) AS episode

FROM aurum_final.ae_gp_cohort a

JOIN aurum_final.ae_gp_cohort b

ON a.patid = b.patid

AND a.obsdate >= b.obsdate

GROUP BY a.patid, a.obsdate;

INSERT INTO aurum_final.ranked_episodes_gp

SELECT 

patid,
indexdate,
exitdate,
exitdate,
0 AS ae_status,
1 AS episode

FROM aurum_final.cohort

WHERE ae_gp = 0;

DROP TABLE IF EXISTS aurum_final.ae_gp_cohort_fc;

CREATE TABLE aurum_final.ae_gp_cohort_fc (
PRIMARY KEY (`patid`, `obsdate`),
KEY (`patid`))
ENGINE=MyISAM
AS

SELECT
a.patid,
a.obsdate,
c.indexdate,
c.exitdate,
a.breathless,
a.cough,
a.sputum,
a.abx,
a.ocs,
a.ltri,
a.ae_code

FROM aurum_final.cohort c
JOIN aurum_final.ae_gp_cohort a

ON a.patid = c.patid

WHERE a.obsdate > c.indexdate

AND a.obsdate < c.exitdate

AND c.bmi IS NOT NULL

AND c.eos_count IS NOT NULL 

AND c.neut_count IS NOT NULL;

DROP TABLE IF EXISTS aurum_final.ranked_episodes_gp_fc;

CREATE TABLE aurum_final.ranked_episodes_gp_fc (
PRIMARY KEY (`patid`, `obsdate`))
ENGINE=MyISAM
AS

SELECT

a.patid,
MIN(a.indexdate) AS indexdate,
MIN(a.exitdate) AS exitdate,
a.obsdate,
1 AS ae_status,
COUNT(*) AS episode

FROM aurum_final.ae_gp_cohort_fc a

JOIN aurum_final.ae_gp_cohort_fc b

ON a.patid = b.patid

AND a.obsdate >= b.obsdate

GROUP BY a.patid, a.obsdate;

INSERT INTO aurum_final.ranked_episodes_gp_fc

SELECT 

patid,
indexdate,
exitdate,
exitdate,
0 AS ae_status,
1 AS episode

FROM aurum_final.cohort

WHERE ae_gp = 0

AND bmi IS NOT NULL

AND eos_count IS NOT NULL

AND neut_count IS NOT NULL;