from flask_sqlalchemy import SQLAlchemy

db = SQLAlchemy()

song_artists = db.Table(
    'song_artists',
    db.Column('song_id', db.Integer, db.ForeignKey('songs.song_id'), primary_key=True),
    db.Column('artist_id', db.Integer, db.ForeignKey('artists.artist_id'), primary_key=True)
)


class Artist(db.Model):
    __tablename__ = 'artists'
    artist_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(100), nullable=False)
    bio = db.Column(db.Text)

    songs = db.relationship(
        'Song',
        secondary=song_artists,
        backref=db.backref('artists', lazy=True)
    )

    albums = db.relationship(
        'Album',
        backref='artist',
        lazy=True
    )

    def to_dto(self):
        return {
            "artist_id": self.artist_id,
            "name": self.name,
            "bio": self.bio
        }


class Album(db.Model):
    __tablename__ = 'albums'
    album_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    title = db.Column(db.String(100), nullable=False)
    release_date = db.Column(db.Date)
    artist_id = db.Column(db.Integer, db.ForeignKey('artists.artist_id'), nullable=False)
    label_id = db.Column(db.Integer, nullable=False)

    def to_dto(self):
        return {
            "album_id": self.album_id,
            "title": self.title,
            "release_date": str(self.release_date) if self.release_date else None,
            "artist_id": self.artist_id,
            "label_id": self.label_id
        }


class Song(db.Model):
    __tablename__ = 'songs'
    song_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    title = db.Column(db.String(150), nullable=False)
    duration_sec = db.Column(db.Integer, nullable=False)

    def to_dto(self):
        return {
            "song_id": self.song_id,
            "title": self.title,
            "duration_sec": self.duration_sec
        }