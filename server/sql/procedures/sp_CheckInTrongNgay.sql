SET QUOTED_IDENTIFIER ON;
GO

-- Ai đã check-in ở một chi nhánh trong một ngày, xếp theo giờ vào.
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
    AND C.ThoiGianVao >= @Ngay AND C.ThoiGianVao < DATEADD(DAY, 1, @Ngay)
  ORDER BY KhungGio, C.ThoiGianVao;
END;
GO
