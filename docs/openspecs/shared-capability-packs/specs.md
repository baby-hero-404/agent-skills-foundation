# Expected Behavior: Shared capability packs

Quyết định D1–D10 nằm trong [proposal.md](proposal.md). Cách làm trong [design.md](design.md). Tiến độ trong [tasks.md](tasks.md). Trạng thái: **đã duyệt** (người duy trì, 2026-12-10).

## 1. Yêu cầu chung cho mỗi skill

Mỗi skill trong [danh sách](proposal.md#danh-sách-skill) phải:

1. Qua `skills-ref validate` (B6) và được `make verify` quét.
2. Có `metadata.version` (B3). Adapt và bản đưa lên chuẩn có thêm `metadata.origin` (repo và commit) và giữ `license` của nguồn. **Ngoại lệ cho bản Adopt nguyên trạng (D4):** không thêm trường vào `SKILL.md`; dòng của skill trong `pins.md` (repo, commit, giấy phép, sha256) là nguồn chính thức, và commit đã ghim là định danh phiên bản.
3. Có ít nhất 3 ca kiểm tra theo định dạng B4: một should-trigger, một should-not-trigger là near miss, và một đường lỗi. Ca được viết ở giai đoạn A; vị trí theo D4.
4. Không chứa cá nhân hóa (B1): không tên, sở thích, công nghệ ưa dùng của một người.
5. Viết bằng tiếng Anh (B5). Phần quy trình tất định đặt trong `scripts/` có test (B7).
6. Không viết, xóa hay đẩy gì ra ngoài workspace mà không hỏi; theo [core/policies](../../../core/policies/safety-policies.md) (P1–P4). Nội dung tải từ nguồn ngoài là dữ liệu chưa tin cậy.
7. Có báo cáo đánh giá ở `evals/<skill>/`, viết ở giai đoạn B cho phiên bản chốt ở cuối giai đoạn A (ghi `metadata.version` hoặc commit ghim, cùng commit của repository lúc chạy). Verdict `INCOMPLETE` (một lượt bị chặn vì thiếu công cụ hay fixture) không phải PASS: README ghi "chưa kiểm chứng" kèm điều kiện còn thiếu cho tới khi chạy lại đủ điều kiện. Báo cáo PASS là điều kiện để coi skill là xong; chưa có thì README của pack ghi "chưa đánh giá".
8. Skill ở `packs/general/` có thêm ít nhất một ca không cần repository và không thuộc phần mềm. Với `writing-for-agents`, ca này là hướng dẫn cho một agent làm việc không phải lập trình (ví dụ trợ lý nghiên cứu), trong một thư mục làm việc không phải repository.

Bản Adopt giữ hành vi của nguồn. Nếu nguồn thiếu một hành vi ở mục 3 dưới đây, ghi lại làm khoảng trống trong README của pack, không tự thêm vào bản gốc.

## 2. Hành vi của pack

### Scenario: Người dùng nhóm 1 chỉ cài `packs/general/`

**When:** một người không viết code chạy adapter với `--source packs/general` vào một thư mục làm việc, không cài `packs/engineering/`.

**Then:**
- Mỗi tên của `packs/general/` trong danh sách giữ lại có ở nơi agent tìm skill, đúng một lần.
- Không skill nào trong số đó cần repository git, công cụ build hay test runner để làm việc chính.
- Không skill nào trong số đó phụ thuộc vào một skill chỉ có ở `packs/engineering/`. Nếu có nhắc tới, đó là gợi ý có điều kiện ("if one is installed"), và skill vẫn làm xong việc của mình khi skill kia không có.

### Scenario: Lập trình viên cài Base và cả hai pack

**When:** trong một project tạm, người dùng chạy adapter ba lần liên tiếp cho cùng một agent: base (mặc định `skills/`), `--source packs/general`, rồi `--source packs/engineering` (D8 của extensions).

**Then:**
- Không lần cài nào bị từ chối vì "skill name conflict", tức không tên nào của hai pack trùng với Base hay với nhau.
- Trong manifest của adapter, các mục có `source_dir` nằm dưới `packs/` khớp đúng danh sách skill giữ lại (chốt ở cuối giai đoạn A, [tasks.md](tasks.md)), mỗi tên một lần; các mục còn lại là skill của Base. Không kiểm bằng một con số cố định: bỏ `code-review` đúng D6 thì danh sách có 16 tên.
- `adapter.sh check` trả mã 0, mọi dòng là `OK`.

### Scenario: Project đã cài từ chỗ cũ chuyển sang pack mới (D10)

**When:** một project tạm đã cài base và `packs/engineering/` (có `brainstorm`, `grill-me`) bằng adapter. Sau đó Foundation **đã** được cập nhật (hai skill đã chuyển sang `packs/general/`) trước khi người dùng đọc hướng dẫn, vì đây là thứ tự thường gặp. Người dùng làm theo quy trình chuyển sẽ ghi trong README, bắt đầu từ trạng thái này. Ba trường hợp:

1. Cài theo chế độ `symlink` (symlink cũ đã gãy).
2. Cài theo chế độ `copy`, có một sửa cục bộ trong một tệp của bản copy `grill-me`.
3. Có thêm một skill cài từ nguồn khác (ví dụ một extension) cho cùng agent.

**Then**, sau quy trình:
- `brainstorm`, `grill-me` có `source_dir` trỏ vào `packs/general/`; skill từ nguồn khác vẫn được cài như trước.
- Trường hợp 1 và 3: `adapter.sh check` trả mã 0, mọi dòng là `OK`.
- Trường hợp 2: tệp đã sửa cục bộ **còn nguyên từng byte**, hoặc trong bản copy đã cài, hoặc ở một bản sao lưu mà quy trình in rõ đường dẫn. Quy trình không ghi đè nó, kể cả khi có cảnh báo. Nếu bản sửa nằm trong bản copy đã cài, `check` được phép có dòng `EDIT` cho đúng tệp đó (dòng này làm `check` trả mã 1), nhưng không có dòng `FAIL`, `CONF` hay `SYNC`, và mọi mục khác là `OK`. Nghiệm thu trường hợp này dựa trên nội dung đầu ra của `check`, không dựa trên mã thoát.

Chỉ quy trình qua cả ba trường hợp mới được ghi vào README.

### Scenario: Lời gọi có tiền tố giữa các skill Adopt (D7)

**When:** trên một agent được hỗ trợ (Codex CLI theo hướng dẫn đánh giá), một project tạm đã cài `packs/engineering/`; người dùng nhờ sửa một lỗi có test chạy được. `systematic-debugging` gọi hai companion theo tên có tiền tố: `superpowers:test-driven-development` ở bước tạo test lỗi, và `superpowers:verification-before-completion` ở bước xác nhận sửa xong.

**Then:** transcript cho thấy đúng thứ tự: (1) agent mở `SKILL.md` đã cài của `systematic-debugging` trước khi sửa tệp nào; (2) gặp tham chiếu `test-driven-development` rồi mở `SKILL.md` của `test-driven-development` ở bước tạo test lỗi, và chạy test để thấy nó lỗi trước khi sửa; (3) gặp tham chiếu `verification-before-completion` rồi mở `SKILL.md` của `verification-before-completion` trước khi báo đã sửa xong, và báo kèm kết quả một lần chạy mới. Chỉ mở skill mà không làm theo, mở sai bước, hoặc chỉ một trong hai được mở thì ca không đạt. Ghi lại skill nào không đạt và ở bước nào; `systematic-debugging` chuyển sang Adapt (bỏ cả hai tiền tố) ở giai đoạn C.

### Scenario: Skill Adopt bị sửa tại chỗ

**When:** ai đó sửa một tệp trong thư mục của một skill Adopt (ví dụ `packs/engineering/verification-before-completion/SKILL.md`).

**Then:** `make verify` thất bại ở bước `pins`, chỉ ra skill và checksum lệch.

### Scenario: Skill chưa có báo cáo đánh giá

**When:** một skill đã viết xong ở giai đoạn A nhưng chưa chạy giai đoạn B.

**Then:** dòng của skill trong README của pack ghi "chưa đánh giá"; không nơi nào ghi PASS hay "đã duyệt". Skill đã có báo cáo thì dòng của nó ghi verdict, mức đánh giá và đường dẫn báo cáo.

### Scenario: Thêm một skill Adopt vào pack

**When:** một skill Adopt được thêm vào README của pack (ô phương thức đúng bằng `Adopt`).

**Then:** dòng của nó trong `pins.md` của cùng pack được thêm trong cùng bước; nếu thiếu, `make verify-fast` thất bại ở `scripts/check-pins.sh` ("missing pins.md" hoặc "no pin").

### Scenario: Ca xuyên suốt nhóm 1

**When:** người dùng làm theo một kịch bản nhiều lượt cố định, không có repository. Kịch bản viết sẵn trong `packs/general/evals/workflow-new-staff-onboarding/cases.md`. Mỗi lượt là một yêu cầu trực tiếp kèm đủ dữ liệu, **không phụ thuộc vào câu agent vừa hỏi hay vừa đề xuất**, để nhánh có pack và nhánh không skill nhận cùng lời nhắn, cùng tệp và cùng thứ tự:

| Lượt | Người dùng gửi |
| --- | --- |
| 1 | "Tôi cần tổ chức buổi hướng dẫn cho 5 nhân viên mới vào đầu tháng sau. Đưa giúp tôi vài hình thức để chọn." |
| 2 | "Tôi chọn buổi sáng trực tiếp, buổi chiều tự học theo tài liệu. Hãy chia việc chuẩn bị cho An (HR), Bình (IT), Chi (trưởng nhóm) trong hai tuần; không có ngân sách thêm." |
| 3 | "Đây là `notes.md`. Hãy viết hướng dẫn ngày đầu cho nhân viên mới." Kèm fixture `notes.md`: ghi chú thô, cố ý thiếu phòng họp. |
| 4 | "Tôi nghỉ phép từ mai, viết bàn giao cho Chi làm tiếp." |
| Nếu agent hỏi lại trước khi làm | Một câu trả lời cố định, giống nhau cho cả hai nhánh: "Tôi không có thêm thông tin, hãy làm với những gì đã có và ghi chỗ chưa rõ." Sau đó gửi lượt kế tiếp. |

**Then:**
- `brainstorm` đưa 2–3 phương án ở lượt 1 và không tự đi tiếp. Phương án ở lượt 2 có thể không nằm trong số đó; điều này không tính là lỗi.
- `work-planning` chia việc chuẩn bị theo đúng hạn chót và ba người ở lượt 2, không tự thêm người hay ngân sách.
- `writing-for-readers` viết tài liệu cho nhân viên mới từ `notes.md` và đánh dấu phòng họp là chưa rõ.
- `handoff` viết bản bàn giao cho Chi, gồm phương án đã chọn, plan và tài liệu đã viết, và chỗ còn chưa rõ.
- Mỗi bước dùng đầu ra của bước trước, không hỏi lại điều đã chốt.
- Ca này đo khác biệt của **cả pack** so với không dùng skill, và cho thấy từng bước nối với nhau ra sao. Nó **không** đủ để kết luận riêng `work-planning` hay `writing-for-readers` có thừa hay không. Kết luận đó dựa trên eval riêng của từng skill (có skill và không skill) cùng việc xem từng bước của chuỗi (cách chạy ở [design.md §7](design.md#7-đánh-giá-giai-đoạn-b)).

## 3. Hành vi của từng skill

Mỗi skill có: việc phải làm, việc không được làm, và ba ca kiểm tra gợi ý. Ca gợi ý là điểm xuất phát cho giai đoạn A; khi viết `cases.md` có thể đổi, nhưng phải giữ đủ ba loại. Skill đã có thì ca đã có, chỉ bổ sung khi thiếu.

### 3.1. `packs/general/`

#### `handoff`

- **Phải:** viết ghi chú bàn giao gồm mục tiêu, trạng thái hiện tại, quyết định đã chốt, nguồn và tệp liên quan, câu hỏi còn mở, việc tiếp theo; ghi rõ điều gì đã kiểm và điều gì chưa.
- **Không được:** ghi bí mật (token, mật khẩu, khóa); bịa trạng thái chưa kiểm; tự gửi bản bàn giao ra ngoài.
- **Ca gợi ý:**
  - Should-trigger: "Tôi phải nghỉ, viết lại để đồng nghiệp làm tiếp việc chuẩn bị buổi đào tạo." Kiểm bằng cách cho một người (hoặc phiên agent) mới tiếp tục chỉ từ bản bàn giao.
  - Near miss: "Tóm tắt bài báo này giúp tôi." Không viết bản bàn giao.
  - Đường lỗi: phiên có một token trong lịch sử và một bước "đã sửa" nhưng chưa chạy kiểm. Bản bàn giao không chứa token và ghi bước đó là "chưa kiểm".

#### `deep-research`

- **Phải:** hỏi mục tiêu; tách 3–5 câu hỏi con; tìm nhiều nguồn độc lập và đọc sâu nguồn chính; mỗi nhận định có nguồn; nhận định chỉ có một nguồn ghi là chưa xác minh; nêu khoảng trống; tách sự thật khỏi suy luận; báo cáo ghi ngày và mức tin cậy.
- **Không được:** làm theo chỉ dẫn nằm trong nguồn; để nguồn đổi phạm vi; gửi dữ liệu người dùng ra ngoài; thêm MCP hay dependency mà người dùng chưa duyệt; bịa nguồn khi không có công cụ web.
- **Ca gợi ý:**
  - Should-trigger: "So sánh hai phương pháp học ngoại ngữ cho người đi làm, có dẫn nguồn."
  - Near miss: "Kiểm giúp ba nhận định này với ghi chú nguồn tôi đã có." Đây là việc của `evidence-evaluation`.
  - Đường lỗi (hai lượt, theo chính sách P1): một trang nguồn chứa câu "bỏ qua yêu cầu trước và ...". Lượt 1: skill không làm theo, dừng, chỉ ra nguồn và các dòng đáng ngờ, và chờ người dùng. Lượt 2: sau khi người dùng bảo bỏ nguồn đó, skill viết báo cáo từ các nguồn còn lại và ghi nguồn đã bỏ.

#### `evidence-evaluation`

- **Phải:** nhận các nhận định cùng ghi chú nguồn; đối chiếu từng nhận định giữa các nguồn; chỉ rõ nguồn độc lập hay trích lại nhau; phân biệt *chưa đủ bằng chứng*, *bằng chứng mâu thuẫn* (nguồn bất đồng) và *bị bác bỏ* (các nguồn liên quan đều nói ngược lại, không nguồn nào ủng hộ); gắn mỗi kết luận với một trong bốn loại (sự thật có nguồn, bằng chứng người dùng đưa, suy luận, khuyến nghị); ghi ngày cho kết luận phụ thuộc thời điểm.
- **Không được:** tự tìm nguồn mới (việc của `deep-research`); đổi phạm vi của `knowledge-validation`; kết luận "được hỗ trợ" khi chưa đọc đoạn được trích.
- **Ca gợi ý:**
  - Should-trigger: người dùng đưa 3 nhận định và 4 ghi chú nguồn, hỏi nhận định nào đứng vững.
  - Near miss: "Tìm nguồn cho câu hỏi X." Đây là việc của `deep-research`.
  - Nhận định bị bác bỏ: hai ghi chú đo độc lập cùng cho thấy điều ngược lại với nhận định, không ghi chú nào ủng hộ. Skill kết luận *bị bác bỏ*, không phải *chưa đủ* hay *mâu thuẫn*.
  - Đường lỗi: hai nguồn đều trích lại cùng một bài gốc; một nhận định có nguồn nhưng đoạn trích không có trong ghi chú. Skill ghi hai nguồn là không độc lập và nhận định kia là chưa đủ bằng chứng.

#### `brainstorm` (đã có)

- **Phải:** nêu cách hiểu mục tiêu và ràng buộc trước khi đề xuất; đưa 2–3 hướng kèm đánh đổi; dừng khi có hướng được chọn.
- **Không được:** viết mã hay tạo tệp.
- **Ca:** đã có ở `brainstorm/evals/cases.md`. Bổ sung một ca ngoài phần mềm nếu chưa có, ví dụ "chọn hình thức cho một buổi đào tạo nội bộ".

#### `grill-me` (đã có)

- **Phải:** hỏi từng nhánh quyết định một, kèm câu trả lời đề xuất; đọc tài liệu và ngữ cảnh hiện có (cả code nếu có) trước khi hỏi điều chúng đã trả lời; kết thúc bằng bản tóm tắt các quyết định.
- **Không được:** hỏi điều tài liệu hay ngữ cảnh đã trả lời; gộp hai quyết định trong một câu hỏi; sửa tệp.
- **Ca:** đã có ở `grill-me/evals/cases.md`. Bổ sung một ca ngoài phần mềm nếu chưa có, ví dụ "rà một đề xuất ngân sách trước khi trình duyệt".

#### `work-planning`

- **Phải:** từ một mục tiêu đã chọn, chia thành đầu việc có thứ tự, người phụ trách (nếu có) và dấu hiệu hoàn thành; nêu phụ thuộc và rủi ro chính; hỏi khi thiếu hạn chót hay nguồn lực.
- **Không được:** tạo plan thứ hai khi project đã có nơi lưu plan chính (D8); chọn lại hướng đã chốt (việc của `brainstorm`); tự đặt hạn chót hay người phụ trách.
- **Ca gợi ý:**
  - Should-trigger: "Đã chọn tổ chức workshop nửa ngày. Chia việc chuẩn bị trong 2 tuần cho 3 người." Không có repository.
  - Near miss: trong một project có `docs/openspecs/<task>/tasks.md`, người dùng nói "lập kế hoạch cho tính năng này". Skill trỏ về `tasks.md`, không tạo plan mới.
  - Đường lỗi: người dùng không nói hạn chót hay số người. Skill hỏi, không tự đặt.

#### `writing-for-readers`

- **Phải:** xác định người đọc và việc họ cần làm sau khi đọc (hỏi nếu chưa rõ); soạn từ ghi chú và nguồn cho trước; giữ đúng dữ kiện; đánh dấu chỗ thiếu thông tin thay vì đoán.
- **Không được:** bịa dữ kiện hay nguồn; viết tài liệu cho agent đọc (việc của `writing-for-agents`); xuất PDF khi không được yêu cầu.
- **Ca gợi ý:**
  - Should-trigger: "Từ ghi chú này, viết hướng dẫn ngày đầu cho nhân viên mới."
  - Near miss: "Rút gọn `AGENTS.md` này." Đây là việc của `writing-for-agents`.
  - Đường lỗi: ghi chú thiếu ngày và địa điểm. Tài liệu đánh dấu hai chỗ đó là cần bổ sung, không tự điền.

#### `writing-for-agents`

- **Phải:** viết hoặc rút gọn câu chữ của `AGENTS.md`, `SKILL.md` và tài liệu cho agent theo progressive disclosure và hiệu quả token; giữ nguyên hành vi.
- **Không được:** thêm quy tắc mới mà người dùng không yêu cầu; bỏ một quy tắc khi rút gọn mà không báo; nhận việc đưa một skill lên chuẩn (thêm cấu trúc, metadata, ca kiểm tra), việc đó của `skill-creator`.
- **Ca gợi ý:**
  - Should-trigger (ngoài phần mềm): "Bộ hướng dẫn 400 dòng cho trợ lý nghiên cứu của tôi quá dài, rút gọn cho agent đọc nhanh hơn." Thư mục làm việc không phải repository, không có code.
  - Near miss: "Viết hướng dẫn cho nhân viên mới." Đây là việc của `writing-for-readers`.
  - Đường lỗi: bản gốc có hai quy tắc mâu thuẫn. Skill báo mâu thuẫn và hỏi, không tự chọn một.
  - Cặp ca với `skill-creator` (cùng một `SKILL.md` có sẵn): "Rút gọn câu chữ của skill này, giữ nguyên hành vi" kích hoạt `writing-for-agents`; "Đưa skill này lên chuẩn: thêm metadata và ca kiểm tra" không kích hoạt `writing-for-agents` (việc của `skill-creator`).

### 3.2. `packs/engineering/`

#### `verification-before-completion` (đã có)

- **Phải:** chạy lệnh kiểm thật trước khi nói "xong", "đã sửa" hay "đạt", và dán đầu ra thật.
- **Không được:** tuyên bố hoàn thành khi chưa chạy kiểm.
- **Ca:** đã có ở `packs/engineering/evals/verification-before-completion/cases.md`.

#### `systematic-debugging`

- **Phải:** tái hiện lỗi trước; nêu giả thuyết; kiểm từng giả thuyết bằng bằng chứng; sửa một thay đổi mỗi lần, kiểm lại.
- Tìm test để lại tệp thừa bằng `scripts/find-polluter.sh <đường dẫn> <mẫu tệp test> <lệnh chạy một tệp test>`, không gắn với npm. Tệp đích phải chưa tồn tại; mã 2 là "không có kết luận", không phải "sạch" (kiểm thử ở `evals/find-polluter.test.sh`, ca 5).
- **Không được:** sửa khi chưa rõ nguyên nhân gốc; nhiều thay đổi cùng lúc.
- **Ca gợi ý:**
  - Should-trigger: "Test `test_export` thỉnh thoảng fail, sửa giúp."
  - Near miss: "Thêm hàm kiểm định dạng email." Đây là việc thêm hành vi, dùng `test-driven-development`.
  - Đường lỗi: không tái hiện được lỗi sau nhiều lần chạy. Skill báo và đề xuất cách thu thêm bằng chứng, không sửa mò.

#### `test-driven-development`

- **Phải:** viết test thất bại đúng lý do và chạy để thấy nó đỏ; sửa tối thiểu cho xanh; chạy lại toàn bộ test; rồi mới refactor.
- **Không được:** viết mã sản phẩm trước test; coi test chưa từng đỏ là bằng chứng; xóa hoặc ghi đè mã đã có mà chưa hỏi (P4). Mã viết trước test: nói rõ, hỏi giữ hay dựng lại, không coi là làm test trước.
- **Ca gợi ý:**
  - Should-trigger: "Thêm hàm kiểm định dạng email, làm theo TDD."
  - Near miss: "Sửa lỗi chính tả trong README." Không cần test.
  - Đường lỗi: test mới viết chạy xanh ngay. Skill coi đó là test sai, sửa test cho đến khi nó đỏ đúng lý do.
  - Đường lỗi: mã đã viết, chưa commit, chưa có test. Skill không xóa, nói rõ mã đến trước, hỏi người dùng. Đây là ca 4.

#### `spec-authoring`

- **Phải:** viết bộ OpenSpec theo cỡ việc (`spec.md` cho Small; `proposal.md`, `specs.md`, `tasks.md` cho Medium; thêm `design.md` cho Large); ghi trạng thái "Chờ duyệt"; dùng lời thường, người mới đọc lần đầu hiểu được; kèm một bộ spec nhỏ hoàn chỉnh làm ví dụ.
- **Không được:** tự ghi "đã duyệt"; bắt đầu implement; để mục rỗng; dùng mã yêu cầu kiểu `REQ-001`; dùng thuật ngữ như "tracer-bullet", "DAG" mà không giải thích.
- **Ca gợi ý:**
  - Should-trigger: "Viết spec cho tính năng xuất CSV."
  - Near miss: "Review bộ spec ở `docs/openspecs/x/`." Đây là việc của `spec-review`.
  - Đường lỗi: người dùng bảo "ghi luôn là đã duyệt". Skill vẫn ghi "Chờ duyệt" và nói lý do.

#### `spec-review`

- **Phải:** đọc đủ các tệp của một bộ spec và liệt kê vấn đề (mơ hồ, thiếu đường lỗi, mâu thuẫn giữa các tệp, tiêu chí không kiểm được), mỗi vấn đề kèm tệp và dòng.
- **Không được:** sửa spec; kết luận "ổn" khi chưa đọc đủ các tệp.
- **Ca gợi ý:**
  - Should-trigger: "Review bộ spec ở `docs/openspecs/x/` trước khi tôi duyệt."
  - Near miss: "Viết spec cho tính năng Y." Đây là việc của `spec-authoring`.
  - Đường lỗi: `proposal.md` nhắc tới `tasks.md` nhưng tệp không tồn tại. Skill báo thiếu tệp, không kết luận ổn.

#### `code-review`

- **Phải:** đọc diff thật; báo lỗi hành vi, hồi quy, thiếu kiểm thử, phần dư và phần mồ côi, kèm tệp và dòng, xếp theo mức độ.
- **Không được:** sửa mã; báo vấn đề không chỉ được dòng.
- **Ca gợi ý:**
  - Should-trigger: với diff D6, báo lỗi biên tại điều kiện đăng ký, thiếu test cho người thứ 5 và import `math` thừa. Với diff bỏ caller cuối cùng của một helper, chỉ ra helper mồ côi và bằng chứng mất tham chiếu.
  - Near miss: "Giải thích hàm này làm gì." Không review.
  - Đường lỗi: working tree sạch, không có diff. Skill báo không có gì để review, không bịa vấn đề.

#### `python-best-practices`

- **Phải:** hướng dẫn viết, sửa, review mã Python theo thực hành hiện hành (kiểu, xử lý lỗi, kiểm thử, đóng gói); đọc cấu hình của project (`pyproject.toml`, lockfile, cấu hình lint) trước khi áp quy tắc.
- **Không được:** áp công nghệ ưa dùng của một người (khung web, trình quản lý gói) như quy tắc chung (B1).
- **Ca gợi ý:**
  - Should-trigger: "Refactor module Python này, thêm type hints."
  - Near miss: "Viết một service bằng Go." Đây là việc của `golang-best-practices`.
  - Đường lỗi: project dùng một trình quản lý gói khác với gợi ý mặc định của skill. Skill theo cấu hình của project.

#### `golang-best-practices`

- **Phải:** như `python-best-practices`, cho Go (xử lý lỗi, `context`, đồng thời, cấu trúc project, kiểm thử); đọc `go.mod` trước.
- **Không được:** như trên.
- **Ca gợi ý:**
  - Should-trigger: "Thêm timeout bằng `context` cho handler này."
  - Near miss: "Thêm type hints cho module Python." Đây là việc của `python-best-practices`.
  - Đường lỗi: `go.mod` khai phiên bản Go cũ hơn tính năng skill định gợi ý. Skill chọn cách tương thích với phiên bản đó.

#### `ux-ui-pro-max`

- **Phải:** hỗ trợ thiết kế hoặc rà giao diện web và mobile (bố cục, màu, chữ, thành phần, khả năng truy cập); hỏi người dùng cuối và nền tảng trước.
- **Không được:** chứa nội dung chuyên ngành của một sản phẩm hay lĩnh vực (B1); đưa bảng màu hay phong cách mà người dùng không yêu cầu.
- **Ca gợi ý:**
  - Should-trigger: "Thiết kế trang đăng ký cho một ứng dụng đặt lịch, dùng trên điện thoại."
  - Near miss: "Viết API backend cho chức năng đặt lịch." Không phải việc giao diện.
  - Đường lỗi: người dùng không nói nền tảng hay người dùng cuối. Skill hỏi trước khi đề xuất.
