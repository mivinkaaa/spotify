from my_project.dao.artist_dao import ArtistDAO

class ArtistService:
    def __init__(self):
        self.dao = ArtistDAO()
        
    def get_all_artists(self):
        artists = self.dao.get_all()
        return [artist.to_dto() for artist in artists]
        
    def get_artist(self, artist_id):
        artist = self.dao.get_by_id(artist_id)
        return artist.to_dto() if artist else None
        
    def create_artist(self, data):
        artist = self.dao.create(data)
        return artist.to_dto()
        
    def update_artist(self, artist_id, data):
        artist = self.dao.update(artist_id, data)
        return artist.to_dto() if artist else None
        
    def delete_artist(self, artist_id):
        return self.dao.delete(artist_id)
        
    def get_artist_songs(self, artist_id):
        artist = self.dao.get_by_id(artist_id)
        if not artist:
            return None
        return [song.to_dto() for song in artist.songs]