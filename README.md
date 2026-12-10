# 🇯🇵 Japanese LMS (Japanese Learning Management System)

Hệ thống quản lý học tập tiếng Nhật trực tuyến (Release 1) được xây dựng theo kiến trúc **Spring Boot MVC**, hỗ trợ học viên ôn luyện theo các cấp độ JLPT (**N5, N4, N3**), giảng viên quản lý khóa học/bài giảng/bài tập và quản trị viên kiểm soát hệ thống.

---

## 🛠️ Công nghệ sử dụng (Tech Stack)

* **Backend:** Java, Spring Boot MVC, Spring Data JPA, Spring Security, Bean Validation[cite: 1, 2]
* **Frontend:** Thymeleaf, Bootstrap, HTML5/CSS3
* **Database:** Microsoft SQL Server (`japanese_lms`)
* **Security & File Handling:** Mã hóa mật khẩu (Password Hashing), phân quyền theo vai trò (RBAC), chống tấn công CSRF/IDOR, lưu trữ tệp tải lên ngoài thư mục `static` với tên định danh UUID.

---

## 👥 Phân quyền người dùng (Actors)

1. **Student (Học viên):**
   * Đăng ký tài khoản công khai (trạng thái khởi tạo `PENDING`).
   * Sau khi được Admin duyệt (`APPROVED`), có thể tìm kiếm, lọc và đăng ký khóa học (N5, N4, N3)[cite: 1].
   * Truy cập nội dung bài học, tài liệu đính kèm (PDF, MP3, YouTube) của các khóa đã ghi danh[cite: 1].
   * Nộp bài tập (tối đa 1 lần/bài tập) và xem điểm số, nhận xét từ giảng viên[cite: 1].
2. **Instructor (Giảng viên):**
   * Tạo, cập nhật và ngừng kích hoạt (Soft Delete) khóa học do mình phụ trách[cite: 1].
   * Quản lý danh sách bài học và tải lên tài liệu học tập (PDF, MP3, liên kết YouTube)[cite: 1].
   * Giao bài tập, xem danh sách bài nộp, chấm điểm (thang 0–10) và nhập nhận xét[cite: 1].
3. **Administrator (Quản trị viên):**
   * Phê duyệt hoặc từ chối yêu cầu đăng ký tài khoản của Học viên[cite: 1].
   * Tạo mới tài khoản Giảng viên/Quản trị viên và quản lý trạng thái hoạt động (`ACTIVE` / `INACTIVE`) của người dùng[cite: 1].
   * Xem danh sách kết quả đánh giá tổng hợp theo quyền hạn[cite: 1].

---

## 🚀 Các tính năng & Luồng nghiệp vụ chính (Release 1)

Hệ thống bao gồm **5 phân hệ chức năng (21 Use Cases / 23 màn hình dự kiến)**[cite: 1]:

* **MF-01: Quản lý tài khoản & Phân quyền (Account & Access Management)**
  * Đăng ký học viên, đăng nhập/đăng xuất theo phiên, quản lý hồ sơ cá nhân & đổi mật khẩu[cite: 1].
  * Admin duyệt/từ chối tài khoản đăng ký, khóa/mở khóa tài khoản người dùng[cite: 1].
* **MF-02: Quản lý khóa học & Ghi danh (Course & Enrollment Management)**
  * Tìm kiếm khóa học theo từ khóa, lọc theo cấp độ **N5 / N4 / N3**, phân trang và sắp xếp phía server (`Pageable`)[cite: 1].
  * Đăng ký khóa học (chống ghi danh trùng lặp) và quản lý danh sách *Khóa học của tôi*[cite: 1].
  * Áp dụng quy tắc **Soft Delete** (`INACTIVE`) đối với khóa học đã có học viên hoặc bài học[cite: 1].
* **MF-03: Quản lý bài học & Tài liệu học tập (Lesson & Learning Material Management)**
  * Tạo và sắp xếp thứ tự bài học trong từng khóa[cite: 1].
  * Tải lên tài liệu `PDF`, tệp âm thanh `MP3` (kiểm soát quyền tải qua backend) và nhúng video `YouTube`[cite: 1].
* **MF-04: Quản lý bài tập & Nộp bài (Assignment & Submission Management)**
  * Tạo bài tập gắn với khóa học hoặc bài học cụ thể, thiết lập hạn nộp[cite: 1].
  * Học viên nộp bài bằng văn bản hoặc tệp đính kèm (`PDF`, `DOCX`, `PNG`, `MP3` — tối đa 20MB), giới hạn 1 lần nộp duy nhất[cite: 1].
* **MF-05: Chấm điểm & Kết quả học tập (Grading & Learning Results)**
  * Giảng viên chấm điểm (0.0 – 10.0) và phản hồi chi tiết cho từng bài nộp[cite: 1].
  * Học viên theo dõi điểm số đã lưu; Giảng viên và Admin tra cứu bảng kết quả đánh giá[cite: 1].

---

## 🗄️ Thiết kế Cơ sở dữ liệu (Database Schema)

Cơ sở dữ liệu `japanese_lms` trên SQL Server gồm **7 bảng cốt lõi**[cite: 1]:

| Bảng | Mô tả nhiệm vụ |
| :--- | :--- |
| `users` | Lưu trữ thông tin tài khoản, vai trò (`STUDENT`, `INSTRUCTOR`, `ADMIN`), trạng thái duyệt (`PENDING`, `APPROVED`, `REJECTED`)[cite: 1]. |
| `courses` | Quản lý thông tin khóa học tiếng Nhật theo cấp độ (`N5`, `N4`, `N3`) và giảng viên phụ trách[cite: 1]. |
| `enrollments` | Bảng trung gian ghi nhận lượt đăng ký khóa học của học viên (`UNIQUE(student_id, course_id)`)[cite: 1]. |
| `lessons` | Quản lý danh sách và thứ tự bài học thuộc từng khóa học (`UNIQUE(course_id, lesson_order)`)[cite: 1]. |
| `learning_materials` | Lưu trữ đường dẫn nội bộ cho file `PDF`/`MP3` hoặc URL ngoài cho video `YOUTUBE`[cite: 1]. |
| `assignments` | Lưu thông tin bài tập, hướng dẫn và hạn nộp thuộc khóa học (có thể gắn hoặc không gắn với `lesson_id`)[cite: 1]. |
| `submissions` | Lưu bài nộp của học viên (`UNIQUE(assignment_id, student_id)`), điểm số (`0–10`) và nhận xét của giảng viên[cite: 1]. |

---

## ⚙️ Hướng dẫn cài đặt & Chạy dự án

### 1. Yêu cầu môi trường
* **JDK:** 17 trở lên
* **Database:** Microsoft SQL Server
* **IDE:** IntelliJ IDEA / Eclipse / VS Code

### 2. Khởi tạo Database
1. Mở SQL Server Management Studio (SSMS) và tạo database mới tên `japanese_lms`[cite: 1].
2. Chạy script DDL tạo 7 bảng (`users`, `courses`, `enrollments`, `lessons`, `learning_materials`, `assignments`, `submissions`) cùng các ràng buộc `CHECK`, `UNIQUE`, `FOREIGN KEY`[cite: 1].

### 3. Cấu hình ứng dụng
Cập nhật thông tin kết nối SQL Server và thư mục lưu trữ file tải lên trong tệp `src/main/resources/application.properties`:

```properties
spring.datasource.url=jdbc:sqlserver://localhost:1433;databaseName=japanese_lms;encrypt=true;trustServerCertificate=true
spring.datasource.username=sa
spring.datasource.password=your_password

spring.jpa.hibernate.ddl-auto=validate
spring.servlet.multipart.max-file-size=20MB
spring.servlet.multipart.max-request-size=20MB
