CREATE OR ALTER PROCEDURE dbo.ScanMemberGate
    @ActorId int, @Role varchar(20), @CardId int, @BranchId int, @Gate varchar(10), @Direction varchar(5)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Role <> 'member' OR @CardId IS NULL OR @CardId <> @ActorId
        THROW 50214, 'Scan the QR code or enter the member ID on your own pass.', 1;
    IF NULLIF(TRIM(@Gate), '') IS NULL OR @Direction IS NULL OR @Direction NOT IN ('entry', 'exit')
        THROW 50215, 'Choose entry or exit and enter the gate code.', 1;
    EXEC dbo.CloseExpiredVisits @ActorId, @Role;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @memberLock int, @entered datetime2(3), @openBranch int;
        SELECT @memberLock = MaHV FROM dbo.HoiVien WITH (UPDLOCK, HOLDLOCK) WHERE MaHV = @ActorId;
        IF @memberLock IS NULL THROW 50214, 'Scan the QR code or enter the member ID on your own pass.', 1;
        DECLARE @now datetime2(0) = DATETRUNC(second, dbo.ClubNow()), @opens time(0), @closes time(0);
        SELECT @opens = GioMoCua, @closes = GioDongCua FROM dbo.ChiNhanh WHERE MaCN = @BranchId;
        IF @opens IS NULL THROW 50203, 'Choose a valid branch.', 1;
        SELECT @entered = ThoiGianVao, @openBranch = MaCN FROM dbo.CheckIn WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHV = @ActorId AND ThoiGianRa IS NULL;
        IF @Direction = 'entry'
        BEGIN
            IF @entered IS NOT NULL THROW 50216, 'You are already checked in. Scan to exit at that branch first.', 1;
            IF CONVERT(time, @now) < @opens OR CONVERT(time, @now) >= @closes
                THROW 50217, 'This branch is closed. Check its opening hours before scanning again.', 1;
            IF NOT EXISTS (SELECT 1 FROM dbo.HoaDon h JOIN dbo.ChiTietHD_GDV d ON d.MaHD = h.MaHD
                           JOIN dbo.GoiDichVu g ON g.MaGoi = d.MaGoi
                           WHERE h.MaHV = @ActorId AND CONVERT(date, @now) BETWEEN d.NgayBatDau AND DATEADD(month, g.ThoiHan, d.NgayBatDau))
                THROW 50218, 'An active plan is required for entry. Please contact reception.', 1;
            INSERT dbo.CheckIn (MaHV, MaCN, ThoiGianVao, ThietBi) VALUES (@ActorId, @BranchId, @now, @Gate);
        END
        ELSE
        BEGIN
            IF @entered IS NULL THROW 50219, 'No open visit was found. Check your visit history.', 1;
            IF @openBranch <> @BranchId THROW 50220, 'Select the branch where you checked in to record your exit.', 1;
            IF @now <= @entered THROW 50221, 'Your entry was just recorded. Scan again in a moment.', 1;
            -- A request can queue on a lock across closing time.
            DECLARE @closing datetime2(0) = DATEADD(second, DATEDIFF(second, CAST('00:00' AS time), @closes),
                                                    CONVERT(datetime2(0), CONVERT(date, @entered)));
            IF @now > @closing SET @now = @closing;
            UPDATE dbo.CheckIn SET ThoiGianRa = @now
            WHERE MaHV = @ActorId AND MaCN = @openBranch AND ThoiGianVao = @entered AND ThoiGianRa IS NULL;
        END;
        COMMIT;
        SELECT @Direction AS direction, CONVERT(char(19), @now, 120) AS recorded;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() IN (2601, 2627) THROW 50222, 'A scan was already recorded. Check your gate status before scanning again.', 1;
        THROW;
    END CATCH;
END;
GO
GRANT EXECUTE ON dbo.ScanMemberGate TO fitlife_app;
GO
