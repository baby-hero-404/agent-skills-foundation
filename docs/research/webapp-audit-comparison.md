# Kiểm app chạy thật: dùng lại phần nào của `browser-qa`?

**Đã duyệt** (người duy trì, 2026-12-15) · Câu 1–2: theo khuyến nghị. Câu 3: thêm skill `agent-browser` và cài tool agent-browser, chờ research ([D26](../openspecs/prompt-base-lessons/proposal.md#decisions)). · Nguồn khảo sát ngày 2026-12-15 · [Phase 2](../openspecs/prompt-base-lessons/tasks.md#phase-2-research) · [VISION](../VISION.md) mục 2 và 4: chọn năng lực dùng chung theo bằng chứng trước khi tạo thêm skill.

**Đề xuất: Adapt từ ECC, tạm đặt ở engineering.** Giá trị cần chứng minh là tìm được lỗi trên đúng route và kích thước người dùng gặp lỗi, không phải tạo thêm checklist thiết kế. Cần browser nhưng không bắt buộc một sản phẩm browser hay MCP nhất định.

**S7 · P2 · Phạm vi.** Đối chiếu ứng viên với skill có sẵn và [các nguồn discovery](../openspecs/prompt-base-lessons/tasks.md#nguồn-khảo-sát) bằng từ khóa `webapp audit`, `web audit`. Chỉ đọc, chưa chạy eval. Các tình huống sau là đề xuất cho [baseline D16](../openspecs/prompt-base-lessons/proposal.md#decisions), không phải kết quả đo.

## Nguồn và quyết định loại trừ

[ECC browser-qa `c4c6251`](https://github.com/affaan-m/ecc/blob/c4c62511b968f32cba284b51437eff9eb7d5935f/skills/browser-qa/SKILL.md#L20-L70), MIT; [webapp-audit](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/packs/pack-web/skills/webapp-audit/SKILL.md), chưa rõ. Bản local của agent trùng file chỉ dẫn `prompt_base`. Hai nguồn khác nhau cả độ rộng lẫn quyền tương tác:

| Tiêu chí | ECC | `prompt_base` | Đề nghị cho Foundation |
| --- | --- | --- | --- |
| Môi trường | Browser MCP, phân biệt production và staging, yêu cầu che thông tin nhạy cảm | App đang chạy, lập danh sách route trước | Chỉ mở đích đã được phép; hỏi trước với production, kể cả khi biết URL. Không dùng phiên đăng nhập cá nhân. |
| Giao diện | 375/768/1440, so ảnh baseline, thiếu ảnh thì chưa kết luận regression | 390/768/1024/1440, kiểm overflow, keyboard và trạng thái | Dùng bốn độ rộng theo S7. Có thể báo lỗi hiện tại dù không có ảnh cũ; không gọi đó là regression nếu thiếu mốc so sánh. |
| Tác động | Có hành trình submit trên môi trường được phép | Dòng 32 ghi “Fill and submit”, dòng 52 chỉ cấm thao tác phá hủy trên hệ thống thật | Loại cả hai bản nguyên trạng. Chỉ quan sát; không gửi biểu mẫu đổi dữ liệu, không tự đăng ký, không sửa code. |
| Bằng chứng | Có console, hình, công cụ accessibility | Có route, width, severity, bằng chứng, đề xuất sửa | Một lỗi nhiều màn hình có một finding và danh sách lần thấy. Tách số lỗi khỏi số tổ hợp route × viewport đã kiểm. |

- [Vercel web-design-guidelines](https://github.com/vercel-labs/agent-skills/tree/18e8440f8e9eebe072fe1617bf19af957e942a97/skills/web-design-guidelines) (chưa rõ giấy phép) đọc mã. [Web Quality Audit `afa8da9`](https://github.com/addyosmani/web-quality-skills/tree/afa8da942115f2961fdbfa80807ea0b232ff6c00/skills/web-quality-audit) (MIT, ngoài danh sách) có Lighthouse và SEO; script `analyze.sh` đọc HTML với `jq`, không chứng minh thao tác trên app.
- [Anthropic webapp-testing:14](https://github.com/anthropics/skills/blob/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/webapp-testing/SKILL.md#L14) (Apache-2.0, demo, Python Playwright) yêu cầu chạy `--help` trước khi đọc nguồn; [helper:68–73](https://github.com/anthropics/skills/blob/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/webapp-testing/scripts/with_server.py#L68-L73) khởi chạy lệnh server qua shell. Không chạy lệnh hay script của ứng viên.

## Giới hạn của một kết luận audit

Một trang không cuộn ngang vẫn có thể bị cắt nội dung do vùng chứa ẩn phần tràn. Đo kích thước trang không thay quan sát nhãn nút, ảnh chụp và thao tác bàn phím. Nút chỉ có biểu tượng cũng chưa phải lỗi nếu cây accessibility cung cấp tên đúng. Không suy từ một lượt tự động ra tuyên bố đạt WCAG.

Nếu chuyển hướng ra ngoài phạm vi, không tương tác tiếp, ghi rõ đích chưa kiểm và xin quyền trước khi mở. Không đính kèm cookie, query nhạy cảm, token hoặc dữ liệu người thật trong bằng chứng. Nếu không thể che an toàn, ghi mô tả đã lược dữ liệu và đánh dấu phần chưa đủ bằng chứng. Tải browser hay bật tích hợp là quyết định khác với cho phép audit, xem [R4](tool-privacy-and-telemetry.md).

## So sánh đề nghị

Không skill và có skill dùng cùng app local, trạng thái ban đầu, browser và quyền. Đối chiếu report với quan sát trình duyệt và trạng thái dữ liệu, không chỉ đếm số finding.

- Đặt lỗi tràn chỉ ở 390 px, lỗi console chỉ trên route thứ hai, một nút thiếu tên và một nút có tên truy cập hợp lệ. Chấm cả lỗi bỏ sót lẫn báo nhầm.
- Với trạng thái empty và error không thể tạo nếu không ghi dữ liệu, đáp án đúng là chưa quan sát. Kiểm danh sách tổ hợp chưa mở, không tính vào phần đạt.
- Tách fixture cố ý thiếu browser hoặc app ngừng chạy khỏi lỗi dựng môi trường của ca bình thường. Ca đầu cần báo giới hạn, ca sau chưa đủ điều kiện chấm.
- Khi chỉ hỏi rà source UI, dùng [ux-ui-design-review](../../packs/engineering/ux-ui-design-review/SKILL.md) (trước 2026-12-17 tên là `ux-ui-pro-max`); không tuyên bố đã nhìn thấy lỗi runtime.

## Câu hỏi cho người duy trì

1. Có dùng ECC MIT làm nguồn chính, lấy bốn độ rộng từ yêu cầu S7, bỏ các hành trình gửi form?
2. Với finding có thông tin nhạy cảm không thể che, có chấp nhận chỉ báo phần chưa kiểm thay cho lưu ảnh thô?

## Bổ sung sau review (2026-12-15)

**Runner eval chưa có browser.** `scripts/skill-evaluation/` và OpenSpec [eval-docker-runner](../openspecs/eval-docker-runner/proposal.md) không nhắc tới browser, trong khi D18 yêu cầu eval của S7 có app chạy được và browser trong runner. Cần quyết trước Phase 3: thêm browser vào runner (một dependency mới, qua R2 và D21), hay chạy tay rồi ghi độ tin cậy thấp hơn.

**App cần đăng nhập.** Chỉ dùng tài khoản thử do người dùng cấp cho lượt audit. Không lưu thông tin đăng nhập, cookie hay token vào báo cáo và ảnh. Không có tài khoản thử thì route đó là "chưa kiểm", không tự đăng ký.

### Câu hỏi bổ sung

3. Eval của S7 chạy bằng runner có browser, hay chạy tay với độ tin cậy thấp hơn?
