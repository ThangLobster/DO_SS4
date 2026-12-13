# Bài tập 1: Khởi tạo môi trường phát triển cơ bản với Docker Compose

## 1. Nguyên nhân gây ra lỗi `Connection refused`

Trong file `docker-compose.yml` ban đầu, service `backend` cấu hình:

```yaml
SPRING_DATASOURCE_URL=jdbc:postgresql://localhost:5432/storex
```

Dựa trên cơ chế mạng (networking) của Docker Compose:
1. **Cô lập Network Namespace:** Mỗi container do Docker tạo ra có một network namespace riêng biệt, bao gồm loopback interface (`127.0.0.1` / `localhost`) riêng. Khi `backend` gọi `localhost:5432`, kết nối được gửi đến chính container `backend` chứ không phải container `postgres`. Vì không có tiến trình PostgreSQL nào lắng nghe ở cổng `5432` bên trong container `backend`, hệ điều hành trả về lỗi `Connection refused`.
2. **Internal DNS của Docker Compose:** Khi chạy `docker compose up`, Docker Compose tự động tạo một bridge network dùng chung cho toàn bộ các service trong cùng file compose và chạy một DNS server nội bộ. Mỗi service được đăng ký vào DNS này bằng chính **tên service** (`backend`, `postgres`).

## 2. Cách khắc phục

Thay đổi hostname trong `SPRING_DATASOURCE_URL` từ `localhost` thành `postgres` (tên service database trong `docker-compose.yml`), đồng thời sửa lỗi thụt lề (tab thành spaces cho chuẩn YAML) và thêm `depends_on`:

```yaml
- SPRING_DATASOURCE_URL=jdbc:postgresql://postgres:5432/storex
```

## 3. Lệnh chạy và kiểm tra log kết nối

```bash
# Khởi chạy các container ở chế độ nền
docker compose up -d

# Kiểm tra trạng thái container
docker compose ps

# Xem log kết nối của backend
docker compose logs -f backend
```

> Lưu ý: Nếu sử dụng Docker Compose v1, thay `docker compose` bằng `docker-compose`.
