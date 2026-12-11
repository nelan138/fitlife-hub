CREATE OR ALTER PROCEDURE dbo.sp_EndEmployment @StaffId INT
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @Today DATE=CAST(GETDATE() AS date);
  IF NOT EXISTS (SELECT 1 FROM NhanVien WHERE MaNV=@StaffId) THROW 50000, 'Employee not found.', 1;
  IF EXISTS (SELECT 1 FROM LichHenPT WHERE MaNV=@StaffId AND TrangThai=N'Đã đặt')
    THROW 50000, 'Resolve outstanding PT bookings first.', 1;
  IF EXISTS (SELECT 1 FROM CongTac WHERE MaNV=@StaffId AND NgayBatDau>@Today)
    THROW 50000, 'Resolve future assignments first.', 1;
  IF EXISTS (SELECT 1 FROM CongTac WHERE MaNV=@StaffId)
  BEGIN
    UPDATE CongTac SET NgayKetThuc=@Today WHERE MaNV=@StaffId AND (NgayKetThuc IS NULL OR NgayKetThuc>@Today);
    UPDATE NhanVien SET MatKhauHash=NULL WHERE MaNV=@StaffId;
  END
  ELSE DELETE NhanVien WHERE MaNV=@StaffId;
END;
GO
