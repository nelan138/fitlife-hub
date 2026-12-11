CREATE OR ALTER PROCEDURE dbo.GetCommerceReceipt @ActorId int, @Role varchar(20), @InvoiceId int
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @branch int = dbo.CurrentBranch(@ActorId), @kind varchar(10);
    SELECT @kind = t.Loai FROM dbo.HoaDon h JOIN dbo.InvoiceTotals t ON t.MaHD = h.MaHD
    WHERE h.MaHD = @InvoiceId AND (
        (@Role = 'member' AND h.MaHV = @ActorId) OR (h.MaCN = @branch AND (
           @Role = 'manager' OR (h.MaNV = @ActorId AND ((@Role = 'reception' AND t.Loai = 'plan') OR (@Role = 'sales' AND t.Loai = 'retail')))
        ))
    );
    IF @kind IS NULL THROW 50404, 'Invoice unavailable.', 1;
    SELECT h.MaHD AS id, @kind AS kind, CONVERT(char(19), h.NgayLap, 120) AS issued,
           m.MaHV AS memberId, m.HoTen AS memberName, n.HoTen AS staffName, c.TenCN AS branch,
           h.HinhThucTT AS payment, h.GiamGia AS discount, t.TongTien AS subtotal, t.TongThanhToan AS total,
           CAST(FLOOR(t.TongThanhToan / 100000) AS int) AS points
    FROM dbo.HoaDon h JOIN dbo.HoiVien m ON m.MaHV = h.MaHV JOIN dbo.NhanVien n ON n.MaNV = h.MaNV
    JOIN dbo.ChiNhanh c ON c.MaCN = h.MaCN JOIN dbo.InvoiceTotals t ON t.MaHD = h.MaHD WHERE h.MaHD = @InvoiceId;
    IF @kind = 'plan'
        SELECT g.MaGoi AS id, g.TenGoi AS name, 1 AS quantity, d.DonGia AS price, d.DonGia AS amount,
               CONVERT(char(10), d.NgayBatDau, 23) AS starts,
               CONVERT(char(10), DATEADD(month, g.ThoiHan, d.NgayBatDau), 23) AS expires
        FROM dbo.ChiTietHD_GDV d JOIN dbo.GoiDichVu g ON g.MaGoi = d.MaGoi WHERE d.MaHD = @InvoiceId ORDER BY g.TenGoi, g.MaGoi;
    ELSE
        SELECT p.MaSP AS id, p.TenSP AS name, d.SoLuong AS quantity, d.DonGia AS price, d.DonGia * d.SoLuong AS amount
        FROM dbo.ChiTietHD_SP d JOIN dbo.SanPham p ON p.MaSP = d.MaSP WHERE d.MaHD = @InvoiceId ORDER BY p.TenSP, p.MaSP;
END;
GO
GRANT EXECUTE ON dbo.GetCommerceReceipt TO fitlife_app;
GO
