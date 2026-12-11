SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_TruHoaDonQuaHan
AS
BEGIN
  DECLARE @NgayRaKhoi DATE = DATEADD(DAY, -1, DATEADD(MONTH, -12, CAST(GETDATE() AS DATE)));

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
        WHERE CAST(H.NgayLap AS DATE) = @NgayRaKhoi
        GROUP BY H.MaHV) X ON X.MaHV = HV.MaHV;

  UPDATE HoiVien
  SET TenHang = (SELECT TOP 1 TenHang FROM HangHoiVien
                 WHERE NguongChiTieu <= HoiVien.TongChiTieu12T
                 ORDER BY NguongChiTieu DESC)
  WHERE MaHV IN (SELECT MaHV FROM HoaDon WHERE CAST(NgayLap AS DATE) = @NgayRaKhoi);
END;
GO
