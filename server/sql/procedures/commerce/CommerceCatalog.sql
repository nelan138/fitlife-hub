CREATE OR ALTER PROCEDURE dbo.CommerceCatalog
    @ActorId int, @Role varchar(20), @Kind varchar(10), @MemberId int = NULL, @IncludeUnstocked bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @branch int = dbo.CurrentBranch(@ActorId), @today date = CAST(dbo.ClubNow() AS date);
    IF @branch IS NULL THROW 50101, 'Your account has no current branch assignment.', 1;
    IF @Kind IS NULL OR @Role IS NULL OR NOT ((@Kind = 'plan' AND @Role IN ('reception','manager'))
       OR (@Kind = 'retail' AND @Role IN ('sales','manager')))
        THROW 50102, 'You cannot view this catalog.', 1;
    SELECT MaCN AS id, TenCN AS name, CONVERT(char(10), @today, 23) AS today FROM dbo.ChiNhanh WHERE MaCN = @branch;
    IF @Kind = 'plan'
        SELECT g.MaGoi AS id, g.TenGoi AS name, s.TenDV AS category, g.GiaTien AS price,
               g.ThoiHan AS months, g.SoBuoiPT AS sessions,
               CONVERT(char(10), DATEADD(day, 1, NULLIF(DATEADD(month, g.ThoiHan, previous.lastStart), '99991231')), 23) AS renewFrom
        FROM dbo.GoiDichVu g JOIN dbo.DichVu s ON s.MaDV = g.MaDV
        OUTER APPLY (
            SELECT MAX(d.NgayBatDau) AS lastStart
            FROM dbo.HoaDon h JOIN dbo.ChiTietHD_GDV d ON d.MaHD = h.MaHD
            WHERE h.MaHV = @MemberId AND d.MaGoi = g.MaGoi AND DATEADD(month, g.ThoiHan, d.NgayBatDau) >= @today
        ) previous
        WHERE g.MaCN = @branch ORDER BY s.TenDV, g.TenGoi, g.MaGoi;
    ELSE
        SELECT p.MaSP AS id, p.TenSP AS name, p.LoaiSP AS category, COALESCE(t.GiaBan, p.GiaBan) AS price,
               COALESCE(t.SoLuongTon, 0) AS stock, CAST(CASE WHEN t.MaSP IS NULL THEN 0 ELSE 1 END AS bit) AS stocked
        FROM dbo.SanPham p LEFT JOIN dbo.TonKho t ON t.MaSP = p.MaSP AND t.MaCN = @branch
        WHERE t.MaSP IS NOT NULL OR (@Role = 'manager' AND @IncludeUnstocked = 1)
        ORDER BY p.TenSP, p.MaSP;
END;
GO
GRANT EXECUTE ON dbo.CommerceCatalog TO fitlife_app;
GO
