CREATE OR ALTER PROCEDURE dbo.RateTrainingSession
    @ActorId int, @Role varchar(20), @BookingId int, @Rating int
AS
BEGIN
    SET NOCOUNT ON;
    IF @Rating IS NULL OR @Rating NOT BETWEEN 1 AND 5 THROW 50209, 'Choose a rating from 1 to 5.', 1;
    UPDATE l SET DiemDanhGia = @Rating
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    WHERE @Role = 'member' AND h.MaHV = @ActorId AND l.MaLH = @BookingId
      AND l.TrangThai = N'Đã hoàn thành' AND l.DiemDanhGia IS NULL;
    IF @@ROWCOUNT = 0 THROW 50210, 'Only your own completed, unrated sessions can be rated.', 1;
END;
GO
GRANT EXECUTE ON dbo.RateTrainingSession TO fitlife_app;
GO
