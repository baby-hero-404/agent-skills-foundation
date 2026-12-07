# Personal AI Video Factory

> Hướng dẫn triển khai và vận hành dài hạn — video ngắn cá nhân, Agent Skills, AI local kết hợp Cloud.

## 1. Kiến trúc và mục tiêu

Phần cứng: ESXi, CPU 14 core, RAM 64 GB, RTX 3060, SSD SATA 2 TB, SSD M.2 500 GB. Mục tiêu sử dụng 3–5 năm, dễ tái triển khai, không phụ thuộc một nhà cung cấp AI.

```mermaid
flowchart TD
 A[May lam viec - SSH / VPN] --> B[Agent Control VM]
 B --> C[AI Compute VM - RTX 3060]
 B --> D[Cloud AI APIs]
 B --> E[Backup doc lap]
 C --> B
```

| Thông số | AI Compute | Agent Control |
|---|---|---|
| OS | Ubuntu Server 24.04 LTS Minimal | Ubuntu Server 24.04 LTS Minimal |
| CPU | 8 vCPU | 4 vCPU |
| RAM | 40 GiB | 16 GiB |
| GPU | PCI Passthrough RTX 3060 | Không |
| RAM reservation | Toàn bộ | Mặc định |
| Firmware | EFI | EFI |
| Network | VMXNET3 | VMXNET3 |
| Storage controller | PVSCSI | PVSCSI |
| CPU/RAM Hot Add | Off | Off |
| IP ví dụ | 192.168.1.101 | 192.168.1.102 |

Giữ 8 GiB RAM cho ESXi và overhead; giảm VM GPU xuống 32 GiB nếu còn VM khác. Ubuntu 24.04 ưu tiên tính trưởng thành; dùng GA kernel 6.8 nếu driver tương thích, tiếp tục nhận bản vá. Standard security maintenance đến 2029; lên kế hoạch nâng cấp LTS trước khi hết hỗ trợ hoặc dùng Ubuntu Pro phù hợp.

### Storage

| Datastore | Mục đích | Ngân sách tham khảo |
|---|---|---:|
| M.2 | ESXi system nếu cài tại đây | 138 GB |
| M.2 | AI OS | 75 GB |
| M.2 | AI scratch | 75 GB |
| M.2 | Agent OS, Docker, DB | 85 GB |
| M.2 | Dự phòng | 127 GB |
| SATA | AI models | 750 GB |
| SATA | Video projects | 750 GB |
| SATA | Dự phòng | 500 GB |

Dung lượng thực tế phụ thuộc phân vùng ESXi, GB/GiB và VMFS overhead. M.2 chưa chắc là NVMe. Tách VMDK OS và data, VMFS6, ext4, thin provisioning không overcommit, giữ 15–20% trống. Không RAID 0, không coi snapshot là backup.

## 2. Kiểm tra ESXi và BIOS

```bash
vmware -vl
esxcli hardware cpu global get
esxcli hardware memory get
esxcli hardware pci list
esxcli storage filesystem list
esxcli storage core device list
```

Bật VT-x/AMD-V, VT-d/IOMMU, Above 4G Decoding nếu hỗ trợ, SMT và Turbo. Giữ C-states, Resizable BAR mặc định trừ khi cần xử lý lỗi. Ưu tiên iGPU làm màn hình host nếu có. ESXi Balanced, không pin CPU hoặc đặt CPU limit tùy tiện. CPU hybrid P/E cần kiểm tra tương thích.

### GPU passthrough

1. Host Client → Manage → Hardware → PCI Devices.
2. Chọn RTX 3060 và PCI functions phụ thuộc nếu cần, bật passthrough.
3. Reboot ESXi; tắt VM GPU rồi Add PCI Device.
4. Reserve all guest memory; bật VM và kiểm tra `lspci`.
5. Kiểm tra GPU sau cả reboot guest và power cycle VM.

RTX 3060 consumer không được đảm bảo tương thích mọi ESXi/mainboard. DirectPath I/O thường không hỗ trợ snapshot, suspend hoặc live vMotion khi gắn PCI device. Backup dữ liệu và cấu hình thay vì dựa vào snapshot.

## 3. Cài Ubuntu trên hai VM

ISO: https://ubuntu.com/download/server — chọn minimized, amd64, ext4/LVM, OpenSSH, không desktop, user `adminops`. Chỉ chọn ổ OS trong installer.

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y open-vm-tools openssh-server ca-certificates curl wget gnupg git jq ripgrep fd-find unzip rsync tmux btop htop sysstat ufw unattended-upgrades python3-venv build-essential restic
sudo timedatectl set-timezone Asia/Ho_Chi_Minh
sudo systemctl enable --now ssh open-vm-tools unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
sudo reboot
```

Kiểm tra: `uname -r`, `hostnamectl`, `free -h`, `lsblk`, `df -h`, `ip -br addr`, `timedatectl`.

### SSH và mạng

DHCP reservation trên router; IP bên dưới chỉ là ví dụ. Trên máy làm việc:

```bash
ssh-keygen -t ed25519
ssh-copy-id adminops@192.168.1.101
ssh-copy-id adminops@192.168.1.102
```

`~/.ssh/config`:

```sshconfig
Host ai-compute
    HostName 192.168.1.101
    User adminops
Host agent-control
    HostName 192.168.1.102
    User adminops
```

Sau khi xác nhận key hoạt động, tạo `/etc/ssh/sshd_config.d/00-hardening.conf`:

```text
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
```

```bash
sudo sshd -t
sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication'
sudo systemctl reload ssh
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 192.168.1.0/24 to any port 22 proto tcp
sudo ufw enable
```

Giữ phiên SSH hiện tại đến khi thử đăng nhập mới thành công. Dùng Tailscale nếu cần remote; không mở port router.

### Mount data

AI: `/srv/ai-data`, `/srv/scratch`; Agent: `/srv/video-data`.

```bash
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS,MODEL
```

**Cảnh báo: mkfs xóa dữ liệu.** Chỉ chạy trên VMDK mới đã xác nhận chính xác; `/dev/sdb` là ví dụ.

```bash
sudo mkfs.ext4 -L ai-data /dev/sdb
sudo mkdir -p /srv/ai-data
sudo blkid /dev/sdb
```

Thêm UUID thật vào `/etc/fstab`:

```fstab
UUID=YOUR-DISK-UUID /srv/ai-data ext4 defaults 0 2
```

```bash
sudo mount -a
findmnt /srv/ai-data
df -h
```

Lặp lại cho các ổ khác. Dùng systemd `RequiresMountsFor` cho dịch vụ phụ thuộc data disk.

## 4. Docker và NVIDIA

Cài Docker trên hai VM mới theo https://docs.docker.com/engine/install/ubuntu/ :

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF2
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF2
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo docker run --rm hello-world
sudo docker compose version
```

Merge vào `/etc/docker/daemon.json`, không ghi đè cấu hình hiện có:

```json
{"log-driver":"local","log-opts":{"max-size":"20m","max-file":"3"},"live-restore":true}
```

```bash
sudo dockerd --validate --config-file=/etc/docker/daemon.json
sudo systemctl restart docker
```

Docker published ports có thể vượt UFW; bind localhost hoặc mạng riêng và kiểm soát firewall. Không cấp Docker socket/group cho Agent.

### NVIDIA (chỉ AI Compute)

```bash
lspci -nn | grep -i nvidia
sudo apt install -y ubuntu-drivers-common
sudo ubuntu-drivers list --gpgpu
sudo ubuntu-drivers install --gpgpu
sudo reboot
```

```bash
nvidia-smi
nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv
```

Nếu không thấy GPU, dừng và xử lý passthrough. Driver phải tương thích CUDA runtime ứng dụng.

```bash
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
curl -fsSL https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
sudo apt update
sudo apt install -y nvidia-container-toolkit
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
sudo docker run --rm --runtime=nvidia --gpus all ubuntu nvidia-smi
```

Không cần CUDA Toolkit đầy đủ trên guest nếu ứng dụng có runtime riêng.

### NVENC smoke test

```bash
sudo apt install -y ffmpeg
ffmpeg -hide_banner -encoders | grep nvenc
ffmpeg -f lavfi -i testsrc2=size=1080x1920:rate=30 -t 10 -c:v h264_nvenc -pix_fmt yuv420p -y test-nvenc.mp4
ffprobe -v error -show_format -show_streams test-nvenc.mp4
```

- [ ] Hai VM ổn định, SSH key hoạt động.
- [ ] Data mount đúng sau reboot.
- [ ] Docker hoạt động trên hai VM.
- [ ] GPU nhận trong guest và container.
- [ ] NVENC encode thành công.
- [ ] GPU hoạt động sau power cycle.

## 5. AI Compute

Ưu tiên SDXL/ComfyUI, Whisper, FFmpeg; TTS tiếng Việt bằng giọng thật hoặc API chính thức. Ollama 7B–8B quantized tùy chọn. Video generation local thử nghiệm sau; Cloud cho model lớn. Giả định RTX 3060 12 GB, cần xác nhận thực tế.

### ComfyUI

```bash
sudo adduser --disabled-password --gecos "" aiworker
sudo install -d -o aiworker -g aiworker /srv/comfyui /srv/ai-data/models/checkpoints /srv/ai-data/models/vae /srv/ai-data/models/loras /srv/ai-data/input /srv/ai-data/output /srv/scratch/cache
sudo -iu aiworker
git clone https://github.com/Comfy-Org/ComfyUI.git /srv/comfyui
cd /srv/comfyui
# Checkout release stable đã chọn trước khi cài dependencies.
git rev-parse HEAD
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
# Chỉ dùng cu130 nếu driver tương thích CUDA 13; nếu không chọn wheel phù hợp.
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu130
pip install -r requirements.txt
python -c 'import torch; print(torch.__version__); print(torch.cuda.is_available()); print(torch.cuda.get_device_name(0))'
```

`/srv/comfyui/extra_model_paths.yaml`:

```yaml
local_models:
  base_path: /srv/ai-data/models
  checkpoints: checkpoints/
  loras: loras/
  vae: vae/
```

Tải model SDXL từ nguồn tin cậy, kiểm tra license và checksum; ưu tiên safetensors. Chạy thử:

```bash
python main.py --listen 127.0.0.1 --port 8188 --input-directory /srv/ai-data/input --output-directory /srv/ai-data/output
```

Từ máy làm việc: `ssh -N -L 8188:127.0.0.1:8188 ai-compute`, mở http://localhost:8188.

Sau khi chạy thử, tạo `/etc/systemd/system/comfyui.service` bằng admin:

```ini
[Unit]
Description=ComfyUI AI Image Server
After=network-online.target
Wants=network-online.target
RequiresMountsFor=/srv/ai-data /srv/scratch
[Service]
Type=simple
User=aiworker
Group=aiworker
WorkingDirectory=/srv/comfyui
Environment=HF_HOME=/srv/scratch/cache/huggingface
ExecStart=/srv/comfyui/.venv/bin/python main.py --listen 127.0.0.1 --port 8188 --input-directory /srv/ai-data/input --output-directory /srv/ai-data/output
Restart=on-failure
RestartSec=10
NoNewPrivileges=true
PrivateTmp=true
[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now comfyui
sudo systemctl status comfyui
journalctl -u comfyui -f
```

API: `POST /prompt`, `GET /history/{prompt_id}`, `GET /queue`, `GET /system_stats`, `POST /upload/image`, `GET /view`, `POST /free`. Export workflow dạng API JSON; Agent chỉ sửa trường được phép. Để Agent VM gọi API localhost cần adapter xác thực hoặc SSH tunnel riêng; không mở ComfyUI công khai.

### Faster Whisper

```bash
mkdir -p ~/whisper-worker && cd ~/whisper-worker
python3 -m venv .venv
source .venv/bin/activate
pip install faster-whisper
```

`transcribe.py`:

```python
import sys
from faster_whisper import WhisperModel
model = WhisperModel('small', device='cpu', compute_type='int8')
segments, info = model.transcribe(sys.argv[1], language='vi', vad_filter=True)
for segment in segments:
    print(f'{segment.start:.2f} {segment.end:.2f} {segment.text}')
```

`python transcribe.py voice.wav`. Nâng cấp xuất SRT/ASS hoặc word timestamps sau. CPU trước để dành VRAM; GPU CTranslate2 cần CUDA/cuDNN tương thích riêng.

### TTS và Ollama

Interface TTS: `tts.generate(text, voice, speed, output_path)`. Ưu tiên giọng thật, API chính thức; Edge TTS chỉ thử nghiệm vì không có cam kết ổn định. Voice cloning chỉ với giọng có quyền sử dụng. Ollama không bắt buộc nếu đã dùng Cloud; chỉ một GPU-heavy job đồng thời.

## 6. Agent Control

Cài Git, uv, mise, Node.js LTS, pnpm, Ruff, Pytest, Taskfile. Không sudo pip, không dùng nhiều runtime manager cùng lúc.

```bash
curl -LsSf https://astral.sh/uv/install.sh -o /tmp/uv-install.sh
less /tmp/uv-install.sh
# Sau khi kiểm tra script:
sh /tmp/uv-install.sh
# Mo lai shell
uv --version
mkdir -p ~/workspace && cd ~/workspace
uv init video-factory
cd video-factory
uv add fastapi pydantic httpx
uv add --dev pytest ruff
uv sync --locked
```

Giữ `uv.lock`, `pnpm-lock.yaml`, `mise.toml` trong Git. Cài Claude Code/Codex theo tài liệu chính thức; Antigravity GUI trên máy làm việc nếu phù hợp. RTK và Headroom chỉ bật sau khi benchmark. MCP khi cần kết nối công cụ. Tách coding agent phát triển hệ thống khỏi runtime sản xuất; kiểm tra quyền sử dụng API/subscription cho automation.

### Remotion

```bash
cd ~/workspace
npx create-video@latest --yes --blank video-renderer
cd video-renderer
npx remotion skills add
```

Kiểm tra lệnh với tài liệu Remotion phiên bản đang dùng. Pin package sau khi khởi tạo. Xây dựng template storytelling, educational, personal-brand; 1080x1920, 30 FPS. Remotion tạo motion graphics và subtitle; FFmpeg xử lý media và encode. Render Remotion vẫn tiêu tốn CPU/RAM.

## 7. n8n và PostgreSQL

Single instance, chưa cần Redis/queue mode. Chỉ cài sau khi công cụ AI chạy độc lập.

```bash
mkdir -p ~/infra/n8n && cd ~/infra/n8n
umask 077
cat > .env <<EOF2
POSTGRES_PASSWORD=$(openssl rand -hex 32)
N8N_ENCRYPTION_KEY=$(openssl rand -hex 32)
N8N_VERSION=REPLACE_WITH_STABLE_VERSION
EOF2
```

Thay placeholder bằng release stable đã chọn. `compose.yaml`:

```yaml
name: video-automation
services:
  postgres:
    image: postgres:17
    restart: unless-stopped
    environment:
      POSTGRES_USER: n8n
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: n8n
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U n8n"]
      interval: 10s
      timeout: 5s
      retries: 5
  n8n:
    image: docker.n8n.io/n8nio/n8n:${N8N_VERSION}
    restart: unless-stopped
    depends_on:
      postgres:
        condition: service_healthy
    ports:
      - "127.0.0.1:5678:5678"
    environment:
      TZ: Asia/Ho_Chi_Minh
      GENERIC_TIMEZONE: Asia/Ho_Chi_Minh
      DB_TYPE: postgresdb
      DB_POSTGRESDB_HOST: postgres
      DB_POSTGRESDB_PORT: 5432
      DB_POSTGRESDB_DATABASE: n8n
      DB_POSTGRESDB_USER: n8n
      DB_POSTGRESDB_PASSWORD: ${POSTGRES_PASSWORD}
      N8N_ENCRYPTION_KEY: ${N8N_ENCRYPTION_KEY}
      N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS: "true"
      N8N_HOST: localhost
      N8N_PORT: 5678
      N8N_PROTOCOL: http
      EXECUTIONS_DATA_PRUNE: "true"
      EXECUTIONS_DATA_MAX_AGE: 168
    volumes:
      - n8n_data:/home/node/.n8n
volumes:
  postgres_data:
  n8n_data:
```

```bash
sudo docker compose config --quiet
sudo docker compose pull
sudo docker compose up -d
sudo docker compose ps
sudo docker compose logs -f n8n
```

`ssh -N -L 5678:127.0.0.1:5678 agent-control` → http://localhost:5678. Không commit `.env`. Backup encryption key, DB và n8n volume. Pin image digest sau kiểm thử.

## 8. Agent Skills ecosystem

Skills First: Agent suy luận; Skills chứa quy trình; script thực hiện tác vụ xác định; n8n/Python điều phối; AI Compute xử lý media. Không để LLM tự viết lại lệnh render mỗi lần.

```text
video-factory/
├── README.md
├── AGENTS.md
├── CLAUDE.md
├── .gitignore
├── .env.example
├── pyproject.toml
├── uv.lock
├── mise.toml
├── Taskfile.yml
├── infra/{ansible,compose,systemd}/
├── skills/
│   ├── topic-research/
│   ├── script-writing/
│   ├── storyboard/
│   ├── visual-generation/
│   ├── voice-production/
│   ├── subtitle-generation/
│   ├── video-rendering/
│   ├── quality-control/
│   └── publish-preparation/
├── services/{ai-worker,comfy-adapter,whisper-adapter,render-worker}/
├── workflows/{n8n,comfyui}/
├── templates/{storytelling,educational,personal-brand}/
├── schemas/{project,storyboard,job}.schema.json
├── tests/{unit,integration,evals}/
└── docs/{architecture,installation,operations,backup,troubleshooting}.md
```

Mỗi skill: `SKILL.md`, `scripts/`, `references/`, `assets/`. Giữ một nguồn Git chuẩn, đồng bộ sang đường dẫn từng Agent hỗ trợ. Review script và dependency của skill bên ngoài. User `agent` không sudo, không Docker socket, không quyền ESXi.

| Skill | Input | Output |
|---|---|---|
| script-writing | Chủ đề | Kịch bản JSON |
| storyboard | Kịch bản | Danh sách cảnh |
| visual-generation | Prompt | Ảnh |
| voice-production | Lời thoại | WAV/MP3 |
| subtitle-generation | Audio | SRT/ASS |
| video-rendering | Media + template | MP4 |
| quality-control | MP4 | QC report |
| publish-preparation | Video duyệt | Caption, hashtag, thumbnail |

## 9. Pipeline sản xuất video

Ý tưởng → kịch bản 30–60 giây → duyệt → storyboard 5–10 cảnh → visuals → audio → captions → render → QC → duyệt cuối → export.

`project.json`:

```json
{
  "schema_version": "1.0",
  "project_id": "short-0001",
  "language": "vi",
  "platform": "youtube-shorts",
  "topic": "3 thoi quen giup lam viec hieu qua",
  "duration_seconds": 45,
  "aspect_ratio": "9:16",
  "resolution": {"width": 1080, "height": 1920},
  "fps": 30,
  "template": "educational-v1",
  "voice": "personal-voice",
  "status": "draft"
}
```

Validate bằng Pydantic/JSON Schema. Dữ liệu gốc trên Agent VM; GPU VM nhận và trả media qua API hoặc SFTP giới hạn quyền.

```text
/srv/video-data/
├── brand/{fonts,logos,colors.json,style-guide.md}
├── library/{music,sound-effects,stock-footage}/
└── projects/short-0001/
    ├── project.json
    ├── research.md
    ├── script.json
    ├── storyboard.json
    ├── assets/{images,footage}/
    ├── audio/narration.wav
    ├── captions/subtitles.srt
    ├── renders/{preview,final}.mp4
    ├── qc-report.json
    ├── publish.json
    └── manifest.json
```

### Video đầu tiên

Chuẩn bị `image.png` và `voice.wav` trên GPU VM:

```bash
ffmpeg -loop 1 -i image.png -i voice.wav \
  -vf "scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,setsar=1" \
  -r 30 -c:v h264_nvenc -pix_fmt yuv420p -c:a aac -b:a 192k \
  -movflags +faststart -shortest output.mp4
```

Sau đó thêm nhiều cảnh, phụ đề, nhạc có quyền sử dụng, Remotion. QC bằng ffprobe và xem video thực tế. GPU-heavy jobs concurrency=1; CPU 1–2 tùy benchmark; retry 2 lần lỗi tạm thời, timeout riêng, job ID duy nhất, idempotency, log lỗi. ComfyUI có queue riêng; cần lock chung nếu thêm Ollama/Whisper GPU. SQLite hoặc PostgreSQL đủ cho một worker.

## 10. Infrastructure as Code

Ansible + Git + Docker Compose; cloud-init khi cần, SOPS/age mã hóa secrets. Roles: common, ssh, docker, nvidia, comfyui, n8n, monitoring, backup.

`inventory/production.yml`:

```yaml
all:
  vars:
    ansible_user: adminops
  children:
    gpu:
      hosts:
        ai-compute:
          ansible_host: 192.168.1.101
    agents:
      hosts:
        agent-control:
          ansible_host: 192.168.1.102
```

```bash
uv tool install ansible
ansible all -i inventory/production.yml -m ping
# Sau khi da viet site.yml va roles:
ansible-playbook -i inventory/production.yml site.yml --check --diff
ansible-playbook -i inventory/production.yml site.yml --ask-become-pass
```

Không tự động format disk hoặc thay đổi passthrough khi chưa xác nhận. Các roles và worker API chưa được viết hoàn chỉnh trong tài liệu này.

## 11. Backup và Disaster Recovery

Backup Skills, source, video projects, DB, credentials mã hóa, template, brand assets, LoRA riêng. Cache/scratch bỏ qua; model tải lại được thì lưu manifest/checksum. Nguyên tắc 3-2-1: 3 bản, 2 thiết bị/loại lưu trữ, 1 bản offsite.

```bash
cd ~/infra/n8n
mkdir -p ~/backups/n8n
umask 077
sudo docker compose exec -T postgres pg_dump -U n8n -d n8n -Fc > ~/backups/n8n/n8n-$(date +%F).dump
ls -lh ~/backups/n8n
```

Backup cả `.env`, compose và volume n8n; tạm dừng n8n để tạo bản sao đồng bộ DB/file. Bảo vệ key độc lập. Ví dụ Restic sau khi đã mount thiết bị backup thật:

```bash
findmnt /mnt/backup
restic -r /mnt/backup/video-factory init
restic -r /mnt/backup/video-factory backup /srv/video-data ~/workspace/video-factory ~/backups/n8n
restic -r /mnt/backup/video-factory snapshots
restic -r /mnt/backup/video-factory check
```

Lệnh ví dụ chưa bao gồm volume và secrets; bổ sung bản sao mã hóa của chúng vào backup thực tế. Không lưu mật khẩu Restic duy nhất trên server. Retention: 7 daily, 4 weekly, 6 monthly, 2 yearly. Thử restore định kỳ.

## 12. Security và monitoring

| Service | Port | Phạm vi |
|---|---:|---|
| SSH | 22 | LAN/VPN |
| ComfyUI | 8188 | Localhost/tunnel |
| n8n | 5678 | Localhost/tunnel |
| PostgreSQL | 5432 | Docker internal |
| Ollama | 11434 | Nội bộ nếu cài |
| Worker API | 8000 | Mạng riêng + xác thực |
| ESXi | 443 | Mạng quản trị |

Không cấp sudo, Docker socket hoặc toàn bộ secrets cho Agent. Giới hạn ngân sách API; duyệt trước xuất bản. Dùng `btop`, `watch -n 2 nvidia-smi`, `iostat -xz 2`, `sudo docker stats`, `df -h`, `esxtop`. Beszel/Uptime Kuma tùy chọn. Kiểm tra khi disk >80%, RAM >85% kéo dài kèm áp lực bộ nhớ, swap tăng liên tục, VRAM OOM, nhiệt độ vượt ngưỡng card, backup quá 24 giờ. GPU 100% khi render là bình thường.

## 13. Roadmap 4 tuần

### Tuần 1 — Infrastructure
- [ ] Kiểm tra ESXi, BIOS, datastore
- [ ] Tạo hai VM Ubuntu
- [ ] SSH, firewall, storage
- [ ] Docker
- [ ] GPU passthrough và NVIDIA driver
- [ ] NVENC smoke test

### Tuần 2 — AI Production
- [ ] ComfyUI
- [ ] Tạo ảnh đầu tiên
- [ ] Faster Whisper
- [ ] Giọng đọc
- [ ] Video FFmpeg đầu tiên
- [ ] Remotion template

### Tuần 3 — Agent Skills
- [ ] Coding agent và runtime
- [ ] Private Git repo
- [ ] Chuẩn hóa Skills
- [ ] JSON schema
- [ ] ComfyUI API
- [ ] Video pipeline
- [ ] QC tự động

### Tuần 4 — Automation & Reliability
- [ ] n8n + PostgreSQL
- [ ] Tích hợp workflow
- [ ] Retry và GPU queue
- [ ] Bước duyệt video
- [ ] Ansible roles
- [ ] Backup
- [ ] Restore thử
- [ ] Tài liệu vận hành

## 14. Vận hành lâu dài

| Tần suất | Việc cần làm |
|---|---|
| Ngày | Backup, job lỗi |
| Tuần | SSD, GPU, RAM, logs |
| Tháng | Review cập nhật dependencies/images |
| Quý | Restore thử, bảo mật, test Skills |
| 6 tháng | Đánh giá model và công nghệ |
| Năm | Sức khỏe phần cứng, kiến trúc |

Update: backup → release notes → thử nghiệm → smoke test → deploy → xác nhận → rollback nếu lỗi. Giữ stable và experimental tách biệt. Không tự động cập nhật toàn bộ custom nodes. Không cần Kubernetes, MinIO, Redis, vector DB hoặc multi-agent framework khi chưa có nhu cầu.

Điện năng tháng = công suất W × giờ/ngày × 30 / 1000. Ví dụ 100 W × 24 giờ = 72 kWh/tháng, với 3.000 đ/kWh giả định là 216.000 đ/tháng, chưa tính thuế/bậc thang/API. Đo tại ổ điện.

Nâng cấp ưu tiên: backup ngoài máy, UPS, NVMe 2 TB, GPU 24 GB nếu thực sự thiếu VRAM. Chưa cần RAM 128 GB hoặc CPU mới.

## 15. Tài liệu chính thức

- Ubuntu: https://ubuntu.com/server/docs/
- Lifecycle: https://ubuntu.com/about/release-cycle
- Broadcom: https://knowledge.broadcom.com/external/article/309986
- Docker: https://docs.docker.com/engine/install/ubuntu/
- NVIDIA: https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html
- PyTorch: https://pytorch.org/get-started/locally/
- ComfyUI: https://docs.comfy.org/ — https://github.com/Comfy-Org/ComfyUI/releases
- Faster Whisper: https://github.com/SYSTRAN/faster-whisper
- Agent Skills: https://agentskills.io/specification
- Claude Code: https://code.claude.com/docs/
- Codex: https://developers.openai.com/codex/
- Remotion: https://www.remotion.dev/docs/
- n8n: https://docs.n8n.io/
- uv: https://docs.astral.sh/uv/
- mise: https://mise.jdx.dev/
- Ansible: https://docs.ansible.com/
- Restic: https://restic.readthedocs.io/

## 16. Phạm vi và quyết định thiết kế

Tài liệu này là bản Markdown biên tập lại từ hướng dẫn trong cuộc trò chuyện, không phải bản sao nguyên văn từng đoạn. Các sơ đồ tương tác được thay bằng Markdown/Mermaid và checklist. Chưa chạy thử lệnh trên PC thực tế; chưa biết model CPU, mainboard, ESXi version, VRAM, dung lượng datastore thực tế. IP, storage budget và RAM là đề xuất. Các placeholder cần thay trước khi chạy. Phiên bản phần mềm cần đối chiếu tài liệu chính thức tại thời điểm cài. Worker API, Ansible roles, workflow n8n và Skills hoàn chỉnh là các phần cần xây dựng tiếp.

**Thứ tự ưu tiên:** ESXi → Ubuntu → GPU → FFmpeg → ComfyUI → Remotion → Agent Skills → n8n → Backup (thiết lập backup dữ liệu quan trọng ngay từ đầu).
