USE spotify_db;

DELIMITER //
CREATE FUNCTION GetAvgSongDuration() RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_avg DECIMAL(10,2);
    SELECT AVG(duration_sec) INTO v_avg FROM songs;
    RETURN IFNULL(v_avg, 0);
END //

CREATE PROCEDURE ShowAvgSongDuration()
BEGIN
    SELECT GetAvgSongDuration() AS average_duration;
END //
DELIMITER ;