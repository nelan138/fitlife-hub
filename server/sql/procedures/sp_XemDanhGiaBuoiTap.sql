-- Web dùng: điểm hội viên chấm cho các buổi của HLV trong ngày.
CREATE OR ALTER PROCEDURE dbo.sp_XemDanhGiaBuoiTap @MaNV INT, @Ngay DATE
AS
BEGIN
  SET NOCOUNT ON;
  SELECT MaLH, DiemDanhGia FROM dbo.LichHenPT
  WHERE MaNV = @MaNV AND CAST(NgayGioTap AS date) = @Ngay AND DiemDanhGia IS NOT NULL;
END;
GO
