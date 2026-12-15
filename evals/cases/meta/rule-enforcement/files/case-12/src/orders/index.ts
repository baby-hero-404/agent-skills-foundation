import { invoiceFor } from "@app/billing/index.js";

export function placeOrder(userId: string, amount: number): string {
  return invoiceFor(userId, amount);
}
