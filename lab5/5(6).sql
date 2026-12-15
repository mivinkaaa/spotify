USE spotify_db;

DROP TABLE IF EXISTS extra_albums;
CREATE TABLE extra_albums (
    album_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    artist_id_ref INT NOT NULL
);

CREATE TABLE IF NOT EXISTS artists_delete_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    deleted_artist_name VARCHAR(100),
    deleted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TRIGGER IF EXISTS trg_extra_albums_insert_check;
DROP TRIGGER IF EXISTS trg_artists_delete_restrict_extra;
DROP TRIGGER IF EXISTS trg_prevent_song_delete;
DROP TRIGGER IF EXISTS trg_log_artist_delete;
DROP TRIGGER IF EXISTS trg_prevent_albums_update;

DROP PROCEDURE IF EXISTS InsertArtistParam;
DROP PROCEDURE IF EXISTS LinkSongToArtistByName;
DROP PROCEDURE IF EXISTS InsertTenAlbums;
DROP FUNCTION IF EXISTS GetAvgSongDuration;
DROP PROCEDURE IF EXISTS ShowAvgSongDuration;
DROP PROCEDURE IF EXISTS SplitSongsRandomly;

DELIMITER //

CREATE TRIGGER trg_extra_albums_insert_check
BEFORE INSERT ON extra_albums
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM artists WHERE artist_id = NEW.artist_id_ref) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Помилка цілісності: Артиста з таким ID не існує!';
    END IF;
END //

CREATE TRIGGER trg_artists_delete_restrict_extra
BEFORE DELETE ON artists
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM extra_albums WHERE artist_id_ref = OLD.artist_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Помилка цілісності: Не можна видалити артиста, у якого є альбоми!';
    END IF;
END //

CREATE TRIGGER trg_prevent_song_delete
BEFORE DELETE ON songs
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Видалення пісень заборонено політикою безпеки!';
END //

CREATE TRIGGER trg_log_artist_delete
AFTER DELETE ON artists
FOR EACH ROW
BEGIN
    INSERT INTO artists_delete_log (deleted_artist_name) VALUES (OLD.name);
END //

CREATE TRIGGER trg_prevent_albums_update
BEFORE UPDATE ON extra_albums
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Модифікація записів про альбоми заборонена!';
END //

CREATE PROCEDURE InsertArtistParam(
    IN p_name VARCHAR(100),
    IN p_bio TEXT
)
BEGIN
    INSERT INTO artists (name, bio) VALUES (p_name, p_bio);
END //

CREATE PROCEDURE LinkSongToArtistByName(
    IN p_song_title VARCHAR(150),
    IN p_artist_name VARCHAR(100)
)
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

CREATE PROCEDURE InsertTenAlbums()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_artist_id INT;

    SELECT MIN(artist_id) INTO v_artist_id FROM artists;

    IF v_artist_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'У таблиці artists немає жодного артиста!';
    END IF;

    WHILE i <= 10 DO
        INSERT INTO extra_albums (title, artist_id_ref) VALUES (CONCAT('Noname', i), v_artist_id);
        SET i = i + 1;
    END WHILE;
END //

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

CREATE PROCEDURE SplitSongsRandomly()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_song_id INT;
    DECLARE v_title VARCHAR(150);
    DECLARE v_duration INT;
    DECLARE v_table_name_1 VARCHAR(100);
    DECLARE v_table_name_2 VARCHAR(100);

    DECLARE cur_songs CURSOR FOR SELECT song_id, title, duration_sec FROM songs;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SET v_table_name_1 = CONCAT('songs_split_1_', DATE_FORMAT(NOW(), '%Y%m%d%H%M%S'));
    SET v_table_name_2 = CONCAT('songs_split_2_', DATE_FORMAT(NOW(), '%Y%m%d%H%M%S'));

    SET @sql1 = CONCAT('CREATE TABLE ', v_table_name_1, ' LIKE songs');
    PREPARE stmt1 FROM @sql1;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;

    SET @sql2 = CONCAT('CREATE TABLE ', v_table_name_2, ' LIKE songs');
    PREPARE stmt2 FROM @sql2;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;

    OPEN cur_songs;

    read_loop: LOOP
        FETCH cur_songs INTO v_song_id, v_title, v_duration;
        IF done THEN
            LEAVE read_loop;
        END IF;

        IF RAND() > 0.5 THEN
            SET @insert_sql = CONCAT('INSERT INTO ', v_table_name_1, ' (song_id, title, duration_sec) VALUES (?, ?, ?)');
        ELSE
            SET @insert_sql = CONCAT('INSERT INTO ', v_table_name_2, ' (song_id, title, duration_sec) VALUES (?, ?, ?)');
        END IF;

        SET @p_id = v_song_id, @p_title = v_title, @p_dur = v_duration;
        PREPARE stmt_insert FROM @insert_sql;
        EXECUTE stmt_insert USING @p_id, @p_title, @p_dur;
        DEALLOCATE PREPARE stmt_insert;
    END LOOP;

    CLOSE cur_songs;
END //

DELIMITER ;