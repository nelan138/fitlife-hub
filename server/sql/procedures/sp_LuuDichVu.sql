-- Web dùng: thêm hoặc sửa dịch vụ.
CREATE OR ALTER PROCEDURE dbo.sp_LuuDichVu @MaDV int, @TenDV nvarchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaDV IS NULL INSERT dbo.DichVu (TenDV) VALUES (@TenDV);
    ELSE
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.DichVu WHERE MaDV=@MaDV AND TenDV=N'PT 1-1') AND @TenDV<>N'PT 1-1'
            THROW 50000, 'PT 1-1 identifies personal training packages and retains its name.', 1;
        UPDATE dbo.DichVu SET TenDV=@TenDV WHERE MaDV=@MaDV;
        IF @@ROWCOUNT=0 THROW 50000, 'Service not found.', 1;
    END;
    SELECT ISNULL(@MaDV,CONVERT(int,SCOPE_IDENTITY())) AS id;
END;
GO
