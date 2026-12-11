SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_ThanhToan
  @MaHD INT
AS
BEGIN
  DECLARE @MaHV INT, @TongThanhToan INT;

  SELECT @MaHV = H.MaHV,
         @TongThanhToan =
             ISNULL((SELECT SUM(DonGia) FROM ChiTietHD_GDV WHERE MaHD = H.MaHD), 0)
           + ISNULL((SELECT SUM(SoLuong * DonGia) FROM ChiTietHD_SP WHERE MaHD = H.MaHD), 0)
           - H.GiamGia
  FROM HoaDon H
  WHERE H.MaHD = @MaHD;

  IF @TongThanhToan < 0
    THROW 50000, N'Giảm giá vượt tổng tiền.', 1;

  -- DiemThuong = phần nguyên của TongThanhToan / 100.000
  UPDATE HoiVien
  SET DiemLoyalty = DiemLoyalty + @TongThanhToan / 100000,
      TongChiTieu12T = TongChiTieu12T + @TongThanhToan
  WHERE MaHV = @MaHV;

  UPDATE HoiVien
  SET TenHang = (SELECT TOP 1 TenHang FROM HangHoiVien
                 WHERE NguongChiTieu <= HoiVien.TongChiTieu12T
                 ORDER BY NguongChiTieu DESC)
  WHERE MaHV = @MaHV;
END;
GO
