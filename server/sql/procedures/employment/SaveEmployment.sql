CREATE OR ALTER PROCEDURE dbo.SaveEmployment
    @ActorId int, @Role varchar(20), @EmployeeId int = NULL, @Name nvarchar(100), @Phone varchar(10),
    @Email varchar(100) = NULL, @Job varchar(20) = NULL, @Salary decimal(12,0) = NULL, @BranchId int = NULL,
    @PasswordHash varchar(512) = NULL, @RequestId uniqueidentifier = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        EXEC dbo.RequireEmploymentExecutive @ActorId, @Role;
        DECLARE @hiring bit = CASE WHEN @EmployeeId IS NULL THEN 1 ELSE 0 END, @today date = dbo.ClubNow();
        DECLARE @active bit, @accountEmail varchar(100), @title nvarchar(20);
        IF @hiring = 1
        BEGIN
            IF @RequestId IS NULL THROW 50400, 'A hire request ID is required.', 1;
            SELECT @EmployeeId = EmployeeId FROM dbo.EmployeeHireRequest WITH (UPDLOCK, HOLDLOCK)
            WHERE ExecutiveId = @ActorId AND RequestId = @RequestId;
            IF @EmployeeId IS NOT NULL
            BEGIN
                COMMIT;
                SELECT @EmployeeId AS id;
                RETURN;
            END;
            SET @title = CASE @Job WHEN 'reception' THEN N'Lễ tân' WHEN 'trainer' THEN N'HLV'
                         WHEN 'manager' THEN N'Quản lý chi nhánh' WHEN 'sales' THEN N'Nhân viên bán hàng' END;
            IF @title IS NULL OR @Salary IS NULL OR @Salary <= 0
                THROW 50400, 'Choose a staff role and a positive starting salary.', 1;
            IF NOT EXISTS (SELECT 1 FROM dbo.ChiNhanh WHERE MaCN = @BranchId)
                THROW 50400, 'Choose an existing branch.', 1;
            IF @PasswordHash IS NULL OR @Email IS NULL
                THROW 50400, 'An employee email and sign-in password are required.', 1;
        END
        ELSE
        BEGIN
            SELECT @active = DangLamViec FROM dbo.NhanVien WITH (UPDLOCK, HOLDLOCK) WHERE MaNV = @EmployeeId;
            IF @active IS NULL THROW 50404, 'Employee not found.', 1;
            IF @active = 0 THROW 50409, 'Employment has ended. Contact details cannot be changed.', 1;
            IF @Job IS NOT NULL OR @Salary IS NOT NULL OR @BranchId IS NOT NULL
                THROW 50400, 'Only contact details can be changed here.', 1;
            SELECT @accountEmail = Email FROM dbo.TaiKhoan WITH (UPDLOCK, HOLDLOCK) WHERE MaNV = @EmployeeId;
            IF @accountEmail IS NOT NULL AND (@Email IS NULL OR @PasswordHash IS NOT NULL)
                THROW 50400, 'Enter a sign-in email to update employee contact details.', 1;
            IF @accountEmail IS NULL AND (@Email IS NULL AND @PasswordHash IS NOT NULL OR @Email IS NOT NULL AND @PasswordHash IS NULL)
                THROW 50400, 'Supply both email and password to enable employee sign-in.', 1;
        END;
        IF NULLIF(TRIM(@Name), '') IS NULL OR @Phone IS NULL OR LEN(@Phone) <> 10 OR @Phone LIKE '%[^0-9]%'
            THROW 50400, 'Enter a full name and a 10-digit phone number.', 1;
        IF EXISTS (SELECT 1 FROM dbo.NhanVien WITH (UPDLOCK, HOLDLOCK)
                   WHERE SDT = @Phone AND (@EmployeeId IS NULL OR MaNV <> @EmployeeId))
            THROW 50409, 'That phone number is already assigned to an employee.', 1;
        IF @Email IS NOT NULL AND (EXISTS (SELECT 1 FROM dbo.TaiKhoan WITH (UPDLOCK, HOLDLOCK)
                    WHERE Email = @Email AND (MaNV IS NULL OR @EmployeeId IS NULL OR MaNV <> @EmployeeId))
                OR EXISTS (SELECT 1 FROM dbo.HoiVien WITH (UPDLOCK, HOLDLOCK) WHERE Email = @Email))
            THROW 50409, 'That email is already in use.', 1;
        IF @hiring = 1
        BEGIN
            INSERT dbo.NhanVien (HoTen, SDT, LuongCoBan, ChucVu) VALUES (@Name, @Phone, @Salary, @title);
            SET @EmployeeId = CONVERT(int, SCOPE_IDENTITY());
            INSERT dbo.CongTac (MaNV, MaCN, NgayBatDau) VALUES (@EmployeeId, @BranchId, @today);
            INSERT dbo.EmployeeHireRequest (ExecutiveId, RequestId, EmployeeId) VALUES (@ActorId, @RequestId, @EmployeeId);
        END
        ELSE
            UPDATE dbo.NhanVien SET HoTen = @Name, SDT = @Phone WHERE MaNV = @EmployeeId;

        IF @accountEmail IS NOT NULL
            UPDATE dbo.TaiKhoan SET Email = @Email WHERE MaNV = @EmployeeId;
        ELSE IF @Email IS NOT NULL
            INSERT dbo.TaiKhoan (Email, PasswordHash, MaNV) VALUES (@Email, @PasswordHash, @EmployeeId);
        COMMIT;
        SELECT @EmployeeId AS id;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO
GRANT EXECUTE ON dbo.SaveEmployment TO fitlife_app;
GO
