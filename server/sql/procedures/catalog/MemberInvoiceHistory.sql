CREATE OR ALTER PROCEDURE dbo.MemberInvoiceHistory @ActorId int, @Role varchar(20), @Page int
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role <> 'member' THROW 50403, 'Member sign-in required.', 1;
    SELECT h.MaHD AS id, CONVERT(char(16),h.NgayLap,120) AS issued, b.TenCN AS branch, t.Loai AS kind, t.TongThanhToan AS total
    FROM dbo.HoaDon h JOIN dbo.InvoiceTotals t ON t.MaHD=h.MaHD JOIN dbo.ChiNhanh b ON b.MaCN=h.MaCN
    WHERE h.MaHV=@ActorId ORDER BY h.NgayLap DESC, h.MaHD DESC OFFSET (CONVERT(bigint,@Page)-1)*20 ROWS FETCH NEXT 21 ROWS ONLY;
END;
GO
GRANT EXECUTE ON dbo.MemberInvoiceHistory TO fitlife_app;
GO
