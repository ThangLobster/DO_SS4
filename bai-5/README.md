# Bài tập 5: Thiết kế kiến trúc triển khai Đa môi trường (Multi-environment)

## 1. Kiến trúc 3 file theo nguyên tắc DRY

| File | Vai trò | Nội dung chính |
| :--- | :--- | :--- |
| `docker-compose.yml` | **Base** (dùng chung) | Định nghĩa `backend` (`storex-backend:v4`), `postgres`, `healthcheck`, `volumes`, `networks` và các biến kết nối DB chung. |
| `docker-compose.override.yml` | **Dev / Staging** | `ENV=staging`, `replicas: 1`, ánh xạ port `8080:8080`, port debug `5005:5005` (JDWP), và mở port `5432:5432` của Postgres để debug. |
| `docker-compose.prod.yml` | **Production** | `ENV=prod`, `restart: always`, `deploy.replicas: 3`, giới hạn tài nguyên `cpus: '0.50'` và `memory: 512M` cho `backend`. |

> **Lưu ý thiết kế:** Cấu hình `ports` của `backend` chỉ nằm trong `docker-compose.override.yml` (Staging), không đặt ở `docker-compose.yml` (Base). Lý do là ở Production, `backend` chạy `3 replicas`; nếu bind cứng port `8080:8080` ra host, 3 container sẽ xung đột cổng. Trên Production, `backend` chỉ `expose: 8080` trong mạng nội bộ để Reverse Proxy / Load Balancer (như Nginx) điều phối vào.

## 2. Hướng dẫn deploy cho từng môi trường

### Môi trường Staging / Dev (Local)
Khi không truyền cờ `-f`, Docker Compose tự động gộp `docker-compose.yml` + `docker-compose.override.yml`:

```bash
# Khởi chạy Staging (1 replica + mở port debug 5005)
docker compose up -d

# Kiểm tra cấu hình sau khi merge
docker compose config

# Dừng môi trường Staging
docker compose down
```

### Môi trường Production
Khi truyền cờ `-f` tường minh, Docker Compose **bỏ qua** `docker-compose.override.yml` và chỉ gộp `docker-compose.yml` + `docker-compose.prod.yml`:

```bash
# Kiểm tra cấu hình Production trước khi chạy
docker compose -f docker-compose.yml -f docker-compose.prod.yml config

# Deploy Production (3 replicas backend, restart always, limit 512M RAM)
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Hoặc chạy script có sẵn:
chmod +x deploy-prod.sh
./deploy-prod.sh

# Kiểm tra 3 replicas đang chạy và giới hạn tài nguyên
docker compose -f docker-compose.yml -f docker-compose.prod.yml ps
docker stats --no-stream
```

> **Ghi chú tương thích:** Nếu dùng `docker-compose` v1 cũ (Python CLI), `deploy.resources.limits` và `deploy.replicas` ở chế độ non-swarm cần thêm cờ `--compatibility`:
> `docker-compose --compatibility -f docker-compose.yml -f docker-compose.prod.yml up -d`.
> Với Docker Compose v2 (`docker compose`), các thiết lập này hoạt động trực tiếp.
