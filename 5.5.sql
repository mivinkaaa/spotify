USE spotify_db;

DROP TABLE IF EXISTS extra_albums;
CREATE TABLE extra_albums (
    album_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    artist_id_ref INT NOT NULL
) ENGINE=INNODB;

DROP TABLE IF EXISTS artists_delete_log;
CREATE TABLE artists_delete_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    deleted_artist_name VARCHAR(100) NOT NULL,
    deleted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=INNODB;

DELIMITER //

CREATE TRIGGER trg_extra_albums_before_insert
BEFORE INSERT ON extra_albums
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM artists WHERE artist_id = NEW.artist_id_ref) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Referenced artist_id does not exist in artists table';
    END IF;
END //

CREATE TRIGGER trg_extra_albums_before_update
BEFORE UPDATE ON extra_albums
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM artists WHERE artist_id = NEW.artist_id_ref) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Referenced artist_id does not exist in artists table';
    END IF;
END //

CREATE TRIGGER trg_songs_no_double_zero
BEFORE INSERT ON songs
FOR EACH ROW
BEGIN
    IF NEW.duration_sec % 100 = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Song duration cannot end with two zeros (00)';
    END IF;
END //

CREATE TRIGGER trg_artists_after_delete
AFTER DELETE ON artists
FOR EACH ROW
BEGIN
    INSERT INTO artists_delete_log (deleted_artist_name)
    VALUES (OLD.name);
END //

CREATE TRIGGER trg_genres_block_delete
BEFORE DELETE ON genres
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Deletion from genres table is prohibited';
END //

CREATE PROCEDURE InsertArtistParam(IN p_name VARCHAR(100), IN p_bio TEXT)
BEGIN
    INSERT INTO artists (name, bio) VALUES (p_name, p_bio);
END //

CREATE PROCEDURE LinkSongToArtistByName(IN p_song_title VARCHAR(150), IN p_artist_name VARCHAR(100))
BEGIN
    DECLARE v_song_id INT;
    DECLARE v_artist_id INT;

    SELECT song_id INTO v_song_id FROM songs WHERE title = p_song_title LIMIT 1;
    SELECT artist_id INTO v_artist_id FROM artists WHERE name = p_artist_name LIMIT 1;

    IF v_song_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Song not found';
    END IF;

    IF v_artist_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Artist not found';
    END IF;

    INSERT IGNORE INTO song_artists (song_id, artist_id) VALUES (v_song_id, v_artist_id);
END //

CREATE PROCEDURE InsertTenAlbums()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 10 DO
        INSERT INTO extra_albums (title, artist_id_ref)
        VALUES (CONCAT('Noname', i), 1);
        SET i = i + 1;
    END WHILE;
END //

CREATE FUNCTION GetAvgSongDuration()
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_avg DECIMAL(10, 2);
    SELECT AVG(duration_sec) INTO v_avg FROM songs;
    RETURN IFNULL(v_avg, 0.00);
END //

CREATE PROCEDURE ShowAvgSongDuration()
BEGIN
    SELECT GetAvgSongDuration() AS avg_duration;
END //

CREATE PROCEDURE SplitSongsRandomly()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_song_id INT;
    DECLARE v_title VARCHAR(150);
    DECLARE v_duration_sec INT;
    DECLARE v_album_id INT;
    DECLARE v_genre_id INT;
    DECLARE v_ts VARCHAR(20);
    DECLARE v_t1 VARCHAR(64);
    DECLARE v_t2 VARCHAR(64);

    DECLARE song_cursor CURSOR FOR
        SELECT song_id, title, duration_sec, album_id, genre_id FROM songs;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SET v_ts = DATE_FORMAT(NOW(), '%Y%m%d_%H%i%s');
    SET v_t1 = CONCAT('songs_part1_', v_ts);
    SET v_t2 = CONCAT('songs_part2_', v_ts);

    SET @sql1 = CONCAT('CREATE TABLE ', v_t1, ' LIKE songs');
    PREPARE stmt1 FROM @sql1;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;

    SET @sql2 = CONCAT('CREATE TABLE ', v_t2, ' LIKE songs');
    PREPARE stmt2 FROM @sql2;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;

    OPEN song_cursor;
    read_loop: LOOP
        FETCH song_cursor INTO v_song_id, v_title, v_duration_sec, v_album_id, v_genre_id;
        IF done THEN
            LEAVE read_loop;
        END IF;

        IF RAND() < 0.5 THEN
            SET @ins = CONCAT('INSERT INTO ', v_t1, ' VALUES (?, ?, ?, ?, ?)');
        ELSE
            SET @ins = CONCAT('INSERT INTO ', v_t2, ' VALUES (?, ?, ?, ?, ?)');
        END IF;

        SET @p1 = v_song_id;
        SET @p2 = v_title;
        SET @p3 = v_duration_sec;
        SET @p4 = v_album_id;
        SET @p5 = v_genre_id;

        PREPARE stmt_ins FROM @ins;
        EXECUTE stmt_ins USING @p1, @p2, @p3, @p4, @p5;
        DEALLOCATE PREPARE stmt_ins;
    END LOOP;
    CLOSE song_cursor;
END //

DELIMITER ;