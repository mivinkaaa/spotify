from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from my_project.domain.models import db, Artist


class ArtistDAO:
    def get_all(self):
        return Artist.query.all()

    def get_by_id(self, artist_id):
        return db.session.get(Artist, artist_id)

    def create(self, artist_data):
        try:
            new_artist = Artist(
                name=artist_data['name'],
                bio=artist_data.get('bio', '')
            )
            db.session.add(new_artist)
            db.session.commit()
            return new_artist
        except SQLAlchemyError as e:
            db.session.rollback()
            raise ValueError(str(e.orig) if hasattr(e, 'orig') else str(e))

    def update(self, artist_id, artist_data):
        artist = self.get_by_id(artist_id)
        if not artist:
            return None
        try:
            artist.name = artist_data.get('name', artist.name)
            artist.bio = artist_data.get('bio', artist.bio)
            db.session.commit()
            return artist
        except SQLAlchemyError as e:
            db.session.rollback()
            raise ValueError(str(e.orig) if hasattr(e, 'orig') else str(e))

    def delete(self, artist_id):
        artist = self.get_by_id(artist_id)
        if not artist:
            return False
        try:
            db.session.delete(artist)
            db.session.commit()
            return True
        except SQLAlchemyError as e:
            db.session.rollback()
            raise ValueError(str(e.orig) if hasattr(e, 'orig') else str(e))

    def get_songs_by_artist(self, artist_id):
        artist = self.get_by_id(artist_id)
        if not artist:
            return None
        return artist.songs

    def get_albums_by_artist(self, artist_id):
        artist = self.get_by_id(artist_id)
        if not artist:
            return None
        return artist.extra_albums

    def call_insert_artist_param(self, name, bio):
        try:
            db.session.execute(
                text("CALL InsertArtistParam(:name, :bio)"),
                {"name": name, "bio": bio}
            )
            db.session.commit()
        except SQLAlchemyError as e:
            db.session.rollback()
            raise ValueError(str(e.orig) if hasattr(e, 'orig') else str(e))

    def call_link_song_to_artist(self, song_title, artist_name):
        try:
            db.session.execute(
                text("CALL LinkSongToArtistByName(:song_title, :artist_name)"),
                {"song_title": song_title, "artist_name": artist_name}
            )
            db.session.commit()
        except SQLAlchemyError as e:
            db.session.rollback()
            raise ValueError(str(e.orig) if hasattr(e, 'orig') else str(e))

    def call_insert_ten_albums(self):
        try:
            db.session.execute(text("CALL InsertTenAlbums()"))
            db.session.commit()
        except SQLAlchemyError as e:
            db.session.rollback()
            raise ValueError(str(e.orig) if hasattr(e, 'orig') else str(e))

    def call_show_avg_song_duration(self):
        try:
            result = db.session.execute(text("CALL ShowAvgSongDuration()")).fetchone()
            db.session.commit()
            return float(result[0]) if result and result[0] is not None else 0.0
        except SQLAlchemyError as e:
            db.session.rollback()
            raise ValueError(str(e.orig) if hasattr(e, 'orig') else str(e))

    def call_split_songs_randomly(self):
        try:
            db.session.execute(text("CALL SplitSongsRandomly()"))
            db.session.commit()
        except SQLAlchemyError as e:
            db.session.rollback()
            raise ValueError(str(e.orig) if hasattr(e, 'orig') else str(e))