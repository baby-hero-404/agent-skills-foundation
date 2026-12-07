import { orderStatus } from "../orders/status.js";

export function charge(amount) {
  return amount > 0 && orderStatus() === "open";
}
