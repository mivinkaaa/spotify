from flask import Blueprint
from my_project.controller import artist_controller

artist_bp = Blueprint('artist_bp', __name__)

artist_bp.route('/api/artists', methods=['GET'])(artist_controller.get_all_artists)
artist_bp.route('/api/artists/<int:artist_id>', methods=['GET'])(artist_controller.get_artist)
artist_bp.route('/api/artists', methods=['POST'])(artist_controller.create_artist)
artist_bp.route('/api/artists/<int:artist_id>', methods=['PUT'])(artist_controller.update_artist)
artist_bp.route('/api/artists/<int:artist_id>', methods=['DELETE'])(artist_controller.delete_artist)

artist_bp.route('/api/artists/<int:artist_id>/songs', methods=['GET'])(artist_controller.get_artist_songs)
artist_bp.route('/api/artists/<int:artist_id>/albums', methods=['GET'])(artist_controller.get_artist_albums)

artist_bp.route('/api/procedures/insert-artist', methods=['POST'])(artist_controller.proc_insert_artist)
artist_bp.route('/api/procedures/link-song-artist', methods=['POST'])(artist_controller.proc_link_song_artist)
artist_bp.route('/api/procedures/insert-ten-albums', methods=['POST'])(artist_controller.proc_insert_ten_albums)
artist_bp.route('/api/procedures/avg-song-duration', methods=['GET'])(artist_controller.proc_avg_song_duration)
artist_bp.route('/api/procedures/split-songs', methods=['POST'])(artist_controller.proc_split_songs_randomly)