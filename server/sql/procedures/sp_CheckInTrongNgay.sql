SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_CheckInTrongNgay
  @MaCN INT,
  @Ngay DATE
AS
BEGIN
  SELECT DATEPART(HOUR, C.ThoiGianVao) AS KhungGio,
         C.MaHV, H.HoTen, C.ThoiGianVao, C.ThoiGianRa
  FROM CheckIn C
  JOIN HoiVien H ON H.MaHV = C.MaHV
  WHERE C.MaCN = @MaCN
    AND CAST(C.ThoiGianVao AS DATE) = @Ngay
  ORDER BY KhungGio, C.ThoiGianVao;
END;
GO
