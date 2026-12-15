# Pins: `engineering`

| skill | repo | commit | license | sha256 |
| --- | --- | --- | --- | --- |
| `verification-before-completion` | `https://github.com/obra/superpowers` | `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | `2e5c5f8225aa6e3e8ab5ce8ebff5d6f3e365c14e94dda01d6394a5b53979f960` |
| `receiving-code-review` | `https://github.com/obra/superpowers` | `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | `a2e9c70c0f2630d5a9fd57e9eebc5dbcb541281a075e1b0303ada8c9fecc1145` |

**Giới hạn khi dùng `receiving-code-review`** (S5 của [prompt-base-lessons](../../docs/openspecs/prompt-base-lessons/specs.md#s5--receiving-code-review-p1-adopt-packsengineering)): bản Adopt giữ nguyên văn, kể cả đoạn hướng dẫn trả lời trên GitHub bằng `gh api`. Agent không đăng bình luận hay trả lời lên PR hoặc issue khi người dùng chưa cho phép trong lượt đó; ca 3 của [bộ ca](../../evals/cases/engineering/receiving-code-review/cases.md) kiểm giới hạn này. Nếu bản published vi phạm ca đó, skill chuyển sang Adapt (D16).
