-- Web dùng: danh sách và hồ sơ nhân viên theo quyền của người xem.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuNhanVien @MaNguoiDung INT, @VaiTro VARCHAR(20), @MaNV INT = NULL, @Thang DATE = NULL
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @HomNay DATE = CAST(GETDATE() AS DATE);
  SELECT a.MaCN INTO #branches FROM CongTac a WHERE a.MaNV=@MaNguoiDung
    AND @HomNay BETWEEN a.NgayBatDau AND ISNULL(a.NgayKetThuc,'99991231');

  SELECT n.MaNV AS id, n.HoTen AS name, n.ChucVu AS jobTitle, n.SDT AS phone, a.MaCN AS branchId,
         b.TenCN AS branch, n.Email AS email,
         CASE WHEN @MaNV IS NOT NULL AND (@VaiTro='executive' OR n.MaNV=@MaNguoiDung) THEN n.LuongCoBan END AS salary,
         CAST(CASE WHEN n.MatKhauHash IS NULL AND EXISTS (SELECT 1 FROM CongTac c WHERE c.MaNV=n.MaNV)
               AND NOT EXISTS (SELECT 1 FROM CongTac c WHERE c.MaNV=n.MaNV AND (c.NgayKetThuc IS NULL OR c.NgayKetThuc>@HomNay))
              THEN 0 ELSE 1 END AS bit) AS active
  INTO #staff
  FROM NhanVien n OUTER APPLY (
    SELECT TOP (1) c.MaCN FROM CongTac c WHERE c.MaNV=n.MaNV
      AND @HomNay BETWEEN c.NgayBatDau AND ISNULL(c.NgayKetThuc,'99991231')
    ORDER BY c.NgayBatDau DESC,c.MaCN
  ) a LEFT JOIN ChiNhanh b ON b.MaCN=a.MaCN
  WHERE (@MaNV IS NULL OR n.MaNV=@MaNV) AND (@VaiTro='executive' OR
        (@VaiTro='manager' AND EXISTS(SELECT 1 FROM #branches WHERE MaCN=a.MaCN)) OR (@MaNV=@MaNguoiDung AND n.MaNV=@MaNguoiDung));
  SELECT * FROM #staff ORDER BY name,id;
  IF @MaNV IS NULL OR NOT EXISTS (SELECT 1 FROM #staff) RETURN;

  SELECT b.MaCN AS branchId,b.TenCN AS branch,CONVERT(char(10),a.NgayBatDau,23) AS starts,
         CONVERT(char(10),a.NgayKetThuc,23) AS ends FROM CongTac a JOIN ChiNhanh b ON a.MaCN=b.MaCN
  WHERE a.MaNV=@MaNV AND (@VaiTro<>'manager' OR a.MaCN IN (SELECT MaCN FROM #branches)) ORDER BY starts DESC;
  SELECT l.MaCN, l.NgayGioTap, l.DiemDanhGia INTO #sessions
  FROM LichHenPT l WHERE l.MaNV=@MaNV AND l.TrangThai=N'Đã hoàn thành'
    AND (@VaiTro<>'manager' OR l.MaCN IN (SELECT MaCN FROM #branches));
  SELECT COUNT(*) AS sessions, COUNT(DiemDanhGia) AS reviews, AVG(CAST(DiemDanhGia AS float)) AS rating FROM #sessions;
  SELECT b.MaCN AS branchId,b.TenCN AS branch,COUNT(*) AS sessions,COUNT(s.DiemDanhGia) AS reviews,
         AVG(CAST(s.DiemDanhGia AS float)) AS rating FROM #sessions s JOIN ChiNhanh b ON b.MaCN=s.MaCN
  WHERE YEAR(s.NgayGioTap)=YEAR(@Thang) AND MONTH(s.NgayGioTap)=MONTH(@Thang)
  GROUP BY b.MaCN,b.TenCN ORDER BY b.TenCN,b.MaCN;
END;
GO
