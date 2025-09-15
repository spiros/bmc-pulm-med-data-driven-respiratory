# based on largest ever man in britain!

DELETE FROM aurum_final.bmi WHERE value > 100;
DELETE FROM aurum_final.bmi WHERE value <= 12;

SELECT * FROM aurum_final.bmi ORDER BY value DESC LIMIT 10;