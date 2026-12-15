-- Підключаємось до нашої бази Spotify
USE spotify_db;

-- 1.Завдання: Вивести всі пісні альбому з ID=2, тривалість яких менше 5 хв.
SELECT title, duration_sec 
FROM songs 
WHERE album_id = 2 AND duration_sec < 300;


-- 2.Завдання: Обчислити середню тривалість пісень кожного виконавця.
SELECT a.name AS artist_name, AVG(s.duration_sec) AS avg_duration_seconds
FROM artists a
JOIN song_artists sa ON a.artist_id = sa.artist_id
JOIN songs s ON sa.song_id = s.song_id
GROUP BY a.artist_id, a.name;



SELECT g.name AS genre_name, COUNT(s.song_id) AS songs_count
FROM genres g
JOIN songs s ON g.genre_id = s.genre_id
GROUP BY g.genre_id, g.name
HAVING COUNT(s.song_id) > 10;


-- 4.Завдання: Вивести усі пісні разом із виконавцями, альбомами та плейлистами, до яких вони входять.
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