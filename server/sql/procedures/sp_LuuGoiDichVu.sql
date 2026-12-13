-- Web dùng: thêm hoặc sửa gói dịch vụ. Gói đã bán thì không đổi được điều khoản.
CREATE OR ALTER PROCEDURE dbo.sp_LuuGoiDichVu @MaGoi int, @TenGoi nvarchar(100),
    @MaCN int, @MaDV int, @ThoiHan tinyint, @GiaTien int, @SoBuoiPT tinyint
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM DichVu WHERE MaDV=@MaDV
        AND ((TenDV=N'PT 1-1' AND @SoBuoiPT IS NOT NULL) OR (TenDV<>N'PT 1-1' AND @SoBuoiPT IS NULL)))
        THROW 50000, 'Session allowance must match the service.', 1;
    IF EXISTS (SELECT 1 FROM ChiTietHD_GDV WHERE MaGoi=@MaGoi)
        AND EXISTS (SELECT 1 FROM GoiDichVu WHERE MaGoi=@MaGoi
          AND (MaCN<>@MaCN OR MaDV<>@MaDV OR ThoiHan<>@ThoiHan OR ISNULL(SoBuoiPT,0)<>ISNULL(@SoBuoiPT,0)))
        THROW 50000, 'Purchased plan terms are fixed.', 1;
    IF @MaGoi IS NULL
        INSERT dbo.GoiDichVu (TenGoi,MaCN,MaDV,ThoiHan,GiaTien,SoBuoiPT) VALUES (@TenGoi,@MaCN,@MaDV,@ThoiHan,@GiaTien,@SoBuoiPT);
    ELSE
    BEGIN
        UPDATE dbo.GoiDichVu SET TenGoi=@TenGoi,MaCN=@MaCN,MaDV=@MaDV,ThoiHan=@ThoiHan,GiaTien=@GiaTien,SoBuoiPT=@SoBuoiPT WHERE MaGoi=@MaGoi;
        IF @@ROWCOUNT=0 THROW 50000, 'Plan not found.', 1;
    END;
    SELECT ISNULL(@MaGoi,CONVERT(int,SCOPE_IDENTITY())) AS id;
END;
GO
