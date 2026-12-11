CREATE OR ALTER PROCEDURE dbo.sp_PortalBranches @StaffId INT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SELECT MaCN AS id, TenCN AS name, CONVERT(char(5), GioMoCua,108) AS opens, CONVERT(char(5), GioDongCua,108) AS closes
  FROM ChiNhanh b WHERE @StaffId IS NULL OR EXISTS (
    SELECT 1 FROM CongTac a WHERE a.MaNV=@StaffId AND a.MaCN=b.MaCN AND a.NgayBatDau<=CAST(GETDATE() AS date)
      AND (a.NgayKetThuc IS NULL OR a.NgayKetThuc>=CAST(GETDATE() AS date)))
  ORDER BY TenCN, MaCN;
END;
GO
