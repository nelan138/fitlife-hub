# Chạy CSDL FitLife Hub từ đầu trên SQL Server

Thư mục này chứa mọi script SQL của đồ án CSC12002 (Cơ sở dữ liệu nâng cao). README này hướng dẫn dựng CSDL `FitLifeHub` trên máy mới bằng SSMS, nạp dữ liệu hơn 1 triệu dòng, rồi chạy lại phần đánh giá ở chương 4.

- Báo cáo: `https://docs.google.com/document/d/1EMUngPEoE8aCklRSQF4YLBitWPp5O-dKpnp8g3aAtRA/edit?tab=t.0#heading=h.wcoo3lkhgxr5`
- GitHub Project (bảng phân công): `https://github.com/users/LeTrHieu06/projects/4/views/1?visibleFields=%5B%22Title%22%2C%22Assignees%22%2C%22Status%22%2C459827221%2C459827222%2C%22Linked+pull+requests%22%5D`
- Nhóm: 

## Cần có

- SQL Server 2022 trở lên (đã chạy trên 2022 và 2025) và SSMS. Đăng nhập bằng tài khoản có quyền `sysadmin`, ví dụ Windows Authentication.
- PowerShell, chỉ để gộp 58 file thủ tục thành một file.
- Muốn chạy web thì cần thêm Node.js 22.12 trở lên. Phần web ở cuối file.

## Trong thư mục có gì

| File | Việc nó làm |
|---|---|
| `create-tables.sql` | Tạo 14 bảng, khóa, ràng buộc CHECK theo mục 3.3.2 |
| `procedures/` | 58 file, mỗi file một thủ tục (mục 3.3.3 và phần web) |
| `sample-bulk.sql` | Sinh dữ liệu mẫu: 12 chi nhánh, 20.000 hội viên, 80.000 hóa đơn, khoảng 150.000 check-in. Chỉ chạy được một lần, đã có hóa đơn thì tự bỏ qua |
| `checkin-1m.sql` | Đưa bảng `CheckIn` lên khoảng 1.000.000 dòng |
| `check-bulk.sql` | Đếm số dòng và kiểm tra dữ liệu có vi phạm luật nghiệp vụ nào không |
| `sample-accounts.sql` | Tạo 6 tài khoản để đăng nhập web, mỗi vai trò một cái |
| `index-partition.sql` | Các index và partition của mục 3.3.4 |
| `danh-gia-chuong-4.sql` | Toàn bộ phần đo ở chương 4, chạy từng khối |
| `upgrade-login.sql` | `npm run local` (Docker) tự gọi, không chạy tay |
| `cap-nhat.sql` | Chỉ để nâng một DB cũ lên bản mới. Dựng từ đầu thì không cần |

## Dựng CSDL từ đầu

Mọi bước làm trong SSMS. Với mỗi file: File → Open → File, **chọn `FitLifeHub` ở ô danh sách database trên thanh công cụ**, rồi bấm F5. Đây là chỗ dễ sai nhất, xem mục "Lỗi hay gặp" ở dưới.

### Bước 1. Tạo database trống

Mở New Query, chạy:

```sql
USE master;
GO
IF DB_ID(N'FitLifeHub') IS NOT NULL
BEGIN
    ALTER DATABASE FitLifeHub SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE FitLifeHub;
END;
GO
CREATE DATABASE FitLifeHub;
GO
```

Đoạn này xóa hẳn `FitLifeHub` nếu đã có. Cần giữ dữ liệu cũ thì sao lưu trước bằng `BACKUP DATABASE`.

### Bước 2. Tạo 14 bảng

Mở `create-tables.sql`, chọn `FitLifeHub`, F5. Kết quả đúng: *Commands completed successfully*.

### Bước 3. Tạo 58 thủ tục

SSMS mở được một file mỗi lần, nên gộp 58 file lại. Mở PowerShell ở thư mục gốc của repo và chạy (file tạm nằm ngoài repo):

```powershell
Get-Content server\sql\procedures\*.sql -Encoding UTF8 | Set-Content "$env:TEMP\tat-ca-thu-tuc.sql" -Encoding UTF8
```

Trong SSMS mở `%TEMP%\tat-ca-thu-tuc.sql` (gõ `%TEMP%` vào ô đường dẫn của hộp thoại Open), chọn `FitLifeHub`, F5. Có vài cảnh báo *depends on the missing object* thì kệ, vì thủ tục này gọi thủ tục kia chưa kịp tạo. Báo lỗi đỏ mới là có vấn đề.

Kiểm tra:

```sql
USE FitLifeHub;
SELECT COUNT(*) AS SoThuTuc FROM sys.procedures;   -- 58
```

### Bước 4. Sinh dữ liệu mẫu

1. `sample-bulk.sql`: chạy vài phút. Cuối file in số dòng các bảng, mỗi bảng chính trên 70.000 dòng.
2. `checkin-1m.sql`: đưa `CheckIn` lên khoảng 1.000.000 dòng, lâu hơn bước trước. Chạy lại thì gần như không thêm gì.
3. `check-bulk.sql`: cột `KetQua` của bảng kết quả phải **toàn `OK`**. Có dòng `LOI` thì dừng lại, đừng chạy tiếp.
4. `sample-accounts.sql`: in bảng 6 dòng gồm vai trò, mã, họ tên, email.

Số "ngẫu nhiên" tính từ số thứ tự dòng nên máy nào chạy cũng ra dữ liệu giống nhau, chỉ lệch ngày vì dữ liệu tính lùi từ hôm nay.

### Bước 5. Login cho web

Web đăng nhập bằng login `fitlife_app`, chỉ được gọi thủ tục. Tạo login một lần ở cấp server (đổi mật khẩu của bạn vào), rồi cấp quyền trong `FitLifeHub`:

```sql
USE master;
IF SUSER_ID(N'fitlife_app') IS NULL
    CREATE LOGIN fitlife_app WITH PASSWORD = N'<mật khẩu của bạn>', CHECK_POLICY = OFF;
GO
USE FitLifeHub;
CREATE USER fitlife_app FOR LOGIN fitlife_app;
GRANT EXECUTE ON SCHEMA::dbo TO fitlife_app;
GO
```

Login nằm ở cấp server nên vẫn còn khi bạn xóa và tạo lại database. Lần dựng lại sau chỉ cần `CREATE USER` và `GRANT`.

### Bước 6. Index và partition

Chọn một trong hai cách:

- **Không đo chương 4**: chạy `index-partition.sql`. File tạo 4 unique index có lọc (chặn đặt trùng giờ HLV, check-in trùng, email trùng, một HLV hai chi nhánh), các index của mục 3.3.4 và partition theo tháng cho `CheckIn`. Chạy lại không sao.
- **Có đo chương 4**: bỏ qua file này, chạy `danh-gia-chuong-4.sql` ở mục dưới. Khối 5.1 và 5.2 trong file đó tạo lại đúng những thứ này.

Đừng để DB ở trạng thái đã bỏ index. Web sẽ cho đặt trùng giờ HLV nếu thiếu unique index.

## Chạy lại chương 4

Mở `danh-gia-chuong-4.sql`, chọn `FitLifeHub`, bấm Ctrl+M để bật Execution plan. Đi từ trên xuống, mỗi lần **bôi đen một khối** (từ dòng tên khối tới chữ `GO` cuối khối) rồi F5. Đừng F5 cả file. Cả chương mất khoảng 40 phút.

| Khối | Việc | Chụp gì |
|---|---|---|
| 1.0 | Đếm số dòng 5 bảng | Results (mục 4.1) |
| 2.0 và 2.1 | Bỏ index và partition, đưa DB về trạng thái "trước" (bôi cả hai khối) | Results |
| 3.1 | Truy vấn 1, xóa cache | Messages, plan |
| 3.2 | Truy vấn 1, cache nóng. **Chạy 2 lần**, lấy số lần sau | Messages |
| 3.3 | Truy vấn 2, chưa có unique index | Results: 2 dòng trùng giờ |
| 3.4 | Truy vấn 3 | Messages, plan |
| 3.5 | Truy vấn 4, chưa có index lẫn partition | Messages, plan |
| 3.6 | Truy vấn 5 | Messages, plan |
| 4.1, 4.2 | Truy vấn 4 khi chỉ có index | Messages, plan |
| 5.1 rồi 5.2, rồi 5.3 | Tạo unique index, index, partition (mất vài phút), xem lại danh sách | 2 bảng kết quả của 5.3 |
| 6.1 đến 6.6 | Đo lại 5 truy vấn khi đã có index và partition (6.2 chạy 2 lần) | Messages, plan |

Từ Messages lấy logical reads từng bảng, physical reads, CPU time, elapsed time. Từ plan lấy tên toán tử đọc bảng chính và Estimated Subtree Cost. Số đo sẽ lệch ít so với báo cáo vì dữ liệu tính theo ngày hôm nay. Lệch gấp nhiều lần mới đáng nghi.

Hai khối thử đặt lịch trùng (3.3 và 6.3) đều ROLLBACK nên không để lại dữ liệu. **Chạy hết khối 6.6** thì DB về đúng trạng thái của mục 3.3.4 và web dùng tiếp được. Dừng giữa chừng thì chạy `index-partition.sql` để dựng lại.

## Chạy web với DB này

Web (Nuxt) tự nối tới `127.0.0.1:1433`, nên SQL Server cài trên Windows cần:

1. Bật chế độ đăng nhập hỗn hợp (SQL Server and Windows Authentication) trong Server Properties → Security, rồi restart service.
2. Bật TCP/IP ở SQL Server Configuration Manager, đặt cổng cố định 1433 (instance có tên như `MSSQL25` mặc định dùng cổng ngẫu nhiên), restart service.

Rồi ở thư mục gốc của repo:

```powershell
npm ci
$env:FITLIFE_DB_NAME = "FitLifeHub"
$env:FITLIFE_DB_PASSWORD = "<mật khẩu login fitlife_app ở bước 5>"
npm run dev
```

Mở địa chỉ `http://localhost:3000/`. `npm run local` chỉ dành cho Docker và dùng DB riêng `FitLifeHubLocal`, không dính tới DB trong README này.

Tài khoản demo, mật khẩu chung `FitLife@2026` (chỉ dùng trên máy mình):

| Vai trò | Email |
|---|---|
| Hội viên | `member@fitlife.test` |
| Lễ tân | `reception@fitlife.test` |
| Huấn luyện viên | `trainer@fitlife.test` |
| Nhân viên bán hàng | `sales@fitlife.test` |
| Quản lý chi nhánh | `manager@fitlife.test` |
| Ban giám đốc | `executive@fitlife.test` |

Check-in chỉ nhận lượt trong giờ mở cửa của chi nhánh (khoảng 05:00 đến 22:00), nên thử ngoài giờ đó sẽ bị từ chối.

## Lỗi hay gặp

| Triệu chứng | Nguyên nhân và cách xử lý |
|---|---|
| Bảng và thủ tục nằm sai chỗ, `FitLifeHub` trống | Ô database trên thanh công cụ đang là `master`. Xóa nhầm trong `master`, chọn `FitLifeHub` rồi chạy lại. Đừng đoán, kiểm tra bằng `SELECT DB_NAME()` |
| `Invalid object name 'dbo.HoaDon'` | Cùng nguyên nhân: đang đứng ở database khác |
| Lỗi 15023 *User, group, or role 'fitlife_app' already exists* | Vô hại, user đã có. Chạy tiếp `GRANT` |
| Cảnh báo *depends on the missing object* khi tạo thủ tục | Vô hại, xem bước 3 |
| Lỗi `QUOTED_IDENTIFIER` khi tạo index có lọc | Chạy `SET QUOTED_IDENTIFIER ON;` rồi chạy lại. File trong repo đã có sẵn dòng này |
| `sample-bulk.sql` chỉ in "DB đã có hóa đơn, bỏ qua" | Đã sinh dữ liệu rồi. Muốn sinh lại thì làm lại từ bước 1 |
| Sau khi đo chương 4, web cho đặt trùng giờ HLV hoặc check-in hai lần | Index đã bị bỏ ở khối 2.0 và chưa tạo lại. Chạy khối 5.1 và 5.2, hoặc `index-partition.sql` |
| Web báo không kết nối được DB | Chưa bật TCP/IP cổng 1433, chưa bật đăng nhập hỗn hợp, hoặc quên đặt `FITLIFE_DB_NAME` (mặc định web nối `FitLifeHubLocal`) |
| Đăng nhập web báo sai tài khoản | Chưa chạy `sample-accounts.sql`, hoặc chạy trước `sample-bulk.sql` |
