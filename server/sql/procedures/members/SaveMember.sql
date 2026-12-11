CREATE OR ALTER PROCEDURE dbo.SaveMember
    @ActorId int, @Role varchar(20), @MemberId int = NULL, @Name nvarchar(100), @Phone varchar(10),
    @Email varchar(100), @NationalId varchar(12), @Gender nvarchar(5), @BirthDate date,
    @PasswordHash varchar(512) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Role <> 'reception' THROW 50403, 'Only reception can update member records.', 1;
    BEGIN TRANSACTION;
    DECLARE @Joined date = dbo.ClubNow(), @HasAccount bit = 0;
    IF @MemberId IS NOT NULL
    BEGIN
        SELECT @Joined = NgayDangKy FROM dbo.HoiVien WITH (UPDLOCK, HOLDLOCK) WHERE MaHV = @MemberId;
        IF @@ROWCOUNT = 0 THROW 50404, 'Member not found.', 1;
        IF EXISTS (SELECT 1 FROM dbo.TaiKhoan WHERE MaHV = @MemberId) SET @HasAccount = 1;
    END;
    IF @BirthDate >= @Joined THROW 50400, 'Date of birth must be earlier than the registration date.', 1;
    IF @Email IS NULL AND (@HasAccount = 1 OR @PasswordHash IS NOT NULL)
        THROW 50400, 'An email address is required for member sign-in.', 1;
    IF @HasAccount = 1 AND @PasswordHash IS NOT NULL
        THROW 50400, 'This member already has a sign-in account.', 1;
    IF EXISTS (SELECT 1 FROM dbo.HoiVien WITH (UPDLOCK, HOLDLOCK) WHERE MaHV <> ISNULL(@MemberId, 0)
        AND (SDT = @Phone OR CCCD = @NationalId OR Email = @Email))
        THROW 50409, 'That phone number, national ID or email already belongs to another member.', 1;
    IF EXISTS (SELECT 1 FROM dbo.TaiKhoan WITH (UPDLOCK, HOLDLOCK)
        WHERE Email = @Email AND (MaHV IS NULL OR MaHV <> ISNULL(@MemberId, 0)))
        THROW 50409, 'That email is already used for another account.', 1;
    IF @MemberId IS NULL
    BEGIN
        INSERT dbo.HoiVien (HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy)
        VALUES (@Name, @Phone, @Email, @NationalId, @Gender, @BirthDate, @Joined);
        SET @MemberId = SCOPE_IDENTITY();
    END
    ELSE
        UPDATE dbo.HoiVien SET HoTen = @Name, SDT = @Phone, Email = @Email,
            CCCD = @NationalId, GioiTinh = @Gender, NgaySinh = @BirthDate WHERE MaHV = @MemberId;
    IF @HasAccount = 1 UPDATE dbo.TaiKhoan SET Email = @Email WHERE MaHV = @MemberId;
    IF @PasswordHash IS NOT NULL
        INSERT dbo.TaiKhoan (MaHV, Email, PasswordHash) VALUES (@MemberId, @Email, @PasswordHash);
    COMMIT;
    SELECT @MemberId AS id;
END;
GO
GRANT EXECUTE ON dbo.SaveMember TO fitlife_app;
GO
