# LENINN® STUDIO — Website Thương Mại Điện Tử Local Brand Streetwear (JSP / Servlet MVC)

> **Bài Tập Nhóm Công Nghệ Web**  
> **Link Demo Online (24/7):** https://nicopazstore.onrender.com/  
> **GitHub Repository:** https://github.com/phuthinhn2410-cyber/NicoPazStore-

---

## 1. Thành Viên Nhóm & Phân Công
| STT | Họ và Tên | MSSV | Vai Trò | Đóng Góp Chính |
|---|---|---|---|---|
| 1 | **Nguyễn Phú Thịnh** | `102240400` | **Nhóm trưởng** | Kiến trúc MVC, CSDL 7 bảng, JDBC Connection Pool & Cache, `AuthFilter` phân quyền 3 cấp, Transaction đặt/hủy đơn hoàn kho, Deploy Render + Aiven MySQL & kiểm thử |
| 2 | **Lê Phú Quang** | `102240389` | Thành viên | Giao diện Trang chủ (`HomeServlet`), Shop & bộ lọc đa tiêu chí (`ShopServlet`), Chi tiết SP & gallery theo màu (`ProductDetailServlet`), Wishlist AJAX, Đánh giá, SEO & dữ liệu 55 sản phẩm |
| 3 | **Phan Quang Đăng Khoa** | `102240374` | Thành viên | Giỏ hàng & Voucher kiểm tra tồn kho (`CartServlet`), Hồ sơ cá nhân & đổi mật khẩu (`ProfileServlet`), Lịch sử/hủy đơn (`OrderServlet`), Admin Dashboard CRUD SP, xử lý đơn & quản lý tài khoản (`AdminProductServlet`) |

---

## 2. Cấu Trúc Project (Eclipse Dynamic Web Project — MVC)
- `src/controller/`: `AuthFilter`, `HomeServlet`, `ShopServlet`, `ProductDetailServlet`, `CartServlet`, `OrderServlet`, `WishlistServlet`, `ProfileServlet`, `AuthServlet`, `AdminProductServlet`, `SitemapServlet`
- `src/model/bean/`: `User`, `Product`, `CartItem`, `Order`, `OrderDetail`, `Voucher`, `Review`
- `src/model/bo/`: `UserBO`, `ProductBO`
- `src/model/dao/`: `DBConnection` (Connection Pool + hỗ trợ biến môi trường Cloud), `UserDAO`, `ProductDAO`, `OrderDAO`, `VoucherDAO`, `ReviewDAO`, `WishlistDAO`
- `WebContent/`: `index.jsp`, `shop.jsp`, `product-detail.jsp`, `cart.jsp`, `orders.jsp`, `wishlist.jsp`, `profile.jsp`, `login.jsp`, `register.jsp`, `403.jsp`, `admin-products.jsp`, `header.jsp`, `footer.jsp`, `robots.txt`, `WEB-INF/web.xml`, `WEB-INF/lib/mysql-connector-j-8.3.0.jar`
- `database/`:
  - `leninn_store_db.sql`: Script SQL đầy đủ tạo database `noithat_db`, 7 bảng và dữ liệu mẫu (chạy trên XAMPP/MySQL Workbench local).
  - `noithat_db_cloud.sql`: Script SQL dành cho Cloud DB (không chứa `CREATE DATABASE` / `USE`).
- `Dockerfile` & `DEPLOY_GUIDE.md`: Đóng gói Apache Tomcat 9 + JDK 17 để deploy lên Render/Cloud.

---

## 3. Hướng Dẫn Cài Đặt & Chạy Local (Eclipse + Tomcat 9 + XAMPP MySQL)
1. **Import Cơ sở dữ liệu:**
   - Mở XAMPP → Start **MySQL** (mặc định code đang cấu hình fallback `localhost:3307`, hoặc đặt biến môi trường `DB_PORT=3306` nếu MySQL chạy cổng `3306`).
   - Import file `database/leninn_store_db.sql` vào MySQL.
2. **Mở Project trong Eclipse:**
   - Chọn **File → Open Projects from File System...** → chọn thư mục `NoiThatStore_MVC` → **Finish**.
   - Đã có sẵn `WebContent/WEB-INF/lib/mysql-connector-j-8.3.0.jar`.
3. **Chạy Server:**
   - Chuột phải project `NoiThatStore_MVC` → **Run As → Run on Server** → chọn **Apache Tomcat v9.0**.
   - Truy cập: `http://localhost:8080/NoiThatStore_MVC/`

---

## 4. Tài Khoản & Mã Giảm Giá Kiểm Thử
- **Quản trị viên (ADMIN):** `admin` / `123456`
- **Khách hàng (CUSTOMER):** `khach01` / `123456` (hoặc đăng ký tài khoản mới)
- **Mã giảm giá mẫu:** `NOIR10` (giảm 10% tối đa 150k đơn từ 300k), `STREET20` (giảm 20% tối đa 300k đơn từ 800k), `FREESHIP` (giảm 50k đơn từ 200k).
