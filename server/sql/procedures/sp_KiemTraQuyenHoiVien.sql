SET QUOTED_IDENTIFIER ON;
GO

-- Hội viên có gói nào còn hạn hôm nay không.
CREATE OR ALTER PROCEDURE sp_KiemTraQuyenHoiVien
  @MaHV INT,
  @CoQuyen BIT OUTPUT
AS
BEGIN
  SET @CoQuyen = 0;
  IF EXISTS (SELECT 1
             FROM HoaDon H
             JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
             JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
             WHERE H.MaHV = @MaHV
               AND C.NgayBatDau <= CAST(GETDATE() AS DATE)
               AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) >= CAST(GETDATE() AS DATE))
    SET @CoQuyen = 1;
END;
GO
