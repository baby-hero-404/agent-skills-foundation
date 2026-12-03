# Báo Cáo: Khung Kiến Trúc Và Phương Pháp Triển Khai Nhóm Kỹ Năng Memory & Knowledge Engineering Cho AI Agent Systems

> Tài liệu nghiên cứu này phục vụ mục tiêu Memory & Knowledge Architecture trong [VISION](../../VISION.md#5-research--architecture-redesign).

## 1. Khung Tổng Quan Và Động Cơ Kiến Trúc

### 1.1 Tái định hình bộ nhớ Agent: từ Append-Only Logs sang Multi-Tiered Cognitive Substrate

Việc triển khai các AI Agent tự vận hành (Autonomous LLM Agents) trong các môi trường phức tạp, chu kỳ kéo dài (long-horizon tasks) đã bộc lộ những hạn chế cố hữu của cửa sổ bối cảnh tĩnh (static context window) và nhật ký hội thoại tuyến tính (linear message buffers). Nếu coi LLM như một bộ vi xử lý trung tâm (CPU), việc chỉ duy trì một danh sách tin nhắn nối tiếp khiến hệ thống nhanh chóng chạm ngưỡng giới hạn token, làm suy giảm khả năng tập trung suy luận (context saturation), đồng thời làm phân tán thông tin quan trọng qua các đợt nén bối cảnh (context compaction).

Để xây dựng các hệ thống AI Agent cấp sản xuất (production-grade stateful agents), hạ tầng kỹ thuật bắt buộc phải coi bộ nhớ không phải là tệp log ghi nối tiếp đơn thuần, mà là một Hệ thống Lưu trữ Nhận thức Phân tầng (Integrated Multi-Tiered Cognitive Storage System). Sự chuyển dịch này đòi hỏi sự phối hợp nhịp nhàng của 7 kỹ năng cốt lõi thuộc nhóm Memory & Knowledge Engineering:

1.  Trích xuất tri thức đa nguồn (knowledge-extraction)
2.  Phân loại và tổ chức tri thức động (knowledge-management)
3.  Xác minh nguồn gốc và ranh giới ủy quyền (knowledge-validation)
4.  Quản lý vòng đời bối cảnh ảo kiểu Hệ điều hành (memory-management)
5.  Trích xuất bài học phi tham số sau nhiệm vụ (session-reflection)
6.  Tổng hợp, cô đọng và kết tinh kỹ năng (memory-consolidation)
7.  Cập nhật và bảo trì tri thức theo ngân sách tính toán (knowledge-maintenance)

```text
                   [Perceptual Stream / Unstructured Inputs]
                                      │
                                      ▼
                         [1. knowledge-extraction]
                           (Dual-Level Graph-Vector)
                                      │
                                      ▼
                         [3. knowledge-validation]
                          (Epistemic Admission & Taint)
                                      │
                                      ▼
                         [2. knowledge-management]
                        (Bi-Temporal KG & Taxonomies)
                                      │
             ┌────────────────────────┴────────────────────────┐
             ▼                                                 ▼

    [4. memory-management] [6. memory-consolidation]
    (Virtual Context / OS Paging) (Skill Crystallization)
    │ │
    ▼ ▼
    [Active Context Window] [5. session-reflection]
    (RAM: Core/Message Buffer) (Verbal RL / Reflexion)
    │ │
    └────────────────────────┬────────────────────────┘
    ▼
    [7. knowledge-maintenance]
    (ERRAND Value-of-Information)
```

### 1.2 Ma trận tổng quan bảy kỹ năng Memory & Knowledge Engineering

Bảng tổng hợp dưới đây hệ thống hóa vai trò kiến trúc, mức độ ưu tiên, hạ tầng kỹ thuật nền tảng và các mô hình thất bại trọng yếu của 7 kỹ năng Memory & Knowledge Engineering:

| Kỹ năng | Trách nhiệm kiến trúc cốt lõi | Priority | Nền tảng kỹ thuật và paradigm | Mô hình thất bại cần ngăn ngừa |
| --- | --- | --- | --- | --- |
| `knowledge-extraction` | Trích xuất tri thức cấu trúc từ văn bản thô, log hội thoại và trace thực thi API. | P0 | Dual-Level Graph-Vector RAG, LightRAG, ArchRAG, Profiling Functions. | Phân mảnh thực thể (entity fragmentation), mất ranh giới bối cảnh toàn cục. |
| `knowledge-management` | Phân loại, đánh chỉ mục và tổ chức tri thức doanh nghiệp động theo các phân tầng nhận thức. | P0 | Bi-Temporal Knowledge Graphs (Graphiti/Zep), bốn tầng bộ nhớ (Working, Episodic, Semantic, Procedural). | Sai lệch lược đồ (schema drift), nghẽn truy xuất, cứng nhắc về ngữ nghĩa. |
| `knowledge-validation` | Xác minh nguồn gốc tri thức, kiểm soát ranh giới ủy quyền và gắn nhãn vấy bẩn (taint). | P1 | Epistemic Admission Control, Lineage Auditing, AgentKernel Cognition Lattice Taint Propagation. | Rửa quyền nội sinh (Endogenous Authorization Laundering - EAL), tiêm nhiễm tri thức chưa xác minh. |
| `memory-management` | Điều phối phân bổ cửa sổ bối cảnh, thực hiện tráo trang (paging) giữa RAM và Disk. | P0 | Virtual Context Management (MemGPT/Letta), OS-Inspired Paging, Core/Recall/Archival Memory. | Tráo trang bối cảnh liên tục (context thrashing), tráo nhầm dữ liệu quan trọng ra ngoài. |
| `session-reflection` | Rút ra bài học kinh nghiệm bằng ngôn ngữ tự nhiên sau khi hoàn thành hoặc thất bại nhiệm vụ. | P1 | Verbal Reinforcement Learning, Reflexion, Linguistic Feedback Buffers. | Phản hồi ảo giác (feedback hallucination), học quá khớp theo quỹ đạo thất bại đơn lẻ. |
| `memory-consolidation` | Nén chuỗi tương tác thô, loại bỏ trùng lặp và cô đọng thành tri thức quy trình tái sử dụng. | P1 | Skill Crystallization (ExpeL, AWM, Voyager), Progressive Disclosure Packaging. | Mất mát thông tin do nén quá mức, giữ lại nhiễu không cần thiết. |
| `knowledge-maintenance` | Cập nhật tri thức đã suy thoái, invalidation các cạnh thời gian và tái revalidate theo ngân sách. | P1 | Bi-Temporal Invalidation (T × T'), ERRAND Decision-Theoretic Shadow Price Indexing. | Mất mát tính đúng đắn (epistemic decay), phình to bộ nhớ, cập nhật không kiểm soát. |

## 2. Phân Tích Chi Tiết Bộ Ba Kỹ Năng Nền Tảng (P0 Core Pillars)

### 2.1 `knowledge-extraction` (Priority P0 — Trích Xuất Tri Thức Đa Nguồn)

#### Mục tiêu kiến trúc

knowledge-extraction đóng vai trò là ranh giới cảm nhận (perceptual boundary) đầu tiên của hệ thống bộ nhớ Agent. Kỹ năng này chịu trách nhiệm chuyển đổi các luồng hội thoại không cấu trúc, phản hồi API, tệp mã nguồn và nhật ký thực thi công cụ thành các đơn vị tri thức có cấu trúc (Knowledge Units) để nạp vào hệ thống lưu trữ dài hạn.

#### Nền tảng kỹ thuật và giải pháp cốt lõi

Các hệ thống Retrieval-Augmented Generation (RAG) truyền thống phụ thuộc vào việc cắt đoạn văn bản phẳng (flat chunking) và so khớp độ tương đồng Vector. Tuy nhiên, cắt đoạn phẳng làm phá vỡ mối quan hệ phụ thuộc giữa các thực thể và thất bại trong việc bắt giữ tri thức toàn cục (global semantic relationships) nằm rải rác ở nhiều tài liệu khác nhau.

Để khắc phục, knowledge-extraction áp dụng mô hình Dual-Level Graph-Vector RAG (điển hình như kiến trúc LightRAG và ArchRAG):

- Trích xuất Mức Thấp (Low-Level Extraction): Trích xuất các thực thể cụ thể (Entities), mối quan hệ trực tiếp (Relationships), và các thuộc tính chi tiết từ từng đoạn văn bản.
- Trích xuất Mức Cao (High-Level Extraction): Tổng hợp các cộng đồng thực thể (Entity Communities) và các chủ đề bao quát nhằm phản ánh cấu trúc tri thức toàn cục.
- Profiling Functions: Các hàm tự động trích xuất hồ sơ người dùng, sở thích kỹ thuật và các quy tắc đặc thù từ lịch sử tương tác.

#### Tệp mô tả kỹ năng chuẩn (`SKILL.md`)

```yaml
---

name: knowledge-extraction
description: "Trích xuất tri thức cấu trúc từ luồng văn bản không cấu trúc, log hội thoại và trace thực thi bằng mô hình Dual-Level Graph-Vector RAG."
priority: P0
metadata:
  input_types: ["text/plain", "application/json", "text/markdown"]
  output_format: "graph_vector_tuple"

---
```

##### Quy trình trích xuất tri thức đa nguồn

###### 1. Phân Tách Bối Cảnh Và Nhận Diện Thực Thể

1. Quét luồng văn bản đầu vào để xác định ranh giới câu và đoạn hội thoại.
2. Trích xuất tập hợp thực thể $E = \{e_1, e_2, \dots, e_n\}$ và thuộc tính kèm theo.
3. Nhận diện các mối quan hệ nhị phân $R = \{(e_i, r_{ij}, e_j)\}$.

###### 2. Xây Dựng Chỉ Mục Dual-Level

1. **Low-Level Index**: Tạo vector embedding cho từng thực thể $e_i$ và quan hệ $r_{ij}$ để phục vụ truy vấn chính xác.
2. **High-Level Index**: Chạy thuật toán phát hiện cộng đồng (Community Detection) để nhóm các thực thể liên quan thành khái niệm bậc cao.
3. Đóng gói kết quả thành bộ định dạng chuẩn `GraphVectorTuple` trước khi chuyển sang khâu kiểm soát ủy quyền.

### 2.2 `knowledge-management` (Priority P0 — Quản Lý Tri Thức Động Và Phân Tầng)

#### Mục tiêu kiến trúc

Sau khi tri thức được trích xuất, knowledge-management chịu trách nhiệm phân loại, đánh chỉ mục và tổ chức tri thức vào các công cụ lưu trữ chuyên biệt. Dựa trên mô hình tâm lý học nhận thức con người, hệ thống phân định rõ 4 phân tầng bộ nhớ:

1. In-Context Working Memory: Bộ nhớ làm việc tức thì (System prompt, buffer tin nhắn ngắn hạn).
2. Episodic Memory: Bộ nhớ sự kiện lưu trữ chuỗi tương tác kèm mốc thời gian (interaction traces).
3. Semantic Memory: Tri thức thực thể, quy tắc nghiệp vụ và sơ đồ quan hệ dưới dạng Bi-Temporal Knowledge Graph.
4. Procedural Memory: Bộ nhớ quy trình lưu trữ các tệp SKILL.md và chính sách thực thi có thể gọi lại.

```text
+---------------------------------------------------------------------------------+
| AGENT MEMORY ENGINE |
+---------------------------------------------------------------------------------+
| 1. Working Memory | Active LLM Context Window (System Prompt + FIFO Buffer) |
| 2. Episodic Memory | Time-stamped Interaction Traces & Action Logs (BM25/Vector)|
| 3. Semantic Memory | Bi-Temporal Knowledge Graph (Zep/Graphiti: Fact Invalidation)|
| 4. Procedural Memory| Modular SKILL.md Stores (Progressive Disclosure Loading) |
+---------------------------------------------------------------------------------+
```

#### Bi-Temporal Knowledge Graph Substrate

Điểm đột phá của knowledge-management là việc triển khai Đồ thị Tri thức Hai Chiều Thời gian (Bi-Temporal Knowledge Graph) dựa trên các công nghệ như Zep và Graphiti:

- Thời gian Thực tế (Event Time - T): Thời điểm sự kiện thực sự xảy ra trong thế giới thực.
- Thời gian Ghi nhận (Assertion Time - T'): Thời điểm hệ thống Agent phát hiện và ghi nhận sự thật đó vào CSDL.

Cơ chế hai chiều thời gian cho phép Agent thực hiện truy vấn ngược quá khứ (point-in-time state reconstruction) và tự động vô hiệu hóa các cạnh tri thức cũ mà không làm mất vết lịch sử kiểm toán.

### 2.3 `memory-management` (Priority P0 — Quản Lý Vòng Đời Bối Cảnh Ảo Kiểu OS)

#### Mục tiêu kiến trúc

memory-management quản lý cách Agent phân bổ cửa sổ bối cảnh hữu hạn (RAM) so với cơ sở dữ liệu bên ngoài (Secondary Disk). Lấy cảm hứng từ kiến trúc MemGPT và nền tảng Letta, hệ thống coi LLM là CPU, Context Window là RAM, và Vector/KG Databases là Đĩa cứng.

```text
LLM CONTEXT WINDOW (Fast Active RAM)
+-------------------------------------------------------------------------+
| System Prompt & Core Memory Blocks (User State, Persona, Preferences) |
+-------------------------------------------------------------------------+
| Message Buffer (FIFO Sliding Window of Recent Interactions) |
+-------------------------------------------------------------------------+
▲
│ Autonomous Tool Calls
│ (core_memory_append, archival_memory_search)
▼
EXTERNAL STORAGE TIERS (Unlimited Secondary Disk)
+-----------------------------------+ +----------------------------------+
| Recall Memory (Event/Chat Logs) | | Archival Memory (KG / Vector) |
+-----------------------------------+ +----------------------------------+
```

#### Phân trang cửa sổ bối cảnh

- Core Memory Block: Khối bộ nhớ cốt lõi luôn nằm trong bối cảnh, chứa hướng dẫn hệ thống, thông tin người dùng và trạng thái nhân vật.
- Message Buffer: Bộ đệm trượt FIFO chứa các lượt hội thoại gần nhất.
- Recall Memory: CSDL tìm kiếm toàn bộ lịch sử tương tác dạng sự kiện.
- Archival Memory: CSDL vector và đồ thị tri thức có dung lượng không giới hạn.

Agent sử dụng các công cụ tự chỉnh sửa bối cảnh (core_memory_append, core_memory_replace, archival_memory_insert) để chủ động tráo đổi dữ liệu giữa RAM và Đĩa. memory-management ngăn chặn tình trạng Context Thrashing (tráo trang liên tục làm cạn kiệt tài nguyên) và đảm bảo các chỉ dẫn quan trọng không bị tráo ra ngoài đĩa.

## 3. Phân Tích Chi Tiết Bộ Bốn Kỹ Năng Nâng Cao (P1 Evolution & Governance Layers)

### 3.1 `knowledge-validation` (Priority P1 — Xác Minh Tri Thức Và Ranh Giới An Ninh)

#### Rửa Quyền Nội Sinh (Endogenous Authorization Laundering - EAL)

Khi bộ nhớ Agent chuyển từ bộ đệm đơn lẻ sang kiến trúc dùng chung doanh nghiệp, nguy cơ tiêm nhiễm tri thức trở thành rủi ro hàng đầu. Nghiên cứu về EAL (EAL-BENCH) chỉ ra rằng: Agent có thể nạp các đoạn văn bản chứa thông tin chưa xác minh hoặc độc hại do người dùng tải lên. Qua thời gian, các đoạn bối cảnh rải rác này tự tổng hợp thành một đơn vị tri thức mới mang hàm ý về mức ủy quyền cao hơn. Khi được truy xuất trong các phiên làm việc sau, tri thức "đã rửa quyền" này qua mặt các câu lệnh kiểm tra, khiến Agent thực thi các hành động đặc quyền trái phép.

```text
[Untrusted Web / User Input] ──► [Fragmented Memory Writes]
│
▼ (Time & Aggregation)
[Unauthorized Transaction] ◄── [Laundered High-Trust Memory]
```

#### Giải pháp kỹ thuật: AgentKernel Cognition Pillar Và Lattice Taint Propagation

Để giải quyết bài toán này, knowledge-validation tích hợp cơ chế lan truyền vấy bẩn trên lưới bảo mật (lattice-based entry-level taint propagation) từ kiến trúc AgentKernel:

1. Phân đoạn Nguồn gốc (Source Segmentation): Gắn nhãn provenance cho từng đoạn dữ liệu đầu vào.
2. Tính toán Nhãn Bảo mật Tối thiểu: Xác định nhãn vấy bẩn trên đại số lưới (product lattice) cho từng item bộ nhớ dựa trên các nguồn hỗ trợ nó.
3. Phân rã Ranh giới Ủy quyền: Đảm bảo nhãn vấy bẩn của tri thức được kế thừa chính xác, ngăn chặn việc một mảng dữ liệu không tin cậy Masquerade thành sự thật vận hành.

$$
\text{TaintLabel}(\text{MemoryItem}) = \bigsqcup_{s \in \text{SupportingSources}} \text{SecurityLabel}(s)
$$

### 3.2 `session-reflection` (Priority P1 — Trích Xuất Bài Học Qua Verbal RL)

#### Học Tăng Cường Bằng Ngôn Ngữ (Verbal Reinforcement Learning)

Khác với mô hình Học tăng cường (RL) truyền thống đòi hỏi hàng ngàn bước thử nghiệm và tinh chỉnh trọng số mạng neuron (fine-tuning) tốn kém, session-reflection áp dụng cơ chế Verbal RL (điển hình là framework Reflexion).

```text
+------------------+ Feedback +-------------------+
| Environment / | ────────────────►| Evaluator Node |
| Task Execution | | (Scalar/Language) |
+------------------+ +-------------------+
▲ │
│ Actions ▼
+------------------+ +-------------------+
| LLM Actor Agent | | Self-Reflection |
| (Policy Execution| | Module (LLM) |
+------------------+ +-------------------+
▲ │
│ Retrieved Prior Reflections ▼
+---------------------------------------------------------+
| EPISODIC REFLECTION BUFFER (Memory Store) |
+---------------------------------------------------------+
```

#### Chu Trình Của Reflexion

1. Actor Node: Thực thi tác vụ và sinh ra các lệnh/thao tác công cụ.
2. Evaluator Node: Đánh giá kết quả đầu ra dựa trên phản hồi môi trường hoặc tiêu chí đo lường.
3. Self-Reflection Module: Phân tích vết thực thi (trace) và tín hiệu đánh giá để sinh ra một bài học bằng văn bản tự nhiên (verbal reflection), chỉ ra nguyên nhân thất bại và phương hướng khắc phục.
4. Reflection Buffer: Lưu trữ bài học vào bộ nhớ sự kiện. Trong các phiên tiếp theo, Agent truy xuất bài học này vào bối cảnh làm việc như một tri thức phi tham số (non-parametric prior), giúp tăng tỷ lệ vượt qua bài test từ 80% lên 91% mà không tốn chi phí huấn luyện lại mô hình.

### 3.3 `memory-consolidation` (Priority P1 — Cô Đọng Tri Thức Và Tinh Thể Hóa Skill)

#### Từ Traces Thô Đến Tinh Thể Hóa Kỹ Năng (Skill Crystallization)

Việc tích lũy liên tục các log sự kiện thô khiến hệ thống bị suy giảm tốc độ truy xuất và phình to chi phí token. memory-consolidation chịu trách nhiệm tổng hợp các vết tương tác thành công lặp đi lặp lại (như Voyager, ExpeL, Agent Workflow Memory - AWM) và "tinh thể hóa" chúng thành các gói Agent Skill chuẩn hóa (SKILL.md).

```text
Unstructured Episode Logs
==> Consolidation Engine (ExpeL / AWM / Voyager)
==> Standardized SKILL.md Package
==> Lazy Loading via Progressive Disclosure
```

#### Quy Chuẩn Đóng Gói Chuẩn `SKILL.md`

Kỹ năng sau khi cô đọng được lưu trữ theo cấu trúc thư mục tiêu chuẩn với YAML frontmatter:

```yaml
---

name: enterprise_database_migration
description: "Tự động kiểm tra khóa ngoại, chạy schema diff và thực hiện chuyển đổi CSDL doanh nghiệp."
version: 1.0.0
---
```

##### Quy Trình Chuyển Đổi CSDL

###### Các Bước Thực Thi

1. Chạy công cụ kiểm tra cấu trúc đối với schema mục tiêu.
2. So sánh checksum giữa CSDL chính và CSDL phụ.
3. Thực thi script migration nằm trong `scripts/migrate.py`.

Hệ thống Agent Harness sử dụng cơ chế Nạp Phân tầng (Progressive Disclosure): Khi khởi tạo, hệ thống chỉ nạp name và description (~100 tokens/skill). Nội dung chi tiết của SKILL.md chỉ được đọc khi nhiệm vụ yêu cầu kích hoạt kỹ năng đó.

### 3.4 `knowledge-maintenance` (Priority P1 — Bảo Trì Tri Thức Và Định Giá Thông Tin ERRAND)

#### Sự Suy Thoái Tri Thức (Epistemic Decay)

Trong môi trường doanh nghiệp thực tế, các sự thật liên tục thay đổi (quyền sở hữu tài khoản chuyển giao, API cập nhật giao thức, tham số dự án biến động). Bộ nhớ giữ nguyên các thông tin cũ sẽ phục vụ bối cảnh mâu thuẫn cho LLM, gây ra ảo giác và thất bại hành động.

#### Định Giá Thông Tin Theo Quyết Định Luận (ERRAND Framework)

Thay vì liên tục đi kiểm tra lại toàn bộ thông tin trong bộ nhớ (eager revalidation — gây lãng phí tài nguyên và chi phí API), knowledge-maintenance triển khai khung ERRAND (Decision-Theoretic Maintenance):

Hệ thống tính toán Chỉ số Nhắc việc (Errand Index) dựa trên giá trị bóng (shadow price) của sự mơ hồ tri thức. Hành động cập nhật bộ nhớ chỉ được cấp ngân sách thực thi khi Giá trị Thông tin Kỳ vọng (V_I) thu được vượt quá Chi phí Biên của Hành động (Marginal Action Cost):

$$
\text{Điều kiện Revalidate Tri thức: } V_I(\text{Fact Uncertainty}) > \text{Marginal Action Cost}
$$

```text
                           [Tri thức Trong Bộ Nhớ]
                                      │
                         Tính toán Giá trị Thông tin $V_I$
                                      │
                    ┌─────────────────┴─────────────────┐
                    ▼                                   ▼
        $V_I > \text{Action Cost}$          $V_I \le \text{Action Cost}$
                    │                                   │
                    ▼                                   ▼
       [Kích hoạt Revalidation]               [Bỏ qua - Giữ Nguyên]
     (Cập nhật CSDL / Gọi API)               (Tối ưu Chi phí Action)
```

Thực nghiệm chứng minh phương pháp bảo trì theo lý thuyết quyết định ERRAND giúp tăng 10% tỷ lệ hoàn thành tác vụ so với phương pháp revalidate tràn lan, đồng thời giảm hơn 80% số bước hành động không cần thiết.

## 4. Đối Chiếu Các Dự Án Và Framework Thực Nghiệm Đi Đầu

Bảng dưới đây so sánh các hệ thống quản lý bộ nhớ tiêu biểu trên thị trường hiện nay theo các tiêu chí kỹ thuật cốt lõi:

| Platform / Framework | Mô hình kiến trúc | Chiến lược thời gian và bảo trì | Benchmark và tốc độ | Case study sử dụng tối ưu |
| --- | --- | --- | --- | --- |
| Mem0 | Layered Vector Stores + Graph Integrations. | Cập nhật thực thể cơ bản, lưu log hội thoại phẳng. | 49.0% trên LongMemEval; tính linh hoạt cao. | Lớp ứng dụng hội thoại đa framework cần theo dõi sở thích người dùng nhanh. |
| Zep / Graphiti | Bi-Temporal Knowledge Graph (Neo4j / FalkorDB). | Tự động vô hiệu hóa cạnh tri thức trên hai chiều thời gian (T × T'). | 71.2% trên LongMemEval, 94.8% trên DMR; độ trễ truy xuất sub-second. | AI Agent doanh nghiệp trong môi trường biến động, yêu cầu truy vết lịch sử nghiêm ngặt. |
| Letta (MemGPT) | Virtual Context Management (RAM/Disk Paging). | Tự động phân trang và tự sửa bộ nhớ qua tool-calls. | Xử lý phiên làm việc không giới hạn; dễ nghẽn tráo trang nếu tool-call lỗi. | Agent tự vận hành chu kỳ dài cần tự quản lý dung lượng bối cảnh. |
| LightRAG | Dual-Layer Graph & Vector Text Indexing. | Cập nhật đồ thị theo cơ chế cuốn chiếu (incremental updates). | Độ chính xác multi-hop cao; chi phí indexing thấp hơn nhiều so với GraphRAG. | Hệ thống lưu trữ tài liệu quy mô lớn cần trích xuất mối quan hệ đa tầng. |
| ERRAND | Decision-Theoretic Shadow Price Indexing. | Phân bổ ngân sách bảo trì theo chỉ số đơn đỉnh V_I. | Tăng +10% tỷ lệ pass tác vụ; giảm 80% số bước action bảo trì. | Deployed Agents chạy trong môi trường biến động nhanh với ngân sách action hạn chế. |
| AgentKernel (Cognition) | Managed Labeled Memory Data Plane (Lattice Taint). | Lan truyền nhãn vấy bẩn trên lưới sản phẩm, chia sẻ private-by-default. | Khả năng kháng rửa quyền EAL và ngăn ngừa nhiễm độc bộ nhớ tuyệt đối. | Hạ tầng an toàn AI Agent cấp hệ điều hành cho môi trường đa bên (cross-organization). |

## 5. Lộ Trình Triển Khai Và Chuẩn Hóa Sản Xuất (Implementation Roadmap)

### 5.1 Lộ Trình Triển Khai Ba Giai Đoạn

```text
[Giai đoạn 1: Foundation Storage]
├── Đóng gói knowledge-extraction (Dual-Level LightRAG)
├── Triển khai knowledge-management (Bi-Temporal KG - Graphiti/Zep)
└── Cấu hình memory-management (MemGPT Core/Recall/Archival Layout)
│
▼
[Giai đoạn 2: Validation & Reflection Loop]
├── Cài đặt knowledge-validation (AgentKernel Lattice Taint Propagation)
└── Kích hoạt session-reflection (Reflexion Verbal RL Buffer)
│
▼
[Giai đoạn 3: Budgeted Maintenance & Crystallization]
├── Triển khai memory-consolidation (ExpeL / SKILL.md Crystallization)
└── Tích hợp knowledge-maintenance (ERRAND Value-of-Information Indexing)
```

Giai đoạn 1: Hạ Tầng Lưu Trữ & Phân Tầng Bộ Nhớ (Foundation Storage)

- Đóng gói kỹ năng knowledge-extraction sử dụng mô hình Dual-Level Graph-Vector RAG.
- Xây dựng lớp knowledge-management dựa trên Bi-Temporal Knowledge Graph để lưu trữ tri thức ngữ nghĩa và thực thể.
- Cấu hình memory-management phân định rõ Core Memory, Message Buffer, Recall Memory và Archival Memory theo chuẩn MemGPT/Letta.

Giai đoạn 2: Xác Minh An Ninh & Vòng Lặp Trích Xuất Bài Học (Validation & Reflection Loop)

- Tích hợp kỹ năng knowledge-validation với cơ chế lan truyền vấy bẩn (Lattice Taint Propagation) để chống nguy cơ rửa quyền EAL.
- Tích hợp kỹ năng session-reflection cho phép Agent tự rút ra bài học kinh nghiệm (Verbal RL) sau mỗi nhiệm vụ thất bại và lưu vào Episodic Reflection Buffer.

Giai đoạn 3: Bảo Trì Định Giá & Tinh Thể Hóa Kỹ Năng (Budgeted Maintenance & Crystallization)

- Tự động hóa memory-consolidation: Chuyển đổi các vết tương tác lặp lại thành tệp SKILL.md đóng gói theo cơ chế Nạp Phân tầng (Progressive Disclosure).
- Triển khai knowledge-maintenance áp dụng công thức định giá thông tin ERRAND (V_I > \text{Marginal Action Cost}) để tối ưu hóa ngân sách bảo trì bộ nhớ.

### 5.2 Bộ Tiêu Chí Kiểm Tra Chất Lượng (Quality Checklist)

- [ ] Bảo vệ Cửa sổ Bối cảnh: Mức tiêu thụ token tại bước khởi tạo session có nằm dưới 150 tokens/skill nhờ cơ chế Progressive Disclosure không?
- [ ] Kháng Rửa Quyền (EAL Resistance): Mọi item ghi vào bộ nhớ dài hạn có được gắn nhãn Provenance và Taint Label không?
- [ ] Tính Đúng Đắn Hai Chiều Thời Gian: Các truy vấn tri thức quá khứ có tái lập chính xác trạng thái tại điểm thời gian T mà không bị nhiễu bởi các bản cập nhật tại T' không?
- [ ] Hiệu Quả Verbal RL: Các bài học rút ra từ session-reflection có cải thiện tỷ lệ pass tác vụ tương tự mà không cần điều chỉnh trọng số LLM không?
- [ ] Tối Ưu Ngân Sách Bảo Trì: Tỷ lệ bước hành động dành cho việc revalidate tri thức có duy trì ở mức <15\% tổng ngân sách thao tác nhờ chỉ số ERRAND không?
