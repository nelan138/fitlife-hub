SET QUOTED_IDENTIFIER ON;
GO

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
END;
GO
