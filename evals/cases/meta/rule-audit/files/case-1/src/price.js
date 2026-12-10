const formatter = new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" });

export default function showPrice(cents) {
	return formatter.format(cents / 100);
}
