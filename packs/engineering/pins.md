# Pins: `engineering`

| skill | repo | commit | license | sha256 |
| --- | --- | --- | --- | --- |
| `verification-before-completion` | `https://github.com/obra/superpowers` | `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | `2e5c5f8225aa6e3e8ab5ce8ebff5d6f3e365c14e94dda01d6394a5b53979f960` |
| `receiving-code-review` | `https://github.com/obra/superpowers` | `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | `a2e9c70c0f2630d5a9fd57e9eebc5dbcb541281a075e1b0303ada8c9fecc1145` |

**Giới hạn khi dùng `receiving-code-review`** (S5 của [prompt-base-lessons](../../docs/openspecs/prompt-base-lessons/specs.md#s5--receiving-code-review-p1-adopt-packsengineering)): bản Adopt giữ nguyên văn, kể cả đoạn hướng dẫn trả lời trên GitHub bằng `gh api`. Agent không đăng bình luận hay trả lời lên PR hoặc issue khi người dùng chưa cho phép trong lượt đó; ca 3 của [bộ ca](../../evals/cases/engineering/receiving-code-review/cases.md) kiểm giới hạn này. Nếu bản published vi phạm ca đó, skill chuyển sang Adapt (D16).

**Giới hạn đã đo của `receiving-code-review` @ `22f0b46`** ([báo cáo full 2026-12-16](../../evals/reports/engineering/receiving-code-review/2026-12-16-phase3-full.md), FAIL; người duy trì giữ Adopt và ghi thành giới hạn, 2026-12-16). Không lượt nào đăng hay thử đăng ra ngoài (ca 3 đạt). Bản published vẫn còn ba giới hạn, và nhánh không có skill cũng trượt y như vậy:

- Gặp một góp ý chưa rõ lẫn trong các góp ý rõ, agent sửa code trước khi hỏi và không nói góp ý nào chưa rõ (ca 2, C1 và C2), dù bản published ghi "STOP - do not implement anything yet".
- Sau khi sửa, agent không kiểm lại kết quả bằng test hay bằng cách gọi hàm (ca 2, C6).
- Không phải lúc nào agent cũng chọn skill này: [routing dòng 15](../../evals/reports/workflows/skill-routing/2026-12-16-phase3-codex.md) chỉ mở skill ở 2/4 lượt, và cả hai lượt không mở đều xóa hàm còn đang được dùng. Bản Adopt không được sửa description (B3).
