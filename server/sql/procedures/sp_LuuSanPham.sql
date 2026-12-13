-- Web dùng: thêm hoặc sửa sản phẩm.
CREATE OR ALTER PROCEDURE dbo.sp_LuuSanPham @MaSP int, @TenSP nvarchar(100),
    @LoaiSP nvarchar(20), @GiaBan int
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaSP IS NULL
        INSERT dbo.SanPham (TenSP,LoaiSP,GiaBan) VALUES (@TenSP,@LoaiSP,@GiaBan);
    ELSE
    BEGIN
        UPDATE dbo.SanPham SET TenSP=@TenSP,LoaiSP=@LoaiSP,GiaBan=@GiaBan WHERE MaSP=@MaSP;
        IF @@ROWCOUNT=0 THROW 50000, 'Product not found.', 1;
    END;
    SELECT ISNULL(@MaSP,CONVERT(int,SCOPE_IDENTITY())) AS id;
END;
GO
