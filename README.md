# LogStreamWebUI

Dự án **LogStreamWebUI** gồm:
- **Backend:** Python + FastAPI, dùng `uv` để quản lý môi trường và chạy server.
- **Frontend:** Vue.js để hiển thị log real-time.

---

## 1. Cài đặt `uv` trên Ubuntu

`uv` là công cụ quản lý môi trường và dependencies Python rất nhanh, thay thế cho `venv` và `pip`.

### Bước 1. Kiểm tra Python
`uv` yêu cầu Python >= 3.8.  
Kiểm tra phiên bản:
```bash
python3 --version
pip3 --version
````

Nếu chưa có hoặc phiên bản quá cũ, cài đặt Python:

```bash
sudo apt update
sudo apt install -y python3 python3-pip python3-venv
```

---

### Bước 2. Cài đặt `uv`

#### Cách 1. Cài nhanh bằng script (khuyến nghị)

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

Sau khi cài xong, thêm vào `PATH` (nếu cần):

```bash
export PATH="$HOME/.cargo/bin:$PATH"
```

#### Cách 2. Cài bằng pipx

```bash
sudo apt install -y pipx
pipx ensurepath
pipx install uv
```

---

### Bước 3. Kiểm tra cài đặt

```bash
uv --version
```

Ví dụ kết quả:

```
uv 0.5.0
```

---

## 2. Chạy Backend (FastAPI)

### Cài dependencies

```bash
cd backend
uv run pip install -r requirements.txt
```

### Chạy server

```bash
chmod +x run.sh
./run.sh
```

Server mặc định chạy tại:
[http://localhost:8000](http://localhost:8000)

---

## 3. Chạy Frontend (Vue.js)

```bash
cd frontend
npm install
npm run dev
```

Frontend mặc định chạy tại:
[http://localhost:5173](http://localhost:5173)

---

## 4. Test log real-time

Mở trình duyệt và truy cập:

* Vue UI: [http://localhost:5173](http://localhost:5173)

Sau đó gửi request test log:

```bash
curl http://localhost:8000/test-log
```

Kết quả log sẽ hiển thị ngay lập tức trên giao diện Vue.

---

## 5. Cấu trúc thư mục

```
LogStreamWebUI/
├── backend/                # FastAPI backend
│   ├── app/
│   │   ├── main.py
│   │   ├── websocket.py
│   │   └── routes/
│   │       └── test_log.py
│   ├── requirements.txt
│   └── run.sh
│
├── frontend/               # Vue.js frontend
│   ├── src/
│   │   └── components/
│   │       └── LogViewer.vue
│   ├── package.json
│   └── vite.config.js
│
└── README.md
```

---

## 6. Nâng cấp hoặc gỡ bỏ `uv`

* **Nâng cấp `uv`:**

  ```bash
  uv self update
  ```

* **Gỡ bỏ `uv` nếu cài bằng pipx:**

  ```bash
  pipx uninstall uv
  ```

* **Gỡ bỏ `uv` nếu cài bằng script:**

  ```bash
  rm -rf ~/.cargo/bin/uv
  ```

---

## 7. Tài liệu tham khảo

* [Astral uv Documentation](https://docs.astral.sh/uv/)
* [FastAPI Documentation](https://fastapi.tiangolo.com/)
* [Vue.js Documentation](https://vuejs.org/)

