SET QUOTED_IDENTIFIER ON;
GO

-- Các giờ còn trống của HLV trong một ngày.
CREATE OR ALTER PROCEDURE sp_XemLichTrongHLV
  @MaNV INT,
  @Ngay DATE
AS
BEGIN
  SELECT K.Gio AS GioTrong
  FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),
               (12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22),(23)) AS K(Gio)
  JOIN CongTac CT ON CT.MaNV = @MaNV
                 AND CT.NgayBatDau <= @Ngay
                 AND (CT.NgayKetThuc IS NULL OR CT.NgayKetThuc >= @Ngay)
  JOIN ChiNhanh C ON C.MaCN = CT.MaCN
  WHERE K.Gio >= DATEPART(HOUR, C.GioMoCua)
    AND K.Gio < DATEPART(HOUR, C.GioDongCua)
    AND NOT EXISTS (SELECT 1 FROM LichHenPT L
                    WHERE L.MaNV = @MaNV
                      AND L.TrangThai <> N'Hủy'
                      AND CAST(L.NgayGioTap AS DATE) = @Ngay
                      AND DATEPART(HOUR, L.NgayGioTap) = K.Gio)
  ORDER BY K.Gio;
END;
GO
