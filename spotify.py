from flask import Flask
from my_project.domain.models import db
from my_project.route.artist_routes import artist_bp

app = Flask(__name__)

# Підключення до бази MySQL (Впишіть свій пароль замість ВАШ_ПАРОЛЬ)
app.config['SQLALCHEMY_DATABASE_URI'] = 'mysql+pymysql://root:24Dar4uK2006@localhost:3306/spotify_db'
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

db.init_app(app)

app.register_blueprint(artist_bp)

if __name__ == '__main__':
    app.run(debug=True)