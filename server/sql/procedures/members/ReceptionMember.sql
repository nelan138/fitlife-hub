CREATE OR ALTER PROCEDURE dbo.ReceptionMember @ActorId int, @Role varchar(20), @MemberId int
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role <> 'reception' THROW 50403, 'This member record requires reception access.', 1;
    SELECT h.MaHV AS id, h.HoTen AS name, h.SDT AS phone, h.Email AS email, h.CCCD AS nationalId,
        h.GioiTinh AS gender, CONVERT(char(10), h.NgaySinh, 23) AS birthDate,
        CONVERT(char(10), h.NgayDangKy, 23) AS joined, h.TenHang AS tier,
        h.DiemLoyalty AS points, h.TongChiTieu12T AS spend,
        CONVERT(bit, CASE WHEN a.MaHV IS NULL THEN 0 ELSE 1 END) AS hasAccount
    FROM dbo.HoiVien h LEFT JOIN dbo.TaiKhoan a ON a.MaHV = h.MaHV WHERE h.MaHV = @MemberId;
    SELECT g.TenGoi AS name, b.TenCN AS branch, CONVERT(char(10), c.NgayBatDau, 23) AS starts,
        CONVERT(char(10), DATEADD(MONTH, g.ThoiHan, c.NgayBatDau), 23) AS expires
    FROM dbo.HoaDon h JOIN dbo.ChiTietHD_GDV c ON c.MaHD = h.MaHD
    JOIN dbo.GoiDichVu g ON g.MaGoi = c.MaGoi JOIN dbo.ChiNhanh b ON b.MaCN = g.MaCN
    WHERE h.MaHV = @MemberId ORDER BY c.NgayBatDau DESC, h.MaHD DESC, c.MaGoi;
END;
GO
GRANT EXECUTE ON dbo.ReceptionMember TO fitlife_app;
GO
