#!/usr/bin/env bash
set -euo pipefail

echo "Kiểm tra cấu hình Production sau khi merge..."
docker compose -f docker-compose.yml -f docker-compose.prod.yml config > /dev/null

echo "Triển khai StoreX ở môi trường Production (3 replicas backend)..."
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d

echo "Trạng thái các container Production:"
docker compose -f docker-compose.yml -f docker-compose.prod.yml ps
