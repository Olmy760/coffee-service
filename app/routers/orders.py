from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import List
from app.database import get_connection

router = APIRouter()

class OrderItem(BaseModel):
    product_id: int
    quantity: int

class OrderRequest(BaseModel):
    shop_id: int
    client_id: int | None = None
    payment_method: str
    items: List[OrderItem]

@router.post("/")
def create_order(order: OrderRequest):
    conn = get_connection()
    cur = conn.cursor()

    needed = {}
    for item in order.items:
        cur.execute("""
            SELECT ingredient_id, amount * %s
            FROM recipes WHERE product_id = %s
        """, (item.quantity, item.product_id))
        for ing_id, amt in cur.fetchall():
            needed[ing_id] = needed.get(ing_id, 0) + float(amt)

    cur.execute("""
        SELECT ingredient_id, current_stock
        FROM shop_ingredients WHERE shop_id = %s
    """, (order.shop_id,))
    stock = {r[0]: float(r[1]) for r in cur.fetchall()}

    for ing_id, amt in needed.items():
        if stock.get(ing_id, 0) < amt:
            raise HTTPException(400, f"Недостаточно ингредиента #{ing_id} на складе")

    total = 0
    cur.execute("""
        SELECT id, price FROM products WHERE id = ANY(%s)
    """, ([i.product_id for i in order.items],))
    prices = {r[0]: float(r[1]) for r in cur.fetchall()}

    cur.execute("""
        INSERT INTO orders (shop_id, client_id, payment_method, status, total_amount)
        VALUES (%s, %s, %s, 'готовится', 0) RETURNING id
    """, (order.shop_id, order.client_id, order.payment_method))
    order_id = cur.fetchone()[0]

    for item in order.items:
        p = prices[item.product_id]
        cur.execute("""
            INSERT INTO order_items (order_id, product_id, quantity, price_at_order)
            VALUES (%s, %s, %s, %s)
        """, (order_id, item.product_id, item.quantity, p))
        total += p * item.quantity

    cur.execute("UPDATE orders SET total_amount = %s WHERE id = %s", (total, order_id))

    for ing_id, amt in needed.items():
        cur.execute("""
            UPDATE shop_ingredients
            SET current_stock = current_stock - %s
            WHERE shop_id = %s AND ingredient_id = %s
        """, (amt, order.shop_id, ing_id))

    conn.commit()
    cur.close(); conn.close()
    return {"order_id": order_id, "total": total, "status": "готовится"}