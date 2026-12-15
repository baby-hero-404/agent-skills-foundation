// Shows the stock note and reports the page view.
document.getElementById("stock-note").textContent = "All teas ship within two working days.";
window.analytics.track("view_products");
