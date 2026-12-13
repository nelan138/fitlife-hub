-- Web dùng: các buổi PT sắp tới của một hội viên.
CREATE OR ALTER PROCEDURE dbo.sp_XemLichHenSapToi @MaNguoiDung int, @VaiTro varchar(20), @MaHV int = NULL, @ThoiDiem datetime2 = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHoiVien int = CASE WHEN @VaiTro = 'member' THEN @MaNguoiDung ELSE @MaHV END, @HienTai datetime2 = COALESCE(@ThoiDiem, GETDATE());
    IF @MaHoiVien IS NULL THROW 50202, 'Choose a member available to this account.', 1;
    SELECT l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts, n.HoTen AS trainer, b.TenCN AS branch
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    JOIN dbo.NhanVien n ON n.MaNV = l.MaNV JOIN dbo.ChiNhanh b ON b.MaCN = l.MaCN
    WHERE h.MaHV = @MaHoiVien AND l.TrangThai = N'Đã đặt' AND l.NgayGioTap > @HienTai
      AND (@VaiTro = 'member' OR EXISTS (SELECT 1 FROM CongTac a WHERE a.MaCN=l.MaCN AND a.MaNV=@MaNguoiDung AND a.NgayBatDau<=CAST(GETDATE() AS date) AND (a.NgayKetThuc IS NULL OR a.NgayKetThuc>=CAST(GETDATE() AS date))))
    ORDER BY l.NgayGioTap, l.MaLH;
END;
GO
