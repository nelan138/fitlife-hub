SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_NhapHangDieuChinhTon
  @MaCN INT,
  @MaSP INT,
  @SoLuongThem INT
AS
BEGIN
  IF EXISTS (SELECT 1 FROM TonKho WHERE MaCN = @MaCN AND MaSP = @MaSP)
    UPDATE TonKho
    SET SoLuongTon = SoLuongTon + @SoLuongThem
    WHERE MaCN = @MaCN AND MaSP = @MaSP;
  ELSE
    INSERT INTO TonKho (MaCN, MaSP, SoLuongTon)
    VALUES (@MaCN, @MaSP, @SoLuongThem);
END;
GO
