USE spotify_db;

-- Створення нової таблиці з унікальною назвою
CREATE TABLE extra_albums (
    album_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    artist_id_ref INT NOT NULL
);

DELIMITER //

-- Тригер 1: Перевірка при INSERT (чи існує такий артист)
CREATE TRIGGER trg_extra_albums_insert_check
BEFORE INSERT ON extra_albums
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM artists WHERE artist_id = NEW.artist_id_ref) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Помилка цілісності: Артиста з таким ID не існує!';
    END IF;
END //

-- Тригер 2: Заборона видалення артиста, якщо у нього є альбоми в новій таблиці
CREATE TRIGGER trg_artists_delete_restrict_extra
BEFORE DELETE ON artists
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM extra_albums WHERE artist_id_ref = OLD.artist_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Помилка цілісності: Не можна видалити артиста, у якого є альбоми!';
    END IF;
END //

DELIMITER ;