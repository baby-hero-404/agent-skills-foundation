import { charge } from "../payments/charge.js";

export function createInvoice(order) {
  return { id: order.id, paid: charge(order.total) };
}
