CREATE OR ALTER PROCEDURE dbo.ListCommerceInvoices
    @ActorId int, @Role varchar(20), @Kind varchar(10), @Query nvarchar(100) = N'', @Page int = 1
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @branch int = dbo.CurrentBranch(@ActorId);
    IF @Role IS NULL OR @Role <> 'manager' OR @branch IS NULL THROW 50123, 'Branch invoice access is unavailable.', 1;
    IF @Kind IS NULL OR @Kind NOT IN ('plan','retail') OR @Page IS NULL OR @Page < 1 THROW 50124, 'Invalid invoice filter.', 1;
    SELECT TenCN AS branch FROM dbo.ChiNhanh WHERE MaCN = @branch;
    SELECT h.MaHD AS id, CONVERT(char(16), h.NgayLap, 120) AS issued, m.HoTen AS memberName,
           n.HoTen AS staffName, h.HinhThucTT AS payment, t.TongThanhToan AS total
    FROM dbo.HoaDon h JOIN dbo.InvoiceTotals t ON t.MaHD = h.MaHD
    JOIN dbo.HoiVien m ON m.MaHV = h.MaHV JOIN dbo.NhanVien n ON n.MaNV = h.MaNV
    WHERE h.MaCN = @branch AND t.Loai = @Kind AND
        (@Query = N'' OR h.MaHD = TRY_CONVERT(int, @Query) OR CHARINDEX(@Query, m.HoTen) > 0 OR CHARINDEX(@Query, n.HoTen) > 0)
    ORDER BY h.NgayLap DESC, h.MaHD DESC OFFSET ((CAST(@Page AS bigint) - 1) * 25) ROWS FETCH NEXT 26 ROWS ONLY;
END;
GO
GRANT EXECUTE ON dbo.ListCommerceInvoices TO fitlife_app;
GO
