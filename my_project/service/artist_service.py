from my_project.dao.artist_dao import ArtistDAO


class ArtistService:
    def __init__(self):
        self.dao = ArtistDAO()

    def get_all_artists(self):
        return [artist.to_dto() for artist in self.dao.get_all()]

    def get_artist(self, artist_id):
        artist = self.dao.get_by_id(artist_id)
        return artist.to_dto() if artist else None

    def create_artist(self, data):
        if not data or not data.get('name'):
            raise ValueError("Field 'name' is required")
        artist = self.dao.create(data)
        return artist.to_dto()

    def update_artist(self, artist_id, data):
        if not data:
            raise ValueError("Request body is empty")
        artist = self.dao.update(artist_id, data)
        return artist.to_dto() if artist else None

    def delete_artist(self, artist_id):
        return self.dao.delete(artist_id)

    def get_artist_songs(self, artist_id):
        songs = self.dao.get_songs_by_artist(artist_id)
        if songs is None:
            return None
        return [song.to_dto() for song in songs]

    def get_artist_albums(self, artist_id):
        albums = self.dao.get_albums_by_artist(artist_id)
        if albums is None:
            return None
        return [album.to_dto() for album in albums]

    def insert_artist_param(self, data):
        if not data or not data.get('name'):
            raise ValueError("Field 'name' is required")
        self.dao.call_insert_artist_param(data['name'], data.get('bio', ''))

    def link_song_to_artist(self, data):
        if not data or not data.get('song_title') or not data.get('artist_name'):
            raise ValueError("Fields 'song_title' and 'artist_name' are required")
        self.dao.call_link_song_to_artist(data['song_title'], data['artist_name'])

    def insert_ten_albums(self):
        self.dao.call_insert_ten_albums()

    def get_avg_song_duration(self):
        return self.dao.call_show_avg_song_duration()

    def split_songs_randomly(self):
        self.dao.call_split_songs_randomly()