SET QUOTED_IDENTIFIER ON;
GO

-- Doanh thu từng chi nhánh trong khoảng ngày, để so sánh.
CREATE OR ALTER PROCEDURE sp_DoanhThuHeThong
  @TuNgay DATE,
  @DenNgay DATE
AS
BEGIN
  SELECT C.MaCN, C.TenCN, SUM(CAST(T.SoTien AS DECIMAL(18,0))) AS DoanhThu
  FROM (SELECT MaHD, DonGia AS SoTien FROM ChiTietHD_GDV
        UNION ALL
        SELECT MaHD, SoLuong * DonGia FROM ChiTietHD_SP
        UNION ALL
        SELECT MaHD, -GiamGia FROM HoaDon) T
  JOIN HoaDon H ON H.MaHD = T.MaHD
  JOIN ChiNhanh C ON C.MaCN = H.MaCN
  WHERE CAST(H.NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay
  GROUP BY C.MaCN, C.TenCN
  ORDER BY DoanhThu DESC;
END;
GO
