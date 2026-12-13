-- Web dùng: danh sách hóa đơn theo quyền của người xem, có phân trang.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuHoaDon
  @MaNguoiDung INT, @VaiTro VARCHAR(20), @MaHD INT = NULL,
  @LoaiHD NVARCHAR(15) = NULL, @TuKhoa NVARCHAR(100) = N'', @Trang INT = 1
AS
BEGIN
  SET NOCOUNT ON;
  SELECT h.MaHD AS id INTO #visible
  FROM HoaDon h JOIN HoiVien m ON m.MaHV = h.MaHV JOIN NhanVien n ON n.MaNV = h.MaNV
  WHERE (@MaHD IS NULL OR h.MaHD = @MaHD)
    AND (@LoaiHD IS NULL OR h.LoaiHD = @LoaiHD)
    AND (@TuKhoa = N'' OR h.MaHD = TRY_CONVERT(int, @TuKhoa) OR CHARINDEX(@TuKhoa, m.HoTen) > 0 OR CHARINDEX(@TuKhoa, n.HoTen) > 0)
    AND ((@VaiTro = 'member' AND h.MaHV = @MaNguoiDung) OR
        ((@VaiTro = 'manager' OR (@VaiTro IN ('reception','sales') AND h.MaNV = @MaNguoiDung))
          AND EXISTS (SELECT 1 FROM CongTac a WHERE a.MaNV = @MaNguoiDung AND a.MaCN = h.MaCN
            AND CAST(GETDATE() AS date) BETWEEN a.NgayBatDau AND ISNULL(a.NgayKetThuc,'99991231'))))
  ORDER BY h.NgayLap DESC, h.MaHD DESC
  OFFSET (CAST(@Trang AS bigint) - 1) * 20 ROWS FETCH NEXT 21 ROWS ONLY;

  SELECT v.id, h.MaHV AS memberId, m.HoTen AS memberName, n.HoTen AS staffName, b.TenCN AS branch,
         CONVERT(char(19), h.NgayLap, 120) AS issued, h.HinhThucTT AS payment, h.GiamGia AS discount,
         CASE h.LoaiHD WHEN N'Gói dịch vụ' THEN 'plan' ELSE 'retail' END AS kind,
         sums.subtotal, sums.subtotal - h.GiamGia AS total, (sums.subtotal - h.GiamGia) / 100000 AS points
  FROM #visible v JOIN HoaDon h ON h.MaHD = v.id JOIN HoiVien m ON m.MaHV = h.MaHV
  JOIN NhanVien n ON n.MaNV = h.MaNV JOIN ChiNhanh b ON b.MaCN = h.MaCN
  CROSS APPLY (SELECT ISNULL((SELECT SUM(DonGia) FROM ChiTietHD_GDV WHERE MaHD = v.id),0)
    + ISNULL((SELECT SUM(SoLuong * DonGia) FROM ChiTietHD_SP WHERE MaHD = v.id),0) AS subtotal) sums
  ORDER BY h.NgayLap DESC, v.id DESC;

  IF @MaHD IS NOT NULL
    SELECT g.MaGoi AS id, g.TenGoi AS name, 1 AS quantity, d.DonGia AS price, d.DonGia AS amount,
           CONVERT(char(10), d.NgayBatDau, 23) AS starts, CONVERT(char(10),DATEADD(month,g.ThoiHan,d.NgayBatDau),23) AS expires
    FROM #visible v JOIN ChiTietHD_GDV d ON d.MaHD = v.id JOIN GoiDichVu g ON g.MaGoi = d.MaGoi
    UNION ALL
    SELECT p.MaSP,p.TenSP,d.SoLuong,d.DonGia,d.SoLuong*d.DonGia,NULL,NULL
    FROM #visible v JOIN ChiTietHD_SP d ON d.MaHD = v.id JOIN SanPham p ON p.MaSP = d.MaSP ORDER BY id;
END;
GO
