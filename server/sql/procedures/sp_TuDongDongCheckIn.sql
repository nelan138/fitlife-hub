SET QUOTED_IDENTIFIER ON;
GO

-- Chạy cuối ngày: lượt nào chưa check-out thì lấy giờ đóng cửa làm giờ ra.
CREATE OR ALTER PROCEDURE sp_TuDongDongCheckIn
AS
BEGIN
  UPDATE K
  SET ThoiGianRa = CAST(CAST(K.ThoiGianVao AS DATE) AS DATETIME) + CAST(C.GioDongCua AS DATETIME)
  FROM CheckIn K
  JOIN ChiNhanh C ON C.MaCN = K.MaCN
  WHERE K.ThoiGianRa IS NULL;
END;
GO
