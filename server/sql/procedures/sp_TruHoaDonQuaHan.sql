SET QUOTED_IDENTIFIER ON;
GO

-- Chạy mỗi đêm: trừ khỏi tổng chi tiêu những hóa đơn vừa ra khỏi cửa sổ 12 tháng.
CREATE OR ALTER PROCEDURE sp_TruHoaDonQuaHan
AS
BEGIN
  DECLARE @DenNgay DATE = DATEADD(MONTH, -12, CAST(GETDATE() AS DATE));
  DECLARE @TuNgay DATE = DATEADD(MONTH, -12, DATEADD(DAY, -1, CAST(GETDATE() AS DATE)));

  UPDATE HV
  SET TongChiTieu12T = HV.TongChiTieu12T - X.SoTien
  FROM HoiVien HV
  JOIN (SELECT H.MaHV, SUM(T.SoTien) AS SoTien
        FROM (SELECT MaHD, DonGia AS SoTien FROM ChiTietHD_GDV
              UNION ALL
              SELECT MaHD, SoLuong * DonGia FROM ChiTietHD_SP
              UNION ALL
              SELECT MaHD, -GiamGia FROM HoaDon) T
        JOIN HoaDon H ON H.MaHD = T.MaHD
        WHERE H.NgayLap >= @TuNgay AND H.NgayLap < @DenNgay
        GROUP BY H.MaHV) X ON X.MaHV = HV.MaHV;

  UPDATE HoiVien
  SET TenHang = (SELECT TOP 1 TenHang FROM HangHoiVien
                 WHERE NguongChiTieu <= HoiVien.TongChiTieu12T
                 ORDER BY NguongChiTieu DESC)
  WHERE MaHV IN (SELECT MaHV FROM HoaDon WHERE NgayLap >= @TuNgay AND NgayLap < @DenNgay);
END;
GO
