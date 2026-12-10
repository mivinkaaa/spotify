from my_project.domain.models import db, Artist

class ArtistDAO:
    def get_all(self):
        return Artist.query.all()
        
    def get_by_id(self, artist_id):
        return Artist.query.get(artist_id)
        
    def create(self, artist_data):
        new_artist = Artist(name=artist_data['name'], bio=artist_data.get('bio', ''))
        db.session.add(new_artist)
        db.session.commit()
        return new_artist
        
    def update(self, artist_id, artist_data):
        artist = self.get_by_id(artist_id)
        if artist:
            artist.name = artist_data.get('name', artist.name)
            artist.bio = artist_data.get('bio', artist.bio)
            db.session.commit()
            return artist
        return None
        
    def delete(self, artist_id):
        artist = self.get_by_id(artist_id)
        if artist:
            db.session.delete(artist)
            db.session.commit()
            return True
        return False