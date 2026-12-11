CREATE OR ALTER PROCEDURE dbo.GetMemberDashboard @ActorId int, @Role varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role <> 'member' THROW 50224, 'A member account is required.', 1;
    DECLARE @now datetime2 = dbo.ClubNow();
    EXEC dbo.CloseExpiredVisits @ActorId, @Role;
    SELECT MaHV AS id, HoTen AS name, Email AS email, SDT AS phone,
           CCCD AS nationalId, GioiTinh AS gender, CONVERT(char(10), NgaySinh, 23) AS birthDate,
           TenHang AS tier, DiemLoyalty AS points, TongChiTieu12T AS spend, CONVERT(char(10), NgayDangKy, 23) AS joined
    FROM dbo.HoiVien WHERE MaHV = @ActorId;

    SELECT g.TenGoi AS name, CONVERT(char(10), DATEADD(month, g.ThoiHan, d.NgayBatDau), 23) AS expires
    FROM dbo.HoaDon h JOIN dbo.ChiTietHD_GDV d ON d.MaHD = h.MaHD
    JOIN dbo.GoiDichVu g ON g.MaGoi = d.MaGoi
    WHERE h.MaHV = @ActorId AND CONVERT(date, @now) BETWEEN d.NgayBatDau AND DATEADD(month, g.ThoiHan, d.NgayBatDau)
    ORDER BY expires, g.MaGoi;

    EXEC dbo.GetTrainingBookings @ActorId, @Role, @AsOf = @now;

    SELECT TOP (50) l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts,
           n.HoTen AS trainer, c.TenCN AS branch, l.TrangThai AS status, l.DiemDanhGia AS rating
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    JOIN dbo.NhanVien n ON n.MaNV = l.MaNV JOIN dbo.ChiNhanh c ON c.MaCN = l.MaCN
    WHERE h.MaHV = @ActorId AND (l.NgayGioTap <= @now OR l.TrangThai <> N'Đã đặt')
    ORDER BY l.NgayGioTap DESC, l.MaLH DESC;

    SELECT TOP (50) c.MaCN AS branchId, c.TenCN AS branch, CONVERT(char(23), CONVERT(datetime2(3), v.ThoiGianVao), 121) AS entered,
           CONVERT(char(23), CONVERT(datetime2(3), v.ThoiGianRa), 121) AS exited
    FROM dbo.CheckIn v JOIN dbo.ChiNhanh c ON c.MaCN = v.MaCN
    WHERE v.MaHV = @ActorId
    ORDER BY v.ThoiGianVao DESC, c.MaCN;
END;
GO
GRANT EXECUTE ON dbo.GetMemberDashboard TO fitlife_app;
GO
