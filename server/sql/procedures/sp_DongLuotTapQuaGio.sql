-- Web dùng: đóng các lượt quên check-out của một chi nhánh khi đã qua giờ đóng cửa.
CREATE OR ALTER PROCEDURE dbo.sp_DongLuotTapQuaGio @MaCN INT
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @HienTai DATETIME2(0) = SYSDATETIME();
  UPDATE k SET ThoiGianRa = t.GioRa
  FROM dbo.CheckIn k JOIN dbo.ChiNhanh c ON c.MaCN = k.MaCN
  CROSS APPLY (SELECT DATEADD(second, DATEDIFF(second, CAST('00:00' AS time), c.GioDongCua),
                              CAST(CAST(k.ThoiGianVao AS date) AS datetime2(0))) AS GioDong) d
  CROSS APPLY (SELECT CASE WHEN d.GioDong <= k.ThoiGianVao THEN DATEADD(second, 1, k.ThoiGianVao) ELSE d.GioDong END AS GioRa) t
  WHERE k.MaCN = @MaCN AND k.ThoiGianRa IS NULL AND t.GioRa <= @HienTai;
  SELECT @@ROWCOUNT AS updated;
END;
GO
