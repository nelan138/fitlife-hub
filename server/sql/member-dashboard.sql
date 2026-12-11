CREATE OR ALTER PROCEDURE dbo.GetMemberDashboard @MaHV int
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2 = CAST(SYSUTCDATETIME() AT TIME ZONE 'UTC' AT TIME ZONE 'SE Asia Standard Time' AS datetime2);
    SELECT MaHV AS id, HoTen AS name, Email AS email, SDT AS phone,
           TenHang AS tier, DiemLoyalty AS points,
           CONVERT(char(10), NgayDangKy, 23) AS joined
    FROM dbo.HoiVien WHERE MaHV = @MaHV;

    -- The local database can be provisioned before the sales and booking modules.
    IF OBJECT_ID('dbo.HoaDon', 'U') IS NOT NULL AND OBJECT_ID('dbo.ChiTietHD_GDV', 'U') IS NOT NULL
        AND OBJECT_ID('dbo.GoiDichVu', 'U') IS NOT NULL
        SELECT g.TenGoi AS name, CONVERT(char(10), DATEADD(month, g.ThoiHan, d.NgayBatDau), 23) AS expires
        FROM dbo.HoaDon h JOIN dbo.ChiTietHD_GDV d ON d.MaHD = h.MaHD
        JOIN dbo.GoiDichVu g ON g.MaGoi = d.MaGoi
        WHERE h.MaHV = @MaHV AND CAST(@now AS date) BETWEEN d.NgayBatDau AND DATEADD(month, g.ThoiHan, d.NgayBatDau)
        ORDER BY expires, g.MaGoi;
    ELSE SELECT CAST(NULL AS nvarchar(100)) AS name, CAST(NULL AS char(10)) AS expires WHERE 1 = 0;

    IF OBJECT_ID('dbo.LichHenPT', 'U') IS NOT NULL AND OBJECT_ID('dbo.HoaDon', 'U') IS NOT NULL
        AND OBJECT_ID('dbo.ChiNhanh', 'U') IS NOT NULL
        SELECT l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts,
               n.HoTen AS trainer, c.TenCN AS branch
        FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
        JOIN dbo.NhanVien n ON n.MaNV = l.MaNV JOIN dbo.ChiNhanh c ON c.MaCN = l.MaCN
        WHERE h.MaHV = @MaHV AND l.TrangThai = N'Đã đặt' AND l.NgayGioTap >= @now
        ORDER BY l.NgayGioTap, l.MaLH;
    ELSE SELECT CAST(NULL AS int) AS id, CAST(NULL AS char(16)) AS starts,
                CAST(NULL AS nvarchar(100)) AS trainer, CAST(NULL AS nvarchar(100)) AS branch WHERE 1 = 0;

    IF OBJECT_ID('dbo.LichHenPT', 'U') IS NOT NULL AND OBJECT_ID('dbo.HoaDon', 'U') IS NOT NULL
        AND OBJECT_ID('dbo.ChiNhanh', 'U') IS NOT NULL
        SELECT TOP (20) l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts,
               n.HoTen AS trainer, c.TenCN AS branch, l.TrangThai AS status
        FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
        JOIN dbo.NhanVien n ON n.MaNV = l.MaNV JOIN dbo.ChiNhanh c ON c.MaCN = l.MaCN
        WHERE h.MaHV = @MaHV AND (l.NgayGioTap < @now OR l.TrangThai <> N'Đã đặt')
        ORDER BY l.NgayGioTap DESC, l.MaLH DESC;
    ELSE SELECT CAST(NULL AS int) AS id WHERE 1 = 0;

    IF OBJECT_ID('dbo.CheckIn', 'U') IS NOT NULL AND OBJECT_ID('dbo.ChiNhanh', 'U') IS NOT NULL
        SELECT TOP (20) c.TenCN AS branch, CONVERT(char(19), v.ThoiGianVao, 120) AS entered,
               CONVERT(char(19), v.ThoiGianRa, 120) AS exited
        FROM dbo.CheckIn v JOIN dbo.ChiNhanh c ON c.MaCN = v.MaCN
        WHERE v.MaHV = @MaHV
        ORDER BY v.ThoiGianVao DESC, c.MaCN;
    ELSE SELECT CAST(NULL AS nvarchar(100)) AS branch WHERE 1 = 0;
END;
GO
GRANT EXECUTE ON dbo.GetMemberDashboard TO fitlife_app;
