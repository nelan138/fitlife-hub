CREATE OR ALTER PROCEDURE dbo.BookTrainingSession
    @ActorId int, @Role varchar(20), @MemberId int = NULL, @BranchId int,
    @Day date, @Hour int, @TrainerId int, @InvoiceId int, @PlanId int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @subject int = dbo.TrainingMemberId(@ActorId, @Role, @MemberId), @memberLock int, @trainerLock int;
        -- Concurrent purchases/appointments for one member and reservations or transfers of one trainer serialize here.
        SELECT @memberLock = MaHV FROM dbo.HoiVien WITH (UPDLOCK, HOLDLOCK) WHERE MaHV = @subject;
        IF @memberLock IS NULL THROW 50202, 'Choose a member available to this account.', 1;
        IF @Role = 'reception' AND NOT EXISTS (SELECT 1 WHERE @BranchId = dbo.CurrentBranch(@ActorId))
            THROW 50203, 'Choose a branch available to this account.', 1;
        DECLARE @now datetime2 = dbo.ClubNow();
        IF @Day IS NULL OR @Day < CONVERT(date, @now) OR @Hour IS NULL OR @Hour NOT BETWEEN 0 AND 22
            THROW 50204, 'Choose an available future session.', 1;
        SELECT @trainerLock = n.MaNV FROM dbo.NhanVien n WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.CongTac c WITH (HOLDLOCK) ON c.MaNV = n.MaNV
        WHERE n.MaNV = @TrainerId AND n.ChucVu = N'HLV' AND n.DangLamViec = 1 AND c.MaCN = @BranchId
          AND c.NgayBatDau <= @Day AND (c.NgayKetThuc IS NULL OR c.NgayKetThuc >= @Day);
        IF @trainerLock IS NULL THROW 50205, 'This trainer is not assigned to this branch on the selected date.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.AvailableTrainingPlans(@subject, @Day)
                       WHERE invoiceId = @InvoiceId AND planId = @PlanId)
            THROW 50206, 'The selected PT plan has no sessions available on this date.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.AvailableTrainingSlots(@BranchId, @Day, @subject, @now, @TrainerId)
                       WHERE slotHour = @Hour)
            THROW 50207, 'This time is no longer available. Choose another session.', 1;
        INSERT dbo.LichHenPT (MaHD, MaGoi, MaNV, MaCN, NgayGioTap, TrangThai)
        VALUES (@InvoiceId, @PlanId, @TrainerId, @BranchId, DATEADD(hour, @Hour, CONVERT(datetime2(0), @Day)), N'Đã đặt');
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() IN (2601, 2627) THROW 50207, 'This time is no longer available. Choose another session.', 1;
        THROW;
    END CATCH;
END;
GO
GRANT EXECUTE ON dbo.BookTrainingSession TO fitlife_app;
GO
