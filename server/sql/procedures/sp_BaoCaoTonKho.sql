SET QUOTED_IDENTIFIER ON;
GO

-- Tồn kho của một chi nhánh, món sắp hết lên đầu.
CREATE OR ALTER PROCEDURE sp_BaoCaoTonKho
  @MaCN INT
AS
BEGIN
  SELECT S.MaSP, S.TenSP, S.LoaiSP, T.SoLuongTon
  FROM TonKho T
  JOIN SanPham S ON S.MaSP = T.MaSP
  WHERE T.MaCN = @MaCN
  ORDER BY T.SoLuongTon;
END;
GO
