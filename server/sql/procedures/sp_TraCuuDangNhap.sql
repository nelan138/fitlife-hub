-- Web dùng: tìm tài khoản theo email lúc đăng nhập.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuDangNhap
  @Email VARCHAR(100)
AS
BEGIN
  SET NOCOUNT ON;

  SELECT MaHV AS profileId, HoTen AS name, 'member' AS role, MatKhauHash AS passwordHash
  FROM dbo.HoiVien
  WHERE Email = @Email AND MatKhauHash IS NOT NULL
  UNION ALL
  SELECT MaNV, HoTen,
         CASE ChucVu
           WHEN N'Lễ tân' THEN 'reception'
           WHEN N'HLV' THEN 'trainer'
           WHEN N'Nhân viên bán hàng' THEN 'sales'
           WHEN N'Quản lý chi nhánh' THEN 'manager'
           WHEN N'Ban giám đốc' THEN 'executive'
         END,
         MatKhauHash
  FROM dbo.NhanVien
  WHERE Email = @Email AND MatKhauHash IS NOT NULL;
END;
GO
