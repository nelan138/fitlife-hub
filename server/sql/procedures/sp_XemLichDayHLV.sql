-- Web dùng: lịch dạy của HLV đang đăng nhập.
CREATE OR ALTER PROCEDURE dbo.sp_XemLichDayHLV @MaNguoiDung int, @VaiTro varchar(20), @Ngay date = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @VaiTro <> 'trainer' THROW 50211, 'A trainer account is required.', 1;
    DECLARE @HienTai datetime2 = GETDATE();
    SELECT l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts, m.HoTen AS member, b.TenCN AS branch,
           l.TrangThai AS status, CAST(CASE WHEN l.TrangThai = N'Đã đặt' AND l.NgayGioTap <= @HienTai
                                          THEN 1 ELSE 0 END AS bit) AS canComplete
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    JOIN dbo.HoiVien m ON m.MaHV = h.MaHV JOIN dbo.ChiNhanh b ON b.MaCN = l.MaCN
    WHERE l.MaNV = @MaNguoiDung AND ((@Ngay IS NULL AND l.TrangThai = N'Đã đặt')
          OR (@Ngay IS NOT NULL AND CONVERT(date, l.NgayGioTap) = @Ngay))
    ORDER BY l.NgayGioTap, l.MaLH;
END;
GO
