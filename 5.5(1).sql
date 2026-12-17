USE spotify_db;

DROP PROCEDURE IF EXISTS SplitSongsRandomly;

DELIMITER //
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
            SET @ins = CONCAT('INSERT INTO ', v_t1, ' (song_id, title, duration_sec, album_id, genre_id) VALUES (?, ?, ?, ?, ?)');
        ELSE
            SET @ins = CONCAT('INSERT INTO ', v_t2, ' (song_id, title, duration_sec, album_id, genre_id) VALUES (?, ?, ?, ?, ?)');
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