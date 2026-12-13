SET QUOTED_IDENTIFIER ON;
GO

-- Số người trong phòng tập theo từng giờ và tỷ lệ so với sức chứa.
CREATE OR ALTER PROCEDURE sp_TyLeLapDay
  @MaCN INT,
  @Ngay DATE
AS
BEGIN
  SELECT K.Gio AS KhungGio,
         COUNT(CI.MaHV) AS SoHoiVien,
         COUNT(CI.MaHV) * 100.0 / C.SucChua AS TyLeLapDay
  FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),
               (12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22),(23)) AS K(Gio)
  JOIN ChiNhanh C ON C.MaCN = @MaCN
  LEFT JOIN CheckIn CI ON CI.MaCN = @MaCN
                      AND CI.ThoiGianVao >= @Ngay AND CI.ThoiGianVao < DATEADD(DAY, 1, @Ngay)
                      AND DATEPART(HOUR, CI.ThoiGianVao) <= K.Gio
                      AND (CI.ThoiGianRa IS NULL OR DATEPART(HOUR, CI.ThoiGianRa) >= K.Gio)
  WHERE K.Gio >= DATEPART(HOUR, C.GioMoCua)
    AND K.Gio < DATEPART(HOUR, C.GioDongCua)
  GROUP BY K.Gio, C.SucChua
  ORDER BY K.Gio;
END;
GO
