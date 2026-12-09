from fastapi import APIRouter, HTTPException
from app.database import get_connection
from app.routers import orders, menu, analytics, clients

router = APIRouter()

app.include_router(clients.router, prefix="/api/clients", tags=["clients"])


@router.get("/{shop_id}")
def get_shop_menu(shop_id: int):
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("""
        SELECT p.id, p.name, p.category, p.price, p.calories
        FROM products p
        JOIN shop_menu sm ON sm.product_id = p.id
        WHERE sm.shop_id = %s
        ORDER BY p.category, p.name
    """, (shop_id,))
    items = [
        {"id": r[0], "name": r[1], "category": r[2], "price": float(r[3]), "calories": r[4]}
        for r in cur.fetchall()
    ]
    cur.close(); conn.close()
    return {"shop_id": shop_id, "items": items}

@router.get("/shops")
def get_shops():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("SELECT id, name, city FROM coffee_shops ORDER BY name")
    shops = [{"id": r[0], "name": r[1], "city": r[2]} for r in cur.fetchall()]
    cur.close()
    conn.close()
    return shops