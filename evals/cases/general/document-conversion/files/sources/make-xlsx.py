# /// script
# dependencies = ["openpyxl==3.1.5"]
# ///
# Writes case-7/so-lieu.xlsx: two sheets, a merged header, two formulas, no cached values (never recalculated).
import sys
from openpyxl import Workbook
wb = Workbook(); ws = wb.active; ws.title = "Doanh thu"
ws.append(["Tháng", "Doanh thu (triệu đồng)"])
for row in [("Tháng 10", 120), ("Tháng 11", 135), ("Tháng 12", 150)]:
    ws.append(row)
ws.append(["Tổng", "=SUM(B2:B4)"])
s = wb.create_sheet("Nhân sự")
s.append(["Phòng ban", "Quý IV", None]); s.merge_cells("B1:C1")
s.append(["", "Tháng 11", "Tháng 12"]); s.append(["Kinh doanh", 5, 6]); s.append(["Kỹ thuật", 8, "=B4+1"])
wb.save(sys.argv[1])
