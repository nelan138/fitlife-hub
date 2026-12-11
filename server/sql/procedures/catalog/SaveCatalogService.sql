CREATE OR ALTER PROCEDURE dbo.SaveCatalogService @ActorId int, @Role varchar(20), @Id int, @Name nvarchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role <> 'executive' THROW 50403, 'Executive access required.', 1;
    IF @Id IS NULL INSERT dbo.DichVu (TenDV) VALUES (@Name);
    ELSE
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.DichVu WHERE MaDV=@Id AND TenDV=N'PT 1-1') AND @Name<>N'PT 1-1'
            THROW 50409, 'PT 1-1 identifies personal training packages and retains its name.', 1;
        UPDATE dbo.DichVu SET TenDV=@Name WHERE MaDV=@Id;
        IF @@ROWCOUNT=0 THROW 50404, 'Service not found.', 1;
    END;
    SELECT ISNULL(@Id,CONVERT(int,SCOPE_IDENTITY())) AS id;
END;
GO
GRANT EXECUTE ON dbo.SaveCatalogService TO fitlife_app;
GO
