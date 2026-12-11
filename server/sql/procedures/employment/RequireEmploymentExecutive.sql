CREATE OR ALTER PROCEDURE dbo.RequireEmploymentExecutive @ActorId int, @Role varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF ISNULL(@Role, '') <> 'executive' OR NOT EXISTS (
        SELECT 1 FROM dbo.NhanVien WITH (HOLDLOCK)
        WHERE MaNV = @ActorId AND DangLamViec = 1 AND ChucVu = N'Ban giám đốc'
    ) THROW 50403, 'An active executive account is required.', 1;
END;
GO
