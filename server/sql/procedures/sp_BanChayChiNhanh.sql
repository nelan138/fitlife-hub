SET QUOTED_IDENTIFIER ON;
GO

-- 5 gói bán được nhiều nhất ở một chi nhánh trong khoảng ngày.
CREATE OR ALTER PROCEDURE sp_BanChayChiNhanh
  @MaCN INT,
  @TuNgay DATE,
  @DenNgay DATE
AS
BEGIN
  SELECT TOP 5 G.MaGoi, G.TenGoi, COUNT(*) AS SoLuongBan
  FROM HoaDon H
  JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE H.MaCN = @MaCN
    AND CAST(H.NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay
  GROUP BY G.MaGoi, G.TenGoi
  ORDER BY SoLuongBan DESC;

  SELECT TOP 5 S.MaSP, S.TenSP, SUM(D.SoLuong) AS SoLuongBan
  FROM HoaDon H
  JOIN ChiTietHD_SP D ON D.MaHD = H.MaHD
  JOIN SanPham S ON S.MaSP = D.MaSP
  WHERE H.MaCN = @MaCN
    AND CAST(H.NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay
  GROUP BY S.MaSP, S.TenSP
  ORDER BY SoLuongBan DESC;
END;
GO
