-- Web dùng: tính lại tổng chi tiêu 12 tháng và hạng của mọi hội viên.
CREATE OR ALTER PROCEDURE dbo.sp_CapNhatChiTieuVaHang
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @HomNay DATE = CAST(GETDATE() AS date);
  WITH HoaDonTrongKy AS (
    SELECT h.MaHV, CAST(ISNULL(g.Tong, 0) + ISNULL(s.Tong, 0) - h.GiamGia AS bigint) AS ThanhTien
    FROM dbo.HoaDon h
    OUTER APPLY (SELECT SUM(CAST(d.DonGia AS bigint)) AS Tong FROM dbo.ChiTietHD_GDV d WHERE d.MaHD = h.MaHD) g
    OUTER APPLY (SELECT SUM(CAST(d.SoLuong AS bigint) * d.DonGia) AS Tong FROM dbo.ChiTietHD_SP d WHERE d.MaHD = h.MaHD) s
    WHERE h.NgayLap >= DATEADD(month, -12, @HomNay) AND h.NgayLap < DATEADD(day, 1, @HomNay)
  ), ChiTieu AS (
    SELECT MaHV, SUM(ThanhTien) AS Tong FROM HoaDonTrongKy GROUP BY MaHV
  )
  UPDATE hv SET TongChiTieu12T = ISNULL(ct.Tong, 0), TenHang = hang.TenHang
  FROM dbo.HoiVien hv LEFT JOIN ChiTieu ct ON ct.MaHV = hv.MaHV
  OUTER APPLY (SELECT TOP (1) TenHang FROM dbo.HangHoiVien WHERE NguongChiTieu <= ISNULL(ct.Tong, 0)
               ORDER BY NguongChiTieu DESC) hang
  WHERE hv.TongChiTieu12T <> ISNULL(ct.Tong, 0) OR hv.TenHang <> hang.TenHang
     OR (hv.TenHang IS NULL AND hang.TenHang IS NOT NULL) OR (hv.TenHang IS NOT NULL AND hang.TenHang IS NULL);
  SELECT @@ROWCOUNT AS updated;
END;
GO
