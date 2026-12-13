-- Web dùng: hồ sơ của một hội viên.
CREATE OR ALTER PROCEDURE dbo.sp_HoSoHoiVien
  @MaHV INT
AS
BEGIN
  SET NOCOUNT ON;

  SELECT MaHV, HoTen, SDT, CCCD, TenHang, DiemLoyalty, TongChiTieu12T,
         Email, GioiTinh, CONVERT(CHAR(10), NgaySinh, 23) AS NgaySinh,
         CONVERT(CHAR(10), NgayDangKy, 23) AS NgayDangKy,
         CAST(CASE WHEN MatKhauHash IS NULL THEN 0 ELSE 1 END AS BIT) AS CoTaiKhoan
  FROM dbo.HoiVien
  WHERE MaHV = @MaHV;
END;
GO
