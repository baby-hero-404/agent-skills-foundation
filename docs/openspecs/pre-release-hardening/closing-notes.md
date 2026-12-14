# Ghi chú đóng: gia cố trước release `v0.1.0`

Phục vụ [VISION](../../VISION.md) mục 5 (Success Criteria 4). [Proposal](proposal.md) · [Specs](specs.md) · [Design](design.md) · [Tasks](tasks.md). **Bản nháp, chờ kết quả eval** (Phase 8 chưa đóng).

Tài liệu này giữ ba thứ cho Phase 8: kết quả rà độ mới của bằng chứng (8.1), trạng thái đã ghi ở README (8.2), và danh sách đầu vào cho `CHANGELOG.md` và `SECURITY.md` của [release-v0.1.0](../release-v0.1.0/spec.md) (8.3). Mục có dấu **[chờ]** phải viết lại sau khi người duy trì chạy xong 1.6, 4b.5 và 7.2. Không chép nội dung này vào `CHANGELOG.md` trước khi đóng.

## 8.1 Độ mới của bằng chứng (2026-12-14)

Cách rà: với mỗi thư mục ca trong `evals/cases/`, so thời điểm thay đổi cuối của nó (commit, hoặc tệp chưa commit) với báo cáo mới nhất của skill đó. Giới hạn của cách này: nó không so từng tiêu chí, và nó dựa vào thời điểm chứ không dựa vào cây ca được ghi trong báo cáo; một báo cáo một phần (ví dụ ca 9 của `knowledge-extraction`) làm skill trông "mới" dù các ca khác chưa chạy lại.

| Phát hiện | Kết luận |
| --- | --- |
| `verification-before-completion`: `cases.md` đổi sau báo cáo full | Ca thêm sau đó có báo cáo bổ sung ([full-check-trap](../../../evals/reports/engineering/verification-before-completion/2026-12-12-phase5-full-check-trap.md)). Không cần làm gì thêm |
| `code-review`: `cases.md` đổi sau báo cáo 0.1.3 | Chỉ là ghi chú hai tầng ở ca 6 (không đổi tiêu chí). Không cần làm gì thêm |
| `research-source-note`, `example-status-note`: chưa có báo cáo | Đã ghi ở README của profile và extension |
| Skill đổi version trong vòng này: `knowledge-extraction` 0.0.8, `code-review` 0.1.4, `dev-pr-note` 0.1.2, `python-best-practices` 0.1.2, `golang-best-practices` 0.1.8 | Báo cáo hiện có gắn bản cũ; đã ghi "chờ chạy lại" ở catalog hoặc README. **[chờ]** cập nhật sau khi chạy lại |

## 8.2 Trạng thái đã ghi

- `packs/engineering/README.md`: câu "Cả 9 skill có báo cáo PASS … đúng phiên bản hiện tại" đã đổi thành 6 trong 9, và nêu ba skill chờ chạy lại. **[chờ]** viết lại khi có kết quả.
- `examples/developer-profile/README.md`: ghi `dev-pr-note` chưa có báo cáo PASS (hai báo cáo FAIL) và 0.1.2 chưa chạy. **[chờ]**
- `examples/research-profile/README.md` và `extensions/example/README.md`: ghi chưa có báo cáo riêng. Đúng tại thời điểm này.
- `docs/catalog.md`: dòng `knowledge-extraction` ghi 0.0.8 chờ chạy lại. **[chờ]**
- Giới hạn Go (concurrency, 2/4), TDD (existing-red, 1/4) và `writing-for-readers` (onboarding lặp lại, 2/3) đã nằm ở README của pack từ trước. Không đổi.

## 8.3 Đầu vào cho `CHANGELOG.md` (D2)

### Behavior changes

- `code-review` và `dev-pr-note`: đọc thay đổi qua `changes.sh`, không in nội dung bằng `git diff`, `git show` hay `git log -p`. Từ chối đọc thay đổi chưa commit khi cấu hình của repository đặt `filter.*`, và gợi ý review một commit range.
- `code-review`: báo thay đổi đã staged và chưa staged thành hai phần riêng; lấy số dòng từ `changes.sh show`.
- `knowledge-extraction`: từ chối đường dẫn đi qua symlink ra ngoài nơi người dùng chỉ định, tệp không phải tệp thường, và tên tệp có thể chứa secret sau khi phân giải; khi người dùng nêu một thư mục, liệt kê cả symlink và báo là không đọc; truyền trích dẫn cho `source-ref.sh` trong dấu nháy đơn.
- `python-best-practices` và `golang-best-practices`: không sửa tệp khi chỉ được nhờ review.
- `dev-pr-note`: khi Makefile có target `test`, ghi `make test`.
- `scripts/check-copies.sh` kiểm cả `packs/`, `examples/` và `extensions/`.

### Known limitations

- **Skill là lời dặn, không phải sandbox.** Ở `code-review` 0.1.3, agent chạy `git status` và `git diff` trực tiếp trước khi gọi `changes.sh` ở 11/11 lượt, và filter của repository đã chạy. Script từ chối đúng khi được gọi (có test), nhưng việc agent gọi nó trước lệnh git đầu tiên chỉ là hướng dẫn. **[chờ]** kết quả ca 6 của 0.1.4.
- Nhận diện secret chỉ dựa vào tên tệp. Không phát hiện secret nằm trong tệp có tên bình thường.
- `changes.sh` và `source-path.sh` không bảo vệ trước chương trình đặt trong cấu hình git của người dùng (global hoặc system), hardlink, hay tệp bị đổi giữa lúc kiểm và lúc đọc.
- `golang-best-practices`: ca concurrency 2/4 tiêu chí; `test-driven-development`: ca existing-red 1/4; `writing-for-readers`: onboarding lặp lại đạt 2/3 phiên; `verification-before-completion`: Δ = 0.
- Chưa có báo cáo riêng cho `research-source-note` và `example-status-note`.
- Mọi báo cáo ở độ tin cậy `limited` (một lượt mỗi ca, một agent: Codex CLI 0.177.3).
- **[chờ]** Lỗi định tuyến còn lại sau 7.3, nếu có. Bộ ca chạy trên một agent; trên agent không đưa description vào catalog (Codex CLI 0.175.0) việc tự chọn skill không đo được.

## 8.3 Đầu vào cho `SECURITY.md` (D3)

`SECURITY.md` trỏ tới [design mục 2](design.md#2-hợp-đồng-an-toàn), gồm điều kiện của cột "bảo đảm" (chỉ đúng khi script được gọi). Không hứa: một lượt review không bao giờ chạy chương trình của repository; người dùng nên review repository không tin cậy trong một sandbox hoặc với quyền hạn chế.
