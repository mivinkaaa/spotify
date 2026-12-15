USE spotify_db;

DELIMITER //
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
    
    -- Цикл курсора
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