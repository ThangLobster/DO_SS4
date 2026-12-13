# Bài tập 4: Xây dựng hệ thống Reverse Proxy với Nginx

## 1. Phân tích nguyên nhân lỗi `502 Bad Gateway`

Trong cấu hình ban đầu của `nginx.conf`:
```nginx
proxy_pass http://localhost:8081/;
```
1. Mỗi service (`nginx_proxy`, `user_service`, `product_service`) chạy trong một container riêng biệt với network namespace riêng.
2. Bên trong container `nginx_proxy`, `localhost` (127.0.0.1) trỏ về **chính container Nginx**, không phải host hay container `user_service` / `product_service`.
3. Do không có dịch vụ nào lắng nghe tại cổng `8081` hoặc `8082` trong container Nginx, kết nối upstream bị từ chối (`Connection refused`), khiến Nginx trả về HTTP **`502 Bad Gateway`**.

## 2. Sửa cấu hình DNS nội bộ & Rewrite Path

- **DNS nội bộ:** Thay `localhost` bằng tên service khai báo trong `docker-compose.yml`:
  - `http://user_service:8081/`
  - `http://product_service:8082/`
- **Xử lý Rewrite Path:**
  - Khi kết hợp `location /users/` với `proxy_pass http://user_service:8081/;` (có dấu `/` ở cuối URI đích), Nginx sẽ tự động loại bỏ phần prefix `/users/` trước khi chuyển tiếp request:
    - Request `GET http://localhost/users/` → `http://user_service:8081/`
    - Request `GET http://localhost/users/123` → `http://user_service:8081/123`
  - *(Ghi chú: Nếu microservice backend định nghĩa endpoint có sẵn prefix `/users/...` thì bỏ dấu `/` ở cuối `proxy_pass`, tức `proxy_pass http://user_service:8081;`.)*
- **Proxy Headers:** Bổ sung `Host`, `X-Real-IP`, `X-Forwarded-For`, `X-Forwarded-Proto` để backend nhận diện đúng thông tin client gốc.

## 3. Lệnh chạy và kiểm thử

```bash
# Khởi chạy hệ thống
docker compose up -d

# Kiểm tra cú pháp nginx.conf bên trong container
docker compose exec nginx_proxy nginx -t

# Gửi thử request qua Reverse Proxy
curl -i http://localhost/users/
curl -i http://localhost/products/
```
