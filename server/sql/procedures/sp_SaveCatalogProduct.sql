CREATE OR ALTER PROCEDURE dbo.sp_SaveCatalogProduct @Id int, @Name nvarchar(100),
    @Category nvarchar(20), @Price int
AS
BEGIN
    SET NOCOUNT ON;
    IF @Id IS NULL
        INSERT dbo.SanPham (TenSP,LoaiSP,GiaBan) VALUES (@Name,@Category,@Price);
    ELSE
    BEGIN
        UPDATE dbo.SanPham SET TenSP=@Name,LoaiSP=@Category,GiaBan=@Price WHERE MaSP=@Id;
        IF @@ROWCOUNT=0 THROW 50000, 'Product not found.', 1;
    END;
    SELECT ISNULL(@Id,CONVERT(int,SCOPE_IDENTITY())) AS id;
END;
GO
