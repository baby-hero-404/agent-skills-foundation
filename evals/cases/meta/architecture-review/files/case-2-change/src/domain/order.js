import { save } from "../infra/db.js";

export function placeOrder(order) {
  return save("orders", { ...order, placed: true });
}
