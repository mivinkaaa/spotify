SET SQL_SAFE_UPDATES = 0;
DELETE FROM artists WHERE name = 'ТНМК';
SELECT * FROM artists_delete_log;
SET SQL_SAFE_UPDATES = 1;