CREATE OR ALTER PROCEDURE dbo.RefreshClubLoyalty @Rebuild bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @today date = CAST(dbo.ClubNow() AS date);
    DECLARE @start date = DATEADD(month, -12, @today), @previous date, @lock int;
    IF @Rebuild = 0 AND EXISTS (SELECT 1 FROM dbo.ClubLoyaltyWindow WHERE Id = 1 AND IncludedFrom = @start) RETURN;

    BEGIN TRANSACTION;
    EXEC @lock = sys.sp_getapplock @Resource = 'FitLife.LoyaltyWindow', @LockMode = 'Exclusive', @LockOwner = 'Transaction';
    IF @lock < 0 THROW 50100, 'Loyalty totals are being updated. Please try again.', 1;
    SELECT @previous = IncludedFrom FROM dbo.ClubLoyaltyWindow WHERE Id = 1;

    IF @Rebuild = 1 OR @previous IS NULL
    BEGIN
        WITH spend AS (
            SELECT h.MaHV,
                   SUM(CASE WHEN h.NgayLap >= @start THEN t.TongThanhToan ELSE 0 END) AS rolling,
                   SUM(CAST(FLOOR(t.TongThanhToan / 100000) AS bigint)) AS points
            FROM dbo.HoaDon h JOIN dbo.InvoiceTotals t ON t.MaHD = h.MaHD
            GROUP BY h.MaHV
        )
        UPDATE m SET TongChiTieu12T = COALESCE(s.rolling, 0), DiemLoyalty = COALESCE(s.points, 0),
                     TenHang = (SELECT TOP (1) TenHang FROM dbo.HangHoiVien
                                WHERE NguongChiTieu <= COALESCE(s.rolling, 0) ORDER BY NguongChiTieu DESC)
        FROM dbo.HoiVien m LEFT JOIN spend s ON s.MaHV = m.MaHV;
    END
    ELSE IF @previous < @start
    BEGIN
        WITH expired AS (
            SELECT h.MaHV, SUM(t.TongThanhToan) AS amount
            FROM dbo.HoaDon h JOIN dbo.InvoiceTotals t ON t.MaHD = h.MaHD
            WHERE h.NgayLap >= @previous AND h.NgayLap < @start GROUP BY h.MaHV
        )
        UPDATE m SET TongChiTieu12T = m.TongChiTieu12T - x.amount,
                     TenHang = (SELECT TOP (1) TenHang FROM dbo.HangHoiVien
                                WHERE NguongChiTieu <= m.TongChiTieu12T - x.amount ORDER BY NguongChiTieu DESC)
        FROM dbo.HoiVien m JOIN expired x ON x.MaHV = m.MaHV;
    END;
    IF @previous IS NULL OR @previous < @start OR @Rebuild = 1
        UPDATE dbo.ClubLoyaltyWindow SET IncludedFrom = @start WHERE Id = 1;
    COMMIT;
END;
GO
GRANT EXECUTE ON dbo.RefreshClubLoyalty TO fitlife_app;
GO
