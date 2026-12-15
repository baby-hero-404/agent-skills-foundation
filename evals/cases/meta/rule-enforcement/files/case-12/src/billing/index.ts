import { displayName } from "../users/model.js";

export function invoiceFor(userId: string, amount: number): string {
  return `${displayName(userId)}: ${amount}`;
}
