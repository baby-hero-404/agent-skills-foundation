import { createInvoice } from "../billing/invoice.js";

export function checkout(order) {
  return createInvoice(order);
}
