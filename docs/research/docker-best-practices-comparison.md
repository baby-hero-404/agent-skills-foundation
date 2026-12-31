# So sánh và nghiên cứu `docker-best-practices`: Dockerfile, `.dockerignore` và Docker Compose

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 2 (Layer 2: Shared Capabilities), mục 4 (thứ tự Adopt → Adapt → Build), mục 5 (Research & Review Requirements) và mục 6 (#9 Secure by Design, #16 Least Privilege, #17 Automation First). |
| Ngày đọc | 2026-12-31 |
| Độ sâu | `deep dive` (phục vụ rà soát và hoàn thiện skill [docker-best-practices](../../packs/engineering/docker-best-practices/SKILL.md)) |
| Nguồn đã đọc | 13 tệp/trang (8 nguồn gốc độc lập: `affaan-m/ecc`, `docker/skills`, `github/awesome-copilot`, `bagelhole/devops-security-agent-skills`, `briiirussell/cybersecurity-skills`, `OWASP/CheatSheetSeries`, `hadolint/hadolint`, `aquasecurity/trivy`). Các repo còn lại trong `sources.md` và `local-skills.sh` được rà chỉ mục và không có skill Docker. |
| Độ tin cậy | **Medium**, vì đã đọc trực tiếp mã nguồn các skill và OWASP Cheat Sheet, nhưng chưa chạy thực nghiệm `hadolint`/`trivy`/`docker build --check` trên máy cục bộ và chỉ đọc tóm tắt tìm kiếm cho CIS Docker Benchmark và Docker Docs thay vì toàn văn gốc. |
| Trạng thái | **Chờ duyệt** |

> Các repo ngoài [sources.md](../../skills/skill-discovery/references/sources.md) (`docker/skills`, `github/awesome-copilot`, `bagelhole/devops-security-agent-skills`, `briiirussell/cybersecurity-skills`) chỉ dùng mức **Reference only** (không sao chép văn bản, không Adopt). Toàn bộ bản clone tạm đã được xóa bằng `skills/skill-discovery/scripts/remove-clones.sh` sau khi đọc.

---

## Tóm tắt

- **Không có skill cục bộ hoặc trong 5 repo đã duyệt** đáp ứng trọn vẹn nhu cầu bảo mật `Dockerfile`, `.dockerignore` và Docker Compose gọn dưới 500 dòng, trung lập công cụ, có kiểm tra tĩnh offline và đủ điểm dừng an toàn B9. Quyết định **Build** mới ([docker-best-practices](../../packs/engineering/docker-best-practices/SKILL.md) `0.1.0`) là hợp lý.
- **Phát hiện quan trọng từ báo cáo:** nghiên cứu sâu từ **OWASP Docker Security Cheat Sheet** (commit `beadfc30561e`, 2026-12-26) và **4 repo tham khảo ngoài danh sách duyệt** đã phát hiện **7 khoảng trống/điểm cần sửa thật** trong bản `0.1.0` hiện tại — quan trọng nhất là: (1) cảnh báo mount `/var/run/docker.sock:ro` **không** làm Docker API trở thành read-only, (2) ngoại lệ `DF008` khi dùng BuildKit `--mount=type=cache,target=/var/lib/apt`, (3) `COPY --link --chown` bắt buộc dùng UID:GID số, (4) pattern healthcheck sidecar cho `distroless`/`scratch`, và (5) phân biệt rạch ròi giữa phát hiện bảo mật đã xác nhận và *hardening notes*.
- Nếu người duy trì duyệt, các mục này nên được cập nhật vào bản **`0.2.0`** của `docker-best-practices` (đề xuất ở mục 6).

---

## 1. Phạm vi và câu hỏi con

1. Các skill Docker hiện có trong repo và trong 5 nguồn đã duyệt (`sources.md`) có đủ để Adopt/Extend không?
2. Các skill Docker/bảo mật nổi bật trên `skills.sh` (ngoài danh sách duyệt) tổ chức quy tắc, cảnh báo phá hủy và script xác minh ra sao?
3. Các tiêu chuẩn và tài liệu chính thức (OWASP Docker Security Cheat Sheet, Docker Docs/BuildKit, CIS Docker Benchmark) nêu những quy tắc cốt lõi hoặc bẫy kỹ thuật nào mà bản `0.1.0` còn thiếu?
4. Các công cụ ngoài tùy chọn (`hadolint`, `trivy`, `docker build --check`, `docker compose config --quiet`) đang ở phiên bản/cờ nào và có rủi ro rò rỉ bí mật hay mạng gì?
5. Cần cập nhật gì ở `docker-best-practices` `0.1.0` và `scripts/check-docker.sh`?

---

## 2. Nguồn đã duyệt ([sources.md](../../skills/skill-discovery/references/sources.md))

Kiểm tra 46 skill cục bộ qua `skills/skill-discovery/scripts/local-skills.sh`: không có skill Docker nào.

Năm repository đã duyệt đã được clone nông và rà soát qua `repo-skills.sh`:
- `anthropics/skills` @ `719bc4d77075`: không có skill Docker.
- `Fission-AI/OpenSpec` @ `44db134422e9`: không có skill Docker.
- `obra/superpowers` @ `522986dabe61`: không có skill Docker.
- `vercel-labs/agent-skills` @ `18e8440f8e9e`: không có skill Docker.
- `affaan-m/ecc` @ `e6e43109fa6c` (MIT, `LICENSE` gốc): có 3 ứng viên liên quan:

| Skill | Commit | License | Số tệp đã đọc | Điểm mạnh | Hạn chế khiến không chọn |
| --- | --- | --- | --- | --- | --- |
| `docker-patterns` | `e6e43109fa6c` | MIT | 1/1 (`SKILL.md`, 559 dòng) | Bao phủ cơ bản Compose dev, non-root, `no-new-privileges`, `read_only`, `cap_drop`, custom networks, `.dockerignore`, và isolation contract | Vượt ngưỡng 500 dòng (A3); dòng 255–480 gắn chặt với harness `docker/plugin-setup/compose.yaml`, `ECC_TMPFS_SIZE`, `codex login` (vi phạm B1/B2); thiếu `metadata.version`, kiểm tra tĩnh, B9 stop rules, BuildKit `--mount=type=secret`, `docker.sock`, `privileged`, `seccomp`/`apparmor` |
| `deployment-patterns` | `e6e43109fa6c` | MIT | 1/1 (`SKILL.md`, 428 dòng) | Ví dụ multi-stage Dockerfile cho Node, Go, Python và danh sách good/bad ngắn | Phạm vi quá rộng (CI/CD, rolling/blue-green/canary, K8s); không có Compose hardening, không có kiểm tra tĩnh |
| `platform-factory` | `e6e43109fa6c` | MIT | Chỉ frontmatter + 30 dòng đầu | Build OCI deterministic và SBOM qua CLI `pf` | Phụ thuộc binary `pf` riêng, không phải hướng dẫn `Dockerfile`/Compose tổng quát |

---

## 3. Các ứng viên tham khảo ngoài danh sách duyệt (`skills.sh`, *Reference only*)

Truy vấn `skills.sh` với 5 từ khóa (`dockerfile`, `docker compose`, `docker security`, `container security`, `docker`; mỗi truy vấn trả 100 kết quả). Đọc trực tiếp 4 repo nổi bật để rút kinh nghiệm kỹ thuật (**không Adopt**, chỉ *Reference only*):

| Skill & Repository | Commit | License | Tệp đã đọc | Điểm nổi bật đáng học hỏi | Giới hạn / lý do không dùng trực tiếp |
| --- | --- | --- | --- | --- | --- |
| `docker-build-strategies` (`docker/skills`) | `80c327c9d230` | Apache-2.0 (`LICENSE` gốc) | `SKILL.md` (166 dòng) | Rất chặt về BuildKit: `RUN --mount=type=bind` cho manifest, `RUN --mount=type=cache` với `sharing=locked` cho `apt`/`apk`, `COPY --link` (lưu ý `--chown` phải dùng UID:GID số), `RUN --mount=type=secret` (`required=true|false`, cấm `echo "$(cat ...)"`), `RUN --mount=type=ssh` (cảnh báo `StrictHostKeyChecking=no` và `ssh-keyscan` không ghim key), `LABEL org.opencontainers.image.source` | `scripts/verify-build.sh` chạy thẳng `docker build` (không phù hợp chế độ mặc định chỉ kiểm tĩnh); tách thành nhiều skill thay vì một skill Docker tổng hợp |
| `docker-compose-patterns` (`docker/skills`) | `80c327c9d230` | Apache-2.0 (`LICENSE` gốc) | `SKILL.md` (171 dòng) | Chuẩn tên `compose.yaml` (bỏ legacy `docker-compose.yml`); **healthcheck sidecar** cho ảnh `distroless`/`scratch` (`network_mode: "service:api"`, limit 32M); `develop.watch` (`sync`/`rebuild`/`sync+restart`); cảnh báo `docker compose config` thường lộ credential (chỉ dùng `--quiet`, lưu ý warning vẫn có thể chứa chi tiết nhạy cảm); phân biệt rõ `down` vs `down -v` vs volume `external: true` | Không tập trung bảo mật runtime sâu (`cap_drop`, `no-new-privileges`, `read_only`, `seccomp`, loopback port bind); không có kiểm tra tĩnh |
| `docker-destructive-guardrails` (`docker/skills`) | `80c327c9d230` | Apache-2.0 (`LICENSE` gốc) | `SKILL.md` (76 dòng) | Tách rõ rủi ro từng lệnh phá hủy Docker CLI (`system prune` vs `-a` vs `--volumes` chỉ xóa anonymous volume; `volume prune -a` mới đụng named volume; `docker stop` có thể hoàn tác nhưng mất state RAM) | Ngoài phạm vi authoring/audit Dockerfile & Compose (chỉ là policy guard lệnh CLI phá hủy) |
| `multi-stage-dockerfile` (`github/awesome-copilot`) | `a76e5d427864` | MIT (`LICENSE` gốc) | `SKILL.md` (46 dòng) | Ngắn gọn, đúng trọng tâm multi-stage: `dependencies → build → test → runtime`, `COPY --chown` | Rất cơ bản; không có frontmatter `metadata`, không có BuildKit secrets, `.dockerignore` chi tiết, Compose, hay script kiểm tra |
| `container-hardening` (`bagelhole/devops-security-agent-skills`) | `0365f57a079b` | MIT (`LICENSE` gốc) | `SKILL.md` (102 dòng) | Checklist ngắn gọn Dockerfile + `docker run` + K8s + Trivy | Ví dụ dùng tag cũ (`alpine:3.18`, `debian11`) và `:latest` trong lệnh `docker run`/`trivy image`; trộn K8s |
| `docker-compose` (`bagelhole/devops-security-agent-skills`) | `0365f57a079b` | MIT (`LICENSE` gốc) | 120/458 dòng đầu | Tổng quan cú pháp build, env, ports, volumes | Ví dụ cơ bản còn dùng `version: '3.8'` và mật khẩu plaintext `postgres:secret` trực tiếp trong YAML |
| `container-audit` (`briiirussell/cybersecurity-skills`) | `b19875422c13` | MIT (`LICENSE` gốc) | 250/281 dòng đầu | Rất sâu về tư duy audit: phân biệt **`confirmed` finding** với **`needs_validation`**, **`rejected`** và **`hardening notes`**; cảnh báo CVE kernel phải vá ở **host**, không phải rebuild image; cảnh báo `mptcp`/network namespace và xác minh CVE theo vendor distro thay vì chỉ NVD | Thiên về Kubernetes/cluster + pipeline JS (`validate-findings.mjs`, `to-sarif.mjs`); quá nặng cho nhu cầu authoring & Compose |

---

## 4. Đối chiếu tiêu chuẩn và công cụ chính thức

### 4.1. OWASP Docker Security Cheat Sheet
- **Nguồn gốc đã đọc toàn văn:** `https://raw.githubusercontent.com/OWASP/CheatSheetSeries/master/cheatsheets/Docker_Security_Cheat_Sheet.md` (commit `beadfc30561ed2bfe583387a2d3928d66fd02490`, `2026-12-26`).
- **Điểm quan trọng phát hiện thêm:**
  - **Rule #0 (Host & rebuilding):** phần mềm trong image chỉ được vá khi rebuild & redeploy (trích NIST SP 800-190 §3.1.1); kernel CVE phải vá trên host.
  - **Rule #1 (`docker.sock`):** trích nguyên văn ý chính — *"Mounting the socket read-only does not make the Docker API read-only: a process that can connect to the socket can still send requests that modify containers or the host."* Bản `0.1.0` của ta mới khuyên socket proxy nhưng **chưa** ghi rõ cảnh báo `:ro` không bảo vệ được Docker API.
  - **Rule #5a (Firewall bypass):** Docker tự chèn rule `iptables`/`nftables` vượt qua rule `DENY` của UFW; bind `127.0.0.1:PORT:PORT` là biện pháp chính trên single-host Compose. Ngoài ra, trên **Docker Swarm** routing mesh không hỗ trợ bind port theo 1 IP host (tham chiếu `moby/moby#26696`).
  - **Rule #13 (Supply chain):** SBOM (CycloneDX), image signing (Notary/Sigstore), trusted registry, continuous vulnerability matching.
  - **VM-based isolation:** ghi nhận Podman (daemonless, rootless) và Kata Containers / Docker Sandboxes cho workload không tin cậy hoặc multi-tenant, nhưng vẫn không thay thế các control least-privilege bên trong VM.

### 4.2. Công cụ kiểm tra ngoài (cờ và phiên bản)
- **`hadolint`:** bản phát hành mới nhất kiểm tra qua GitHub API là **`v2.20.0`** (`2026-12-31T01:23:15Z`, `https://github.com/hadolint/hadolint/releases/tag/v2.20.0`). Các mã luật `DL3006`, `DL3007`, `DL3008`, `DL3018`, `DL3020`, `DL3025`, `DL4006` trong `references/external-tools.md` khớp đúng mô tả từ tìm kiếm tài liệu chính thức/ArtifactHub.
- **`trivy`:** bản phát hành mới nhất kiểm tra qua GitHub API là **`v0.77.0`** (`2026-12-01T10:54:41Z`, `https://github.com/aquasecurity/trivy/releases/tag/v0.77.0`). Cặp cờ `trivy config --offline-scan --skip-check-update` đúng mục đích air-gapped/offline theo tài liệu Trivy (qua kết quả tìm kiếm).
- **`docker build --check`:** có từ Buildx v0.15+, bắt các cảnh báo như `JSONArgsRecommended` và `InvalidDefaultArgInFrom` mà không thực thi bước build (qua kết quả tìm kiếm tài liệu Docker Docs).
- **CIS Docker Benchmark (v1.6/v1.7):** nhấn mạnh Section 4 (Container Images & Build File: non-root, minimal image, no secrets, `COPY` thay `ADD`, `HEALTHCHECK`, ký ảnh/OCI signing thay thế dần DCT) và Section 5 (Runtime: no `--privileged`, `--cap-drop=ALL`, `--read-only`, `pids-limit`, AppArmor/SELinux, không mount `docker.sock`). *Ghi chú:* các điểm này được tổng hợp qua kết quả tìm kiếm (chưa mở toàn văn PDF gốc của CIS), nên gắn nhãn **chưa đối chiếu số mục gốc**.

---

## 5. Phản chứng và giới hạn (Evidence against and limits)

- **Không phải mọi rule đều nên coi là lỗ hổng nghiêm trọng như nhau:** theo `container-audit`, thiếu `HEALTHCHECK` hay dùng tag cụ thể chưa kèm `@sha256:` là *hardening note* (phòng thủ chiều sâu), khác với `ENV` chứa secret thật, `privileged: true` hay mount `docker.sock` (rủi ro cao trực tiếp).
- **BuildKit cache mount xung đột với kiểm tra `DF008` hiện tại:** trong `docker-build-strategies`, cách chuẩn mới với BuildKit là `RUN --mount=type=cache,target=/var/cache/apt,sharing=locked --mount=type=cache,target=/var/lib/apt,sharing=locked apt-get update && apt-get install ...` (không cần `rm -rf /var/lib/apt/lists/*` vì cache nằm ngoài layer ảnh). Hiện `scripts/check-docker.sh` dòng `DF008` sẽ **báo sai (false positive)** cho pattern hợp lệ này!
- **Tác dụng phụ của `read_only: true` và `noexec`:** ảnh bên thứ ba hoặc tool ghi cache/file tạm sẽ lỗi nếu không khai báo đủ `tmpfs` (và `tmpfs` không có `noexec` khi thực thi file tạm được biên dịch).
- **Giới hạn của `check-docker.sh`:** chỉ phân tích tĩnh văn bản bằng `bash`/`awk` — không thay thế YAML parser chuẩn, không kiểm tra nội dung thực tế trong image layer/SBOM, không kiểm tra CVE runtime hay cấu hình host kernel.
- **Một số phần của báo cáo chưa đọc toàn văn gốc:** CIS Docker Benchmark PDF gốc (chỉ qua tìm kiếm), toàn bộ `references/` con trong `docker/skills` và `briiirussell/cybersecurity-skills`, cũng như dòng 121–458 của `bagelhole/devops-security-agent-skills/devops/containers/docker-compose/SKILL.md` và dòng 251–281 của `container-audit/SKILL.md`.

---

## 6. Đề xuất cập nhật `docker-best-practices` lên `0.2.0` (chờ duyệt)

| Tệp | Thay đổi đề xuất | Nguồn căn cứ |
| --- | --- | --- |
| `scripts/check-docker.sh` + test | Cho phép `RUN --mount=type=cache` nhắm tới `/var/lib/apt` không bị báo sai `DF008` (thiếu `rm -rf /var/lib/apt/lists/*`); bổ sung kiểm tra `chmod 4755` / SUID nếu phù hợp; giữ nguyên offline, không dependency mới. | `docker/skills` (`docker-build-strategies`) + `briiirussell/cybersecurity-skills` (`container-audit`) |
| `references/compose-hardening.md` | (1) Ghi rõ cảnh báo **`/var/run/docker.sock:ro` không làm Docker API read-only**; (2) Giải thích rõ Docker vượt qua UFW/iptables và ngoại lệ Swarm routing mesh; (3) Thêm pattern **healthcheck sidecar** cho ảnh `distroless`/`scratch`; (4) Ghi tên chuẩn `compose.yaml`, `develop.watch`, và phân biệt rõ `down` vs `down -v` vs volume `external: true`. | OWASP Rule #1 & #5a + `docker/skills` (`docker-compose-patterns`, `docker-destructive-guardrails`) |
| `references/dockerfile-hardening.md` | (1) Bổ sung `COPY --link` phải dùng `--chown=<uid>:<gid>` dạng số; (2) Bổ sung BuildKit `--mount=type=bind` cho manifest và `--mount=type=cache` (`sharing=locked`); (3) Bổ sung cảnh báo `echo "$(cat /run/secrets/...)"` và `StrictHostKeyChecking=no`/`ssh-keyscan`; (4) Bổ sung OCI label `org.opencontainers.image.source`, SBOM/signing, và lưu ý **kernel CVE vá trên host, không phải rebuild image**. | OWASP Rule #0 & #13 + `docker/skills` (`docker-build-strategies`) + `container-audit` |
| `references/external-tools.md` | Ghi nhận phiên bản tham chiếu (`hadolint v2.20.0`, `trivy v0.77.0`, Buildx `v0.15+` cho `--check`), lưu ý cảnh báo/lỗi của `docker compose config --quiet` vẫn có thể chứa chi tiết nhạy cảm, và nhắc kiểm chứng cờ khi phiên bản trên máy khác. | GitHub Releases + Docker Docs + `docker-compose-patterns` |
| `SKILL.md` | Tách rõ **Confirmed issues** vs **Hardening notes** trong mẫu Output (không thổi phồng `HEALTHCHECK` hay tag-without-digest thành rủi ro ngang `privileged: true`/`docker.sock`/secret leak); cập nhật `metadata.version` lên `"0.2.0"` và đồng bộ `packs/engineering/README.md`. | `container-audit` + chuẩn repo |

---

## 7. Khoảng trống (Gaps)

1. Chưa kiểm tra trực tiếp `docker build --check`, `hadolint v2.20.0` và `trivy v0.77.0` trên môi trường runtime của dự án.
2. Chưa đọc toàn văn PDF chính thức của CIS Docker Benchmark v1.6/v1.7 (mới qua tóm tắt tìm kiếm) — không gắn số mục cụ thể vào tài liệu khi chưa kiểm chứng bản gốc.
3. Chưa đọc `references/` phụ của `docker/skills` (`references/layer-caching.md`, `references/multi-stage-builds.md`, `references/docker-cli-destructive-commands.md`) và `briiirussell/cybersecurity-skills` (`references/runtime-exposure.md`, `references/vendor-severity.md`).
4. Chưa chạy đánh giá mô hình (`skill-evaluator`) cho `docker-best-practices` `0.1.0` trên 4 ca trong `evals/cases/engineering/docker-best-practices/cases.md`.

---

## 8. Nguồn tham khảo

1. `OWASP/CheatSheetSeries`, `cheatsheets/Docker_Security_Cheat_Sheet.md` @ `beadfc30561ed2bfe583387a2d3928d66fd02490` (`2026-12-26`): toàn văn Rule #0–#13, Podman, VM isolation.
2. `affaan-m/ecc` @ `e6e43109fa6c` (MIT, *approved*): `skills/docker-patterns/SKILL.md`, `skills/deployment-patterns/SKILL.md`, `skills/platform-factory/SKILL.md` (frontmatter).
3. `docker/skills` @ `80c327c9d230` (Apache-2.0, *Reference only*): `docker-build-strategies`, `docker-compose-patterns`, `docker-destructive-guardrails`.
4. `github/awesome-copilot` @ `a76e5d427864` (MIT, *Reference only*): `skills/multi-stage-dockerfile/SKILL.md`.
5. `bagelhole/devops-security-agent-skills` @ `0365f57a079b` (MIT, *Reference only*): `security/hardening/container-hardening/SKILL.md`, `devops/containers/docker-compose/SKILL.md` (120 dòng đầu).
6. `briiirussell/cybersecurity-skills` @ `b19875422c13` (MIT, *Reference only*): `skills/container-audit/SKILL.md` (250 dòng đầu).
7. `hadolint/hadolint` release `v2.20.0` (`2026-12-31`): https://github.com/hadolint/hadolint/releases/tag/v2.20.0
8. `aquasecurity/trivy` release `v0.77.0` (`2026-12-01`): https://github.com/aquasecurity/trivy/releases/tag/v0.77.0
9. Các kết quả tìm kiếm web cho Docker Docs (`docker build --check`, BuildKit secrets), `hadolint` rules (`DL3006`–`DL4006`), `trivy config --offline-scan --skip-check-update`, và CIS Docker Benchmark v1.6/v1.7 (xem giới hạn ở mục 5 và mục 7).

**Đã xem trong kết quả tìm kiếm, chưa mở trực tiếp toàn văn:** `josiahsiegel/claude-plugin-marketplace/docker-security-guide`, `buruviqis88/agent-skills-kit/docker`, `buruviqis88/agent-skills-kit/docker-compose`, `manutej/luxor-claude-marketplace/docker-compose-orchestration`, `alirezarezvani/claude-skills/docker-development`, PDF gốc CIS Docker Benchmark.
