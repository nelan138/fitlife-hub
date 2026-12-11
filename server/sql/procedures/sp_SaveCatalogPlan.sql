CREATE OR ALTER PROCEDURE dbo.sp_SaveCatalogPlan @Id int, @Name nvarchar(100),
    @Branch int, @Service int, @Months tinyint, @Price int, @Sessions tinyint
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM DichVu WHERE MaDV=@Service
        AND ((TenDV=N'PT 1-1' AND @Sessions IS NOT NULL) OR (TenDV<>N'PT 1-1' AND @Sessions IS NULL)))
        THROW 50000, 'Session allowance must match the service.', 1;
    IF EXISTS (SELECT 1 FROM ChiTietHD_GDV WHERE MaGoi=@Id)
        AND EXISTS (SELECT 1 FROM GoiDichVu WHERE MaGoi=@Id
          AND (MaCN<>@Branch OR MaDV<>@Service OR ThoiHan<>@Months OR ISNULL(SoBuoiPT,0)<>ISNULL(@Sessions,0)))
        THROW 50000, 'Purchased plan terms are fixed.', 1;
    IF @Id IS NULL
        INSERT dbo.GoiDichVu (TenGoi,MaCN,MaDV,ThoiHan,GiaTien,SoBuoiPT) VALUES (@Name,@Branch,@Service,@Months,@Price,@Sessions);
    ELSE
    BEGIN
        UPDATE dbo.GoiDichVu SET TenGoi=@Name,MaCN=@Branch,MaDV=@Service,ThoiHan=@Months,GiaTien=@Price,SoBuoiPT=@Sessions WHERE MaGoi=@Id;
        IF @@ROWCOUNT=0 THROW 50000, 'Plan not found.', 1;
    END;
    SELECT ISNULL(@Id,CONVERT(int,SCOPE_IDENTITY())) AS id;
END;
GO
