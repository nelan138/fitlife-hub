SET QUOTED_IDENTIFIER ON;
GO

-- Thanh toán xong một hóa đơn thì cộng điểm, cộng chi tiêu 12 tháng và xét lại hạng.
CREATE OR ALTER PROCEDURE sp_ThanhToan
  @MaHD INT
AS
BEGIN
  DECLARE @MaHV INT, @TongThanhToan INT;

  -- Tổng tiền = các dòng gói + các dòng sản phẩm - giảm giá
  SELECT @MaHV = H.MaHV,
         @TongThanhToan =
             ISNULL((SELECT SUM(DonGia) FROM ChiTietHD_GDV WHERE MaHD = H.MaHD), 0)
           + ISNULL((SELECT SUM(SoLuong * DonGia) FROM ChiTietHD_SP WHERE MaHD = H.MaHD), 0)
           - H.GiamGia
  FROM HoaDon H
  WHERE H.MaHD = @MaHD;

  IF @MaHV IS NULL
    THROW 50000, N'Hóa đơn không tồn tại.', 1;

  IF @TongThanhToan < 0
    THROW 50000, N'Giảm giá vượt tổng tiền.', 1;

  -- Cứ 100.000 đồng được 1 điểm, phần lẻ bỏ đi (chia số nguyên)
  UPDATE HoiVien
  SET DiemLoyalty = DiemLoyalty + @TongThanhToan / 100000,
      TongChiTieu12T = TongChiTieu12T + @TongThanhToan
  WHERE MaHV = @MaHV;

  -- Lấy hạng cao nhất mà tổng chi tiêu đã đạt ngưỡng
  UPDATE HoiVien
  SET TenHang = (SELECT TOP 1 TenHang FROM HangHoiVien
                 WHERE NguongChiTieu <= HoiVien.TongChiTieu12T
                 ORDER BY NguongChiTieu DESC)
  WHERE MaHV = @MaHV;
END;
GO
