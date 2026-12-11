CREATE OR ALTER PROCEDURE dbo.sp_StaffDirectory @ActorId INT, @Role VARCHAR(20), @StaffId INT = NULL, @Month DATE = NULL
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @Today DATE = CAST(GETDATE() AS DATE);
  SELECT a.MaCN INTO #branches FROM CongTac a WHERE a.MaNV=@ActorId
    AND @Today BETWEEN a.NgayBatDau AND ISNULL(a.NgayKetThuc,'99991231');

  SELECT n.MaNV AS id, n.HoTen AS name, n.ChucVu AS jobTitle, n.SDT AS phone, a.MaCN AS branchId,
         b.TenCN AS branch, n.Email AS email,
         CASE WHEN @StaffId IS NOT NULL AND (@Role='executive' OR n.MaNV=@ActorId) THEN n.LuongCoBan END AS salary,
         CAST(CASE WHEN n.MatKhauHash IS NULL AND EXISTS (SELECT 1 FROM CongTac c WHERE c.MaNV=n.MaNV)
               AND NOT EXISTS (SELECT 1 FROM CongTac c WHERE c.MaNV=n.MaNV AND (c.NgayKetThuc IS NULL OR c.NgayKetThuc>@Today))
              THEN 0 ELSE 1 END AS bit) AS active
  INTO #staff
  FROM NhanVien n OUTER APPLY (
    SELECT TOP (1) c.MaCN FROM CongTac c WHERE c.MaNV=n.MaNV
      AND @Today BETWEEN c.NgayBatDau AND ISNULL(c.NgayKetThuc,'99991231')
    ORDER BY c.NgayBatDau DESC,c.MaCN
  ) a LEFT JOIN ChiNhanh b ON b.MaCN=a.MaCN
  WHERE (@StaffId IS NULL OR n.MaNV=@StaffId) AND (@Role='executive' OR
        (@Role='manager' AND EXISTS(SELECT 1 FROM #branches WHERE MaCN=a.MaCN)) OR (@StaffId=@ActorId AND n.MaNV=@ActorId));
  SELECT * FROM #staff ORDER BY name,id;
  IF @StaffId IS NULL OR NOT EXISTS (SELECT 1 FROM #staff) RETURN;

  SELECT b.MaCN AS branchId,b.TenCN AS branch,CONVERT(char(10),a.NgayBatDau,23) AS starts,
         CONVERT(char(10),a.NgayKetThuc,23) AS ends FROM CongTac a JOIN ChiNhanh b ON a.MaCN=b.MaCN
  WHERE a.MaNV=@StaffId AND (@Role<>'manager' OR a.MaCN IN (SELECT MaCN FROM #branches)) ORDER BY starts DESC;
  SELECT l.MaCN, l.NgayGioTap, l.DiemDanhGia INTO #sessions
  FROM LichHenPT l WHERE l.MaNV=@StaffId AND l.TrangThai=N'Đã hoàn thành'
    AND (@Role<>'manager' OR l.MaCN IN (SELECT MaCN FROM #branches));
  SELECT COUNT(*) AS sessions, COUNT(DiemDanhGia) AS reviews, AVG(CAST(DiemDanhGia AS float)) AS rating FROM #sessions;
  SELECT b.MaCN AS branchId,b.TenCN AS branch,COUNT(*) AS sessions,COUNT(s.DiemDanhGia) AS reviews,
         AVG(CAST(s.DiemDanhGia AS float)) AS rating FROM #sessions s JOIN ChiNhanh b ON b.MaCN=s.MaCN
  WHERE YEAR(s.NgayGioTap)=YEAR(@Month) AND MONTH(s.NgayGioTap)=MONTH(@Month)
  GROUP BY b.MaCN,b.TenCN ORDER BY b.TenCN,b.MaCN;
END;
GO
