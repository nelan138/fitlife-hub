-- Web dùng: thêm hoặc sửa chi nhánh.
CREATE OR ALTER PROCEDURE dbo.sp_LuuChiNhanh
    @MaCN int, @TenCN nvarchar(100), @DiaChi nvarchar(200), @SDT char(10),
    @GioMoCua time(0), @GioDongCua time(0), @SucChua smallint, @MaCNMau int
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF @GioMoCua >= @GioDongCua THROW 50000, 'Closing time must be later than opening time.', 1;
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM dbo.ChiNhanh WITH (UPDLOCK,HOLDLOCK) WHERE DiaChi=@DiaChi AND (@MaCN IS NULL OR MaCN<>@MaCN))
        THROW 50000, 'Branch address already exists.', 1;
    IF @MaCN IS NULL
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.ChiNhanh) AND NOT EXISTS (SELECT 1 FROM dbo.GoiDichVu WHERE MaCN=@MaCNMau)
            THROW 50000, 'Choose an existing branch to copy its opening catalog.', 1;
        INSERT dbo.ChiNhanh (TenCN,DiaChi,SDT,GioMoCua,GioDongCua,SucChua) VALUES (@TenCN,@DiaChi,@SDT,@GioMoCua,@GioDongCua,@SucChua);
        SET @MaCN=SCOPE_IDENTITY();
        INSERT dbo.GoiDichVu (TenGoi,ThoiHan,GiaTien,SoBuoiPT,MaDV,MaCN)
            SELECT TenGoi,ThoiHan,GiaTien,SoBuoiPT,MaDV,@MaCN FROM dbo.GoiDichVu WHERE MaCN=@MaCNMau;
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.ChiNhanh WITH (UPDLOCK,HOLDLOCK) WHERE MaCN=@MaCN) THROW 50000, 'Branch not found.', 1;
        IF EXISTS (SELECT 1 FROM dbo.LichHenPT WHERE MaCN=@MaCN AND TrangThai=N'Đã đặt' AND NgayGioTap >= GETDATE()
            AND (CONVERT(time,NgayGioTap)<@GioMoCua OR CONVERT(time,DATEADD(HOUR,1,NgayGioTap))>@GioDongCua))
            THROW 50000, 'A booked PT session falls outside those hours.', 1;
        IF EXISTS (SELECT 1 FROM dbo.CheckIn WHERE MaCN=@MaCN AND ThoiGianRa IS NULL
            AND (CONVERT(time,ThoiGianVao)<@GioMoCua OR CONVERT(time,ThoiGianVao)>=@GioDongCua))
            THROW 50000, 'An open visit falls outside those hours.', 1;
        UPDATE dbo.ChiNhanh SET TenCN=@TenCN,DiaChi=@DiaChi,SDT=@SDT,GioMoCua=@GioMoCua,GioDongCua=@GioDongCua,SucChua=@SucChua WHERE MaCN=@MaCN;
    END;
    COMMIT;
    SELECT @MaCN AS id;
END;
GO
