CREATE OR ALTER PROCEDURE dbo.sp_BranchPlans @BranchId INT, @MemberId INT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SELECT g.MaGoi AS id, g.TenGoi AS name, s.TenDV AS category, g.GiaTien AS price,
         g.ThoiHan AS months, g.SoBuoiPT AS sessions,
         CONVERT(char(10), DATEADD(day, 1, renewal.expires), 23) AS renewFrom
  FROM GoiDichVu g JOIN DichVu s ON s.MaDV = g.MaDV
  OUTER APPLY (
    SELECT DATEADD(month, g.ThoiHan, MAX(d.NgayBatDau)) AS expires
    FROM ChiTietHD_GDV d JOIN HoaDon h ON h.MaHD = d.MaHD
    WHERE d.MaGoi = g.MaGoi AND h.MaHV = @MemberId
      AND DATEADD(month, g.ThoiHan, d.NgayBatDau) >= CAST(GETDATE() AS date)
  ) renewal
  WHERE g.MaCN = @BranchId
  ORDER BY g.TenGoi, g.MaGoi;
END;
GO
