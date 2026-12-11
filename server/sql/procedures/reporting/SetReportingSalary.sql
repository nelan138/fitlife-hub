CREATE OR ALTER PROCEDURE dbo.SetReportingSalary
    @ActorId int, @Role varchar(20), @EmployeeId int, @Salary decimal(12,0)
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.RequireReportingStaff @ActorId, @Role, 'executive';
    IF @Salary IS NULL OR @Salary <= 0 THROW 50400, 'Enter a base salary greater than zero.', 1;
    UPDATE dbo.NhanVien SET LuongCoBan = @Salary WHERE MaNV = @EmployeeId AND DangLamViec = 1;
    IF @@ROWCOUNT = 0
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = @EmployeeId)
            THROW 51010, 'Employment has ended. The base salary cannot be changed.', 1;
        THROW 50404, 'This staff profile is unavailable to your account.', 1;
    END
END;
GO
GRANT EXECUTE ON dbo.SetReportingSalary TO fitlife_app;
GO
