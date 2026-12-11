SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_TyLePhanBoHang
AS
BEGIN
  SELECT ISNULL(TenHang, N'Chưa có hạng') AS Hang,
         COUNT(*) AS SoHoiVien,
         COUNT(*) * 100.0 / (SELECT COUNT(*) FROM HoiVien) AS TyLe
  FROM HoiVien
  GROUP BY TenHang
  ORDER BY SoHoiVien DESC;
END;
GO
