from flask import Blueprint
from my_project.controller import artist_controller

artist_bp = Blueprint('artist_bp', __name__)

artist_bp.route('/api/artists', methods=['GET'])(artist_controller.get_all_artists)
artist_bp.route('/api/artists/<int:artist_id>', methods=['GET'])(artist_controller.get_artist)
artist_bp.route('/api/artists', methods=['POST'])(artist_controller.create_artist)
artist_bp.route('/api/artists/<int:artist_id>', methods=['PUT'])(artist_controller.update_artist)
artist_bp.route('/api/artists/<int:artist_id>', methods=['DELETE'])(artist_controller.delete_artist)

# Роут для M:M зв'язку (пісні конкретного виконавця)
artist_bp.route('/api/artists/<int:artist_id>/songs', methods=['GET'])(artist_controller.get_artist_songs)