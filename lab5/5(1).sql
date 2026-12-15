USE spotify_db;

DELIMITER //
CREATE PROCEDURE LinkSongToArtistByName(IN p_song_title VARCHAR(150), IN p_artist_name VARCHAR(100))
BEGIN
    DECLARE v_song_id INT;
    DECLARE v_artist_id INT;
    
    SELECT song_id INTO v_song_id FROM songs WHERE title = p_song_title LIMIT 1;
    SELECT artist_id INTO v_artist_id FROM artists WHERE name = p_artist_name LIMIT 1;
    
    IF v_song_id IS NOT NULL AND v_artist_id IS NOT NULL THEN
        INSERT IGNORE INTO song_artists (song_id, artist_id) VALUES (v_song_id, v_artist_id);
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Пісню або артиста не знайдено!';
    END IF;
END //
DELIMITER ;