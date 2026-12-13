-- Web dùng: cho nhân viên nghỉ việc, đóng công tác và khóa tài khoản.
CREATE OR ALTER PROCEDURE dbo.sp_ChoNhanVienThoiViec @MaNV INT
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @HomNay DATE=CAST(GETDATE() AS date);
  IF NOT EXISTS (SELECT 1 FROM NhanVien WHERE MaNV=@MaNV) THROW 50000, 'Employee not found.', 1;
  IF EXISTS (SELECT 1 FROM LichHenPT WHERE MaNV=@MaNV AND TrangThai=N'Đã đặt')
    THROW 50000, 'Resolve outstanding PT bookings first.', 1;
  IF EXISTS (SELECT 1 FROM CongTac WHERE MaNV=@MaNV AND NgayBatDau>@HomNay)
    THROW 50000, 'Resolve future assignments first.', 1;
  IF EXISTS (SELECT 1 FROM CongTac WHERE MaNV=@MaNV)
  BEGIN
    UPDATE CongTac SET NgayKetThuc=@HomNay WHERE MaNV=@MaNV AND (NgayKetThuc IS NULL OR NgayKetThuc>@HomNay);
    UPDATE NhanVien SET MatKhauHash=NULL WHERE MaNV=@MaNV;
  END
  ELSE DELETE NhanVien WHERE MaNV=@MaNV;
END;
GO
