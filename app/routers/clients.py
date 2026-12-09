from fastapi import APIRouter
from app.database import get_connection

router = APIRouter()

@router.get("/")
def get_clients():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("SELECT id, name, phone, email FROM clients ORDER BY id")
    clients = [
        {"id": r[0], "name": r[1], "phone": r[2], "email": r[3]}
        for r in cur.fetchall()
    ]
    cur.close()
    conn.close()
    return clients