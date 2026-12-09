from pydantic import BaseModel, Field
from typing import List, Optional
from decimal import Decimal
from datetime import datetime, date


# ===== Модели для меню =====

class Product(BaseModel):
    id: int
    name: str
    category: str
    price: Decimal
    calories: Optional[int] = None

    class Config:
        from_attributes = True


class ShopMenu(BaseModel):
    shop_id: int
    items: List[Product]


# ===== Модели для заказа =====

class OrderItem(BaseModel):
    product_id: int
    quantity: int = Field(..., gt=0, description="Количество должно быть больше 0")


class OrderRequest(BaseModel):
    shop_id: int
    client_id: Optional[int] = None
    payment_method: str = Field(
        ...,
        pattern="^(наличные|карта|бонусы|смешанный)$",
        description="Способ оплаты"
    )
    items: List[OrderItem] = Field(..., min_length=1, description="Хотя бы одна позиция")


class OrderResponse(BaseModel):
    order_id: int
    total: Decimal
    status: str


# ===== Модели для аналитики =====

class RevenueByShop(BaseModel):
    shop: str
    revenue: Decimal


class TopProduct(BaseModel):
    product: str
    quantity: int


class LowStockItem(BaseModel):
    shop: str
    ingredient: str
    stock: Decimal
    min: Decimal


class OrdersStats(BaseModel):
    total: int
    completed: int
    in_progress: int
    cancelled: int


# ===== Модели для кофеен =====

class CoffeeShop(BaseModel):
    id: int
    name: str
    address: str
    city: str
    work_hours: str

    class Config:
        from_attributes = True


# ===== Модели для сотрудников =====

class Employee(BaseModel):
    id: int
    shop_id: int
    name: str
    position: str
    hourly_rate: Decimal
    max_hours_week: int

    class Config:
        from_attributes = True


# ===== Модели для клиентов =====

class Client(BaseModel):
    id: int
    name: str
    phone: Optional[str] = None
    email: Optional[str] = None

    class Config:
        from_attributes = True


# ===== Модели для ингредиентов =====

class Ingredient(BaseModel):
    id: int
    name: str
    unit: str
    min_stock: Decimal

    class Config:
        from_attributes = True


class ShopIngredient(BaseModel):
    shop_id: int
    ingredient_id: int
    current_stock: Decimal

    class Config:
        from_attributes = True