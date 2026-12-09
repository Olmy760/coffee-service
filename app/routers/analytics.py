from fastapi import APIRouter
from app.database import get_connection

router = APIRouter()

@router.get("/revenue")
def revenue_by_shop():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("""
        SELECT cs.name, SUM(o.total_amount)
        FROM orders o
        JOIN coffee_shops cs ON cs.id = o.shop_id
        WHERE o.status = 'выдан'
        GROUP BY cs.name ORDER BY 2 DESC
    """)
    res = [{"shop": r[0], "revenue": float(r[1])} for r in cur.fetchall()]
    cur.close(); conn.close()
    return res

@router.get("/top-products")
def top_products():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("""
        SELECT p.name, SUM(oi.quantity) as qty
        FROM order_items oi
        JOIN products p ON p.id = oi.product_id
        JOIN orders o ON o.id = oi.order_id
        WHERE o.status = 'выдан'
        GROUP BY p.name ORDER BY qty DESC LIMIT 10
    """)
    res = [{"product": r[0], "quantity": int(r[1])} for r in cur.fetchall()]
    cur.close(); conn.close()
    return res

@router.get("/low-stock")
def low_stock():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("""
        SELECT cs.name, i.name, si.current_stock, i.min_stock
        FROM shop_ingredients si
        JOIN coffee_shops cs ON cs.id = si.shop_id
        JOIN ingredients i ON i.id = si.ingredient_id
        WHERE si.current_stock < i.min_stock
    """)
    res = [{"shop": r[0], "ingredient": r[1], "stock": float(r[2]), "min": float(r[3])}
           for r in cur.fetchall()]
    cur.close(); conn.close()
    return res

@router.get("/orders-stats")
def orders_stats():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("""
        SELECT 
            count(*) as total,
            count(*) FILTER (WHERE status = 'выдан') as completed,
            count(*) FILTER (WHERE status IN ('готовится', 'готов')) as in_progress,
            count(*) FILTER (WHERE status = 'отменен') as cancelled
        FROM orders
    """)
    row = cur.fetchone()
    res = {
        "total": row[0],
        "completed": row[1],
        "in_progress": row[2],
        "cancelled": row[3]
    }
    cur.close()
    conn.close()
    return res