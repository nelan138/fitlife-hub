CREATE OR ALTER PROCEDURE dbo.GetBranchReport
    @ActorId int, @Role varchar(20), @ForDate date = NULL, @Period varchar(8) = 'month'
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.RequireReportingStaff @ActorId, @Role, 'manager';
    DECLARE @Branch int = dbo.CurrentBranch(@ActorId), @Now datetime2(0) = dbo.ClubNow();
    IF @Branch IS NULL THROW 51002, 'Your staff profile has no current branch assignment.', 1;
    SET @ForDate = ISNULL(@ForDate, CAST(@Now AS date));
    IF @Period IS NULL OR @Period NOT IN ('day','month','quarter','year') OR YEAR(@ForDate) = 9999
        THROW 50400, 'Choose a calendar day, month, quarter or year within the supported dates.', 1;
    DECLARE @Start date, @End date;
    SELECT @Start = startDate, @End = endExclusive FROM dbo.ReportingPeriod(@ForDate, @Period);

    SELECT b.MaCN AS id, b.TenCN AS name, b.SucChua AS capacity,
           CONVERT(char(10), @Start, 23) AS starts, CONVERT(char(10), DATEADD(day, -1, @End), 23) AS ends,
           CONVERT(char(10), @ForDate, 23) AS attendanceDate
    FROM dbo.ChiNhanh b WHERE b.MaCN = @Branch;

    SELECT ISNULL(SUM(t.TongThanhToan), 0) AS revenue,
           ISNULL(SUM(CASE WHEN t.Loai = 'plan' THEN t.TongThanhToan ELSE 0 END), 0) AS planRevenue,
           ISNULL(SUM(CASE WHEN t.Loai = 'retail' THEN t.TongThanhToan ELSE 0 END), 0) AS retailRevenue,
           COUNT(*) AS invoices
    FROM dbo.HoaDon h JOIN dbo.InvoiceTotals t ON t.MaHD = h.MaHD
    WHERE h.MaCN = @Branch AND h.NgayLap >= @Start AND h.NgayLap < @End;

    DECLARE @Midnight datetime2(0) = CAST(@ForDate AS datetime2(0)), @Opens datetime2(0), @Closes datetime2(0);
    SELECT @Opens = DATEADD(second, DATEDIFF(second, CAST('00:00' AS time), GioMoCua), @Midnight),
           @Closes = DATEADD(second, DATEDIFF(second, CAST('00:00' AS time), GioDongCua), @Midnight)
    FROM dbo.ChiNhanh WHERE MaCN = @Branch;

    ;WITH Hours AS (
        SELECT DATEADD(hour, DATEPART(hour, @Opens), @Midnight) AS hourStart
        UNION ALL
        SELECT DATEADD(hour, 1, hourStart) FROM Hours WHERE DATEADD(hour, 1, hourStart) < @Closes
    ), Slots AS (
        SELECT CASE WHEN hourStart < @Opens THEN @Opens ELSE hourStart END AS starts,
               CASE WHEN DATEADD(hour, 1, hourStart) > @Closes THEN @Closes ELSE DATEADD(hour, 1, hourStart) END AS ends
        FROM Hours
    )
    SELECT CONVERT(char(5), s.starts, 108) AS starts, CONVERT(char(5), s.ends, 108) AS ends,
           COUNT(DISTINCT v.MaHV) AS members,
           CAST(COUNT(DISTINCT v.MaHV) * 100.0 / b.SucChua AS decimal(12,2)) AS occupancy
    FROM Slots s CROSS JOIN dbo.ChiNhanh b
    LEFT JOIN dbo.CheckIn v ON v.MaCN = b.MaCN AND v.ThoiGianVao >= @Midnight
        AND v.ThoiGianVao < s.ends AND v.ThoiGianVao <= @Now
        AND COALESCE(v.ThoiGianRa, CASE WHEN @Now < @Closes THEN @Now ELSE @Closes END) > s.starts
    WHERE b.MaCN = @Branch
    GROUP BY s.starts, s.ends, b.SucChua ORDER BY s.starts;

    SELECT TOP (5) g.MaGoi AS id, g.TenGoi AS name, COUNT(*) AS units
    FROM dbo.HoaDon h JOIN dbo.ChiTietHD_GDV d ON d.MaHD = h.MaHD
    JOIN dbo.GoiDichVu g ON g.MaGoi = d.MaGoi
    WHERE h.MaCN = @Branch AND h.NgayLap >= @Start AND h.NgayLap < @End
    GROUP BY g.MaGoi, g.TenGoi ORDER BY units DESC, g.TenGoi, g.MaGoi;

    SELECT TOP (5) p.MaSP AS id, p.TenSP AS name, SUM(CONVERT(bigint, d.SoLuong)) AS units
    FROM dbo.HoaDon h JOIN dbo.ChiTietHD_SP d ON d.MaHD = h.MaHD
    JOIN dbo.SanPham p ON p.MaSP = d.MaSP
    WHERE h.MaCN = @Branch AND h.NgayLap >= @Start AND h.NgayLap < @End
    GROUP BY p.MaSP, p.TenSP ORDER BY units DESC, p.TenSP, p.MaSP;
END;
GO
GRANT EXECUTE ON dbo.GetBranchReport TO fitlife_app;
GO
