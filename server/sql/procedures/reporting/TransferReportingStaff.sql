CREATE OR ALTER PROCEDURE dbo.TransferReportingStaff
    @ActorId int, @Role varchar(20), @EmployeeId int, @NewBranch int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    EXEC dbo.RequireReportingStaff @ActorId, @Role, 'executive';
    DECLARE @Today date = dbo.ClubNow(), @Title nvarchar(20), @Active bit, @OldBranch int, @Started date;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Booking and transfer writers both lock the trainer before inspecting assignments or sessions.
        SELECT @Title = ChucVu, @Active = DangLamViec FROM dbo.NhanVien WITH (UPDLOCK, HOLDLOCK) WHERE MaNV = @EmployeeId;
        IF @Title IS NULL THROW 50404, 'This staff profile is unavailable to your account.', 1;
        IF @Active = 0 THROW 51010, 'Employment has ended. This employee cannot be transferred.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ChiNhanh WHERE MaCN = @NewBranch)
            THROW 50400, 'Choose an existing destination branch.', 1;
        SELECT @OldBranch = MaCN, @Started = NgayBatDau FROM dbo.CongTac WITH (UPDLOCK, HOLDLOCK)
        WHERE MaNV = @EmployeeId AND NgayKetThuc IS NULL;
        IF @NewBranch = @OldBranch THROW 50400, 'Choose a branch different from the current assignment.', 1;
        IF @Title = N'HLV' AND EXISTS (SELECT 1 FROM dbo.LichHenPT WITH (UPDLOCK, HOLDLOCK)
            WHERE MaNV = @EmployeeId AND TrangThai = N'Đã đặt')
            THROW 51007, 'This trainer still has booked PT sessions. Complete or cancel those sessions before transferring.', 1;
        IF @Started >= @Today OR EXISTS (SELECT 1 FROM dbo.CongTac WHERE MaNV = @EmployeeId AND NgayKetThuc >= @Today)
            THROW 51008, 'This assignment already covers today. A new assignment can start on the next available day.', 1;
        UPDATE dbo.CongTac SET NgayKetThuc = DATEADD(day, -1, @Today)
        WHERE MaNV = @EmployeeId AND NgayKetThuc IS NULL;
        INSERT dbo.CongTac (MaNV, MaCN, NgayBatDau, NgayKetThuc) VALUES (@EmployeeId, @NewBranch, @Today, NULL);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO
GRANT EXECUTE ON dbo.TransferReportingStaff TO fitlife_app;
GO
