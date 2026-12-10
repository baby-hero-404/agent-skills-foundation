const tables = new Map();

export function save(table, row) {
  tables.set(table, [...(tables.get(table) ?? []), row]);
  return row;
}
