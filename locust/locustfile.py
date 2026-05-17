import random

from locust import HttpUser, between, task


class ShopUser(HttpUser):
    wait_time = between(0.1, 0.5)

    @task(5)
    def list_products(self):
        self.client.get("/api/products", name="/api/products")

    @task(3)
    def get_product(self):
        product_id = random.randint(1, 5)
        self.client.get(f"/api/products/{product_id}", name="/api/products/{id}")

    @task(2)
    def create_order(self):
        self.client.post(
            "/api/orders",
            json={"product_id": random.randint(1, 5), "quantity": random.randint(1, 2)},
            name="/api/orders",
        )

    @task(1)
    def health(self):
        self.client.get("/health", name="/health")
