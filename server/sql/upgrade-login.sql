-- Nâng DB cũ lên bản có đăng nhập: thêm email, mật khẩu và chức vụ ban giám đốc. Script npm run local tự gọi, không cần chạy tay.
ALTER TABLE dbo.HoiVien ADD MatKhauHash VARCHAR(255) NULL;
ALTER TABLE dbo.NhanVien ADD Email VARCHAR(100) NULL, MatKhauHash VARCHAR(255) NULL;

DECLARE @jobCheck SYSNAME;
SELECT @jobCheck = name
FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID(N'dbo.NhanVien')
  AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'dbo.NhanVien'), 'ChucVu', 'ColumnId');

IF @jobCheck IS NULL THROW 50000, 'Staff job constraint missing.', 1;
DECLARE @dropCheck NVARCHAR(300) = N'ALTER TABLE dbo.NhanVien DROP CONSTRAINT ' + QUOTENAME(@jobCheck);
EXEC (@dropCheck);

ALTER TABLE dbo.NhanVien ADD CHECK (ChucVu IN (N'HLV', N'Lễ tân', N'Quản lý chi nhánh', N'Nhân viên bán hàng', N'Ban giám đốc'));
