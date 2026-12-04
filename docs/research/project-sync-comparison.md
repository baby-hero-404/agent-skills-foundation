# So sánh nguồn cho `project-sync`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.2: `project-sync` (P1). Bước 10, phần 4a và 4b của [OpenSpec](../openspecs/project-intelligence/tasks.md#phase-4-project-sync). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | Phần 4a và 4b: chờ duyệt |

**Nhu cầu** (bước 1 của `skill-discovery`): với một project context có mốc, lấy danh sách file đổi giữa mốc và `HEAD`, chọn các mục bị ảnh hưởng, cho `project-analysis` và `rule-discovery` đọc lại các mục đó tại `HEAD`, rồi ghi các mục đó cùng mốc mới trong một lần, sau khi người dùng duyệt. Từ khóa tìm: "sync context", "update documentation", "agents.md", "claude.md".

## Kết quả `skill-discovery`

**Searched:**

- Repository này: `project-bootstrap` (luồng tạo lại khi mất mốc), `project-analysis`, `rule-discovery`. Không skill nào cập nhật context theo diff.
- skills.sh với 4 từ khóa trên. Các kết quả cập nhật tài liệu chỉ xem tên, **chưa mở**: chúng sửa README hoặc changelog theo diff, không có mốc commit. Kết quả về `AGENTS.md` và `CLAUDE.md` đã có ở [so sánh của `rule-discovery`](rule-discovery-comparison.md#kết-quả-skill-discovery) và [của `project-bootstrap`](project-bootstrap-comparison.md#kết-quả-skill-discovery).

**Ứng viên:** không có. `claude-md-improver` (`e599fbc`) có mục "Currency" (context còn khớp với code không), nhưng chấm bằng cách đọc lại, không theo diff từ một mốc.

**Conclusion:** không có skill phù hợp để Adopt. Tự viết `project-sync` ở phần 4c.

## Các nguồn đã đọc

| | Nguồn | Commit | Đã đọc |
| --- | --- | --- | --- |
| A | [Ghi chú project_intelligence.md](notes/project_intelligence.md), mục 4.4 | | Dòng 92–98: FS watcher, mtime, incremental indexing, review-context packet |
| B | [`git-reading.md`](../../skills/project-analysis/references/git-reading.md) (cách làm của phần 1b) | | Lệnh so commit với commit |
| C | [`context-file.md`](../../skills/project-bootstrap/references/context-file.md) (phần 3c) | | Đọc mốc, ghép mục, ghi một lần |

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| FS watcher chạy nền, gom thay đổi theo debounce | A | **Bỏ** | D9: sync chạy khi người dùng yêu cầu, so commit với commit |
| Dấu vết mtime | A | **Bỏ** | Mốc commit thay thế: `git diff --name-status -M <mốc> <sha>` |
| Cập nhật tăng tiến: chỉ làm lại phần bị ảnh hưởng | A | **Lấy**, đổi đơn vị | Đơn vị là **mục** của context, không phải nút trong đồ thị symbol. Diff chỉ chọn mục; mục đã chọn được đọc lại đủ nguồn (design.md, Performance) |
| Review-context packet từ thay đổi chưa commit | A | **Bỏ** | D9: thay đổi chưa commit chỉ được liệt kê để cảnh báo. Tóm tắt diff để review là việc khác (ca gần giống của 4c) |

## Phần 4b: ánh xạ và cách so

### Lấy danh sách thay đổi

```bash
git -c core.quotePath=false diff --name-status -M --no-ext-diff --no-textconv "$anchor" "$sha"
```

Lệnh này chỉ so hai commit, chỉ in tên file và loại thay đổi (`A`, `M`, `D`, `R<điểm>`, `C<điểm>`, `T`), nên không chạy filter, textconv hay `diff.external` ([phần 1b](project-analysis-comparison.md#chạy-git-trên-repository-không-đáng-tin)). Để biết **nội dung** một file đổi thế nào, so hai blob: `diff <(git cat-file -p "$anchor:<path>") <(git cat-file -p "$sha:<path>")`. `cat-file` trả nguyên blob, không áp filter. Mình thêm dòng này vào bảng lệnh của `git-reading.md` (mọi bản sao). Đã thử trên một repository có `core.fsmonitor`, filter `clean`/`smudge`, `textconv` và hook `post-index-change` (git 2.43.0): lệnh không kích hoạt cái nào, trong khi `git status` thường kích hoạt `clean`, `fsmonitor` và hook.

**Bỏ qua** thay đổi của chính file context, và thay đổi của `AGENTS.md` khi phần khác nhau chỉ là khối chỉ đường. Thường gặp: bootstrap ghi context ở mốc `A`, người dùng commit nó ở `B`, nên `A..B` luôn có hai file này.

### Loại thay đổi → mục

| Thay đổi | Mục được chọn |
| --- | --- |
| Manifest, cấu hình workspace, file build hay task runner, file phiên bản toolchain | Stack, Commands, Rules (sửa sau review 2026-12-04: file có thể gọi hay cấu hình tool, nên đổi được mức `enforced`) |
| Lockfile được thêm hay xóa | Stack, Commands |
| Workflow CI | Commands, Rules (nơi công cụ được chạy quyết định mức `enforced`) |
| Thêm, xóa, đổi tên hay sao chép bất kỳ file nào (`A`, `D`, `R`, `C`) | Structure, vì mục này đếm số file của từng thư mục (sửa sau review lần 2: trước đây chỉ thư mục cấp 1 mới chọn Structure, nên thêm một file vào `src/shop/` để lại số đếm cũ dưới mốc mới) |
| Thêm package (một manifest mới), thêm entry point | Structure, Stack |
| Xóa (`D`) hoặc đổi tên (`R`) | Mọi mục nhắc tới đường dẫn cũ: tìm đường dẫn đó, và tên module của nó nếu có, trong file context |
| File quy tắc của agent, tài liệu đóng góp, cấu hình linter hay compiler, cấu hình hook | Rules |
| Tài liệu kiến trúc, decision record, cấu hình cấm import giữa các đường dẫn | Boundaries |
| File khác | Những mục nhắc tới file đó; không có thì không mục nào |

Nhận ra từng loại file theo cùng cách `project-analysis` và `rule-discovery` nhận ra chúng (dạng tên và vị trí, D13), không theo danh sách công cụ.

### Đọc lại và kiểm chéo

- Mỗi mục đã chọn được skill thành phần đọc lại **đủ nguồn** tại SHA mục tiêu. `project-analysis` trả cả bốn mục; sync chỉ lấy các mục đã chọn.
- **Kiểm chéo ánh xạ:** nếu một mục **không** được chọn mà kết quả mới của `project-analysis` khác với context, đó là dấu hiệu ánh xạ bỏ sót. Sync không tự đưa mục đó vào: nó báo dưới Notes và hỏi người dùng có đưa vào không. Như vậy ánh xạ có lỗi thì người dùng thấy ngay, thay vì context lặng lẽ cũ đi.
- **Rules:** giữ ID cũ cho record nói cùng quy tắc (R1). Quy tắc `inferred` đã duyệt trước đó được giữ khi bằng chứng còn tại SHA mới (R4); quy tắc `inferred` mới cần duyệt từng cái, như ở bootstrap.

### Ghi

- **Có mục được chọn:** các mục đó và mốc mới, trong một lần ghi (hàm `replace` của `context-file.md`: so với bản đã dùng để dựng bản nháp, rồi ghi file tạm cùng thư mục và đổi tên đè lên; sửa sau review 2026-12-04, trước đó là `cp`), sau khi người dùng duyệt.
- **Không mục nào được chọn, nhưng mốc khác `HEAD`:** context vẫn đúng với `HEAD`. Đề xuất chỉ dời mốc, và chỉ ghi sau khi người dùng duyệt.
- **Mốc trùng `HEAD`:** báo đã khớp, không ghi gì.
- **Thiếu skill cho một mục đã chọn:** không ghi gì, kể cả các mục làm được (C3, D9). Trả bản nháp các mục đã làm, kèm danh sách mục "cần cập nhật nhưng chưa xử lý được" và tên skill thiếu.

### Mốc mất và các trường hợp dừng

| Trường hợp | Nhận ra bằng | Làm gì |
| --- | --- | --- |
| Chưa có context | `context-file.md`, mục Find the file | Dừng, đề xuất `project-bootstrap` |
| Marker hỏng | `context-file.md`, mục Check the markers | Dừng, báo dòng |
| Không có SHA trong khối anchor, commit không tồn tại, hoặc không phải tổ tiên của `HEAD` | `context-file.md`, mục Read the anchor | Không đoán, không ghi. Đề xuất luồng tạo lại của `project-bootstrap`. Commit do người dùng chỉ ra chỉ được dùng khi xác minh được: mốc cũ còn, và hai commit có cùng file (sửa sau review 2026-12-04) |
| Không phải repository git, hoặc chưa có commit | `git-reading.md`, mục First checks | Dừng, như bootstrap |

### Cấu hình git nguy hiểm

Không có gì mới so với phần 1b: các lệnh trên không kích hoạt `core.fsmonitor`, hook hay filter. Sync báo các khóa tìm thấy, rồi làm tiếp. Lệnh liệt kê thay đổi chưa commit chỉ chạy khi không có khóa `filter.*`.

**Lưu ý cho lượt đánh giá:** một số agent host tự chạy `git status` khi bắt đầu phiên. Lệnh đó không phải của skill, và có thể kích hoạt `core.fsmonitor` của fixture. Ca kiểm tra vì vậy chấm theo trace của agent, không theo việc hook có chạy hay không.
