-- Web dùng: nhân viên đã có tài khoản đăng nhập chưa.
CREATE OR ALTER PROCEDURE dbo.sp_KiemTraTaiKhoanNhanVien @MaNV INT
AS
BEGIN
  SET NOCOUNT ON;
  SELECT MaNV FROM NhanVien WHERE MaNV=@MaNV AND MatKhauHash IS NOT NULL;
END;
GO
