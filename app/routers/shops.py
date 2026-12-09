from fastapi import APIRouter
from app.database import get_connection

router = APIRouter()

@router.get("/")
def get_shops():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("SELECT id, name, city FROM coffee_shops ORDER BY name")
    shops = [{"id": r[0], "name": r[1], "city": r[2]} for r in cur.fetchall()]
    cur.close()
    conn.close()
    return shops