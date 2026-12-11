CREATE OR ALTER PROCEDURE dbo.GetTeachingSchedule @ActorId int, @Role varchar(20), @Day date = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role <> 'trainer' THROW 50211, 'A trainer account is required.', 1;
    DECLARE @now datetime2 = dbo.ClubNow();
    SELECT l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts, m.HoTen AS member, b.TenCN AS branch,
           l.TrangThai AS status, CAST(CASE WHEN l.TrangThai = N'Đã đặt' AND DATEADD(hour, 1, l.NgayGioTap) <= @now
                                          THEN 1 ELSE 0 END AS bit) AS canComplete
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    JOIN dbo.HoiVien m ON m.MaHV = h.MaHV JOIN dbo.ChiNhanh b ON b.MaCN = l.MaCN
    WHERE l.MaNV = @ActorId AND ((@Day IS NULL AND l.TrangThai = N'Đã đặt')
          OR (@Day IS NOT NULL AND CONVERT(date, l.NgayGioTap) = @Day))
    ORDER BY l.NgayGioTap, l.MaLH;
END;
GO
GRANT EXECUTE ON dbo.GetTeachingSchedule TO fitlife_app;
GO
