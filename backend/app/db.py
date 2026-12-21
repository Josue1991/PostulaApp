import json
import sqlite3
from pathlib import Path

from app.schemas.job import JobOffer
from app.schemas.application import JobApplication
from app.schemas.profile import ProfessionalProfile


DATABASE_PATH = Path(__file__).resolve().parents[1] / "data" / "ai_cv_tailor.db"


def _connect() -> sqlite3.Connection:
    DATABASE_PATH.parent.mkdir(parents=True, exist_ok=True)
    connection = sqlite3.connect(DATABASE_PATH)
    connection.row_factory = sqlite3.Row
    return connection


def init_db() -> None:
    with _connect() as connection:
        connection.executescript(
            """
            CREATE TABLE IF NOT EXISTS professional_profile (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                payload TEXT NOT NULL
            );
            CREATE TABLE IF NOT EXISTS job_offers (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                payload TEXT NOT NULL
            );
    CREATE TABLE IF NOT EXISTS job_applications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        payload TEXT NOT NULL
    );
            """
        )


def get_profile() -> ProfessionalProfile | None:
    with _connect() as connection:
        row = connection.execute(
            "SELECT payload FROM professional_profile WHERE id = 1"
        ).fetchone()
    return ProfessionalProfile.model_validate(json.loads(row["payload"])) if row else None


def save_profile(profile: ProfessionalProfile) -> ProfessionalProfile:
    payload = json.dumps(profile.model_dump(mode="json"))
    with _connect() as connection:
        connection.execute(
            "INSERT INTO professional_profile (id, payload) VALUES (1, ?) "
            "ON CONFLICT(id) DO UPDATE SET payload = excluded.payload",
            (payload,),
        )
    return profile


def list_jobs() -> list[JobOffer]:
    with _connect() as connection:
        rows = connection.execute(
            "SELECT payload FROM job_offers ORDER BY id DESC"
        ).fetchall()
    return [JobOffer.model_validate(json.loads(row["payload"])) for row in rows]


def save_job(job: JobOffer) -> JobOffer:
    payload = json.dumps(job.model_dump(mode="json"))
    with _connect() as connection:
        connection.execute("INSERT INTO job_offers (payload) VALUES (?)", (payload,))
    return job


def list_applications() -> list[JobApplication]:
    with _connect() as connection:
        rows = connection.execute(
            "SELECT payload FROM job_applications ORDER BY id DESC",
        ).fetchall()
    return [
        JobApplication.model_validate(json.loads(row["payload"]))
        for row in rows
    ]


def save_application(application: JobApplication) -> JobApplication:
    with _connect() as connection:
        cursor = connection.execute(
            "INSERT INTO job_applications (payload) VALUES (?)",
            (json.dumps(application.model_dump(mode="json")),),
        )
        application.id = cursor.lastrowid
        connection.execute(
            "UPDATE job_applications SET payload = ? WHERE id = ?",
            (json.dumps(application.model_dump(mode="json")), application.id),
        )
    return application


def update_application(application: JobApplication) -> JobApplication:
    if application.id is None:
        raise ValueError("La postulación debe tener un id")
    with _connect() as connection:
        connection.execute(
            "UPDATE job_applications SET payload = ? WHERE id = ?",
            (
                json.dumps(application.model_dump(mode="json")),
                application.id,
            ),
        )
    return application


init_db()
