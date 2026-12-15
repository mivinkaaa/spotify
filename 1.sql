CREATE DATABASE IF NOT EXISTS spotify_db;
USE spotify_db;

DROP TABLE IF EXISTS listening_history;
DROP TABLE IF EXISTS playlist_songs;
DROP TABLE IF EXISTS playlists;
DROP TABLE IF EXISTS song_artists;
DROP TABLE IF EXISTS songs;
DROP TABLE IF EXISTS albums;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS artists;
DROP TABLE IF EXISTS labels;
DROP TABLE IF EXISTS genres;

CREATE TABLE genres (
    genre_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE = INNODB;

CREATE TABLE labels (
    label_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(50)
) ENGINE = INNODB;

CREATE TABLE artists (
    artist_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    bio TEXT
) ENGINE = INNODB;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE = INNODB;

CREATE TABLE albums (
    album_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    release_date DATE,
    artist_id INT NOT NULL,
    label_id INT NOT NULL,
    CONSTRAINT FK_album_artist FOREIGN KEY (artist_id) REFERENCES artists(artist_id) ON DELETE CASCADE,
    CONSTRAINT FK_album_label FOREIGN KEY (label_id) REFERENCES labels(label_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE TABLE songs (
    song_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    duration_sec INT NOT NULL,
    album_id INT NOT NULL,
    genre_id INT NOT NULL,
    CONSTRAINT FK_song_album FOREIGN KEY (album_id) REFERENCES albums(album_id) ON DELETE CASCADE,
    CONSTRAINT FK_song_genre FOREIGN KEY (genre_id) REFERENCES genres(genre_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE TABLE song_artists (
    song_id INT NOT NULL,
    artist_id INT NOT NULL,
    PRIMARY KEY (song_id, artist_id),
    CONSTRAINT FK_sa_song FOREIGN KEY (song_id) REFERENCES songs(song_id) ON DELETE CASCADE,
    CONSTRAINT FK_sa_artist FOREIGN KEY (artist_id) REFERENCES artists(artist_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE TABLE playlists (
    playlist_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    user_id INT NOT NULL,
    CONSTRAINT FK_playlist_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE TABLE playlist_songs (
    playlist_id INT NOT NULL,
    song_id INT NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (playlist_id, song_id),
    CONSTRAINT FK_ps_playlist FOREIGN KEY (playlist_id) REFERENCES playlists(playlist_id) ON DELETE CASCADE,
    CONSTRAINT FK_ps_song FOREIGN KEY (song_id) REFERENCES songs(song_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE TABLE listening_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    song_id INT NOT NULL,
    played_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_currently_playing BOOLEAN DEFAULT FALSE,
    CONSTRAINT FK_history_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT FK_history_song FOREIGN KEY (song_id) REFERENCES songs(song_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE INDEX idx_songs_duration ON songs(duration_sec);
CREATE INDEX idx_playlists_name ON playlists(name);
CREATE INDEX idx_users_email ON users(email);

INSERT INTO genres (name) VALUES 
('Pop'), ('Rock'), ('Hip-Hop'), ('Electronic'), ('R&B'), 
('Jazz'), ('Classical'), ('Indie'), ('Metal'), ('Reggae');

INSERT INTO labels (name, country) VALUES 
('Universal Music', 'USA'), ('Sony Music', 'USA'), ('Warner Music', 'UK'), 
('Def Jam', 'USA'), ('OVO Sound', 'Canada'), ('Columbia', 'USA'), 
('Republic', 'USA'), ('Interscope', 'USA'), ('Capitol', 'USA'), ('Atlantic', 'USA');

INSERT INTO artists (name, bio) VALUES 
('The Weeknd', 'Canadian singer'), ('Dua Lipa', 'English-Albanian singer'), 
('Drake', 'Canadian rapper'), ('Imagine Dragons', 'American pop rock band'), 
('Daft Punk', 'French electronic duo'), ('Eminem', 'American rapper'), 
('Adele', 'English singer-songwriter'), ('Ed Sheeran', 'English singer'), 
('Coldplay', 'British rock band'), ('Rihanna', 'Barbadian singer');

INSERT INTO users (username, email) VALUES 
('alex_music', 'alex@example.com'), ('maria_99', 'maria@example.com'), 
('john_doe', 'john@example.com'), ('olena_v', 'olena@example.com'), 
('dj_ivan', 'ivan@example.com'), ('music_lover', 'lover@example.com'), 
('rock_fan', 'rock@example.com'), ('hiphop_head', 'hiphop@example.com'), 
('pop_queen', 'pop@example.com'), ('classic_guy', 'classic@example.com');

INSERT INTO albums (title, release_date, artist_id, label_id) VALUES 
('After Hours', '2020-03-20', 1, 1), ('Future Nostalgia', '2020-03-27', 2, 3), 
('Scorpion', '2018-06-29', 3, 5), ('Evolve', '2017-06-23', 4, 1), 
('Discovery', '2001-03-12', 5, 2), ('The Eminem Show', '2002-05-26', 6, 8), 
('21', '2011-01-24', 7, 6), ('Divide', '2017-03-03', 8, 10), 
('Parachutes', '2000-07-10', 9, 9), ('Anti', '2016-01-28', 10, 4);

INSERT INTO songs (title, duration_sec, album_id, genre_id) VALUES 
('Blinding Lights', 200, 1, 1), ('Save Your Tears', 215, 1, 1), 
('Levitating', 203, 2, 1), ('Don''t Start Now', 183, 2, 1),
('Gods Plan', 198, 3, 3), ('In My Feelings', 217, 3, 3),
('Believer', 204, 4, 2), ('Thunder', 187, 4, 2),
('Harder, Better', 224, 5, 4), ('One More Time', 320, 5, 4),
('Without Me', 290, 6, 3), ('Rolling in the Deep', 228, 7, 1),
('Shape of You', 233, 8, 1), ('Yellow', 269, 9, 2),
('Work', 219, 10, 5), ('Starboy', 230, 1, 1),
('Die For You', 260, 1, 1), ('Physical', 193, 2, 1),
('Break My Heart', 221, 2, 1), ('Someone Like You', 285, 7, 1),
('Bad Habits', 231, 8, 1);

INSERT INTO song_artists (song_id, artist_id) VALUES 
(1, 1), (2, 1), (3, 2), (4, 2), (5, 3), 
(6, 3), (7, 4), (8, 4), (9, 5), (10, 5), 
(11, 6), (12, 7), (13, 8), (14, 9), (15, 10),
(16, 1), (17, 1), (18, 2), (19, 2), (20, 7), (21, 8);

INSERT INTO playlists (name, user_id) VALUES 
('My Top 2024', 1), ('Workout', 2), ('Chill Vibes', 3), 
('Party Hits', 4), ('Driving', 5), ('Study Focus', 6), 
('Rock Classics', 7), ('Rap God', 8), ('Pop Essentials', 9), ('Morning Coffee', 10);

INSERT INTO playlist_songs (playlist_id, song_id) VALUES 
(1, 1), (1, 3), (2, 5), (2, 7), (3, 2), 
(3, 14), (4, 3), (4, 4), (5, 1), (5, 9), 
(6, 12), (7, 14), (8, 11), (9, 2), (10, 13);

INSERT INTO listening_history (user_id, song_id, is_currently_playing) VALUES 
(1, 1, TRUE), (2, 5, FALSE), (3, 2, TRUE), (4, 3, FALSE), (5, 9, TRUE), 
(6, 12, FALSE), (7, 14, TRUE), (8, 11, FALSE), (9, 4, TRUE), (10, 13, FALSE),
(1, 3, FALSE), (2, 7, TRUE), (3, 14, FALSE), (4, 4, TRUE), (5, 1, FALSE);