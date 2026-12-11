CREATE OR ALTER PROCEDURE dbo.CancelTrainingBooking
    @ActorId int, @Role varchar(20), @MemberId int = NULL, @BookingId int
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @subject int = dbo.TrainingMemberId(@ActorId, @Role, @MemberId);
    UPDATE l SET TrangThai = N'Hủy'
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    WHERE l.MaLH = @BookingId AND h.MaHV = @subject AND l.TrangThai = N'Đã đặt'
      AND l.NgayGioTap > dbo.ClubNow() AND (@Role = 'member' OR l.MaCN = dbo.CurrentBranch(@ActorId));
    IF @@ROWCOUNT = 0 THROW 50208, 'Only an upcoming booking for this member at an accessible branch can be cancelled.', 1;
END;
GO
GRANT EXECUTE ON dbo.CancelTrainingBooking TO fitlife_app;
GO
