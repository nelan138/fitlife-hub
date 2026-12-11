CREATE OR ALTER PROCEDURE dbo.CompleteTrainingSession @ActorId int, @Role varchar(20), @BookingId int
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.LichHenPT SET TrangThai = N'Đã hoàn thành'
    WHERE @Role = 'trainer' AND MaNV = @ActorId AND MaLH = @BookingId AND TrangThai = N'Đã đặt'
      AND DATEADD(hour, 1, NgayGioTap) <= dbo.ClubNow();
    IF @@ROWCOUNT = 0 THROW 50212, 'You can complete an assigned booking after its 60-minute session ends.', 1;
END;
GO
GRANT EXECUTE ON dbo.CompleteTrainingSession TO fitlife_app;
GO
