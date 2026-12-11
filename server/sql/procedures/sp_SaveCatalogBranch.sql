CREATE OR ALTER PROCEDURE dbo.sp_SaveCatalogBranch
    @Id int, @Name nvarchar(100), @Address nvarchar(200), @Phone char(10),
    @Opens time(0), @Closes time(0), @Capacity smallint, @Template int
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF @Opens >= @Closes THROW 50000, 'Closing time must be later than opening time.', 1;
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM dbo.ChiNhanh WITH (UPDLOCK,HOLDLOCK) WHERE DiaChi=@Address AND (@Id IS NULL OR MaCN<>@Id))
        THROW 50000, 'Branch address already exists.', 1;
    IF @Id IS NULL
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.ChiNhanh) AND NOT EXISTS (SELECT 1 FROM dbo.GoiDichVu WHERE MaCN=@Template)
            THROW 50000, 'Choose an existing branch to copy its opening catalog.', 1;
        INSERT dbo.ChiNhanh (TenCN,DiaChi,SDT,GioMoCua,GioDongCua,SucChua) VALUES (@Name,@Address,@Phone,@Opens,@Closes,@Capacity);
        SET @Id=SCOPE_IDENTITY();
        INSERT dbo.GoiDichVu (TenGoi,ThoiHan,GiaTien,SoBuoiPT,MaDV,MaCN)
            SELECT TenGoi,ThoiHan,GiaTien,SoBuoiPT,MaDV,@Id FROM dbo.GoiDichVu WHERE MaCN=@Template;
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.ChiNhanh WITH (UPDLOCK,HOLDLOCK) WHERE MaCN=@Id) THROW 50000, 'Branch not found.', 1;
        IF EXISTS (SELECT 1 FROM dbo.LichHenPT WHERE MaCN=@Id AND TrangThai=N'Đã đặt' AND NgayGioTap >= GETDATE()
            AND (CONVERT(time,NgayGioTap)<@Opens OR CONVERT(time,DATEADD(HOUR,1,NgayGioTap))>@Closes))
            THROW 50000, 'A booked PT session falls outside those hours.', 1;
        IF EXISTS (SELECT 1 FROM dbo.CheckIn WHERE MaCN=@Id AND ThoiGianRa IS NULL
            AND (CONVERT(time,ThoiGianVao)<@Opens OR CONVERT(time,ThoiGianVao)>=@Closes))
            THROW 50000, 'An open visit falls outside those hours.', 1;
        UPDATE dbo.ChiNhanh SET TenCN=@Name,DiaChi=@Address,SDT=@Phone,GioMoCua=@Opens,GioDongCua=@Closes,SucChua=@Capacity WHERE MaCN=@Id;
    END;
    COMMIT;
    SELECT @Id AS id;
END;
GO
