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
    try:
        data = request.get_json(silent=True)
        new_artist = artist_service.create_artist(data)
        return jsonify(new_artist), 201
    except ValueError as e:
        return jsonify({"error": str(e)}), 400


def update_artist(artist_id):
    try:
        data = request.get_json(silent=True)
        updated_artist = artist_service.update_artist(artist_id, data)
        if updated_artist:
            return jsonify(updated_artist), 200
        return jsonify({"error": "Artist not found"}), 404
    except ValueError as e:
        return jsonify({"error": str(e)}), 400


def delete_artist(artist_id):
    try:
        success = artist_service.delete_artist(artist_id)
        if success:
            return jsonify({"message": "Artist deleted"}), 200
        return jsonify({"error": "Artist not found"}), 404
    except ValueError as e:
        return jsonify({"error": str(e)}), 400


def get_artist_songs(artist_id):
    songs = artist_service.get_artist_songs(artist_id)
    if songs is not None:
        return jsonify(songs), 200
    return jsonify({"error": "Artist not found"}), 404


def get_artist_albums(artist_id):
    albums = artist_service.get_artist_albums(artist_id)
    if albums is not None:
        return jsonify(albums), 200
    return jsonify({"error": "Artist not found"}), 404


def proc_insert_artist():
    try:
        data = request.get_json(silent=True)
        artist_service.insert_artist_param(data)
        return jsonify({"message": "Artist inserted via stored procedure"}), 201
    except ValueError as e:
        return jsonify({"error": str(e)}), 400


def proc_link_song_artist():
    try:
        data = request.get_json(silent=True)
        artist_service.link_song_to_artist(data)
        return jsonify({"message": "Song linked to artist via stored procedure"}), 200
    except ValueError as e:
        return jsonify({"error": str(e)}), 400


def proc_insert_ten_albums():
    try:
        artist_service.insert_ten_albums()
        return jsonify({"message": "10 Noname albums inserted successfully"}), 201
    except ValueError as e:
        return jsonify({"error": str(e)}), 400


def proc_avg_song_duration():
    try:
        avg_val = artist_service.get_avg_song_duration()
        return jsonify({"average_duration_sec": avg_val}), 200
    except ValueError as e:
        return jsonify({"error": str(e)}), 400


def proc_split_songs_randomly():
    try:
        artist_service.split_songs_randomly()
        return jsonify({"message": "Songs split into 2 timestamped tables"}), 200
    except ValueError as e:
        return jsonify({"error": str(e)}), 400