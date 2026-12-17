import os
from urllib.parse import quote_plus
from flask import Flask
from my_project.domain.models import db
from my_project.route.artist_routes import artist_bp

app = Flask(__name__)

db_password = os.getenv('DB_PASSWORD', 'ТВІЙ_ПАРОЛЬ')
app.config['SQLALCHEMY_DATABASE_URI'] = (
    f'mysql+pymysql://root:{quote_plus(db_password)}@localhost:3306/spotify_db'
)
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

db.init_app(app)
app.register_blueprint(artist_bp)

if __name__ == '__main__':
    app.run(debug=True)