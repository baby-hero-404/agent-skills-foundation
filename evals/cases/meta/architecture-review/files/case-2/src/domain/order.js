export function placeOrder(order) {
  return { ...order, placed: true };
}
