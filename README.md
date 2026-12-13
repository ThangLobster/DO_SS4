# DevOps Session 4 - Thực hành Docker Compose (StoreX)

Repository chứa lời giải và cấu hình cho 5 bài tập Docker Compose của hệ thống **StoreX**.

## Cấu trúc thư mục

| Bài tập | Thư mục | Nội dung chính |
| :--- | :--- | :--- |
| **Bài 1** `[Khá]` | [`bai-1/`](./bai-1) | Sửa lỗi `Connection refused` bằng DNS nội bộ (`postgres` thay cho `localhost`). |
| **Bài 2** `[Khá]` | [`bai-2/`](./bai-2) | Thêm `healthcheck` (`pg_isready`, `redis-cli ping`), `depends_on` với `condition: service_healthy`, và named volume `postgres_data`. |
| **Bài 3** `[Giỏi]` | [`bai-3/`](./bai-3) | Tách biến nhạy cảm sang `.env` (`.env.example` mẫu + `.gitignore`), đóng port `5432`, cô lập bằng custom network `storex-net`. |
| **Bài 4** `[Giỏi]` | [`bai-4/`](./bai-4) | Reverse Proxy Nginx trỏ đúng DNS nội bộ `user_service:8081` & `product_service:8082`, cấu hình rewrite path và proxy headers. |
| **Bài 5** `[Xuất sắc]` | [`bai-5/`](./bai-5) | Kiến trúc 3 file multi-environment DRY (`docker-compose.yml`, `docker-compose.override.yml`, `docker-compose.prod.yml`) với `3 replicas` và giới hạn `512M` RAM ở Production. |

## Lưu ý khi nộp Git

- File `.gitignore` đã loại trừ `.env` để tránh lộ thông tin nhạy cảm khi đẩy code lên GitHub/GitLab.
- Chỉ file `.env.example` được theo dõi trong Git đối với Bài 3.
