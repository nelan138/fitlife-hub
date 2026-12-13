SET QUOTED_IDENTIFIER ON;
GO

-- Thêm một sản phẩm vào hóa đơn, lấy giá bán lúc bán.
CREATE OR ALTER PROCEDURE sp_ThemSanPhamVaoHoaDon
  @MaHD INT,
  @MaSP INT,
  @SoLuong SMALLINT
AS
BEGIN
  INSERT INTO ChiTietHD_SP (MaHD, MaSP, SoLuong, DonGia)
  SELECT H.MaHD, S.MaSP, @SoLuong, S.GiaBan
  FROM HoaDon H
  JOIN TonKho T ON T.MaCN = H.MaCN
  JOIN SanPham S ON S.MaSP = T.MaSP
  WHERE H.MaHD = @MaHD
    AND H.LoaiHD = N'Sản phẩm'
    AND T.MaSP = @MaSP
    AND T.SoLuongTon >= @SoLuong;
  IF @@ROWCOUNT = 0
    THROW 50000, N'Không thêm được sản phẩm: sai loại hóa đơn hoặc kho không đủ hàng.', 1;
END;
GO
