SET QUOTED_IDENTIFIER ON;
GO

-- 5 gói có doanh thu cao nhất trong 6 tháng gần đây.
CREATE OR ALTER PROCEDURE sp_GoiDoanhThuCaoNhat
AS
BEGIN
  SELECT TOP 5 G.TenGoi, SUM(CAST(C.DonGia AS DECIMAL(18,0))) AS DoanhThu
  FROM ChiTietHD_GDV C
  JOIN HoaDon H ON H.MaHD = C.MaHD
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE H.NgayLap >= DATEADD(MONTH, -6, GETDATE())
  GROUP BY G.TenGoi
  ORDER BY DoanhThu DESC;
END;
GO
