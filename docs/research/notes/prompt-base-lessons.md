# Học gì từ `prompt_base` để cải thiện skill, báo cáo và công cụ của Foundation?

**Đề xuất:** kiểm chứng trước hai việc người dùng có thể nhận ra ngay: đọc report và spec nhanh hơn mà không bỏ sót rủi ro; phát hiện một quy tắc hay bị vi phạm bằng kiểm tra tự động. Với công cụ, nên bắt đầu bằng việc báo máy đã có gì và còn thiếu gì, không cài sẵn cả bộ. [Mục 6](#6-skill-công-cụ-và-research-cần-bổ-sung) liệt kê skill, công cụ và research cần bổ sung, theo thứ tự.

| | |
| --- | --- |
| Người đọc | Người duy trì Foundation đang cân nhắc nên thử gì tiếp theo và phần nào không cần xây lại. |
| Phục vụ | [VISION](../../VISION.md) mục 2 (phân lớp), 4 (ưu tiên tái sử dụng), 5 (đánh giá, tương thích giữa agent) và 6 (kiểm chứng, cải tiến liên tục). |
| Ngày và phạm vi | 2026-12-15. Đối chiếu tài liệu, skill và script trên bản làm việc `prompt_base` có HEAD `e5c90d49ee904dcd4338fc9cab48c2fbe37f277b` với Foundation. Không phải audit lại toàn bộ repository. |
| Trạng thái | Tài liệu tham khảo. Các đề xuất **chờ duyệt**, không thay đổi roadmap hay [quyết định của lần audit trước](../prompt-base-audit.md). Chưa benchmark công cụ hoặc đo thời gian đọc của người thật. |

## 1. Ba lựa chọn đáng cân nhắc trước khi thêm skill

| Nhu cầu | Foundation đã có | Phần đáng thử và cách nhận biết có ích |
| --- | --- | --- |
| Hiểu nhanh tài liệu dài | `writing-for-readers` 0.2.0 có chế độ report và spec | Cho người chưa biết đề tài đọc bản gốc hoặc bản biên tập. So thời gian tìm câu trả lời **và** số câu đúng, nhất là rủi ro và điều kiện ngoại lệ. |
| Tránh lặp lại lỗi đã ghi trong quy tắc | `rule-discovery` tìm quy tắc; `rule-audit` rà mâu thuẫn và dấu hiệu lỗi thời | Thử `rule-enforcement` trên một lỗi thường gặp. Cùng một phép kiểm phải cho qua ví dụ đúng và chỉ đúng vị trí ở ví dụ sai. |
| Biết nên giữ skill và công cụ nào | `skill-audit` rà thư viện; `skill-evaluator` đo kết quả; adapter kiểm trạng thái cài skill | Tách hai câu hỏi: máy có công cụ tương thích không, và agent có thực sự dùng skill trong công việc không? Thử kiểm tra môi trường trước; thống kê phiên làm việc chỉ khi người dùng đồng ý. |

Lần audit ngày 2026-12-03 xét **52 skill**. README của `prompt_base` ở lần đối chiếu này ghi **62 skill**, gồm 46 core và 16 trong bốn pack. Cách đóng gói đã thay đổi; chênh lệch số lượng không cho biết Foundation thiếu bao nhiêu năng lực. Đối chiếu theo việc cần làm, không theo tên thư mục.

## 2. Report và spec: giúp người đọc tìm đúng ý, không chỉ cắt chữ

[Write for Human](write_for_human.md) đặt vấn đề về tải nhận thức. [Chế độ report và spec](../../../packs/general/writing-for-readers/references/reports-and-specs.md) đã áp dụng ba lớp đọc: khoảng **30 giây** để nắm vấn đề, kết luận và việc cần quyết định; khoảng **2 phút** để hiểu nguyên nhân, phương án và đánh đổi; sau đó tra chi tiết khi cần. Đây là mục tiêu thử nghiệm, không phải cam kết về tốc độ đọc.

**Không cần tạo thêm `write-for-human` chỉ để đổi tên.** [Spec-authoring](../../../packs/engineering/spec-authoring/SKILL.md) viết đặc tả mới; [spec-review](../../../packs/engineering/spec-review/SKILL.md) tìm lỗi và không sửa; [writing-for-readers](../../../packs/general/writing-for-readers/SKILL.md) biên tập để người đọc hiểu. Khi biên tập một spec, giữ nguyên template, trạng thái quyết định, điều kiện thất bại và tiêu chí kiểm tra. Không tạo một bản spec thứ hai.

### Năm kỹ thuật có thể học từ `pdf-report-writing` mà không cần xuất PDF

| Kỹ thuật | Áp dụng vào tài liệu Markdown |
| --- | --- |
| Đặt tiêu đề nêu phát hiện | Thay «Kết quả đánh giá» bằng «Bản 0.2.0 còn thiếu đánh giá đầy đủ». Áp dụng cả cho tiêu đề bảng và hình khi dữ liệu đủ kết luận. |
| Chọn cấu trúc theo câu hỏi | Báo cáo tiến độ: lệch kế hoạch ở đâu? Nghiên cứu: biết gì, chắc đến đâu? Audit: lỗi nào ảnh hưởng lớn nhất? Đề xuất: cần chọn gì, chịu chi phí nào? |
| Tách dữ kiện, diễn giải và khuyến nghị | «Chưa có báo cáo» không đồng nghĩa với «skill không đạt». Mỗi đề xuất phải chỉ ra phát hiện làm căn cứ. |
| Chọn hình theo quan hệ cần thấy | Tra số chính xác dùng bảng; xem xu hướng dùng đường; xếp hạng dùng thanh. Quy trình có nhánh dùng flowchart, tương tác theo thời gian dùng sequence diagram. Một câu đủ rõ thì không vẽ. |
| Kiểm số liệu tại nơi người đọc dùng | Ghi đơn vị, mẫu số, thời kỳ, nguồn và ngoại lệ cạnh bảng hoặc hình. Không đánh đồng tỷ lệ lượt đạt với tỷ lệ tiêu chí đạt. Không chép lại cả bảng bằng lời. |

**Giới hạn bằng chứng:** [OpenSpec của chế độ report](../../openspecs/writing-for-readers-report-mode/spec.md) còn chờ đánh giá đầy đủ bản 0.2.0. Kết quả của 0.1.4 không chứng minh chế độ mới hiệu quả. Ngoài kiểm tra nội dung, nên thử với người đọc mới: họ có chỉ ra được đề xuất, cái giá phải trả và vị trí của một điều kiện biên không? Lời tự nhận của agent rằng bản thảo vượt qua bài kiểm tra 30 giây không thay thế phép đo này.

## 3. Từ quy tắc và lịch sử sử dụng đến bằng chứng

### Quy tắc nào máy kiểm được thì chứng minh bằng một ca vi phạm

`prompt_base` yêu cầu chỉ ra quy tắc nào có lint hoặc test, nơi kiểm tra được gọi và cách chứng minh nó bắt được lỗi. Foundation đã có ví dụ thực tế: [kiểm tra catalog](../../../scripts/check-catalog.sh) đối chiếu phiên bản với `SKILL.md`. Phần còn thiếu là cách giúp **project khác** tạo phép kiểm tương tự bằng công cụ sẵn có của họ.

Ví dụ: với quy tắc «phiên bản trong catalog phải khớp với skill», thử trên bản mẫu có một phiên bản lệch. Kết quả hữu ích phải nêu skill, hai giá trị và nơi cần sửa. Khi hai giá trị khớp, phép kiểm phải qua. Chỉ gọi quy tắc là có thực thi khi xác định được nơi chạy và phạm vi áp dụng. Quy tắc cần phán đoán vẫn để người review. Không ép mọi project dùng Makefile hay hook riêng của `prompt_base`.

### Đã nạp skill không có nghĩa là skill đã giúp ích

| Câu hỏi | Bằng chứng phù hợp |
| --- | --- |
| Skill có trùng, mâu thuẫn hoặc lỗi thời? | [Skill audit](../../../skills/skill-audit/SKILL.md): mô tả, prompt, chỉ dẫn, phiên bản và nguồn. |
| Agent tự chọn đúng skill khi có nhiều lựa chọn? | [Đánh giá định tuyến](../../openspecs/pre-release-hardening/design.md): quan sát skill mở đầu tiên, bàn giao, đầu ra và thay đổi ngoài ý muốn. |
| Dùng skill có cải thiện kết quả không? | [Đánh giá có đối chứng](../../guides/skill-evaluation.md) trên cùng đầu vào và môi trường. |
| Skill có được nạp trong công việc hằng ngày? | Ý tưởng từ `skill_usage.py`: đếm theo agent và khoảng thời gian, tách đọc bản cài khỏi đọc mã nguồn để bảo trì. Không có log thì ghi «không biết», không ghi «không dùng». |

[Skill Engineering P1, D6](../../openspecs/skill-engineering-p1/proposal.md) chủ động loại đọc log khỏi `skill-audit` để không phụ thuộc từng agent. Nếu cần, nên thử một công cụ riêng, chỉ đọc dữ liệu người dùng cho phép, xử lý cục bộ và chỉ xuất số liệu tổng hợp. Không tự lưu hội thoại, gỡ hay lưu trữ skill vì ít lượt dùng. Một skill khôi phục sự cố có thể hiếm khi dùng nhưng vẫn cần giữ.

## 4. Những hành vi đáng học mà chưa cần tạo skill mới

| Nguồn trong `prompt_base` | Hướng áp dụng cho Foundation |
| --- | --- |
| `wait-what` | Khi người đọc nói chưa hiểu, giải thích lại bằng một ví dụ cụ thể: chuyện gì xảy ra, vì sao đáng quan tâm, điều gì chưa chắc. Dùng thuật ngữ của project nếu có. Thử như một cách trả lời trước khi tạo skill riêng. |
| `grill-with-docs` | Kết hợp `grill-me` với `knowledge-management` và `spec-authoring`. Tách điều người dùng quyết định khỏi giả định và việc giao agent tự chọn. Chỉ ghi vào nguồn chính sau khi được phép; giữ `grill-me` ở chế độ chỉ đọc. |
| `receiving-code-review` | Kiểm chứng từng góp ý với code trước khi sửa. Nếu có nhu cầu, ưu tiên đối chiếu bản published trong [ma trận thay thế](../replacement-matrix.md). |
| `test-hygiene` | Tìm test vẫn xanh khi hành vi sai hoặc đỏ dù hành vi không đổi. Khác với hướng dẫn viết test mới. |
| `webapp-audit` | Dùng ứng dụng đang chạy để kiểm tra bàn phím, bố cục, trạng thái rỗng và lỗi. Chỉ thử khi có sản phẩm và phạm vi được phép. |

**Không làm lại:** `init-context` và phần khảo sát của `explore-codebase` đã có nhóm Project Intelligence; `domain-modeling` và `retro` đã được phủ phần lớn bởi `knowledge-management` và `session-reflection`; `build-skill` và `create-skill` đã gộp vào `skill-creator`. Không chuyển nguyên engine bộ nhớ, bộ hook toàn cục hay workflow cá nhân vào base. Xem [ranh giới và các mục để dành theo nhu cầu](../../openspecs/shared-capability-packs/proposal.md).

## 5. Công cụ: đề xuất theo nhu cầu, không chọn sẵn cả 13

[Điều kiện cài Foundation](../../../README.md) hiện là Bash, Git, Python 3 và agent người dùng chọn. Các nhóm dưới đây là **gợi ý cho profile**, không phải điều kiện mới. Ưu tiên khả năng agent hoặc project đã có.

| Nhu cầu | Công cụ trong `prompt_base` | Khi nào đáng dùng |
| --- | --- | --- |
| Tìm kiếm và lọc dữ liệu | `rg`, `fd`, `jq` | Tìm nội dung, tên file và trích trường JSON thay vì đưa toàn bộ đầu ra vào context. |
| Phát triển phần mềm | `uv`, `ast-grep`, `Gitleaks` | Cô lập tool Python, tìm theo cấu trúc cú pháp, phát hiện nguy cơ lộ secret. Che giá trị khi báo cáo. |
| Hiểu codebase | `Graphify` | Lần theo quan hệ module trong repo lớn. Kiểm độ mới của graph và xác nhận bằng source hoặc LSP. |
| Kiểm tra giao diện | `Agent Browser` | Khi cần tương tác với web thật và agent chưa có browser phù hợp. Cài CLI khác với tải browser. |
| Kiểm tra bảo mật | `Trivy`, `Semgrep` | Kiểm dependency hoặc image và rà source theo rule đã xem xét. Nêu rõ khi cần tải cơ sở dữ liệu hoặc rule qua mạng. |
| Kiểm trước commit | `pre-commit` | Chỉ khi project có nhu cầu và đã xem hook nào chạy, tải dependency hoặc sửa file. [Release spec D6](../../openspecs/release-v0.1.0/spec.md) để ngỏ việc này. |
| Giảm context | `RTK`, `Headroom` | Thử riêng RTK cho đầu ra terminal và Headroom cho nén, truy xuất qua MCP. Giữ đầu ra gốc để đối chiếu khi debug, review và chấm eval. |

**Ứng viên ngoài danh sách:** người bảo trì skill đã dùng [`skills-ref` với `uv`](../../../core/standards/skill-standard.md#using-skills-ref). Có thể cân nhắc **ShellCheck** cho shell script, **actionlint** cho GitHub Actions và **Mermaid CLI** cho sơ đồ. Theo từng project: language server qua LSP để tra symbol, `yq` cho YAML, `delta` để người đọc xem diff, Vale để kiểm văn phong, Pandoc để chuyển định dạng và Typst khi thực sự cần PDF.

### Giữ cách quản lý nguồn cài, đổi cách xin phép

Trong terminal, `prompt_base` chọn sẵn tất cả công cụ. Chọn RTK hoặc Headroom còn dẫn tới cấu hình hook hoặc MCP cho nhiều agent. Đây là thay đổi rộng hơn việc tải một CLI. Ngược lại, catalog tách khỏi installer, kiểm SHA-256 cho binary, môi trường Python riêng và launcher hạn chế telemetry là những điểm đáng học. Phiên bản gói Python trực tiếp đã ghim không đồng nghĩa mọi phụ thuộc gián tiếp đã khóa; thiết lập riêng tư của launcher cũng không tự áp dụng cho mọi bản cài khác.

**Đề xuất bắt đầu bằng `doctor` chỉ đọc:** với từng nhu cầu, báo công cụ đang có, phiên bản, tương thích hay chưa rõ, khả năng thay thế và phần còn thiếu. Không tải gì, không sửa cấu hình. Nếu các lần dùng thực tế cho thấy cần installer, tách rõ ba lựa chọn:

1. **Chọn công cụ:** chỉ đề xuất phần thiếu cho profile đã chọn. Không ép dùng một stack hoặc yêu cầu `sudo` mặc định.
2. **Cài đặt:** cho xem trước nguồn, phiên bản, quyền, truy cập mạng và nơi ghi. Chỉ cài sau khi người dùng đồng ý; phân biệt tệp do installer quản lý để cập nhật, hoàn tác hoặc gỡ mà không đụng bản cài riêng.
3. **Bật tích hợp:** xin phép riêng cho từng agent và phạm vi project hoặc cá nhân trước khi bật hook, MCP hay telemetry. Từ chối tích hợp không làm mất quyền dùng CLI trực tiếp.

## 6. Skill, công cụ và research cần bổ sung

**Kết luận:** chỉ `rule-enforcement` đáng tạo thành skill mới (Adapt). Các nhu cầu khác nên giải quyết bằng Extend skill đã có hoặc ghép các skill có sẵn. `doctor` và việc đo mức dùng skill cần research trước. Thứ tự gợi ý: R1 và R2 trước, vì rẻ và mở đường cho S1, S2; các mục còn lại chỉ mở khi thử nghiệm cho thấy cần. Mọi mục **chờ duyệt**. Mỗi mục cần OpenSpec riêng hoặc một lần sửa [danh sách theo nhu cầu của shared packs](../../openspecs/shared-capability-packs/proposal.md#non-goals), và không chen vào chuỗi M1.1–M1.4 khi người duy trì chưa quyết. Kế hoạch thực hiện: [OpenSpec prompt-base-lessons](../../openspecs/prompt-base-lessons/proposal.md) (chờ duyệt).

### 6.1. Skill

| # | Việc | Phương thức | Căn cứ | Mở khi nào, xong khi nào |
| --- | --- | --- | --- | --- |
| S1 | `rule-enforcement` ở base, cạnh `rule-discovery` và `rule-audit` | Adapt từ `prompt_base` (`SKILL.md` 37 dòng và `references/check-recipes.md`) | Mục 3. [Audit 2026-12-03](../prompt-base-audit.md) đã quyết giữ. | Bỏ phần riêng của `prompt_base`: tag `[hook]`, `verify_gate.py`, `pb_trust.py`, giới hạn 60 dòng, bắt buộc dùng Makefile. Giữ: mỗi quy tắc một phép kiểm dùng công cụ sẵn có của project; lỗi nêu mã quy tắc, file và dòng; chứng minh phép kiểm bắt được lỗi bằng một vi phạm thử rồi hoàn tác. Xong thì nâng mức thực thi của quy tắc theo [rule-standard](../../../core/standards/rule-standard.md). Ca đầu: catalog lệch phiên bản (mục 3). |
| S2 | Đưa 5 kỹ thuật ở mục 2 vào chế độ report của `writing-for-readers` | Extend | Mục 2 | Chỉ làm sau eval full 0.2.0, để hai thay đổi không chồng lên một lần đo. Thêm ca: bảng số liệu có hai mẫu số (lượt đạt và tiêu chí đạt). |
| S3 | Phần đầu báo cáo eval: tiêu đề nêu phát hiện; tách dữ kiện, diễn giải và khuyến nghị; ghi mẫu số | Extend `skill-evaluator` | Mục 2: các ví dụ đều là báo cáo của Foundation | Chỉ áp cho báo cáo mới; báo cáo đã lưu giữ nguyên (B4). Sửa trong script in đầu báo cáo, không chép mẫu vào Markdown (quy tắc 9 của `AGENTS.md`). |
| S4 | Hỏi từng quyết định rồi ghi vào tài liệu (ý của `grill-with-docs`) | Ghép `grill-me`, `knowledge-management` và `spec-authoring` bằng `skill-composition` | Mục 4 | Chỉ ghép khi chuỗi ba bước lặp lại trong thử nghiệm; gọi từng skill trong hội thoại thì không cần skill mới. `grill-me` vẫn chỉ đọc. |
| S5 | `receiving-code-review` | Adopt `obra/superpowers` @ `22f0b46` ([matrix #4](../replacement-matrix.md)) | Mục 4 | Khi có một lần review thật mà agent sửa theo góp ý sai. Trước khi ghim, xem lại lệnh `gh api` ở cuối `SKILL.md`. |
| S6 | `test-hygiene` trong `packs/engineering/` | Adapt từ `prompt_base` nếu `skill-discovery` không tìm được bản phù hợp | Mục 4 | Khi project thử có test vẫn xanh dù hành vi sai. Ghi ranh giới với `test-driven-development` (viết test mới) và `code-review` (rà diff). |

**Chưa tạo:**

- `wait-what`: trong thử nghiệm M1.2–M1.3, ghi lại mỗi lần người dùng nói chưa hiểu. Chỉ xét Extend khi việc này lặp lại.
- `webapp-audit`: giữ trong danh sách theo nhu cầu cho tới khi có sản phẩm web và phạm vi được phép.

### 6.2. Công cụ (script, không phải skill)

| # | Việc | Phương thức | Điều kiện |
| --- | --- | --- | --- |
| T1 | `doctor` chỉ đọc. Với từng nhu cầu ở mục 5, báo: công cụ có hay chưa, phiên bản, tương thích hay chưa rõ, thay bằng gì được | Build, script theo B7 | Làm sau R4. Không tải gì, không sửa cấu hình. Cân nhắc gộp vào lệnh `check` của adapter thay vì thêm lệnh mới. Chỉ xét installer khi các lần chạy `doctor` cho thấy cần. |
| T2 | Đếm lượt dùng skill từ log trên máy | Adapt `skill_usage.py` (454 dòng, chỉ đọc, chỉ in tên skill, số lượt và ngày) | Làm sau R3, và chỉ khi người dùng cho phép. Là công cụ riêng, không gắn vào `skill-audit` ([P1 D6](../../openspecs/skill-engineering-p1/proposal.md)). Không có log thì ghi «không biết». |

### 6.3. Research

| # | Câu hỏi | Cách làm | Đầu ra dự kiến | Mở đường cho |
| --- | --- | --- | --- | --- |
| R1 | Chế độ report có giúp người mới hiểu nhanh **và** đúng hơn không? | Lấy 3–5 report hoặc spec thật của Foundation, mỗi cái hai bản: gốc và đã biên tập. Người chưa biết đề tài trả lời ba câu: đề xuất là gì, cái giá phải trả là gì, một điều kiện biên nằm ở đâu. Đo thời gian và số câu đúng. Phép đo này bổ sung cho eval của agent, không thay thế. | `docs/research/report-mode-reader-test.md` | S2; câu hỏi «Tài liệu» ở mục 7 |
| R2 | Project thường biến quy tắc thành phép kiểm bằng công cụ nào? | So `check-recipes.md` với các bản published tìm được qua `skill-discovery`, theo từng loại kiểm: mẫu cấm, ranh giới import, giới hạn kích thước, cặp file bắt buộc. Mỗi loại ghi công cụ sẵn có của các ngôn ngữ phổ biến. Chọn một lỗi lặp lại có thật làm ca đầu. | [rule-enforcement-comparison.md](../rule-enforcement-comparison.md) (đã viết 2026-12-15, chờ duyệt) | S1; câu hỏi «Quy tắc» |
| R3 | Đo mức dùng skill thế nào mà vẫn giữ riêng tư? | Liệt kê nơi Claude Code, Codex CLI và Antigravity lưu log, và log có ghi việc đọc `SKILL.md` không. Định nghĩa «một lần dùng» cho từng agent. Đề xuất cách người dùng cho phép, số liệu được giữ và thời hạn giữ. | `docs/research/skill-usage-measurement.md` | T2; câu hỏi «Quyền riêng tư» |
| R4 | Mỗi profile cần công cụ nào? | Từ catalog và installer của `prompt_base`, ghi cho từng công cụ: nguồn cài, phiên bản, giấy phép, checksum, truy cập mạng, nơi ghi. Ghép theo nhu cầu, công cụ và cách thay thế. | `docs/research/developer-tools.md` | T1 |
| R5 | RTK và Headroom có làm mất thông tin không? | Chạy cùng một bộ phiên debug và chấm eval với đầu ra gốc và đầu ra nén. Đếm số token giảm, cảnh báo bị mất, trích dẫn sai và số lần phải lấy lại bản gốc. | Một mục trong đầu ra của R4 | Câu hỏi «Công cụ» |
| R6 | Nơi người dùng đọc tài liệu có hiển thị Mermaid không? | Thử trên GitHub, GitLab, bản xem trước của VS Code và Antigravity, và giao diện của 3 agent. | Một bảng trong đầu ra của R1 | D7 của [chế độ report](../../openspecs/writing-for-readers-report-mode/spec.md) |

Trước mọi Adapt hoặc Build ở trên, chạy `skill-discovery` và ghi lại đã tìm ở đâu, theo thứ tự Adopt → Adapt → Build ở VISION mục 4.

## 7. Câu hỏi còn mở

- **Tài liệu:** chọn report và spec thực tế nào để thử đọc, và thông tin nào nếu bỏ sót sẽ làm người đọc quyết định sai?
- **Quy tắc:** lỗi lặp lại nào chưa có kiểm tra tự động, đủ rõ để dựng cả ví dụ đúng và sai?
- **Công cụ:** profile nào gặp trở ngại vì thiếu tool? Với RTK hoặc Headroom, số token giảm có đi kèm mất cảnh báo, sai trích dẫn hoặc tăng thời gian tìm lại đầu ra gốc không?
- **Quyền riêng tư:** có cần số liệu sử dụng thực tế ngoài eval không? Nếu có, người dùng cho phép đọc nguồn nào, giữ số liệu gì và trong bao lâu?

## Nguồn đối chiếu trong `prompt_base`

Các đường dẫn sau tính từ gốc bản tham khảo nêu ở đầu báo cáo, không yêu cầu người đọc cài `prompt_base`.

| Chủ đề | Nguồn |
| --- | --- |
| Phạm vi và đóng gói | `README.md`, mục Framework features; `docs/developer-tools.md`. |
| Cách viết và trình bày dữ liệu | `packs/pack-specialty/skills/pdf-report-writing/references/structure-and-writing.md` mục 2–6 và `charts-and-tables.md` mục 1–5. |
| Quy tắc, sử dụng và quy trình | `skills/rule-enforcement/SKILL.md`, `scripts/skill_usage.py`, các `SKILL.md` của `wait-what`, `grill-with-docs`, `receiving-code-review`, `test-hygiene` và `webapp-audit`. |
| Catalog, cài đặt và cấu hình agent | `scripts/dev_tools.json`, `scripts/install_dev_tools.py`, `scripts/dev_tool_integrations.py` và `scripts/local_code_tools.md`. |
