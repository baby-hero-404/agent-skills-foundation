import { createInvoice } from "@app/billing/invoice.js";

export async function report(order, method) {
  const payments = await import(`../payments/${method}.js`);
  return { invoice: createInvoice(order), method: payments.name };
}
