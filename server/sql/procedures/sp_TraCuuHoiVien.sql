SET QUOTED_IDENTIFIER ON;
GO

-- Tìm hội viên theo mã, số điện thoại hoặc CCCD.
CREATE OR ALTER PROCEDURE sp_TraCuuHoiVien
  @MaHV INT = NULL,
  @SDT CHAR(10) = NULL,
  @CCCD CHAR(12) = NULL
AS
BEGIN
  SELECT MaHV, HoTen, SDT, CCCD, TenHang, DiemLoyalty, TongChiTieu12T
  FROM HoiVien
  WHERE MaHV = @MaHV OR SDT = @SDT OR CCCD = @CCCD;
END;
GO
