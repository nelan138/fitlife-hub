CREATE OR ALTER PROCEDURE dbo.EndEmployment @ActorId int, @Role varchar(20), @EmployeeId int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        EXEC dbo.RequireEmploymentExecutive @ActorId, @Role;
        IF @EmployeeId = @ActorId THROW 50409, 'You cannot end your own employment.', 1;
        DECLARE @active bit, @job nvarchar(20), @today date = dbo.ClubNow();
        SELECT @active = DangLamViec, @job = ChucVu FROM dbo.NhanVien WITH (UPDLOCK, HOLDLOCK) WHERE MaNV = @EmployeeId;
        IF @active IS NULL THROW 50404, 'Employee not found.', 1;
        IF @active = 1
        BEGIN
            IF @job = N'HLV' AND EXISTS (SELECT 1 FROM dbo.LichHenPT WHERE MaNV = @EmployeeId AND TrangThai = N'Đã đặt')
                THROW 50409, 'This trainer has booked sessions. Complete or cancel them before ending employment.', 1;
            DELETE dbo.CongTac WHERE MaNV = @EmployeeId AND NgayBatDau > @today;
            UPDATE dbo.CongTac SET NgayKetThuc = @today WHERE MaNV = @EmployeeId AND NgayBatDau <= @today
                AND (NgayKetThuc IS NULL OR NgayKetThuc > @today);
            UPDATE dbo.NhanVien SET DangLamViec = 0 WHERE MaNV = @EmployeeId;
        END;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO
GRANT EXECUTE ON dbo.EndEmployment TO fitlife_app;
GO
