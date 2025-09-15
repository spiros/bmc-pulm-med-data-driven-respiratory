# Clean values for weight

DELETE FROM aurum_final.weight WHERE value > 100000;
DELETE FROM aurum_final.weight WHERE value <= 10;

UPDATE aurum_final.weight SET value = value/1000 WHERE value > 10000;

#Inspect units

SELECT w.numunitid, l.description, count(w.patid) FROM aurum_final.weight w
JOIN aurum_lookup.numunit l ON w.numunitid = l.numunitid GROUP BY w.numunitid;

# Change stone to kg

UPDATE aurum_final.weight 
SET 
value = value*6.35029,
numunitid = 156 
WHERE numunitid IN (1691, 3381, 2318, 6265);

# Small numbers of obscure units can go

DELETE from aurum_final.weight WHERE numunitid NOT IN (156, 827, 1788, 1778, 3283);

# Based on heaviest man in Britain
DELETE FROM aurum_final.weight WHERE value > 350;
