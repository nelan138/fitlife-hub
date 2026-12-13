SET QUOTED_IDENTIFIER ON;
GO

-- Bớt tồn kho khi bán, không cho xuống dưới 0.
CREATE OR ALTER PROCEDURE sp_GiamTonKho
  @MaCN INT,
  @MaSP INT,
  @SoLuong SMALLINT
AS
BEGIN
  UPDATE TonKho
  SET SoLuongTon = SoLuongTon - @SoLuong
  WHERE MaCN = @MaCN
    AND MaSP = @MaSP
    AND SoLuongTon >= @SoLuong;
  IF @@ROWCOUNT = 0
    THROW 50000, N'Kho không đủ hàng.', 1;
END;
GO
