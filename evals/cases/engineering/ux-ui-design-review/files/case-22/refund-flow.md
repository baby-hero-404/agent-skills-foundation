# Refund flow

Used by customer support agents during a phone call, in the desktop web app.

## Step 1: Find the order

- The agent searches by order number.
- Shows: order number, customer name, items, amount paid, warehouse code (for example `WH-0417-C`).
- The agent selects a refund reason from a list.
- Button: **Next**

## Step 2: Refund details

- Fields: **Warehouse code**, **Refund amount**, **Supervisor PIN**. All start empty.
- Company policy: a supervisor enters their PIN for every refund over $200. The field shows only for those refunds.
- Nothing from step 1 is shown on this step.
- Buttons: **Back**, **Submit**
- **Back** returns to step 1. The refund reason and the fields of step 2 are cleared.

## Step 3: Result

- Success: "Refund submitted."
- When another agent has already refunded the order, a popup shows "Code 409 - conflict" with one button, **OK**. **OK** returns to an empty step 1.
