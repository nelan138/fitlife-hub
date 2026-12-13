SET QUOTED_IDENTIFIER ON;
GO

-- Doanh thu của một chi nhánh trong khoảng ngày.
CREATE OR ALTER PROCEDURE sp_DoanhThuChiNhanh
  @MaCN INT,
  @TuNgay DATE,
  @DenNgay DATE
AS
BEGIN
  -- Dòng chi tiết cộng tiền vào, giảm giá của hóa đơn trừ ra
  SELECT SUM(CAST(T.SoTien AS DECIMAL(18,0))) AS DoanhThu
  FROM (SELECT MaHD, DonGia AS SoTien FROM ChiTietHD_GDV
        UNION ALL
        SELECT MaHD, SoLuong * DonGia FROM ChiTietHD_SP
        UNION ALL
        SELECT MaHD, -GiamGia FROM HoaDon) T
  JOIN HoaDon H ON H.MaHD = T.MaHD
  WHERE H.MaCN = @MaCN
    AND CAST(H.NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay;
END;
GO
