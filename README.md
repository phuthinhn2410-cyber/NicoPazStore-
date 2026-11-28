# Website Kinh Doanh Đồ Nội Thất (JSP / Servlet - Mô hình MVC trên Eclipse)

## 1. Cấu trúc chuẩn Dynamic Web Project (Eclipse)
- `src/controller/`: `HomeServlet`, `AuthServlet`, `CartServlet`, `AdminProductServlet`
- `src/model/bean/`: `User`, `Product`, `CartItem`
- `src/model/bo/`: `UserBO`, `ProductBO`
- `src/model/dao/`: `DBConnection`, `UserDAO`, `ProductDAO`, `OrderDAO`
- `WebContent/`: `index.jsp`, `header.jsp`, `login.jsp`, `register.jsp`, `cart.jsp`, `admin-products.jsp`, `WEB-INF/web.xml`
- `database/noithat_db.sql`: File SQL tạo bảng và 8 sản phẩm nội thất mẫu.

## 2. Các bước mở và chạy ngay trên Eclipse
1. **Tạo Database**: Mở XAMPP -> Start **Apache** và **MySQL** -> vào `phpMyAdmin` -> Import file `database/noithat_db.sql` (nếu MySQL của bạn chạy cổng `3307` thì sửa `3306` thành `3307` trong `src/model/dao/DBConnection.java`).
2. **Import Project vào Eclipse**:
   - Giải nén file ZIP.
   - Trong Eclipse chọn **File -> Open Projects from File System...** -> trỏ tới thư mục `NoiThatStore_MVC` -> bấm **Finish**.
3. **Thêm thư viện MySQL Connector**:
   - Copy file `mysql-connector-j-8.x.x.jar` (hoặc `mysql-connector-java-8.x.x.jar`) vào thư mục `WebContent/WEB-INF/lib/`.
4. **Chạy Server**:
   - Chuột phải vào project `NoiThatStore_MVC` -> **Run As -> Run on Server** -> chọn **Apache Tomcat v9.0**.
5. **Tài khoản mẫu**:
   - **Admin** (có nút Quản Lý Sản Phẩm): `admin` / `123456`
   - **Khách hàng**: `khach01` / `123456`
