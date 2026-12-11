# Hướng Dẫn Đưa Website KENTO® Lên Server & Google Search

Project đã được cấu hình sẵn sàng cho môi trường production (Tomcat 9 + JDK 17 + MySQL + SEO):

- `src/model/dao/DBConnection.java`: Tự động đọc biến môi trường `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS`, `DB_SSL_MODE` (hoặc `DB_URL` / biến mặc định của Railway MySQL `MYSQLHOST`, `MYSQLPORT`, `MYSQLDATABASE`, `MYSQLUSER`, `MYSQLPASSWORD`). Nếu chạy ở máy cá nhân chưa đặt biến môi trường thì mặc định kết nối `localhost:3307/noithat_db`.
- `Dockerfile`: Đóng gói sẵn Apache Tomcat 9 + JDK 17 chạy ở cổng `$PORT` (mặc định `8080`).
- `deploy/ROOT.war`: File `.war` đã biên dịch sẵn để upload trực tiếp lên VPS Tomcat 9.
- `database/noithat_db_cloud.sql`: File SQL dành riêng cho Cloud DB (đã bỏ `CREATE DATABASE` / `USE noithat_db` để import trực tiếp vào `defaultdb` / `railway` không bị lỗi quyền).
- SEO: Đã thêm `meta description`, Open Graph, Schema.org (`ClothingStore` & `Product`), `robots.txt` và `sitemap.xml` (`SitemapServlet`).

---

## Cách 1: Deploy lên Render / Railway / Google Cloud Run (Docker)

1. **Tạo MySQL Database Online:**
   - Dùng **Aiven.io** (gói Free MySQL), **Railway MySQL**, hoặc **Google Cloud SQL**.
   - Import toàn bộ file `database/noithat_db_cloud.sql` vào database mới (hoặc `database/leninn_store_db.sql` nếu muốn tự tạo `noithat_db`).
2. **Đẩy code lên GitHub** rồi tạo Web Service (loại **Docker**) trên Render / Railway / Google Cloud Run.
3. **Cài biến môi trường (Environment Variables)** trên Cloud:
   - `DB_HOST` = host của MySQL online
   - `DB_PORT` = port MySQL (ví dụ `3306` hoặc port Aiven cấp)
   - `DB_NAME` = `noithat_db` (hoặc tên DB bạn tạo)
   - `DB_USER` = username
   - `DB_PASS` = password
   - `DB_SSL_MODE` = `REQUIRED` (nếu nhà cung cấp như Aiven yêu cầu SSL)

---

## Cách 2: Deploy file `ROOT.war` lên VPS Ubuntu (Tomcat 9 + MySQL)

1. Cài OpenJDK 17, Tomcat 9, MySQL Server và Nginx trên VPS Ubuntu.
2. Tạo database và nạp dữ liệu:
   ```bash
   mysql -u root -p -e "CREATE DATABASE noithat_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
   mysql -u root -p noithat_db < database/leninn_store_db.sql
   ```
3. Copy file `deploy/ROOT.war` vào `/var/lib/tomcat9/webapps/ROOT.war` (xóa thư mục `ROOT` cũ nếu có).
4. Cấu hình biến môi trường DB cho Tomcat (`/etc/default/tomcat9` hoặc `setenv.sh`).
5. Dùng **Nginx + Certbot (Let's Encrypt)** trỏ tên miền (ví dụ `kento.vn`) về cổng `8080` để bật HTTPS miễn phí.

---

## Bước cuối: Đưa website lên Google Tìm kiếm

1. Truy cập **https://search.google.com/search-console** và đăng nhập tài khoản Google.
2. Chọn **Thêm thuộc tính** → nhập tên miền của bạn (ví dụ `https://kento.vn`) và xác minh bản ghi DNS `TXT`.
3. Vào mục **Sitemaps** → gửi `https://ten-mien-cua-ban/sitemap.xml`.
4. Sau khi Google thu thập dữ liệu (vài ngày đến 1–2 tuần), tìm từ khóa thương hiệu sẽ hiển thị trang chủ và trang sản phẩm trên Google.
