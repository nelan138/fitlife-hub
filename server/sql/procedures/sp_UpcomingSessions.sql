CREATE OR ALTER PROCEDURE dbo.sp_UpcomingSessions @ActorId int, @Role varchar(20), @MemberId int = NULL, @AsOf datetime2 = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @subject int = CASE WHEN @Role = 'member' THEN @ActorId ELSE @MemberId END, @now datetime2 = COALESCE(@AsOf, GETDATE());
    IF @subject IS NULL THROW 50202, 'Choose a member available to this account.', 1;
    SELECT l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts, n.HoTen AS trainer, b.TenCN AS branch
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    JOIN dbo.NhanVien n ON n.MaNV = l.MaNV JOIN dbo.ChiNhanh b ON b.MaCN = l.MaCN
    WHERE h.MaHV = @subject AND l.TrangThai = N'Đã đặt' AND l.NgayGioTap > @now
      AND (@Role = 'member' OR EXISTS (SELECT 1 FROM CongTac a WHERE a.MaCN=l.MaCN AND a.MaNV=@ActorId AND a.NgayBatDau<=CAST(GETDATE() AS date) AND (a.NgayKetThuc IS NULL OR a.NgayKetThuc>=CAST(GETDATE() AS date))))
    ORDER BY l.NgayGioTap, l.MaLH;
END;
GO
