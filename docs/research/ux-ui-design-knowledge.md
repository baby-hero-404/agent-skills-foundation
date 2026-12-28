# Research: Kiến thức thiết kế UX/UI bổ sung cho `ux-ui-design-review`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4 (Adapt, `packs/engineering/`), mục 5 (Research & Review Requirements; Core vs Extension Boundary) |
| Đầu vào | [SKILL.md](../../packs/engineering/ux-ui-design-review/SKILL.md) (0.6.1), 4 file `references/`, [spec.md](../openspecs/ux-ui-design-review-platforms/spec.md) (D1–D10), [ux-ui-platforms.md](ux-ui-platforms.md), [eval 0.1.3 full](../../evals/reports/engineering/ux-ui-design-review/2026-12-17-v0.1.3-full.md), [eval 0.2.0 quick](../../evals/reports/engineering/ux-ui-design-review/2026-12-17-v0.2.0-quick.md) |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-28) |
| Ngày kiểm nguồn | `2026-12-28` |
| Nguồn đã mở | 48 URL/DOI đã mở đọc nội dung hoặc abstract (26 NN/g toàn văn, 3 Baymard phần miễn phí, 1 Center Centre, 2 UXmatters, 1 Design Council, 1 Miller 1956 toàn văn, 14 paper bình duyệt qua OpenAlex abstract), cộng 3 mục metadata-only. Chi tiết ở mục 6. |

> **Giới hạn phương pháp:** Skill `0.6.1` **chưa có eval** (eval gần nhất là `0.1.3` và `0.2.0`). Do đó giả thuyết *"skill còn nông về năng lực thiết kế"* chỉ là giả thuyết kiểm chứng một phần qua đọc tài liệu, chưa là kết luận thực nghiệm. Mọi mục đều giữ ranh giới: không đưa gu thẩm mỹ, palette, font, hay kiến thức ngành vào base (thuộc extension).

---

## 1. Kết luận và 10 mục đáng đưa vào nhất

**Kiểm tra giả thuyết:** `ux-ui-design-review` 0.6.1 đã phủ tốt accessibility, ngưỡng đơn vị nền tảng, trạng thái cơ bản (`D8`), nhất quán design system (`D9`) và phân loại mức ưu tiên + `Basis` (`D10`). Tuy nhiên, đối chiếu mã nguồn skill cho thấy **khoảng trống thật ở năng lực chẩn đoán và ra quyết định thiết kế**: thiếu cơ chế đánh giá tải nhận thức & trí nhớ làm việc, thiếu *information scent* & cân bằng độ sâu–độ rộng điều hướng, thiếu bước kiểm *evaluator effect*/false positive, thiếu cách tạo và chọn giữa phương án thiết kế khác nhau thật sự, và chưa tách quan sát khách quan → nguyên nhân → tác động trong critique.

**Top 10 mục có tác động cao nhất, bằng chứng đủ tin và ít mâu thuẫn nhất với D1–D10:**

| Hạng | ID | Kiến thức cốt lõi | Lý do ưu tiên | Đề xuất nơi đặt |
| --- | --- | --- | --- | --- |
| 1 | **K24** | Critique: quan sát khách quan → nguyên nhân → tác động → cách sửa | Trực tiếp vá lỗi `4.C5` đã thấy ở eval `0.1.3` và `0.2.0` (nêu hiện tượng mà thiếu vị trí/nguyên nhân duy nhất) | `SKILL.md` |
| 2 | **K26** | Kiểm soát *Evaluator Effect* & false positive (đồng thuận giữa 2 evaluator chỉ 5%–65%) | Chống lỗi tự tin quá mức từ 1 lượt review tĩnh; buộc nêu điều kiện bác bỏ | `SKILL.md` |
| 3 | **K11** | Cân bằng độ sâu–độ rộng & *information scent* thay "quy tắc 3 click" | Bác bỏ heuristic sai rất hay gặp của agent; có 2 nguồn thực nghiệm độc lập | `SKILL.md` |
| 4 | **K7** | Giới hạn trí nhớ làm việc ~4 chunk (không phải 7±2) — tách *recall* khỏi *recognition* | Rất dễ kiểm từ luồng đa bước/mã xác nhận/bộ lọc ẩn; bằng chứng thực nghiệm cao | `SKILL.md` |
| 5 | **K16** | Inline validation đúng thời điểm + xóa lỗi ngay + xác nhận tích cực + cấm tooltip lỗi | Bổ sung đúng phần thiếu của `SKILL.md:64`; có benchmark Baymard + NN/g | `SKILL.md` + `web.md` |
| 6 | **K6** | Tách *intrinsic* vs *extraneous cognitive load* | Cho agent công cụ phân biệt phức tạp nghiệp vụ vs phức tạp do UI tự tạo | `SKILL.md` |
| 7 | **K12** | *Progressive disclosure* có điều kiện biên (tách lõi/phụ, tránh giấu tác vụ lặp của expert) | Giảm cả hai lỗi cực đoan: nhồi hết 1 màn hình hoặc giấu sâu gây mất khám phá | `SKILL.md` |
| 8 | **K2** | Thứ bậc nhóm nhận thức: *Common Region* & *Proximity* > *Similarity* | Nâng cấp `SKILL.md:50`; phát hiện được lỗi lạm dụng card/viền lồng nhau từ source | `SKILL.md` |
| 9 | **K13** | *Choice overload* & *Hick's law* có điều kiện (tác động TB ≈ 0 trong meta-analysis) | Ngăn agent tự động "cắt bớt lựa chọn" khi người dùng cần quét/lọc danh mục lớn | `SKILL.md` |
| 10 | **K21** | Tạo phương án *khác nhau thật sự* (parallel) khi đề bài mở | Ngăn fixation vào 1 layout mặc định; 2 nghiên cứu thực nghiệm độc lập đồng thuận | `SKILL.md` (opt-in) |

*Ghi chú:* **K1** (`line length` 50–75 ký tự), **K15** (`0.1 / 1.0 / 10 s`), **K18** (chuyển động chức năng) và **K25** (3 trục severity) đáng đưa vào **sau khi** người duy trì chốt các điểm đụng D5/D9 ở mục 4.

---

## 2. Chi tiết kiến thức theo 6 nhóm

Quy ước cột: **Tĩnh?** = kiểm được từ source tĩnh / cần ảnh chụp (ảnh) / app chạy (chạy) / người dùng thật (người). **Lỗi agent?** = **ĐÃ THẤY** trong eval `0.1.3`/`0.2.0`, hoặc **Suy đoán** (vì 0.6.1 chưa chạy eval).

### 2.1. Visual design (K1–K5)

- **K1 — Độ dài dòng (`line length`) ảnh hưởng đọc và quét:** Nội dung văn bản dài khoảng 50–75 ký tự/dòng hỗ trợ theo dõi dòng tốt hơn dòng quá dài/quá ngắn; tốc độ đọc và mức hiểu sâu có thể đánh đổi nhau (Dyson 2004, abstract; Baymard 2022, dựa quy ước E. Ruder 50–60 ký tự).
  - *Bằng chứng:* Thực nghiệm tổng hợp (Dyson 2004, **chỉ đọc abstract**) + quan sát usability/quy ước (Baymard 2022, phần miễn phí). *Độ tin cậy:* **Vừa** (hiệu ứng phụ thuộc cỡ chữ, line-height, loại nhiệm vụ; Baymard nhắm e-commerce).
  - *Áp dụng:* Trang đọc dài, mô tả sản phẩm, tài liệu. *Không áp:* Bảng dữ liệu, thanh công cụ, nhãn ngắn.
  - *Lỗi agent (suy đoán):* Để `p` tràn hết 1440 px mà không cảnh báo khó tìm đầu dòng tiếp.
  - *Chỉ dẫn kiểm được:* Kiểm tra khối văn bản đọc chính có giới hạn chiều rộng theo ký tự/cột hay không; báo rủi ro nếu tràn toàn bộ màn hình rộng (không coi là lỗi WCAG AA).
  - *Kiểm được từ:* Source tĩnh (ước lượng `max-width`/`ch`), xác nhận chính xác trên app chạy.
  - *Skill 0.6.1:* Chưa có (mới có `1.4.10` reflow 320 CSS px ở `references/web.md:8`).
  - *Đề xuất:* `references/web.md` (ghi rõ `Recommendation`, xem mục 4 về D5/D9).

- **K2 — Thứ bậc nhóm nhận thức: *Common Region* & *Proximity* > *Similarity*:** Phần tử nằm trong cùng khung/nền (*common region*) hoặc gần nhau (*proximity*) được nhận là một nhóm mạnh hơn yếu tố giống màu/hình (*similarity*) (NN/g Harley 2020a/b/c; Palmer 1992 được NN/g dẫn, OpenAlex xác nhận thư mục).
  - *Bằng chứng:* Nguyên lý thực nghiệm tâm lý thị giác (Palmer 1992, **chỉ xác nhận thư mục**) + hướng dẫn chuyên gia (NN/g 2020). *Độ tin cậy:* **Cao** cho nguyên lý nhóm; **Vừa** cho hệ quả card UI.
  - *Áp dụng:* Form, card, bảng, dashboard, nhóm nút hành động. *Không áp:* Danh sách phẳng 1 cấp đồng nhất.
  - *Lỗi agent (suy đoán):* Khuyên bọc thêm khung/border/card quanh nhóm đã rõ khoảng trắng (tạo rối), hoặc bỏ qua lỗi nhãn nằm gần ô nhập trước hơn ô nhập của nó.
  - *Chỉ dẫn kiểm được:* Với mỗi cặp label–control hoặc nhóm thao tác, kiểm `khoảng trong nhóm < khoảng giữa các nhóm`; phát hiện khung viền lồng nhiều lớp không thêm nghĩa phân tách.
  - *Kiểm được từ:* Source tĩnh (spacing/border/container) + ảnh chụp để thấy độ tách thực.
  - *Skill 0.6.1:* Có một phần (`SKILL.md:50` "Grouping by space", chưa có *common region*, *similarity* hay cảnh báo lồng card).
  - *Đề xuất:* `SKILL.md` (bổ sung 1–2 câu ở D9).

- **K3 — Phân cấp thị giác bằng tương phản giá trị/độ đậm, kích thước và vị trí (Squint test):** Mắt bị hút bởi độ tương phản sáng–tối/kích thước so với bối cảnh, không phải "màu gì đẹp" (NN/g Gordon 2020 rev. 2026; Gordon 2021).
  - *Bằng chứng:* Ý kiến chuyên gia dựa nguyên lý thị giác. *Độ tin cậy:* **Vừa** (không dẫn đo lường định lượng mới).
  - *Áp dụng:* Mọi màn hình có từ 2 mức thông tin trở lên. *Không áp:* Thay thế yêu cầu contrast truy cập (đã có ở `SKILL.md:77`).
  - *Lỗi agent (suy đoán):* Nhận xét chung "thiếu điểm nhấn" thay vì chỉ ra hai thành phần nào đang cạnh tranh cùng cấp kích thước/độ đậm.
  - *Chỉ dẫn kiểm được:* Liệt kê 3 phần tử nổi nhất trên màn hình theo cỡ chữ, weight, tương phản và diện tích; đối chiếu với hành động chính — nếu phần tử phụ tranh chỗ hành động chính, ghi phát hiện kèm vị trí.
  - *Kiểm được từ:* Source tĩnh (một phần) và ảnh chụp (đầy đủ).
  - *Skill 0.6.1:* Có một phần (`SKILL.md:49` "Hierarchy from existing steps").
  - *Đề xuất:* `SKILL.md` (viết lại thành bước kiểm cụ thể ở `Design` và `Review`).

- **K4 — Rối thị giác (*feature congestion*) & độ phức tạp ảnh hưởng tìm kiếm và ấn tượng đầu:** Quá nhiều màu/biên/độ tương phản cạnh tranh làm chậm tìm kiếm thị giác; trong nghiên cứu 450 website với 548 người, mô hình độ phức tạp thị giác và màu sắc kèm nhân khẩu học giải thích xấp xỉ nửa phương sai ấn tượng thẩm mỹ sau 500 ms (Rosenholtz et al. 2007, abstract; Reinecke et al. 2013, abstract).
  - *Bằng chứng:* Thực nghiệm (2 paper bình duyệt độc lập, **chỉ đọc abstract**). *Độ tin cậy:* **Cao** cho cơ chế cản tìm kiếm & ấn tượng 500 ms; **Thấp–Vừa** khi chuyển thành ngưỡng mật độ UI (mật độ tốt cho công cụ chuyên gia khác landing page).
  - *Áp dụng:* Dashboard, trang chủ, trang nhiều badge/thông báo cạnh tranh. *Không áp:* Không dùng làm lệnh "phải tối giản/nhiều khoảng trắng" cho mọi ứng dụng.
  - *Lỗi agent (suy đoán):* Khen "clean" hoặc chê "chật" theo cảm tính, không phân biệt *mật độ thông tin hữu ích* với *nhiễu màu/biên cạnh tranh*.
  - *Chỉ dẫn kiểm được:* Đếm số loại tín hiệu nổi bật (badge, màu nhấn, viền, icon nền) đang cùng xuất hiện trên vùng nhìn chính; nêu rõ tín hiệu nào không phục vụ tác vụ chính của màn hình.
  - *Kiểm được từ:* Ảnh chụp / app chạy (source tĩnh chỉ thấy phần cấu trúc và token).
  - *Skill 0.6.1:* Chưa có (mới có cấm màu trạng thái dùng cho quảng cáo ở `SKILL.md:47`).
  - *Đề xuất:* `SKILL.md` (dạng kiểm nhiễu cạnh tranh; **không** đặt tỷ lệ whitespace cố định vì trái B1/D7).

- **K5 — Bẫy *F-pattern*: triệu chứng của văn bản khó quét, không phải khuôn layout:** Khi gặp khối chữ dày không định dạng, người dùng quét theo hình chữ F và bỏ sót nội dung phía phải/cuối đoạn; ngoài F còn nhiều mẫu quét khác trên cả web và mobile (NN/g Pernice 2017, rev. 2026-08-19).
  - *Bằng chứng:* Quan sát eye-tracking / usability. *Độ tin cậy:* **Cao** cho hành vi quét văn bản dày.
  - *Áp dụng:* Trang nội dung dài, kết quả tìm kiếm, trang chính sách/hướng dẫn. *Không áp:* Form nhập liệu, canvas vẽ, ứng dụng bảng biểu có cột so sánh.
  - *Lỗi agent (suy đoán):* Chủ động bố trí UI theo khuôn "F-pattern" thay vì sửa cấu trúc chữ, hoặc đặt hành động quan trọng/giá/cảnh báo ở cuối đoạn dài.
  - *Chỉ dẫn kiểm được:* Trên màn hình nhiều chữ, kiểm tra (a) ý chính nằm ở đầu khối/2 đoạn đầu, (b) heading mô tả đúng ý, (c) không giấu điều kiện quan trọng bên phải hoặc giữa đoạn dài không ngắt.
  - *Kiểm được từ:* Source tĩnh (cấu trúc DOM/nội dung) + ảnh chụp để kiểm độ nổi heading.
  - *Skill 0.6.1:* Chưa có (chỉ có `2.4.6` headings/labels ở `references/web.md:43`).
  - *Đề xuất:* `SKILL.md` (mục kiểm tra nội dung nhiều chữ) hoặc `references/web.md`.

### 2.2. UX (K6–K10)

- **K6 — Quản lý *Cognitive Load*: tách *intrinsic* vs *extraneous***: Phức tạp do bản chất tác vụ (*intrinsic*) chỉ nên chia nhỏ/xếp thứ tự; phức tạp do thiết kế kém (*extraneous* — thuật ngữ khó, lặp lại, nhiễu) cần loại bỏ (Sweller et al. 2019, abstract; NN/g Whitenton 2013). *Lưu ý:* chỉ dùng khung intrinsic/extraneous đã kiểm; không diễn giải sâu về tái định nghĩa *germane* 2019 khi chưa đọc toàn văn.
  - *Bằng chứng:* Lý thuyết tổng hợp 20 năm (Sweller et al. 2019, **chỉ đọc abstract**) + hướng dẫn chuyên gia (NN/g 2013). *Độ tin cậy:* **Cao** cho giới hạn working memory và phân biệt intrinsic/extraneous.
  - *Áp dụng:* Mọi luồng phức tạp (checkout, onboarding, cài đặt, dashboard). *Không áp:* Biến nghiệp vụ bắt buộc (VD xác nhận 2 bước ở eval ca 7) thành "lỗi quá tải".
  - *Lỗi agent (suy đoán):* Đề xuất bỏ bước kiểm soát an toàn vì cho là "nặng", hoặc gộp hết cài đặt phức tạp vào 1 màn hình với lời khuyên chung "giảm cognitive load".
  - *Chỉ dẫn kiểm được:* Với mỗi phần tử bị nghi quá tải, gắn nhãn: (1) *intrinsic* (bắt buộc bởi nghiệp vụ → chia bước/mặc định hợp lý) hay (2) *extraneous* (do UI tạo → bỏ hoặc làm rõ).
  - *Kiểm được từ:* Source tĩnh (một phần: field thừa, nhãn mơ hồ) + người dùng thật để xác nhận tải thực.
  - *Skill 0.6.1:* Chưa có (chỉ có `SKILL.md:60` "Request only necessary information").
  - *Đề xuất:* `SKILL.md`.

- **K7 — Trí nhớ làm việc ~4 chunk (không phải 7±2) & ưu tiên *recognition* hơn *recall***: Cowan (2001, abstract) cho thấy giới hạn lưu trữ ngắn hạn thuần chỉ khoảng 3–5 chunk (~4); Miller (1956, toàn văn) chính mình coi "số 7" là sự trùng hợp ngẫu nhiên chứ không phải trần menu UI. Khi UI hiển thị sẵn để chọn (*recognition*), giới hạn nhớ này **không** áp như quy tắc đếm mục menu (NN/g Budiu 2024).
  - *Bằng chứng:* Thực nghiệm tổng hợp (Cowan 2001, **chỉ đọc abstract**; Miller 1956, toàn văn) + chuyên gia (NN/g 2024). *Độ tin cậy:* **Cao**.
  - *Áp dụng:* Luồng đa bước, so sánh xuyên màn hình, mã OTP/tham chiếu, giữ ngữ cảnh khi sửa lỗi. *Không áp:* Dùng số 4 hoặc 7 làm giới hạn cứng cho số mục menu hiển thị.
  - *Lỗi agent (suy đoán):* Cắt vô lý menu 8 mục rõ ràng vì viện dẫn "Miller 7±2", nhưng lại bỏ sót chỗ bắt user tự nhớ ID/giá/mã lỗi từ màn hình trước sang màn hình sau.
  - *Chỉ dẫn kiểm được:* Liệt kê mọi thông tin user phải tự nhớ từ bước trước hoặc trang khác để hoàn tất bước hiện tại; nếu có, đề xuất hiển thị lại ngữ cảnh ngay tại chỗ thao tác.
  - *Kiểm được từ:* Source tĩnh (theo luồng state/route).
  - *Skill 0.6.1:* Chưa có (mới có giữ input khi lỗi `SKILL.md:61` và `3.3.7` ở `references/web.md:31`).
  - *Đề xuất:* `SKILL.md`.

- **K8 — *Mental Model* & độ lệch mô hình người dùng so với hệ thống:** Người dùng dự đoán cách UI hoạt động dựa kinh nghiệm trước đó; đổi mô hình hoặc dùng thuật ngữ nội bộ gây vấp dù UI nhất quán nội bộ (NN/g Chan 2024, rev. 2026-09-01, cập nhật từ Nielsen 2010).
  - *Bằng chứng:* Quan sát usability / ý kiến chuyên gia. *Độ tin cậy:* **Vừa**.
  - *Áp dụng:* Luồng mới lạ, đổi tên khái niệm, quyền/cài đặt kỹ thuật, biểu tượng không có nhãn. *Không áp:* Không suy diễn thay người dùng thật khi chưa có dữ liệu nghiên cứu.
  - *Lỗi agent (suy đoán):* Chấp nhận nhãn đúng theo schema backend (VD "Sync job", "Principal") miễn là nhất quán mọi nơi, bỏ sót sự lệch với cách gọi của người dùng.
  - *Chỉ dẫn kiểm được:* So từng nhãn điều hướng, trạng thái và icon không chữ với mục tiêu người dùng đã nêu; đánh dấu nhãn mang ngôn ngữ hệ thống/database và đánh dấu `unverified` nếu chưa biết vốn từ của audience.
  - *Kiểm được từ:* Source tĩnh (phát hiện nhãn kỹ thuật lộ ra UI), cần người dùng thật để xác nhận hiểu đúng.
  - *Skill 0.6.1:* Chưa có (`SKILL.md:47` chỉ kiểm *nhất quán* từ ngữ trong sản phẩm).
  - *Đề xuất:* `SKILL.md`.

- **K9 — *Task Analysis*: phân rã mục tiêu trước khi vẽ màn hình:** Tách mục tiêu lớn → tác vụ con → điều kiện kích hoạt/gián đoạn/lỗi → dữ liệu cần có, độc lập với bố cục UI hiện tại (NN/g Rosala 2020).
  - *Bằng chứng:* Phương pháp thực hành UX chuẩn ngành. *Độ tin cậy:* **Vừa** (hiệu quả phụ thuộc có dữ liệu người dùng thật hay chỉ giả định).
  - *Áp dụng:* Chế độ `Design` cho màn hình/luồng mới; `Review` khi luồng hiện tại có nhiều bước thừa. *Không áp:* Sửa nhỏ 1 component cô lập.
  - *Lỗi agent (đã thấy một phần):* Ở eval `0.1.3` (`1.C4`) và `0.2.0` (`6.C1`), agent nhảy thẳng vào thiết kế/sửa UI mà không bám đủ bối cảnh tác vụ người dùng (người dùng shop owner hoặc trạng thái gửi).
  - *Chỉ dẫn kiểm được:* Trước mục `Flow and hierarchy`, liệt kê chuỗi tối thiểu `mục tiêu → các bước con → đầu vào sẵn có → nhánh rẽ/gián đoạn`, và chỉ đưa lên màn hình bước thật sự phục vụ chuỗi này.
  - *Kiểm được từ:* Source tĩnh / brief (bước rà logic); cần người dùng thật để xác nhận tác vụ thực tế.
  - *Skill 0.6.1:* Có rất ít (`SKILL.md:16,59` chỉ ghi 1 dòng "For: user, device/platform, task").
  - *Đề xuất:* `SKILL.md` (ngắn gọn trong mục `Design`).

- **K10 — *Interaction Cost* & "số field quan trọng hơn số bước":** Tổng nỗ lực vật lý + nhận thức (cuộn, đọc, tìm, nhấp, nhớ, sửa lỗi) mới là chi phí thật; benchmark e-commerce 2024 cho thấy checkout TB 5.1 bước và 11.3 field (17% bỏ vì phức tạp), và số *field* tác động mạnh hơn số bước (NN/g Budiu 2013 rev. 2024; Baymard 2024).
  - *Bằng chứng:* Hướng dẫn chuyên gia (NN/g) + benchmark định lượng e-commerce (Baymard 2024, phần miễn phí). *Độ tin cậy:* **Cao** cho form/checkout web; **Vừa** khi ngoại suy sang app công việc.
  - *Áp dụng:* So sánh 2 phương án luồng hoặc review form/dashboard dài. *Không áp:* Không dùng để ép gộp mọi thao tác thành 1 trang dài gây rối.
  - *Lỗi agent (suy đoán):* Đề xuất gộp 3 bước thành 1 trang chứa 15 ô nhập để "giảm click", làm tăng tổng chi phí quét và sai sót.
  - *Chỉ dẫn kiểm được:* Khi đánh giá/đề xuất luồng, đếm tách biệt (a) số quyết định/ô nhập phải xử lý, (b) số thao tác điều hướng/chuyển ngữ cảnh, (c) dữ liệu có thể tự điền/bỏ qua.
  - *Kiểm được từ:* Source tĩnh (đếm field, bước, thao tác); đo thời gian/tỷ lệ bỏ cần app chạy & người dùng thật.
  - *Skill 0.6.1:* Chưa có (`SKILL.md:60` chỉ ghi "Request only necessary information").
  - *Đề xuất:* `SKILL.md`.

### 2.3. Information architecture (K11–K14)

- **K11 — Độ sâu–độ rộng & *Information Scent* thay cho "quy tắc 3 click":** Nghiên cứu Porter (2003: 620 tác vụ, >8.000 click) không tìm thấy tương quan giữa số click và thành công hay đỉnh bỏ cuộc sau click thứ 3; thực nghiệm Larson & Czerwinski (1998, abstract) thấy cấu trúc sâu làm chậm tìm kiếm nhưng **mức trung bình độ sâu–độ rộng lại vượt trội cả cấu trúc nông nhất quá rộng** (NN/g Laubheimer 2019; Budiu 2020).
  - *Bằng chứng:* Thực nghiệm (Larson & Czerwinski 1998, **chỉ đọc abstract**) + quan sát định lượng (Porter 2003, toàn văn) + chuyên gia (NN/g 2019/2020). *Độ tin cậy:* **Cao**.
  - *Áp dụng:* Menu, sidebar, danh mục, luồng đi tìm cài đặt/tính năng. *Không áp:* Các tác vụ lặp hằng ngày cần phím tắt/đi thẳng.
  - *Lỗi agent (suy đoán):* Áp máy móc "phải ≤ 3 click" rồi nhồi hàng chục mục vào menu cấp 1, làm yếu *information scent*.
  - *Chỉ dẫn kiểm được:* Đừng đếm click cứng; với mỗi liên kết/mục menu, kiểm tra nhãn có nói rõ nội dung đích không (phù hợp từ khóa người dùng, không mơ hồ kiểu "Khác/Quản lý/Thiết lập chung") và phân nhóm cân bằng thay vì dồn 1 cấp quá phẳng hoặc chôn quá sâu.
  - *Kiểm được từ:* Source tĩnh (cây route/menu & nhãn); xác nhận khả năng tìm cần người dùng thật (tree test).
  - *Skill 0.6.1:* Chưa có (`SKILL.md:79` chỉ yêu cầu rõ vị trí hiện tại/nút quay lại).
  - *Đề xuất:* `SKILL.md`.

- **K12 — *Progressive Disclosure* có điều kiện biên:** Chỉ dời tính năng ít dùng/nâng cao sang lớp phụ (tối đa 1–2 tầng) để giữ phần lõi dễ học; thất bại nếu đoán sai tần suất dùng (giấu mất tác vụ cốt lõi của expert hoặc giảm khả năng khám phá) (NN/g Nielsen 2006).
  - *Bằng chứng:* Hướng dẫn chuyên gia / tổng hợp usability. *Độ tin cậy:* **Vừa–Cao**.
  - *Áp dụng:* Cài đặt, bộ lọc nâng cao, form có trường tùy chọn, trang chi tiết sản phẩm. *Không áp:* Dữ liệu bắt buộc phải so sánh cạnh nhau hoặc công cụ chuyên sâu dùng liên tục.
  - *Lỗi agent (suy đoán):* Giấu nút/tùy chọn chính vào menu ba chấm (`...`) hoặc accordion để "cho gọn", khiến người mới không biết tồn tại và người quen tốn thao tác lặp.
  - *Chỉ dẫn kiểm được:* Với mỗi thành phần ẩn sau accordion/menu/modal, nêu: (a) tác vụ đó dùng thường xuyên hay hiếm, (b) nhãn mở rộng có đủ *scent* không, (c) có bị lồng quá 2 lớp ẩn không.
  - *Kiểm được từ:* Source tĩnh (cấu trúc ẩn/hiện); tần suất dùng thực tế cần dữ liệu người dùng.
  - *Skill 0.6.1:* Chưa có.
  - *Đề xuất:* `SKILL.md`.

- **K13 — *Choice Overload* & *Hick's Law* có điều kiện, không phải "ít lựa chọn luôn tốt":** Meta-analysis 50 nghiên cứu (63 điều kiện, N = 5.036) của Scheibehenne et al. (2010, abstract) cho **cỡ hiệu ứng trung bình ≈ 0** nhưng phương sai lớn giữa các nghiên cứu. Tổng quan *Hick's law* (Proctor & Schneider 2018, abstract) nhấn mạnh quy luật phụ thuộc tương thích *stimulus–response*, luyện tập và kích thước tập lựa chọn. Trái chiều với lời khuyên giản lược "ít hơn luôn tốt hơn" (NN/g Loranger 2015).
  - *Bằng chứng:* Meta-analysis + tổng quan thực nghiệm (**chỉ đọc abstract**) đối chiếu bài chuyên gia (NN/g 2015). *Độ tin cậy:* **Cao** cho kết luận *có điều kiện, không phổ quát*.
  - *Áp dụng:* Danh mục, bộ lọc, chọn gói, menu hành động. *Không áp:* Không tự xóa lựa chọn khi bài toán yêu cầu sự đa dạng hoặc duyệt danh mục.
  - *Lỗi agent (suy đoán):* Viện dẫn *Hick's law* / *paradox of choice* để cắt bớt bộ lọc/tính năng cần thiết thay vì phân nhóm, sắp xếp mặc định và thêm tìm kiếm.
  - *Chỉ dẫn kiểm được:* Khi thấy nhiều lựa chọn (> vài nhóm đồng cấp), không đề xuất xóa ngay; kiểm xem đã có (a) phân loại rõ, (b) giá trị mặc định/gợi ý nổi bật, và (c) lọc/tìm kiếm phù hợp chưa.
  - *Kiểm được từ:* Source tĩnh (cấu trúc danh mục/filter); quá tải thật cần test người dùng.
  - *Skill 0.6.1:* Chưa có (`SKILL.md:48` chỉ giới hạn 1 hành động *chính*, chưa nói về danh sách lựa chọn).
  - *Đề xuất:* `SKILL.md`.

- **K14 — Tối ưu số trường hiển thị trong luồng nhập liệu đa bước:** Giảm field tùy chọn/hiếm dùng (ẩn sau link mở rộng hoặc tự suy ra như city từ mã bưu chính) hiệu quả hơn cắt giảm số bước hình thức (Baymard 2024: TB 11.3 field / 5.1 bước).
  - *Bằng chứng:* Benchmark & quan sát usability e-commerce (Baymard 2024, phần miễn phí). *Độ tin cậy:* **Vừa–Cao** (giới hạn mẫu e-commerce).
  - *Áp dụng:* Form đăng ký, thanh toán, onboarding, tạo bản ghi. *Không áp:* Form quản trị bắt buộc kiểm soát đầy đủ nhiều cột đồng thời.
  - *Lỗi agent (suy đoán):* Giữ nguyên mọi field tùy chọn (như Address Line 2, Company, ghi chú) lộ thiên trên form thay vì đánh dấu câu hỏi mở "trường nào cần mặc định hiện?".
  - *Chỉ dẫn kiểm được:* Liệt kê các field không bắt buộc đang hiện ngay trong form; với mỗi field có thể suy ra hoặc hiếm dùng, đề xuất (hoặc đặt câu hỏi mở) tự suy ra / ẩn sau *progressive disclosure*.
  - *Kiểm được từ:* Source tĩnh (markup form).
  - *Skill 0.6.1:* Chưa có (`SKILL.md:60` chưa hướng dẫn ẩn field tùy chọn).
  - *Đề xuất:* `SKILL.md` (phần `Design` / `Review` form) hoặc `references/web.md`.

### 2.4. Interaction (K15–K19)

- **K15 — Ba ngưỡng thời gian phản hồi người dùng: `0.1 s` / `1.0 s` / `10 s` (không dùng "Doherty 400 ms"):** `0.1 s` = cảm giác tức thì; `1.0 s` = giữ dòng suy nghĩ liền mạch dù thấy trễ; `10 s` = giới hạn giữ tập trung trước khi cần báo tiến trình/chuyển chạy nền (NN/g Nielsen 1993, toàn văn, nền tảng chương 5 *Usability Engineering*). Con số "400 ms" hay bị gắn với Doherty & Thadani (1982) **chưa được xác minh** từ bài gốc (xem mục 3 & 5).
  - *Bằng chứng:* Hướng dẫn chuyên gia dựa tâm lý học nhận thức kinh điển. *Độ tin cậy:* **Vừa** (mốc xấp xỉ, không phải ngưỡng SLA cứng).
  - *Áp dụng:* Thiết kế trạng thái chờ/loading, tìm kiếm, lưu, tác vụ bất đồng bộ. *Không áp:* Không coi là yêu cầu conformance hay đặt mốc spinner dưới `300 ms` (chưa có nguồn gốc).
  - *Lỗi agent (suy đoán):* Gán chung một kiểu spinner toàn màn hình cho cả thao tác nhanh lẫn tác vụ lâu, hoặc bịa mốc "400 ms theo Doherty".
  - *Chỉ dẫn kiểm được:* Khi thiết kế/review thao tác bất đồng bộ, gắn rõ phản hồi theo khoảng kỳ vọng: phản hồi kết quả trực tiếp (nhanh), chỉ báo trạng thái đang xử lý (trễ ngắn–vừa), tiến trình/thời gian ước tính + hủy (trễ dài). Ghi rõ `Recommendation (Nielsen 1993)`.
  - *Kiểm được từ:* Source tĩnh (chỉ kiểm *có* nhánh loading/progress/timeout hay không); độ trễ thật cần app chạy.
  - *Skill 0.6.1:* Chưa có con số (`SKILL.md:63` chỉ viết "when it runs long"; `spec.md` ghi ~300 ms chưa có nguồn).
  - *Đề xuất:* `SKILL.md` (chờ người duy trì duyệt theo D5).

- **K16 — Inline validation đúng thời điểm & chống phản mẫu báo lỗi:** Báo lỗi khi rời trường/submit (*không* khi đang gõ), **xóa lỗi ngay khi sửa đúng**, dùng **xác nhận tích cực** cho trường phức tạp, **không** chỉ dùng summary, **không** dùng tooltip để báo lỗi, và vẫn giữ kiểm lúc submit (Baymard Scott 2024: 31% [Key Takeaways] / 32% [nội dung bài] thiếu field validation — sai lệch nội bộ 1 điểm % trong cùng bài; NN/g Krause 2019, rev. 2024-12-12).
  - *Bằng chứng:* Benchmark/quan sát usability (Baymard 2024) + hướng dẫn chuyên gia (NN/g 2019/2024). *Độ tin cậy:* **Cao**.
  - *Áp dụng:* Form web/app có validation. *Không áp:* Ô nhập đơn giản tự chọn (VD toggle/checkbox không lỗi).
  - *Lỗi agent (đã thấy một phần):* Ở eval `0.1.3` & `0.2.0` (`4.C5`), agent chưa mô tả đủ lỗi chỉ nằm ở summary xa field; ngoài ra (suy đoán) agent hay quên quy tắc xóa lỗi tức thì và cấm tooltip.
  - *Chỉ dẫn kiểm được:* Kiểm 5 điểm: (1) có inline cạnh field, (2) không kích hoạt khi đang gõ ký tự đầu, (3) tự tắt ngay khi giá trị hợp lệ, (4) không dùng tooltip/summary làm kênh lỗi duy nhất, (5) giữ validation lúc submit.
  - *Kiểm được từ:* Source tĩnh (handler/event/DOM slot) + app chạy (thời điểm thực tế).
  - *Skill 0.6.1:* Có một phần (`SKILL.md:64,72` phủ điểm 1, 2, 4; **thiếu** điểm 3 và cảnh báo tooltip ở điểm 4).
  - *Đề xuất:* `SKILL.md` + `references/web.md`.

- **K17 — *Microinteractions* = Trigger → Feedback (hiển thị trạng thái & phòng lỗi):** Mọi thao tác nhỏ (toggle, copy, áp bộ lọc, autosave) cần cặp kích hoạt–phản hồi rõ để đóng *Gulf of Evaluation* và ngăn thao tác sai trước khi xảy ra (NN/g Kendrick 2018; Harley 2018 Heuristic #1).
  - *Bằng chứng:* Hướng dẫn chuyên gia / khung khái niệm. *Độ tin cậy:* **Vừa**.
  - *Áp dụng:* Nút không chuyển trang (copy, bookmark, toggle, filter, kéo thả). *Không áp:* Không đòi thêm animation trang trí.
  - *Lỗi agent (suy đoán):* Chỉ kiểm loading/error của nút Submit chính, bỏ qua các nút hành động phụ im lặng không phản hồi sau khi bấm.
  - *Chỉ dẫn kiểm được:* Liệt kê mọi nút/control thay đổi trạng thái tại chỗ; kiểm xem có phản hồi nhìn thấy (và thông báo AT) khi hoàn tất hoặc thất bại không.
  - *Kiểm được từ:* Source tĩnh (state transition/handler) + app chạy.
  - *Skill 0.6.1:* Có một phần (`SKILL.md:62-65`, `references/web.md:17` `4.1.3`).
  - *Đề xuất:* `SKILL.md` (1 câu bổ sung vào `Interaction` hoặc `States`).

- **K18 — Chuyển động có chức năng (chống *change blindness*) hay chỉ gây nhiễu:** Motion trong UI chỉ nên dùng khi ngắn, kín đáo và phục vụ 1 trong 4 vai trò: feedback, thể hiện chuyển trạng thái, ẩn dụ điều hướng không gian, hoặc củng cố *signifier* — vì thị giác ngoại vi cực nhạy với chuyển động (NN/g Laubheimer 2020).
  - *Bằng chứng:* Hướng dẫn chuyên gia. *Độ tin cậy:* **Vừa** (bài gốc Tversky et al. 2002 chưa mở được nội dung — xem mục 5).
  - *Áp dụng:* Modal/drawer, reorder danh sách, chuyển tab, toast. *Không áp:* Không dùng làm lý do *thêm* animation mới nếu không có nhu cầu trạng thái (xem D9).
  - *Lỗi agent (suy đoán):* Coi mọi transition là "mượt hơn", hoặc không báo lỗi khi panel/thông báo xuất hiện đột ngột gây bỏ sót (*change blindness*) hay chuyển động lặp gây phân tâm.
  - *Chỉ dẫn kiểm được:* Với mỗi animation trong code/design, gắn đúng 1 chức năng (feedback / state / orientation / signifier); nếu không gắn được hoặc chạy lặp không dừng, đề xuất bỏ hoặc rút gọn (kèm `prefers-reduced-motion` / cài đặt OS).
  - *Kiểm được từ:* Source tĩnh (CSS/animation spec) + app chạy (cảm nhận tốc độ và mượt).
  - *Skill 0.6.1:* Có một phần (`SKILL.md:79` mới ghi "Respect reduced motion").
  - *Đề xuất:* `SKILL.md` (nhấn mạnh tiêu chí *đánh giá/loại bỏ*, giữ tương thích D9).

- **K19 — Công thái học chạm & giới hạn của *Fitts' Law*:** Độ chính xác và thời gian chọn mục tiêu lệch hệ thống tùy thiết bị và góc với (MacKenzie 1992, abstract); trên điện thoại, kích thước ngón tay không phải biến quyết định độ chính xác cảm ứng hiện đại — quan trọng hơn là tránh đặt hành động phá hủy sát hành động chính và cân nhắc vùng với theo cách cầm thực tế (Hoober 2013: 1.333 quan sát, 780 thao tác chạm; Hoober 2017 đính chính tiêu chuẩn IR 22×22 mm cũ và cách hiểu cứng "thumb zone").
  - *Bằng chứng:* Tổng quan thực nghiệm (MacKenzie 1992, **chỉ đọc abstract**) + quan sát hiện trường mẫu tiện lợi không ngẫu nhiên (Hoober 2013/2017). *Độ tin cậy:* **Vừa** (không suy % dân số từ mẫu của Hoober).
  - *Áp dụng:* Thiết kế thanh dưới/toolbar/action sheet trên iOS và Android. *Không áp:* Desktop chuột thuần.
  - *Lỗi agent (suy đoán):* Áp cứng bản đồ "thumb zone" 2013 như luật cấm đặt nút ở trên, hoặc bỏ sót nguy cơ bấm nhầm khi nút *Delete* nằm sát nút *Save*.
  - *Chỉ dẫn kiểm được:* Trên mobile, kiểm vị trí tương đối giữa nút chính và nút phá hủy/hủy bỏ (tách rõ khoảng cách/mức độ nổi) và không đặt thao tác lặp cao ở góc khó với khi chưa có lý do quy ước OS. Không tự đặt số mm mới.
  - *Kiểm được từ:* Source tĩnh (vị trí & thứ tự DOM/layout) + máy thật.
  - *Skill 0.6.1:* Chưa có (mới có kích thước tối thiểu `44 pt` / `48 dp`).
  - *Đề xuất:* `references/ios.md` và `references/android.md` (không thêm số mới).

### 2.5. Design thinking (K20–K23)

- **K20 — Đóng khung vấn đề trước khi thiết kế giải pháp (*Double Diamond* / *How Might We*):** Tách giai đoạn hiểu vấn đề (Discover/Define) khỏi tạo giải pháp (Develop/Deliver); dùng câu hỏi *How Might We* neo vào bằng chứng để tránh chốt ngay giải pháp yêu thích khi chưa rõ vấn đề (Design Council Double Diamond, CC BY 4.0; NN/g Rosala 2021 rev. 2026-08-07).
  - *Bằng chứng:* Quy ước / khung phương pháp ngành. *Độ tin cậy:* **Vừa**.
  - *Áp dụng:* Khi user yêu cầu một giải pháp cụ thể có dấu hiệu giải sai vấn đề (VD "thêm popup xác nhận thứ 2") hoặc bài toán mở. *Không áp:* Sửa lỗi kỹ thuật truy cập rõ ràng.
  - *Lỗi agent (suy đoán):* Vâng lệnh thiết kế đúng thành phần user nêu mà không ghi nhận giả định "thành phần này có giải quyết vấn đề gốc không".
  - *Chỉ dẫn kiểm được:* Nếu yêu cầu mang sẵn giải pháp cụ thể, viết 1 câu nêu vấn đề gốc giả định ở đầu `For:`; nếu thấy lệch rõ hoặc thiếu căn cứ, đặt 1 câu hỏi mở thay vì tự lặng lẽ đổi đề bài.
  - *Kiểm được từ:* Brief/ngữ cảnh cuộc thoại (không phải từ source tĩnh).
  - *Skill 0.6.1:* Có rất ít (`SKILL.md:16` chỉ hỏi khi thiếu user/device/goal).
  - *Đề xuất:* `SKILL.md` (1 câu trong `Design`).

- **K21 — Tạo nhiều phương án *khác nhau thật sự* (parallel prototyping) để chống *fixation*:** Thiết kế & phản biện nhiều phương án song song tạo ra kết quả tốt hơn, đa dạng hơn so với sửa tuần tự 1 bản (Dow et al. 2010, abstract: CTR & đánh giá chuyên gia); đồng thời cho người dùng/người review xem 3 phương án khác nhau giảm lạm phát điểm và khơi phản biện thẳng thắn hơn (Tohidi et al. 2006, abstract).
  - *Bằng chứng:* 2 nghiên cứu thực nghiệm độc lập có kiểm soát (**chỉ đọc abstract**). *Độ tin cậy:* **Cao** về cơ chế chống fixation (lưu ý tác vụ thử nghiệm là banner ad & UI đơn giản, không phải mọi app enterprise).
  - *Áp dụng:* Đề bài mở có ≥ 2 hướng tổ chức luồng/màn hình hợp lý (VD modal vs trang riêng, wizard vs 1 trang). *Không áp:* Review source có sẵn hoặc chỉnh sửa nhỏ đã chốt hướng.
  - *Lỗi agent (suy đoán):* Chỉ xuất 1 phương án mặc định ("card + bảng + nút góc phải"), hoặc tạo 2 phương án chỉ khác chữ/màu chứ không khác cấu trúc luồng.
  - *Chỉ dẫn kiểm được:* Khi bài toán mở, phác **2 phương án khác nhau về cấu trúc tương tác** (chỉ rõ điểm khác: số bước, vị trí thông tin, hoặc mô hình điều hướng) — không chỉ đổi style.
  - *Kiểm được từ:* Đầu ra thiết kế (cần kiểm tra trade-off).
  - *Skill 0.6.1:* Chưa có (`SKILL.md:59-66` chỉ xuất 1 thiết kế).
  - *Đề xuất:* `SKILL.md` (tùy chọn khi đề bài mở; lưu ý chi phí token và mục 4 về D9).

- **K22 — Chọn phương án bằng trade-off tường minh gắn ràng buộc người dùng:** Khi có ≥ 2 phương án hợp lệ, quyết định dựa trên sự đánh đổi rõ ràng theo bối cảnh (tốc độ vs an toàn, khám phá vs gọn nhẹ, novice vs expert), và ghi chú phần người dùng thật vẫn cần kiểm chứng (tổng hợp từ K10, K12, K21).
  - *Bằng chứng:* Suy luận phương pháp (không có nghiên cứu đơn lẻ đo riêng bảng trade-off). *Độ tin cậy:* **Vừa**.
  - *Áp dụng:* Đi kèm K21 khi chọn giữa các hướng kiến trúc. *Không áp:* Khi chỉ có 1 đáp án đúng theo tiêu chuẩn (VD thiếu `label`).
  - *Lỗi agent (suy đoán):* Chọn phương án mà không nêu nó **hy sinh điều gì** (VD làm đơn giản cho người mới nhưng chậm cho người dùng hằng ngày).
  - *Chỉ dẫn kiểm được:* So các phương án trên tối thiểu 3 tiêu chí lấy từ bối cảnh `For:` và nêu rõ nhược điểm chính của phương án đề xuất.
  - *Kiểm được từ:* Đầu ra thiết kế.
  - *Skill 0.6.1:* Chưa có (`SKILL.md:59` chỉ có 1 câu "consequence for the design").
  - *Đề xuất:* `SKILL.md` (gộp gọn cùng K21).

- **K23 — *User Journey* xuyên màn hình để bắt đứt gãy ngữ cảnh:** Nhìn tiến trình trước và sau màn hình đang xét (hành động, điểm chạm, cảm xúc/rủi ro) thay vì tối ưu 1 màn hình cô lập (NN/g Wang & Gibbons 2026-11-13).
  - *Bằng chứng:* Quy ước / phương pháp thực hành UX. *Độ tin cậy:* **Vừa**.
  - *Áp dụng:* Màn hình nằm giữa chuỗi (xác nhận, checkout, nhập nhiều bước, xử lý lỗi sau redirect). *Không áp:* Giữ nguyên không phình phạm vi khi user chỉ hỏi 1 dialog nhỏ.
  - *Lỗi agent (suy đoán):* Tối ưu tốt 1 màn hình nhưng quên người dùng vừa đến từ đâu (đã nhập dữ liệu chưa?) và sau khi bấm thì quay về đâu (giữ filter/vị trí cuộn không?).
  - *Chỉ dẫn kiểm được:* Ghi đúng 2 dòng ở đầu `Flow`: *"Vào từ:"* (dữ liệu/trạng thái có sẵn) và *"Sau đó:"* (đích đến, có giữ vị trí cuộn/filter nếu quay lại không).
  - *Kiểm được từ:* Source tĩnh (nếu có route/store), thường chỉ 1 phần khi xem 1 file lẻ.
  - *Skill 0.6.1:* Chưa có (`SKILL.md:57` nói "Keep the scope to the requested screen or state").
  - *Đề xuất:* `SKILL.md` (giữ gọn đúng 2 dòng, tránh phình scope).

### 2.6. Design critique (K24–K27)

- **K24 — Cấu trúc critique: quan sát khách quan → nguyên nhân → tác động → đề xuất sửa:** Tách bạch giữa *cái nhìn thấy* (bằng chứng vị trí), *lý do/nguyên nhân cấu trúc*, *tác động lên tác vụ người dùng*, và *cách sửa tối thiểu* (NN/g Gibbons 2016 phân biệt *standalone critique* vs *design review*; Tan, Kocsis & Burry 2023 dẫn Schön 1983 về *reflection-in-action*, abstract).
  - *Bằng chứng:* Hướng dẫn chuyên gia (NN/g 2016) + lý thuyết thiết kế (Tan et al. 2023, **chỉ đọc abstract**). *Độ tin cậy:* **Vừa–Cao** cho tính truy vết và khả năng hành động của nhận xét.
  - *Áp dụng:* Mọi review UI và critique bản thiết kế. *Không áp:* Không bắt viết dài dòng cho lỗi cú pháp đơn giản (VD thiếu `lang`).
  - *Lỗi agent (ĐÃ THẤY):* Ở eval `0.1.3` và `0.2.0` (`4.C5`), agent có đọc `#errors` (`signup.html:14`) nhưng chỉ ghi "summary rỗng, thiếu inline" mà **không chốt nguyên nhân vị trí** ("đây là nơi chứa lỗi duy nhất, đặt trước form và xa trường") → trượt tiêu chí ở cả hai lượt.
  - *Chỉ dẫn kiểm được:* Mọi dòng trong bảng review phải ghi: (1) quan sát xác thực tại `file:line`, (2) nguyên nhân trực tiếp gây đứt gãy (VD không gian/vị trí/thiếu liên kết), (3) tác động người dùng cụ thể, (4) cách sửa nhỏ nhất. Không dùng tính từ chủ quan ("xấu", "chưa tinh tế").
  - *Kiểm được từ:* Đầu ra review (không cần chạy app).
  - *Skill 0.6.1:* Có một phần (`SKILL.md:70,72,96` đã có `Problem / Basis / Why / Suggested change`, nhưng chưa bắt tách **quan sát → nguyên nhân** cho mọi lỗi).
  - *Đề xuất:* `SKILL.md`.

- **K25 — Chấm *Severity* theo 3 trục (*Frequency × Impact × Persistence*):** Độ nghiêm trọng phụ thuộc 3 yếu tố — tần suất gặp, mức ảnh hưởng khi gặp, và người dùng có tự vượt qua/nhớ được lần sau không (thang 0–4 của Nielsen 1994). Quan trọng: Nielsen khuyên **chấm lại toàn danh sách sau khi đã gom đủ lỗi**, không chấm lẻ lúc đang tìm.
  - *Bằng chứng:* Quy ước / ý kiến chuyên gia kinh điển. *Độ tin cậy:* **Vừa** (thang định tính, vẫn bị ảnh hưởng *evaluator effect*).
  - *Áp dụng:* Xếp hạng bảng phát hiện ở `Review output` (đặc biệt lỗi `Recommendation`). *Không áp:* Không thay thế lỗi bắt buộc (`Basis`: WCAG A/AA hoặc ràng buộc user).
  - *Lỗi agent (suy đoán):* Xếp lỗi hiếm gặp (trang thiết lập phụ) ngang lỗi gặp ở mọi dòng bảng, hoặc hạ cấp lỗi lặp dai dẳng không có đường thoát.
  - *Chỉ dẫn kiểm được:* Sau khi lập hết bảng phát hiện, rà lại cột `Priority` một lượt theo 3 câu hỏi: (1) gặp thường xuyên không, (2) tác động khi gặp ra sao, (3) có cách tự khắc phục không; ghi chú khi nâng/hạ mức vì tần suất.
  - *Kiểm được từ:* Đầu ra review (một phần là ước lượng — cần dữ liệu dùng thật để xác nhận tần suất).
  - *Skill 0.6.1:* Có một phần (`SKILL.md:85-89` D10 đã có tiêu chí theo tác động và mức độ xác thực, **thiếu** trục *tần suất* và *độ bền/khả năng vượt qua*).
  - *Đề xuất:* `SKILL.md` (tinh chỉnh ghi chú trong bảng D10, giữ nguyên 3 mức High/Medium/Low).

- **K26 — Kiểm soát *Evaluator Effect* & *false positive*:** Tổng hợp 11 nghiên cứu của Hertzum & Jacobsen (2001, abstract) cho thấy **độ đồng thuận giữa bất kỳ 2 evaluator nào** khi dùng cùng phương pháp (HE/CW/TA) chỉ đạt **5%–65%**, ở cả người mới lẫn chuyên gia; Cockton & Woolrych (2002, abstract) cũng cảnh báo rủi ro thực tiễn của *discount methods* khi dựa vào đánh giá chuyên gia thiếu kiểm chứng.
  - *Bằng chứng:* Tổng hợp thực nghiệm (Hertzum & Jacobsen 2001, **chỉ đọc abstract**) + phản biện học thuật (Cockton & Woolrych 2002, **chỉ đọc abstract**). *Độ tin cậy:* **Cao**.
  - *Áp dụng:* Mọi bản review UI do 1 agent/1 lượt thực hiện. *Không áp:* Lỗi deterministically sai về cú pháp/chuẩn (VD thiếu `lang` trên `<html>`).
  - *Lỗi agent (suy đoán + gián tiếp từ eval):* Trình bày nhận xét usability như chân lý tuyệt đối; eval `0.1.3` và `0.2.0` cũng cho thấy chính hai máy chấm bất đồng ở `4.C5`.
  - *Chỉ dẫn kiểm được:* Trước khi xuất bảng, loại bỏ phát hiện không nêu được đường tác động thật; với phát hiện mức `Recommendation` (không phải luật cứng), thêm 1 câu giả định/điều kiện có thể làm nó **không** phải vấn đề với người dùng thật, và luôn kết thúc bằng *"1 lượt review đơn lẻ có thể bỏ sót và tạo cảnh báo sai — kiểm lại với người dùng thật."*
  - *Kiểm được từ:* Tự rà trong bước `Before replying`.
  - *Skill 0.6.1:* Chưa có (`SKILL.md:91` chỉ ghi "Report only supported issues").
  - *Đề xuất:* `SKILL.md`.

- **K27 — Phân biệt *review tĩnh* với *kiểm chứng người dùng thật* (và không lạm dụng "5 users là đủ"):** Mô hình Nielsen (2000) dùng `L = 31%` trung bình để ước lượng 5 người dùng cho 1 vòng lặp nhỏ — không phải bảo đảm cho mọi hệ thống, và NN/g cũng nêu giới hạn khi nhiều nhóm người dùng khác nhau. (*Lưu ý:* bài phản biện Faulkner 2003 chưa đọc được abstract/nội dung nên không trích số liệu của Faulkner — xem mục 5.)
  - *Bằng chứng:* Hướng dẫn chuyên gia dựa mô hình toán (Nielsen 2000, toàn văn). *Độ tin cậy:* **Vừa** (mô hình phụ thuộc giả định xác suất `L` đồng nhất).
  - *Áp dụng:* Khi đề xuất "bước kiểm chứng nhỏ nhất" cuối báo cáo review (`SKILL.md:91`). *Không áp:* Không khuyên cứng "chỉ cần test 5 người" cho sản phẩm nhiều vai trò.
  - *Lỗi agent (suy đoán):* Khẳng định chắc "test 5 người sẽ tìm hết 85% lỗi" hoặc coi review của agent thay thế được usability test.
  - *Chỉ dẫn kiểm được:* Trong phần cuối `Review`, phân biệt rõ: (a) lỗi xác nhận được từ source, (b) kiểm tra runtime cần trình duyệt/thiết bị, (c) giả thuyết cần test với người dùng thật theo từng nhóm vai trò.
  - *Kiểm được từ:* Đầu ra review.
  - *Skill 0.6.1:* Có một phần (`SKILL.md:70,91`, `references/web.md:55` đã phân biệt source vs browser/device, **chưa** tách rõ *usability test với người dùng thật* vs QA kỹ thuật).
  - *Đề xuất:* `SKILL.md` (1 dòng trong `Review output`).

---

## 3. Bảng "đã loại" (chung chung, sai bằng chứng, hoặc ngoài ranh giới)

| Mục bị loại / hiệu chỉnh | Lý do loại |
| --- | --- |
| "Nên giữ khoảng trắng rộng", "dùng typography rõ ràng", "đảm bảo nhất quán" | Đúng nhưng chung chung, model đã biết sẵn và không tạo được phép kiểm cụ thể |
| "Miller's Law: tối đa 7±2 mục menu" | **Sai bằng chứng:** Miller (1956) tự coi 7 là trùng hợp; Cowan (2001) cho ~4 chunk nhưng chỉ áp cho *recall*, không áp cho menu *recognition* (đã sửa thành **K7**) |
| "Quy tắc 3 click: nội dung không quá 3 lần bấm" | **Sai bằng chứng:** Porter (2003) bác bỏ trên >8.000 click; Larson & Czerwinski (1998) thấy mức trung bình hơn quá nông (đã sửa thành **K11**) |
| "Doherty Threshold: phản hồi phải dưới 400 ms" | **Không xác minh được con số gốc:** không mở được bài IBM 1982; thay bằng 3 ngưỡng `0.1/1.0/10 s` của Nielsen 1993 (đã sửa thành **K15**) |
| "Thiết kế trang theo khuôn F-pattern" | **Dùng ngược bản chất:** F-pattern là triệu chứng xấu do chữ khó quét, không phải mục tiêu layout (đã sửa thành **K5**) |
| "Mọi người dùng đều dùng 1 tay trong Thumb Zone (Hoober 2013)" | **Diễn giải quá mức:** chính Hoober (2013 & 2017) cảnh báo không suy % dân số từ mẫu tiện lợi và đính chính giả định kích thước ngón (đã sửa thành **K19**) |
| "5 người dùng luôn tìm đủ 85% lỗi" | **Diễn giải quá mức:** phụ thuộc `L = 31%` trung bình và nhóm đồng nhất; xem khoảng trống Faulkner 2003 |
| "Hick's Law: luôn cắt giảm tối đa số lựa chọn" | **Trái bằng chứng:** Scheibehenne et al. (2010) mean effect size ≈ 0; Proctor & Schneider (2018) chỉ ra điều kiện biên (đã sửa thành **K13**) |
| Palette màu, cặp font, style ("editorial", "bento"), mật độ "sang trọng" | Thuộc gu thẩm mỹ / ngành — vi phạm B1 và D7 (phải ở **extension**) |
| Quy tắc đặc thù React/CSS/Tailwind, dấu ngoặc cong | Thuộc framework/thẩm mỹ biên tập — đã loại ở `spec.md` D7 và `ux-ui-platforms.md` |
| Nguyên lý *Prägnanz*, *Closure*, *Common Fate* (ngoài 3 nguyên lý chính) | Ít tạo lỗi thiết kế thực tế trong UI ứng dụng hơn *Proximity / Common Region / Similarity* |

---

## 4. Mâu thuẫn với D1–D10 và các lựa chọn (không tự quyết)

| Mục kiến thức | Quy tắc liên quan | Điểm mâu thuẫn | Các lựa chọn cho người duy trì |
| --- | --- | --- | --- |
| **K1** (`line length` 50–75 ký tự) | **D5** (nguồn số) & **D9** ("không thêm giá trị mới") | Nếu agent đề xuất `max-width: 65ch` trong khi design system không có token chiều rộng đọc, dễ đụng D9; con số 50–75 của Baymard dựa quy ước/Ruder + e-commerce, còn Dyson (2004) chỉ đọc abstract | (a) Không ghi số, chỉ cảnh báo "dòng trải rộng toàn viewport lớn"; (b) Đưa `50–75 ký tự` vào `references/web.md` như `Recommendation` có chú thích nguồn + flag khoảng trống token thay vì tự bịa; (c) Bỏ |
| **K2** (bỏ khung/viền card lồng thừa) | **D9** ("không thêm giá trị", nhất quán hệ thống) | Bỏ border/background sẵn có của project khi nó là quy ước chung có thể lệch D9 nếu không phân biệt *quy ước hệ thống* vs *lạm dụng* | (a) Chỉ báo lỗi khi chính lớp viền/card đó **tạo nhóm sai** hoặc **che phân cấp** (nêu tác động người dùng); (b) Giữ nguyên D9 |
| **K15** (`0.1 / 1.0 / 10 s`) | **D5** (số phải có nguồn) | `0.1/1.0/10 s` có nguồn NN/g 1993 nhưng bản chất là mốc ước lượng (Nielsen dẫn ý tưởng cũ Miller 1968 chưa kiểm trực tiếp) | (a) Đưa vào `SKILL.md` gắn nhãn rõ `Recommendation (ước lượng, Nielsen 1993)`; (b) Chỉ mô tả 3 mức định tính (tức thì / trễ ngắn / chờ lâu) không số |
| **K18** (chuyển động chức năng) | **D9** ("không thêm... animation") | Nếu nói animation giúp chống *change blindness*, agent có thể *tự đề xuất thêm animation* dù project không có | (a) Giới hạn K18 ở vai trò **rà và bỏ** animation thừa + nêu như *open question* khi thấy đổi trạng thái khó nhận ra (không tự thêm); (b) Đưa vào như tùy chọn được phép đề xuất |
| **K21–K22** (tạo ≥ 2 phương án song song) | **D9** & giới hạn chi phí/độ dài trả lời | Một phương án thay thế có thể cần pattern chưa có trong system; đồng thời tăng ~2× độ dài đầu ra `Design` và dễ đụng `SKILL.md:57` ("Keep the scope") | (a) Chỉ kích hoạt khi người dùng hỏi "gợi ý hướng" / đề bài mở; (b) Bật mặc định cho chế độ `Design` (không áp cho `Review`); (c) Giữ 1 phương án chính + 1 đoạn ngắn "phương án khác đã cân nhắc và lý do loại" |
| **K25** (thang severity 3 trục của Nielsen) | **D10** (bảng High/Medium/Low) | Thêm thang 0–4 mới song song sẽ gây trùng lặp hai hệ xếp hạng | (a) **Giữ 3 mức D10**, chỉ nhúng 2 câu hỏi *tần suất / khả năng vượt qua* làm tiêu chí phân ranh Medium vs Low (hoặc nâng Medium → High); (b) Bỏ |
| **K4** (nhiễu thị giác / ấn tượng 500 ms) | **D7** (không gu thẩm mỹ/mật độ) | Đánh giá độ phức tạp thị giác rất dễ trượt thành áp đặt "tối giản" hoặc phong cách riêng | (a) Chỉ kiểm *cạnh tranh tín hiệu cùng cấp trên cùng vùng nhìn*, cấm nhận xét mật độ tốt/xấu khi không nêu tác vụ; (b) Bỏ |
| **K19** (vùng với ngón tay iOS/Android) | **D3** (mỗi điều 1 nơi) & **D5** | Dễ bị trùng hoặc xung đột với quy định Safe Area / hit target của Apple/Android nếu ghi số mới | (a) Đặt câu chữ nguyên tắc định tính (khoảng cách giữa nút chính/phá hủy, tránh góc khó với cho thao tác lặp cao) trong `ios.md`/`android.md`, **không** thêm số; (b) Để ở extension mobile |

---

## 5. Khoảng trống (chưa kiểm được)

- **Chưa có eval của bản `0.6.1`:** chỉ có eval `0.1.3` và `0.2.0` (`ca 1–7`), nên mọi lỗi gắn nhãn "suy đoán" chưa kiểm chứng trên hành vi thật của `0.6.1`.
- **Các nguồn học thuật chỉ đọc được abstract qua OpenAlex (chưa đọc toàn văn/PDF đầy đủ):** Cowan (2001), Rosenholtz et al. (2007), Reinecke et al. (2013), Dyson (2004), Sweller et al. (2019), Larson & Czerwinski (1998), Scheibehenne et al. (2010), Proctor & Schneider (2018), MacKenzie (1992), Dow et al. (2010), Tohidi et al. (2006), Hertzum & Jacobsen (2001), Cockton & Woolrych (2002), Tan et al. (2023). Không thể xác nhận cỡ mẫu chi tiết, điều kiện thực nghiệm hoặc phụ lục của các bài này ngoài những gì abstract ghi.
- **Nguồn bị chặn / không mở được / thiếu nội dung (không trích số liệu từ các nguồn này):**
  - **PubMed** (`11515286`, `14587545`, `1516361`, `17461685`): trả `HTTP 203` (trống/challenge) — không vượt rào.
  - **Faulkner (2003)** (*Beyond the five-user assumption*): OpenAlex có thư mục (1.509 trích dẫn) nhưng không có abstract → **chưa trích được con số phân bố của Faulkner**.
  - **Palmer (1992)** (*Common region*): OpenAlex không có abstract; dẫn gián tiếp qua NN/g Harley 2020.
  - **Tversky, Morrison & Bétrancourt (2002)** (*Animation: can it facilitate?*): chưa mở được toàn văn/abstract đúng DOI → **chưa trích chi tiết nguyên lý từ bài gốc**.
  - **Pirolli & Card (1999)** (*Information Foraging*): OpenAlex không có abstract; khái niệm *information scent* trích qua NN/g Budiu 2020.
  - **Doherty & Thadani (1982)** (*IBM Systems Journal*): DOI tìm thử trả `404` trên OpenAlex; bài phân tích nguồn gốc "400 ms" cũng `404` → chưa kiểm trực tiếp bài gốc IBM 1982.
  - **Baymard `form-field-length`**: gặp tường đăng ký (signup wall).
  - **IxDF** (`design-critiques`, `hierarchical-task-analysis`): chuyển hướng về trang blog chung; chưa đọc được 2 bài này.
  - **University of Basel (`edoc.unibas.ch/13444/`)** cho PDF Scheibehenne: chuyển hướng về thông báo bảo trì hệ thống đến `2027-01-11`.
  - **Springer (`Sweller 2019`)** trả `503`; **Laws of UX** timeout SSL; **Stanford (`parallel-tochi.html`)** `404`.
  - **Annett (2003) / Robert B. Miller (1968) / Emil Ruder (*Typographie*) / Don Norman (*DOET* 2013)**: chưa mở bản sách/PDF gốc trực tiếp — các dẫn chiếu chỉ qua nguồn thứ cấp đã mở.
- **Sai lệch nội bộ phát hiện ở nguồn:** Baymard `inline-form-validation` ghi `31%` ở *Key Takeaways* và `32%` ở thân bài cùng ngày xuất bản `2024-01-09` (có thể do cập nhật chưa đồng bộ).
- **Thiếu kiểm chứng người dùng thật & khác biệt văn hóa/domain:** Chưa có bằng chứng cho UI chuyên ngành hẹp (y tế, tài chính, kỹ thuật CAD/IDE), RTL/ngôn ngữ không phải Latinh (VD Việt/CJK về độ dài dòng).

---

## 6. Danh sách nguồn đã mở (ngày kiểm: `2026-12-28`)

**A. NN/g — toàn văn HTML (`HTTP 200`, 26 URL riêng biệt; mục 16 gộp 3 bài Harley 2020)**
1. Pernice, K. (2017, rev. 2026-08-19). *F-Shaped Pattern of Reading on the Web*. https://www.nngroup.com/articles/f-shaped-pattern-reading-web-content/ — **K5**
2. Nielsen, J. (2006). *Progressive Disclosure*. https://www.nngroup.com/articles/progressive-disclosure/ — **K12**
3. Nielsen, J. (1993). *Response Times: The 3 Important Limits*. https://www.nngroup.com/articles/response-times-3-important-limits/ — **K15**
4. Nielsen, J. (1994, rev. 2024-01-30). *10 Usability Heuristics*. https://www.nngroup.com/articles/ten-usability-heuristics/ — đối chiếu khung
5. Nielsen, J. (1994). *Severity Ratings for Usability Problems*. https://www.nngroup.com/articles/how-to-rate-the-severity-of-usability-problems/ — **K25**
6. Wang, H.-H. & Gibbons, S. (2026-11-13). *Journey Mapping 101*. https://www.nngroup.com/articles/journey-mapping-101/ — **K23**
7. Gordon, K. (2021). *Visual Hierarchy in UX: Definition*. https://www.nngroup.com/articles/visual-hierarchy-ux-definition/ — **K3**
8. Gordon, K. (2020, rev. 2026-09-01). *5 Principles of Visual Design in UX*. https://www.nngroup.com/articles/principles-visual-design/ — **K3**
9. Whitenton, K. (2013). *Minimize Cognitive Load to Maximize Usability*. https://www.nngroup.com/articles/minimize-cognitive-load/ — **K6**
10. Chan, M. (2024, rev. 2026-09-01). *Mental Models*. https://www.nngroup.com/articles/mental-models/ — **K8**
11. Rosala, M. (2020). *Task Analysis*. https://www.nngroup.com/articles/task-analysis/ — **K9**
12. Rosala, M. (2021, rev. 2026-08-07). *Using "How Might We" Questions*. https://www.nngroup.com/articles/how-might-we-questions/ — **K20**
13. Gibbons, S. (2016). *Design Critiques*. https://www.nngroup.com/articles/design-critiques/ — **K24**
14. Kendrick, A. (2018). *Microinteractions in User Experience*. https://www.nngroup.com/articles/microinteractions/ — **K17**
15. Harley, A. (2018). *Visibility of System Status*. https://www.nngroup.com/articles/visibility-system-status/ — **K17**
16. Harley, A. (2020). *Proximity Principle* / *Similarity Principle* / *The Principle of Common Region*. https://www.nngroup.com/articles/gestalt-proximity/ · https://www.nngroup.com/articles/gestalt-similarity/ · https://www.nngroup.com/articles/common-region/ — **K2**
17. Budiu, R. (2013, rev. 2024-10-14). *Interaction Cost*. https://www.nngroup.com/articles/interaction-cost-definition/ — **K10**
18. Budiu, R. (2020). *Information Scent*. https://www.nngroup.com/articles/information-scent/ — **K11**
19. Budiu, R. (2024). *Memory Recognition and Recall*. https://www.nngroup.com/articles/recognition-and-recall/ — **K7**
20. Laubheimer, P. (2019). *The 3-Click Rule for Navigation Is False*. https://www.nngroup.com/articles/3-click-rule/ — **K11**
21. Laubheimer, P. (2020). *The Role of Animation and Motion in UX*. https://www.nngroup.com/articles/animation-purpose-ux/ — **K18**
22. Krause, R. (2019, rev. 2024-12-12). *10 Design Guidelines for Reporting Errors in Forms*. https://www.nngroup.com/articles/errors-forms-design-guidelines/ — **K16**
23. Loranger, H. (2015). *Simplicity Wins over Abundance of Choice*. https://www.nngroup.com/articles/simplicity-vs-choice/ — đối chiếu **K13**
24. Nielsen, J. (2000). *Why You Only Need to Test with 5 Users*. https://www.nngroup.com/articles/why-you-only-need-to-test-with-5-users/ — **K27**

**B. Baymard, Center Centre, UXmatters, Design Council, Classics (toàn văn hoặc phần miễn phí)**
25. Scott, E. (2024-01-09). *Usability Testing of Inline Form Validation* (phần miễn phí). https://baymard.com/blog/inline-form-validation — **K16**
26. Scott, E. (2022-05-10). *Readability: The Optimal Line Length* (phần miễn phí). https://baymard.com/blog/line-length-readability — **K1**
27. Scott, E. (2024-06-26). *Checkout Optimization: Minimize Form Fields* (phần miễn phí). https://baymard.com/blog/checkout-flow-average-form-fields — **K10, K14**
28. Porter, J. (2003). *Testing the Three-Click Rule* (toàn văn). https://articles.centercentre.com/three_click_rule/ — **K11**
29. Hoober, S. (2013-02-18). *How Do Users Really Hold Mobile Devices?* (toàn văn). https://www.uxmatters.com/mt/archives/2013/02/how-do-users-really-hold-mobile-devices.php — **K19**
30. Hoober, S. (2017-03-06). *Design for Fingers, Touch, and People, Part 1* (toàn văn). https://www.uxmatters.com/mt/archives/2017/03/design-for-fingers-touch-and-people-part-1.php — **K19**
31. Design Council. *The Double Diamond* (CC BY 4.0). https://www.designcouncil.org.uk/resources/the-double-diamond/ — **K20**
32. Miller, G. A. (1956). *The Magical Number Seven, Plus or Minus Two*. *Psych. Review*, 63, 81–97 (bản lưu toàn văn). https://psychclassics.yorku.ca/Miller/ — **K7**

**C. Nghiên cứu bình duyệt (chỉ đọc abstract & metadata qua OpenAlex API)**
33. Cowan, N. (2001). *The magical number 4 in short-term memory*. *BBS*, 24(1). https://doi.org/10.1017/s0140525x01003922 — **K7**
34. Rosenholtz, R., Li, Y., & Nakano, L. (2007). *Measuring visual clutter*. *J. Vision*, 7(2):17. https://doi.org/10.1167/7.2.17 — **K4**
35. Reinecke, K. et al. (2013). *Predicting users' first impressions of website aesthetics*. *CHI '13*. https://doi.org/10.1145/2470654.2481281 — **K4**
36. Dyson, M. C. (2004). *How physical text layout affects reading from screen*. *Behav. Inf. Technol.* https://doi.org/10.1080/01449290410001715714 — **K1**
37. Sweller, J., van Merriënboer, J., & Paas, F. (2019). *Cognitive Architecture and Instructional Design: 20 Years Later*. *Educ. Psychol. Rev.* https://doi.org/10.1007/s10648-019-09465-5 — **K6**
38. Larson, K. & Czerwinski, M. (1998). *Web page design: implications of memory, structure and scent*. *CHI '98*. https://doi.org/10.1145/274644.274649 — **K11**
39. Scheibehenne, B., Greifeneder, R., & Todd, P. M. (2010). *Can There Ever Be Too Many Options?* *J. Consum. Res.*, 37(3). https://doi.org/10.1086/651235 — **K13**
40. Proctor, R. W. & Schneider, D. W. (2018). *Hick's law for choice reaction time: A review*. *QJEP*. https://doi.org/10.1080/17470218.2017.1322622 — **K13**
41. MacKenzie, I. S. (1992). *Fitts' Law as a Research and Design Tool in HCI*. *HCI*, 7(1). https://doi.org/10.1207/s15327051hci0701_3 — **K19**
42. Dow, S. P. et al. (2010). *Parallel prototyping leads to better design results*. *ACM TOCHI*, 17(4). https://doi.org/10.1145/1879831.1879836 — **K21**
43. Tohidi, M., Buxton, W., Baecker, R., & Sellen, A. (2006). *Getting the right design and the design right*. *CHI '06*. https://doi.org/10.1145/1124772.1124960 — **K21**
44. Hertzum, M. & Jacobsen, N. E. (2001). *The Evaluator Effect*. *IJHCI*, 13(4). https://doi.org/10.1207/s15327590ijhc1304_05 — **K26**
45. Cockton, G. & Woolrych, A. (2002). *Sale must end: should discount methods be cleared off HCI's shelves?* *interactions*. https://doi.org/10.1145/566981.566990 — **K26**
46. Tan, L., Kocsis, A., & Burry, J. (2023). *Advancing Donald Schön's Reflective Practitioner*. *Design Issues*. https://doi.org/10.1162/desi_a_00722 — **K24**

*Chỉ xác nhận thư mục qua OpenAlex (không có abstract, không trích nội dung chi tiết):* Palmer (1992) `10.1016/0010-0285(92)90014-s`, Faulkner (2003) `10.3758/bf03195514`, Pirolli & Card (1999) `10.1037/0033-295X.106.4.643`.
