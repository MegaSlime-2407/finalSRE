import random
import time
from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI, HTTPException, Response
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest
from pydantic import BaseModel

STATIC_DIR = Path(__file__).parent / "static"

REQUEST_COUNT = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "status"],
)
REQUEST_LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency",
    ["method", "endpoint"],
    buckets=(0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5, 5.0),
)

PRODUCTS = [
    {"id": 1, "name": "Wireless Headphones", "price": 79.99, "stock": 120},
    {"id": 2, "name": "Mechanical Keyboard", "price": 129.99, "stock": 45},
    {"id": 3, "name": "USB-C Hub", "price": 49.99, "stock": 200},
    {"id": 4, "name": "4K Monitor", "price": 349.99, "stock": 18},
    {"id": 5, "name": "Ergonomic Chair", "price": 299.99, "stock": 32},
]


class OrderCreate(BaseModel):
    product_id: int
    quantity: int = 1


class Order(BaseModel):
    id: int
    product_id: int
    quantity: int
    total: float
    status: str


orders: list[Order] = []
order_seq = 0


@asynccontextmanager
async def lifespan(_: FastAPI):
    yield


app = FastAPI(title="ShopAPI", version="1.0.0", lifespan=lifespan)

app.mount("/static", StaticFiles(directory=STATIC_DIR), name="static")


def record_metrics(method: str, endpoint: str, status: int, start: float) -> None:
    REQUEST_COUNT.labels(method=method, endpoint=endpoint, status=str(status)).inc()
    REQUEST_LATENCY.labels(method=method, endpoint=endpoint).observe(time.perf_counter() - start)


@app.middleware("http")
async def metrics_middleware(request, call_next):
    start = time.perf_counter()
    path = request.url.path
    if path in {"/health", "/metrics", "/ready"}:
        endpoint = path
    elif path == "/" or path.startswith("/static"):
        endpoint = "/"
    else:
        endpoint = "/api/*"
    response = await call_next(request)
    record_metrics(request.method, endpoint, response.status_code, start)
    return response


@app.get("/")
def storefront():
    return FileResponse(STATIC_DIR / "index.html")


@app.get("/health")
def health():
    return {"status": "ok", "service": "shop-api"}


@app.get("/ready")
def ready():
    return {"ready": True}


@app.get("/metrics")
def metrics():
    return Response(content=generate_latest(), media_type=CONTENT_TYPE_LATEST)


@app.get("/api/products")
def list_products():
    if random.random() < 0.02:
        time.sleep(random.uniform(0.3, 0.8))
    return {"products": PRODUCTS}


@app.get("/api/products/{product_id}")
def get_product(product_id: int):
    product = next((p for p in PRODUCTS if p["id"] == product_id), None)
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")
    return product


@app.post("/api/orders", response_model=Order)
def create_order(body: OrderCreate):
    global order_seq
    product = next((p for p in PRODUCTS if p["id"] == body.product_id), None)
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")
    if body.quantity > product["stock"]:
        raise HTTPException(status_code=400, detail="Insufficient stock")
    if random.random() < 0.05:
        time.sleep(random.uniform(0.2, 1.0))
    order_seq += 1
    order = Order(
        id=order_seq,
        product_id=body.product_id,
        quantity=body.quantity,
        total=round(product["price"] * body.quantity, 2),
        status="confirmed",
    )
    orders.append(order)
    product["stock"] -= body.quantity
    return order


@app.get("/api/orders")
def list_orders():
    return {"orders": orders[-50:]}
