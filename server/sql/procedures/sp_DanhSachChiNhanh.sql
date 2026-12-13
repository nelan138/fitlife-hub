-- Web dùng: các chi nhánh, hoặc chỉ chi nhánh mà nhân viên đang làm.
CREATE OR ALTER PROCEDURE dbo.sp_DanhSachChiNhanh @MaNV INT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SELECT MaCN AS id, TenCN AS name, CONVERT(char(5), GioMoCua,108) AS opens, CONVERT(char(5), GioDongCua,108) AS closes
  FROM ChiNhanh b WHERE @MaNV IS NULL OR EXISTS (
    SELECT 1 FROM CongTac a WHERE a.MaNV=@MaNV AND a.MaCN=b.MaCN AND a.NgayBatDau<=CAST(GETDATE() AS date)
      AND (a.NgayKetThuc IS NULL OR a.NgayKetThuc>=CAST(GETDATE() AS date)))
  ORDER BY TenCN, MaCN;
END;
GO
