import csv


def export_csv(tasks, path):
    with open(path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["title", "done"])
        for t in tasks:
            w.writerow([t["title"], t["done"]])
