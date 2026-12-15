-- Підключаємось до бази Spotify
USE spotify_db;

-- Додаємо ще 6 пісень у жанр Pop (genre_id = 1), щоб у 3-му завданні було > 10 пісень
INSERT INTO songs (title, duration_sec, album_id, genre_id) VALUES 
('Starboy', 230, 1, 1),
('Die For You', 260, 1, 1),
('Physical', 193, 2, 1),
('Break My Heart', 221, 2, 1),
('Someone Like You', 285, 7, 1),
('Bad Habits', 231, 8, 1);

-- 1. Завдання: Вивести всі пісні альбому з ID=2, тривалість яких менше 5 хв.
SELECT title, duration_sec 
FROM songs 
WHERE album_id = 2 AND duration_sec < 300;

-- 2. Завдання: Обчислити середню тривалість пісень кожного виконавця.
SELECT a.name AS artist_name, AVG(s.duration_sec) AS avg_duration_seconds
FROM artists a
JOIN song_artists sa ON a.artist_id = sa.artist_id
JOIN songs s ON sa.song_id = s.song_id
GROUP BY a.artist_id, a.name;

-- 3. Завдання: Підрахувати кількість пісень у кожному жанрі та вивести лише ті, де їх більше 10.
SELECT g.name AS genre_name, COUNT(s.song_id) AS songs_count
FROM genres g
JOIN songs s ON g.genre_id = s.genre_id
GROUP BY g.genre_id, g.name
HAVING COUNT(s.song_id) > 10;

-- 4. Завдання: Вивести усі пісні разом із виконавцями, альбомами та плейлистами, до яких вони входять.
SELECT s.title AS song_title, 
       a.name AS artist_name, 
       al.title AS album_title, 
       p.name AS playlist_name
FROM songs s
JOIN song_artists sa ON s.song_id = sa.song_id
JOIN artists a ON sa.artist_id = a.artist_id
JOIN albums al ON s.album_id = al.album_id
JOIN playlist_songs ps ON s.song_id = ps.song_id
JOIN playlists p ON ps.playlist_id = p.playlist_id;

-- 5. Завдання: Знайти топ-10 найпопулярніших виконавців у плейлистах.
SELECT a.name AS artist_name, 
       (SELECT COUNT(*) 
        FROM playlist_songs ps 
        JOIN song_artists sa ON ps.song_id = sa.song_id 
        WHERE sa.artist_id = a.artist_id) AS playlist_appearances
FROM artists a
ORDER BY playlist_appearances DESC
LIMIT 10;