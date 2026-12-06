from datetime import datetime, timedelta
from database import engine, SessionLocal
import models

models.Base.metadata.create_all(engine)

db = SessionLocal()
now = datetime.now()
db.add_all([
    models.Event(title="Spring Concert", location="University Quad",
                 start_time=now + timedelta(hours=6), category="Music"),
    models.Event(title="Free Pizza & Resume Review", location="Student Union 204",
                 start_time=now + timedelta(days=1, hours=4), category="Career"),
    models.Event(title="Club Soccer vs. State", location="Main Athletic Field",
                 start_time=now + timedelta(days=2), category="Sports"),
])
db.commit()
db.close()
print("Seeded 3 events.")