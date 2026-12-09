from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse
from app.routers import orders, menu, analytics, clients, shops


app = FastAPI(title="CoffeeChain Service")

app.include_router(menu.router, prefix="/api/menu", tags=["menu"])
app.include_router(orders.router, prefix="/api/orders", tags=["orders"])
app.include_router(analytics.router, prefix="/api/analytics", tags=["analytics"])
app.include_router(clients.router, prefix="/api/clients", tags=["clients"])
app.include_router(shops.router, prefix="/api/shops", tags=["shops"])  # ← новая строка


app.mount("/static", StaticFiles(directory="static"), name="static")

@app.get("/")
def root():
    return FileResponse("static/index.html")