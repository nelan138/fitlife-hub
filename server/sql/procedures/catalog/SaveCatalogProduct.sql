CREATE OR ALTER PROCEDURE dbo.SaveCatalogProduct @ActorId int, @Role varchar(20), @Id int, @Name nvarchar(100),
    @Category nvarchar(20), @Price decimal(12,0), @Branch int, @BranchPrice decimal(12,0)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF @Role <> 'executive' THROW 50403, 'Executive access required.', 1;
    BEGIN TRANSACTION;
    IF @Id IS NULL
    BEGIN
        INSERT dbo.SanPham (TenSP,LoaiSP,GiaBan) VALUES (@Name,@Category,@Price);
        SET @Id=SCOPE_IDENTITY();
        INSERT dbo.TonKho (MaCN,MaSP,SoLuongTon,GiaBan) SELECT MaCN,@Id,0,@Price FROM dbo.ChiNhanh;
    END
    ELSE
    BEGIN
        DECLARE @previousPrice decimal(12,0);
        SELECT @previousPrice=GiaBan FROM dbo.SanPham WITH (UPDLOCK,HOLDLOCK) WHERE MaSP=@Id;
        IF @previousPrice IS NULL THROW 50404, 'Product not found.', 1;
        UPDATE dbo.SanPham SET TenSP=@Name,LoaiSP=@Category,GiaBan=@Price WHERE MaSP=@Id;
        IF @previousPrice <> @Price
            UPDATE dbo.TonKho SET GiaBan=@Price WHERE MaSP=@Id AND GiaBan=@previousPrice;
    END;
    IF @Branch IS NOT NULL
    BEGIN
        UPDATE dbo.TonKho WITH (UPDLOCK,SERIALIZABLE) SET GiaBan=@BranchPrice WHERE MaCN=@Branch AND MaSP=@Id;
        IF @@ROWCOUNT=0 INSERT dbo.TonKho (MaCN,MaSP,SoLuongTon,GiaBan) VALUES (@Branch,@Id,0,@BranchPrice);
    END;
    COMMIT;
    SELECT @Id AS id;
END;
GO
GRANT EXECUTE ON dbo.SaveCatalogProduct TO fitlife_app;
GO
