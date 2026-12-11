CREATE OR ALTER PROCEDURE dbo.sp_ReadInvoices
  @ActorId INT, @Role VARCHAR(20), @InvoiceId INT = NULL,
  @Kind NVARCHAR(15) = NULL, @Search NVARCHAR(100) = N'', @Page INT = 1
AS
BEGIN
  SET NOCOUNT ON;
  SELECT h.MaHD AS id INTO #visible
  FROM HoaDon h JOIN HoiVien m ON m.MaHV = h.MaHV JOIN NhanVien n ON n.MaNV = h.MaNV
  WHERE (@InvoiceId IS NULL OR h.MaHD = @InvoiceId)
    AND (@Kind IS NULL OR h.LoaiHD = @Kind)
    AND (@Search = N'' OR h.MaHD = TRY_CONVERT(int, @Search) OR CHARINDEX(@Search, m.HoTen) > 0 OR CHARINDEX(@Search, n.HoTen) > 0)
    AND ((@Role = 'member' AND h.MaHV = @ActorId) OR
        ((@Role = 'manager' OR (@Role IN ('reception','sales') AND h.MaNV = @ActorId))
          AND EXISTS (SELECT 1 FROM CongTac a WHERE a.MaNV = @ActorId AND a.MaCN = h.MaCN
            AND CAST(GETDATE() AS date) BETWEEN a.NgayBatDau AND ISNULL(a.NgayKetThuc,'99991231'))))
  ORDER BY h.NgayLap DESC, h.MaHD DESC
  OFFSET (CAST(@Page AS bigint) - 1) * 20 ROWS FETCH NEXT 21 ROWS ONLY;

  SELECT v.id, h.MaHV AS memberId, m.HoTen AS memberName, n.HoTen AS staffName, b.TenCN AS branch,
         CONVERT(char(19), h.NgayLap, 120) AS issued, h.HinhThucTT AS payment, h.GiamGia AS discount,
         CASE h.LoaiHD WHEN N'Gói dịch vụ' THEN 'plan' ELSE 'retail' END AS kind,
         sums.subtotal, sums.subtotal - h.GiamGia AS total, (sums.subtotal - h.GiamGia) / 100000 AS points
  FROM #visible v JOIN HoaDon h ON h.MaHD = v.id JOIN HoiVien m ON m.MaHV = h.MaHV
  JOIN NhanVien n ON n.MaNV = h.MaNV JOIN ChiNhanh b ON b.MaCN = h.MaCN
  CROSS APPLY (SELECT ISNULL((SELECT SUM(DonGia) FROM ChiTietHD_GDV WHERE MaHD = v.id),0)
    + ISNULL((SELECT SUM(SoLuong * DonGia) FROM ChiTietHD_SP WHERE MaHD = v.id),0) AS subtotal) sums
  ORDER BY h.NgayLap DESC, v.id DESC;

  IF @InvoiceId IS NOT NULL
    SELECT g.MaGoi AS id, g.TenGoi AS name, 1 AS quantity, d.DonGia AS price, d.DonGia AS amount,
           CONVERT(char(10), d.NgayBatDau, 23) AS starts, CONVERT(char(10),DATEADD(month,g.ThoiHan,d.NgayBatDau),23) AS expires
    FROM #visible v JOIN ChiTietHD_GDV d ON d.MaHD = v.id JOIN GoiDichVu g ON g.MaGoi = d.MaGoi
    UNION ALL
    SELECT p.MaSP,p.TenSP,d.SoLuong,d.DonGia,d.SoLuong*d.DonGia,NULL,NULL
    FROM #visible v JOIN ChiTietHD_SP d ON d.MaHD = v.id JOIN SanPham p ON p.MaSP = d.MaSP ORDER BY id;
END;
GO
