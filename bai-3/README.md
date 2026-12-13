# Bài tập 3: Tối ưu hóa biến môi trường và Custom Network

## 1. Các cải tiến bảo mật và mạng đã thực hiện

1. **Tách biến nhạy cảm ra file `.env`:**
   - Toàn bộ thông tin nhạy cảm (`DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASS`) được chuyển ra khỏi `docker-compose.yml` và thay bằng cú pháp nội suy biến `${VAR_NAME}`.
   - File `.env` đã được khai báo trong `.gitignore` để không bị push lên Git.
   - File `.env.example` chứa danh sách các biến mẫu cần thiết để đồng đội dễ dàng thiết lập môi trường.
2. **Đóng port Database ra ngoài Host:**
   - Xóa `ports: - "5432:5432"` ở service `postgres`. PostgreSQL chỉ lắng nghe cổng `5432` trong nội bộ Docker network, ngăn chặn truy cập trực tiếp từ máy host hoặc mạng ngoài.
3. **Cô lập mạng bằng Custom Network (`storex-net`):**
   - Khai báo custom bridge network tên `storex-net`.
   - Chỉ `backend` và `postgres` được gắn vào `storex-net`, giúp cô lập khỏi các container khác chạy trên default bridge network của Docker. Đồng thời, các container trong cùng custom network phân giải được tên service `postgres` qua Docker DNS nội bộ.

## 2. Hướng dẫn chạy

```bash
# Tạo file .env từ mẫu (nếu chưa có)
cp .env.example .env

# Khởi chạy hệ thống
docker compose up -d

# Kiểm tra các biến môi trường đã được inject đúng (không chạy trong production log)
docker compose config
```
