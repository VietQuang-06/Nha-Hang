# 🍽️ Restaurant Management System

Hệ thống quản lý nhà hàng HAH được phát triển bằng Java Web (Servlet & JSP), hỗ trợ khách hàng xem thực đơn, đặt bàn trực tuyến và cung cấp trang quản trị để quản lý món ăn, danh mục và thông tin đặt bàn.

## 📖 Giới thiệu

HAH Restaurant là một website quản lý nhà hàng được xây dựng nhằm hỗ trợ quá trình quản lý và phục vụ khách hàng một cách thuận tiện.

Người dùng có thể:

- Xem thông tin nhà hàng.
- Xem thực đơn theo từng danh mục.
- Xem chi tiết món ăn.
- Đặt bàn trực tuyến.
- Liên hệ với nhà hàng.
- Đăng nhập vào hệ thống.

Quản trị viên có thể:

- Quản lý món ăn.
- Quản lý danh mục món ăn.
- Quản lý thông tin đặt bàn.
- Quản lý tài khoản.
- Quản lý dữ liệu của website.

---

## 🚀 Công nghệ sử dụng

### Backend

- Java Servlet
- JSP (JavaServer Pages)
- JDBC
- Apache Tomcat 9

### Frontend

- HTML5
- CSS3
- Bootstrap
- JavaScript
- jQuery

### Database
- Microsoft SQL Server
### IDE
- Netbean
- SQL Server Management Studio (SSMS)
## ✨ Chức năng chính
### 👤 Khách hàng
- Trang chủ giới thiệu nhà hàng
- Xem thực đơn
- Lọc món ăn theo danh mục
- Xem chi tiết món ăn
- Đặt bàn trực tuyến
- Liên hệ nhà hàng
- Đăng nhập
### 🔑 Quản trị viên
- Quản lý món ăn
- Thêm, sửa, xóa món ăn
- Quản lý danh mục
- Quản lý đơn đặt bàn
- Quản lý người dùng
- Thống kê dữ liệu
## 💾 Cơ sở dữ liệu
Hệ thống sử dụng **Microsoft SQL Server** để lưu trữ dữ liệu gồm:
- Users
- Categories
- Foods
- Reservations
- Contacts
- Roles

## ⚙️ Hướng dẫn cài đặt

### 1. Clone project

```bash
git clone https://github.com/VietQuang-06/Nha-Hang.git
```

### 2. Import project

Import project vào:
Netbean
### 3. Tạo Database
- Mở SQL Server.
- Chạy file SQL trong thư mục `database`.
- Tạo database.

### 4. Cấu hình kết nối

Chỉnh sửa thông tin kết nối SQL Server:
```java
String url = "...";
String username = "...";
String password = "...";
```

---
### 5. Deploy
- Apache Tomcat 9
- Run Project
Truy cập:
```
http://localhost:9999/HAH-Restaurant
```

---
 Giao diện
 Trang chủ
- Menu điều hướng
- Danh sách món ăn
- Phân loại theo danh mục
- Xem chi tiết món ăn
- Đặt bàn trực tuyến

 Chức năng sẽ phát triển
- Thanh toán trực tuyến
- Đăng ký tài khoản
- Quên mật khẩu
- Đánh giá món ăn
- Giỏ hàng
- Email xác nhận đặt bàn
- Dashboard thống kê nâng cao
### Dự án được phát triển phục vụ mục đích học tập và nghiên cứu.
