# Clean values for height

DELETE FROM aurum_final.height WHERE value = 0;
DELETE FROM aurum_final.height WHERE value > 245;
DELETE FROM aurum_final.height WHERE obsdate IS NULL;

#Inspect units

SELECT h.numunitid, l.description, count(h.patid) FROM aurum_final.height h
JOIN aurum_lookup.numunit l ON h.numunitid = l.numunitid GROUP BY h.numunitid;

# Small numbers of obscure units can go

DELETE from aurum_final.height WHERE numunitid NOT IN (122,173,408,432);

# Change meters to cm where there is clearly a wrong unit

UPDATE aurum_final.height
SET 
numunitid = 122
WHERE numunitid IN (173,432) AND value > 10 AND value < 240;

DELETE FROM aurum_final.height WHERE numunitid IN (173,432) AND value >= 2.29;

UPDATE aurum_final.height
SET
value = value*100,
numunitid = 122
WHERE numunitid IN (173,432);

UPDATE aurum_final.height
SET
value = value*100,
numunitid = 122
WHERE value < 7;

DELETE FROM aurum_final.height WHERE value >= 218;

DELETE FROM aurum_final.height WHERE value < 80;