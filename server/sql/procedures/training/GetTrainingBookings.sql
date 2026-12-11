CREATE OR ALTER PROCEDURE dbo.GetTrainingBookings @ActorId int, @Role varchar(20), @MemberId int = NULL, @AsOf datetime2 = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @subject int = dbo.TrainingMemberId(@ActorId, @Role, @MemberId), @now datetime2 = COALESCE(@AsOf, dbo.ClubNow());
    IF @subject IS NULL THROW 50202, 'Choose a member available to this account.', 1;
    SELECT l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts, n.HoTen AS trainer, b.TenCN AS branch
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    JOIN dbo.NhanVien n ON n.MaNV = l.MaNV JOIN dbo.ChiNhanh b ON b.MaCN = l.MaCN
    WHERE h.MaHV = @subject AND l.TrangThai = N'Đã đặt' AND l.NgayGioTap > @now
      AND (@Role = 'member' OR l.MaCN = dbo.CurrentBranch(@ActorId))
    ORDER BY l.NgayGioTap, l.MaLH;
END;
GO
GRANT EXECUTE ON dbo.GetTrainingBookings TO fitlife_app;
GO
