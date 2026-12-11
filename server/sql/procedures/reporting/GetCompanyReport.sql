CREATE OR ALTER PROCEDURE dbo.GetCompanyReport
    @ActorId int, @Role varchar(20), @ForDate date = NULL, @Period varchar(8) = 'month'
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.RequireReportingStaff @ActorId, @Role, 'executive';
    DECLARE @Now datetime2(0) = dbo.ClubNow(), @Start date, @End date;
    SET @ForDate = ISNULL(@ForDate, CAST(@Now AS date));
    IF @Period IS NULL OR @Period NOT IN ('day','month','quarter','year') OR YEAR(@ForDate) = 9999
        THROW 50400, 'Choose a calendar day, month, quarter or year within the supported dates.', 1;
    SELECT @Start = startDate, @End = endExclusive FROM dbo.ReportingPeriod(@ForDate, @Period);
    DECLARE @SixMonthsAgo datetime2(0) = DATEADD(month, -6, @Now);

    SELECT b.MaCN AS id, b.TenCN AS name, ISNULL(SUM(t.TongThanhToan), 0) AS revenue,
           ISNULL(SUM(CASE WHEN t.Loai = 'plan' THEN t.TongThanhToan ELSE 0 END), 0) AS planRevenue,
           ISNULL(SUM(CASE WHEN t.Loai = 'retail' THEN t.TongThanhToan ELSE 0 END), 0) AS retailRevenue,
           COUNT(t.MaHD) AS invoices
    INTO #BranchRevenue
    FROM dbo.ChiNhanh b
    LEFT JOIN dbo.HoaDon h ON h.MaCN = b.MaCN AND h.NgayLap >= @Start AND h.NgayLap < @End
    LEFT JOIN dbo.InvoiceTotals t ON t.MaHD = h.MaHD
    GROUP BY b.MaCN, b.TenCN;

    SELECT CONVERT(char(10), @Start, 23) AS starts, CONVERT(char(10), DATEADD(day, -1, @End), 23) AS ends,
           CONVERT(char(10), @SixMonthsAgo, 23) AS rollingStart, CONVERT(char(10), @Now, 23) AS rollingEnd,
           ISNULL(SUM(revenue), 0) AS revenue, ISNULL(SUM(planRevenue), 0) AS planRevenue,
           ISNULL(SUM(retailRevenue), 0) AS retailRevenue, ISNULL(SUM(invoices), 0) AS invoices
    FROM #BranchRevenue;

    SELECT id, name, revenue, planRevenue, retailRevenue, invoices FROM #BranchRevenue ORDER BY revenue DESC, name, id;

    SELECT ISNULL(SUM(t.TongThanhToan), 0) AS revenue
    FROM dbo.HoaDon h JOIN dbo.InvoiceTotals t ON t.MaHD = h.MaHD
    WHERE h.NgayLap >= @SixMonthsAgo AND h.NgayLap <= @Now;

    SELECT TOP (5) g.MaGoi AS id, g.TenGoi AS name, b.TenCN AS branch, SUM(d.DonGia) AS revenue
    FROM dbo.HoaDon h JOIN dbo.ChiTietHD_GDV d ON d.MaHD = h.MaHD
    JOIN dbo.GoiDichVu g ON g.MaGoi = d.MaGoi JOIN dbo.ChiNhanh b ON b.MaCN = g.MaCN
    WHERE h.NgayLap >= @SixMonthsAgo AND h.NgayLap <= @Now
    GROUP BY g.MaGoi, g.TenGoi, b.TenCN ORDER BY revenue DESC, g.TenGoi, g.MaGoi;

    ;WITH Tiers AS (
        SELECT TenHang, NguongChiTieu FROM dbo.HangHoiVien UNION ALL SELECT NULL, 0
    ), Members AS (
        SELECT TenHang, COUNT(*) AS members FROM dbo.HoiVien GROUP BY TenHang
    ), Distribution AS (
        SELECT COALESCE(t.TenHang, N'Unranked') AS name, t.NguongChiTieu, COALESCE(m.members, 0) AS members
        FROM Tiers t LEFT JOIN Members m ON m.TenHang = t.TenHang OR (t.TenHang IS NULL AND m.TenHang IS NULL)
    )
    SELECT name, members, COALESCE(CAST(members * 100.0 / NULLIF(SUM(members) OVER (), 0) AS decimal(5,2)), 0) AS share
    FROM Distribution ORDER BY NguongChiTieu DESC;
END;
GO
GRANT EXECUTE ON dbo.GetCompanyReport TO fitlife_app;
GO
