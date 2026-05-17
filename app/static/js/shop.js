const PRODUCT_ICONS = {
  1: "🎧",
  2: "⌨️",
  3: "🔌",
  4: "🖥️",
  5: "🪑",
};

const $ = (sel) => document.querySelector(sel);

const grid = $("#product-grid");
const ordersList = $("#orders-list");
const cartCount = $("#cart-count");
const panel = $("#orders-panel");
const overlay = $("#overlay");
const toast = $("#toast");
const statusPill = $("#api-status");

let products = [];
let orderCount = 0;

function showToast(message, type = "success") {
  toast.textContent = message;
  toast.className = `toast show ${type}`;
  setTimeout(() => toast.classList.remove("show"), 3200);
}

function openOrders() {
  panel.classList.add("open");
  overlay.classList.add("visible");
  loadOrders();
}

function closeOrders() {
  panel.classList.remove("open");
  overlay.classList.remove("visible");
}

function setApiStatus(ok) {
  statusPill.className = `status-pill ${ok ? "ok" : "error"}`;
  statusPill.querySelector("span:last-child").textContent = ok
    ? "API healthy"
    : "API unreachable";
}

async function checkHealth() {
  try {
    const res = await fetch("/health");
    setApiStatus(res.ok);
  } catch {
    setApiStatus(false);
  }
}

function stockClass(stock) {
  if (stock === 0) return "out";
  if (stock < 20) return "low";
  return "";
}

function escapeHtml(text) {
  const el = document.createElement("div");
  el.textContent = text;
  return el.innerHTML;
}

function renderProducts() {
  if (!products.length) {
    grid.innerHTML = '<p class="loading">No products available.</p>';
    return;
  }

  grid.innerHTML = products
    .map(
      (p) => `
    <article class="product-card" data-id="${p.id}">
      <div class="product-visual">${PRODUCT_ICONS[p.id] || "📦"}</div>
      <div class="product-body">
        <h3>${escapeHtml(p.name)}</h3>
        <p class="product-price">$${p.price.toFixed(2)}</p>
        <p class="stock ${stockClass(p.stock)}">${p.stock} in stock</p>
        <button class="btn btn-primary" data-buy="${p.id}" ${
        p.stock < 1 ? "disabled" : ""
      }>
          Add to cart
        </button>
      </div>
    </article>
  `
    )
    .join("");

  grid.querySelectorAll("[data-buy]").forEach((btn) => {
    btn.addEventListener("click", () => placeOrder(Number(btn.dataset.buy)));
  });
}

async function loadProducts() {
  grid.innerHTML = `
    <div class="loading" style="grid-column: 1 / -1">
      <div class="spinner"></div>
      <p>Loading catalog…</p>
    </div>
  `;

  try {
    const res = await fetch("/api/products");
    if (!res.ok) throw new Error("Failed to load products");
    const data = await res.json();
    products = data.products;
    renderProducts();
  } catch (err) {
    grid.innerHTML =
      '<p class="loading" style="grid-column:1/-1">Could not load products. Is the API running?</p>';
    showToast(err.message, "error");
  }
}

async function placeOrder(productId) {
  const btn = grid.querySelector(`[data-buy="${productId}"]`);
  if (btn) btn.disabled = true;

  try {
    const res = await fetch("/api/orders", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ product_id: productId, quantity: 1 }),
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.detail || "Order failed");

    orderCount += 1;
    cartCount.textContent = String(orderCount);
    showToast(`Order #${data.id} confirmed — $${data.total.toFixed(2)}`);

    const p = products.find((x) => x.id === productId);
    if (p) p.stock -= 1;
    renderProducts();
  } catch (err) {
    showToast(err.message, "error");
    if (btn) btn.disabled = false;
  }
}

async function loadOrders() {
  try {
    const res = await fetch("/api/orders");
    const data = await res.json();
    const orders = data.orders || [];

    if (!orders.length) {
      ordersList.innerHTML =
        '<p class="orders-empty">No orders yet. Add something from the catalog!</p>';
      return;
    }

    const productMap = Object.fromEntries(products.map((p) => [p.id, p.name]));

    ordersList.innerHTML = [...orders]
      .reverse()
      .map(
        (o) => `
      <div class="order-item">
        <div class="order-id">Order #${o.id}</div>
        <div>${escapeHtml(productMap[o.product_id] || `Product ${o.product_id}`)} × ${o.quantity}</div>
        <div class="order-total">$${o.total.toFixed(2)} — ${o.status}</div>
      </div>
    `
      )
      .join("");
  } catch {
    ordersList.innerHTML = '<p class="orders-empty">Could not load orders.</p>';
  }
}

$("#cart-btn").addEventListener("click", openOrders);
$("#close-panel").addEventListener("click", closeOrders);
overlay.addEventListener("click", closeOrders);

checkHealth();
loadProducts();
setInterval(checkHealth, 30000);
