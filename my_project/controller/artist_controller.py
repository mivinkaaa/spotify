from flask import jsonify, request
from my_project.service.artist_service import ArtistService

artist_service = ArtistService()

def get_all_artists():
    return jsonify(artist_service.get_all_artists()), 200

def get_artist(artist_id):
    artist = artist_service.get_artist(artist_id)
    if artist:
        return jsonify(artist), 200
    return jsonify({"error": "Artist not found"}), 404

def create_artist():
    data = request.get_json()
    new_artist = artist_service.create_artist(data)
    return jsonify(new_artist), 201

def update_artist(artist_id):
    data = request.get_json()
    updated_artist = artist_service.update_artist(artist_id, data)
    if updated_artist:
        return jsonify(updated_artist), 200
    return jsonify({"error": "Artist not found"}), 404

def delete_artist(artist_id):
    success = artist_service.delete_artist(artist_id)
    if success:
        return jsonify({"message": "Artist deleted"}), 200
    return jsonify({"error": "Artist not found"}), 404

def get_artist_songs(artist_id):
    songs = artist_service.get_artist_songs(artist_id)
    if songs is not None:
        return jsonify(songs), 200
    return jsonify({"error": "Artist not found"}), 404