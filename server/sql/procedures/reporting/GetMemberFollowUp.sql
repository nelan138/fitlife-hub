CREATE OR ALTER PROCEDURE dbo.GetMemberFollowUp
    @ActorId int, @Role varchar(20), @ExpiryDays int = 7, @InactiveDays int = 30
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.RequireReportingStaff @ActorId, @Role, 'manager';
    DECLARE @Branch int = dbo.CurrentBranch(@ActorId), @Today date = dbo.ClubNow();
    IF @Branch IS NULL THROW 51002, 'Your staff profile has no current branch assignment.', 1;
    IF @ExpiryDays IS NULL OR @InactiveDays IS NULL OR @ExpiryDays < 0 OR @InactiveDays < 0
        THROW 50400, 'Enter a non-negative number of days for both lists.', 1;

    SELECT h.MaHV, MAX(DATEADD(month, g.ThoiHan, d.NgayBatDau)) AS lastExpiry,
           MAX(CASE WHEN @Today BETWEEN d.NgayBatDau AND DATEADD(month, g.ThoiHan, d.NgayBatDau) THEN 1 ELSE 0 END) AS hasActivePlan
    INTO #LocalPlans
    FROM dbo.GoiDichVu g JOIN dbo.ChiTietHD_GDV d ON d.MaGoi = g.MaGoi JOIN dbo.HoaDon h ON h.MaHD = d.MaHD
    WHERE g.MaCN = @Branch GROUP BY h.MaHV;

    SELECT TenCN AS branch, CONVERT(char(10), @Today, 23) AS asOf FROM dbo.ChiNhanh WHERE MaCN = @Branch;

    SELECT m.MaHV AS id, m.HoTen AS name, m.SDT AS phone, CONVERT(char(10), p.lastExpiry, 23) AS expires,
           DATEDIFF(day, @Today, p.lastExpiry) AS daysLeft
    FROM #LocalPlans p JOIN dbo.HoiVien m ON m.MaHV = p.MaHV
    WHERE DATEDIFF(day, @Today, p.lastExpiry) BETWEEN 0 AND @ExpiryDays ORDER BY p.lastExpiry, m.HoTen, m.MaHV;

    SELECT m.MaHV AS id, m.HoTen AS name, m.SDT AS phone, CONVERT(char(10), v.lastVisit, 23) AS lastVisit,
           DATEDIFF(day, v.lastVisit, @Today) AS daysAway
    FROM #LocalPlans p JOIN dbo.HoiVien m ON m.MaHV = p.MaHV
    OUTER APPLY (SELECT MAX(c.ThoiGianVao) AS lastVisit FROM dbo.CheckIn c WHERE c.MaHV = p.MaHV) v
    WHERE p.hasActivePlan = 1 AND (v.lastVisit IS NULL OR DATEDIFF(day, v.lastVisit, @Today) > @InactiveDays)
    ORDER BY v.lastVisit, m.HoTen, m.MaHV;
END;
GO
GRANT EXECUTE ON dbo.GetMemberFollowUp TO fitlife_app;
GO
