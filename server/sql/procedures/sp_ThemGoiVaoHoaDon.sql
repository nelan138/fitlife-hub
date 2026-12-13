SET QUOTED_IDENTIFIER ON;
GO

-- Thêm một gói vào hóa đơn, lấy giá gói lúc bán.
CREATE OR ALTER PROCEDURE sp_ThemGoiVaoHoaDon
  @MaHD INT,
  @MaGoi INT,
  @NgayBatDau DATE
AS
BEGIN
  INSERT INTO ChiTietHD_GDV (MaHD, MaGoi, NgayBatDau, DonGia)
  SELECT H.MaHD, G.MaGoi, @NgayBatDau, G.GiaTien
  FROM HoaDon H
  JOIN GoiDichVu G ON G.MaCN = H.MaCN
  WHERE H.MaHD = @MaHD
    AND H.LoaiHD = N'Gói dịch vụ'
    AND G.MaGoi = @MaGoi
    AND @NgayBatDau >= CAST(H.NgayLap AS DATE);
  IF @@ROWCOUNT = 0
    THROW 50000, N'Không thêm được gói: sai loại hóa đơn, gói không thuộc chi nhánh hoặc ngày bắt đầu trước ngày lập.', 1;
END;
GO
