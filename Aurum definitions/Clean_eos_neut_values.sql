SELECT h.numunitid, l.description, count(h.patid) FROM aurum_final.eosinophils h
JOIN aurum_lookup.numunit l ON h.numunitid = l.numunitid GROUP BY h.numunitid;

# Remove definite % WBC values
DELETE FROM aurum_final.eosinophils WHERE numunitid IN (1,246,1094,358);
DELETE FROM aurum_final.neutrophils WHERE numunitid IN (1,246,1094,358);

# Delete weird values 
DELETE FROM aurum_final.eosinophils WHERE value>10;

# Delete negative
DELETE FROM aurum_final.eosinophils WHERE value<0;

# Delete weird units

DELETE FROM aurum_final.eosinophils WHERE numunitid NOT IN (
	77,307,82,305,321,69,884,714, 6, 431, 76, 323, 335, 1250, 433,682,585,392,1243,
    1640,14658,1681,1045,821,1354,14659,79,933,1103,1133,1256,1113,1194,1034,1581,6631,1271,7048,1426,1626,6580
    );
    
DELETE FROM aurum_final.neutrophils WHERE numunitid NOT IN (
	77,307,82,305,321,69,884,714, 6, 431, 76, 323, 335, 1250, 433,682,585,392,1243,
    1640,14658,1681,1045,821,1354,14659,79,933,1103,1133,1256,1113,1194,1034,1581,6631,1271,7048,1426,1626,6580
    );
    
SELECT COUNT(*) FROM aurum_final.eosinophils WHERE value > 2;

SELECT COUNT(*) FROM aurum_final.eosinophils WHERE value > 50;