# Bài tập 2: Quản lý dữ liệu (Volumes) và Dependency giữa các container

## 1. Giải thích cơ chế Healthcheck và `depends_on`

### Vấn đề ban đầu
- `depends_on` dạng danh sách (`- postgres`, `- redis`) chỉ đảm bảo container đã **start** (tiến trình PID 1 vừa được tạo), **không** đợi ứng dụng bên trong sẵn sàng nhận kết nối. Do đó `backend` khởi động quá sớm khi PostgreSQL đang khởi tạo database hoặc Redis chưa bind xong port, dẫn tới crash.
- PostgreSQL lưu dữ liệu tại `/var/lib/postgresql/data` bên trong container. Khi không mount volume, dữ liệu nằm ở writable layer của container và bị xóa sạch khi chạy `docker compose down`.

### Cơ chế Healthcheck đã áp dụng
1. **PostgreSQL (`pg_isready`)**:
   - Lệnh kiểm tra: `pg_isready -U admin -d storex_db`
   - `pg_isready` là công cụ dòng lệnh tích hợp sẵn trong image `postgres`, kiểm tra trực tiếp trạng thái kết nối của PostgreSQL server với đúng user (`admin`) và database (`storex_db`). Nếu DB đang trong giai đoạn khởi tạo hoặc recovery, lệnh trả về exit code khác 0; chỉ khi sẵn sàng nhận truy vấn mới trả về exit code `0` (`healthy`).
2. **Redis (`redis-cli ping`)**:
   - Lệnh kiểm tra: `redis-cli ping`
   - Gửi lệnh `PING` tới Redis server. Khi Redis sẵn sàng phục vụ, nó trả về `PONG` với exit code `0` (`healthy`).
3. **Các tham số Healthcheck**:
   - `interval: 10s`: Chu kỳ giữa các lần kiểm tra sức khỏe.
   - `timeout: 5s`: Thời gian tối đa chờ một lần kiểm tra phản hồi.
   - `retries: 5`: Số lần thử lại liên tiếp thất bại trước khi đánh dấu container là `unhealthy`.
   - `start_period: 10s` / `5s`: Thời gian ân hạn ban đầu để service khởi động trước khi tính lỗi retry.
4. **Điều kiện `condition: service_healthy`**:
   - Service `backend` chỉ bắt đầu khởi chạy sau khi cả `postgres` và `redis` đạt trạng thái `healthy`.

## 2. Cơ chế lưu trữ bền vững với Named Volume

- Khai báo top-level volume `postgres_data` và mount vào `/var/lib/postgresql/data` của container `postgres`.
- Khi chạy `docker compose down` (không kèm cờ `-v`), container bị xóa nhưng volume `postgres_data` vẫn được Docker Engine giữ lại trên host. Khi `docker compose up -d` lại, PostgreSQL mount lại volume cũ nên toàn bộ dữ liệu vẫn còn nguyên vẹn.

## 3. Kiểm thử thực tế

```bash
# 1. Khởi chạy stack và theo dõi thứ tự khởi động
docker compose up -d
docker compose ps

# 2. Thêm dữ liệu mẫu vào PostgreSQL
docker compose exec postgres psql -U admin -d storex_db -c "CREATE TABLE IF NOT EXISTS test_items (id SERIAL PRIMARY KEY, name TEXT); INSERT INTO test_items (name) VALUES ('StoreX Persistence Test');"

# 3. Xóa và dựng lại container (không dùng -v)
docker compose down
docker compose up -d

# 4. Kiểm tra dữ liệu vẫn còn sau khi up lại
docker compose exec postgres psql -U admin -d storex_db -c "SELECT * FROM test_items;"
```
