import { charge } from "../payments/charge.js";

export function createInvoice(order, taxPercent = 0) {
  const total = order.total + (order.total * taxPercent) / 100;
  return { id: order.id, total, paid: charge(total) };
}
