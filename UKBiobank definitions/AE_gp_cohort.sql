DROP TABLE IF EXISTS ukb.ae_gp_cohort;

CREATE TABLE ukb.ae_gp_cohort (
PRIMARY KEY (`eid`, `event_dt`),
KEY (`eid`))
ENGINE=MyISAM
AS

SELECT
a.eid,
a.event_dt,
c.indexdate,
c.exitdate,
a.breathless,
a.cough,
a.sputum,
a.abx,
a.ocs,
a.ltri,
a.ae_code

FROM ukb.cohort c
JOIN ukb.ae_gp a

ON a.eid = c.eid

WHERE a.event_dt > c.indexdate

AND a.event_dt < c.exitdate;

DROP TABLE IF EXISTS ukb.ranked_episodes_gp;

CREATE TABLE ukb.ranked_episodes_gp (
PRIMARY KEY (`eid`, `event_dt`))
ENGINE=MyISAM
AS

SELECT

a.eid,
MIN(a.indexdate) AS indexdate,
MIN(a.exitdate) AS exitdate,
a.event_dt,
1 AS ae_status,
COUNT(*) AS episode

FROM ukb.ae_gp_cohort a

JOIN ukb.ae_gp_cohort b

ON a.eid = b.eid

AND a.event_dt >= b.event_dt

GROUP BY a.eid, a.event_dt;

INSERT INTO ukb.ranked_episodes_gp

SELECT 

eid,
indexdate,
exitdate,
exitdate,
0 AS ae_status,
1 AS episode

FROM ukb.cohort

WHERE ae_gp = 0;

DROP TABLE IF EXISTS ukb.ae_gp_cohort_fc;

CREATE TABLE ukb.ae_gp_cohort_fc (
PRIMARY KEY (`eid`, `event_dt`),
KEY (`eid`))
ENGINE=MyISAM
AS

SELECT
a.eid,
a.event_dt,
c.indexdate,
c.exitdate,
a.breathless,
a.cough,
a.sputum,
a.abx,
a.ocs,
a.ltri,
a.ae_code

FROM ukb.cohort c
JOIN ukb.ae_gp a

ON a.eid = c.eid

WHERE a.event_dt > c.indexdate

AND a.event_dt < c.exitdate

AND c.bmi IS NOT NULL

AND c.eos_count IS NOT NULL

AND neut_count IS NOT NULL;

DROP TABLE IF EXISTS ukb.ranked_episodes_gp_fc;

CREATE TABLE ukb.ranked_episodes_gp_fc (
PRIMARY KEY (`eid`, `event_dt`))
ENGINE=MyISAM
AS

SELECT

a.eid,
MIN(a.indexdate) AS indexdate,
MIN(a.exitdate) AS exitdate,
a.event_dt,
1 AS ae_status,
COUNT(*) AS episode

FROM ukb.ae_gp_cohort_fc a

JOIN ukb.ae_gp_cohort_fc b

ON a.eid = b.eid

AND a.event_dt >= b.event_dt

GROUP BY a.eid, a.event_dt;

INSERT INTO ukb.ranked_episodes_gp_fc

SELECT 

eid,
indexdate,
exitdate,
exitdate,
0 AS ae_status,
1 AS episode

FROM ukb.cohort

WHERE ae_gp = 0

AND bmi IS NOT NULL

AND eos_count IS NOT NULL

AND neut_count IS NOT NULL;