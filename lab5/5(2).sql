USE spotify_db;

DELIMITER //
CREATE PROCEDURE InsertTenAlbums()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_artist_id INT;
    
  
    SELECT MIN(artist_id) INTO v_artist_id FROM artists;
    
    WHILE i <= 10 DO
        INSERT INTO extra_albums (title, artist_id_ref) VALUES (CONCAT('Noname', i), v_artist_id);
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;