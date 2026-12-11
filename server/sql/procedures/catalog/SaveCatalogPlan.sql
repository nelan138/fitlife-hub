CREATE OR ALTER PROCEDURE dbo.SaveCatalogPlan @ActorId int, @Role varchar(20), @Id int, @Name nvarchar(100),
    @Branch int, @Service int, @Months tinyint, @Price decimal(12,0), @Sessions tinyint
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role <> 'executive' THROW 50403, 'Executive access required.', 1;
    IF @Id IS NULL
        INSERT dbo.GoiDichVu (TenGoi,MaCN,MaDV,ThoiHan,GiaTien,SoBuoiPT) VALUES (@Name,@Branch,@Service,@Months,@Price,@Sessions);
    ELSE
    BEGIN
        UPDATE dbo.GoiDichVu SET TenGoi=@Name,MaCN=@Branch,MaDV=@Service,ThoiHan=@Months,GiaTien=@Price,SoBuoiPT=@Sessions WHERE MaGoi=@Id;
        IF @@ROWCOUNT=0 THROW 50404, 'Plan not found.', 1;
    END;
    SELECT ISNULL(@Id,CONVERT(int,SCOPE_IDENTITY())) AS id;
END;
GO
GRANT EXECUTE ON dbo.SaveCatalogPlan TO fitlife_app;
GO
