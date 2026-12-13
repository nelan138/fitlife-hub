-- Web dùng: chi nhánh, dịch vụ và gói cho trang danh mục.
CREATE OR ALTER PROCEDURE dbo.sp_XemDanhMuc @VaiTro varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @VaiTro NOT IN ('member','executive') THROW 50403, 'Catalog access is unavailable for this role.', 1;
    SELECT MaCN AS id, TenCN AS name, DiaChi AS address, SDT AS phone,
        CONVERT(char(5),GioMoCua,108) AS opens, CONVERT(char(5),GioDongCua,108) AS closes,
        SucChua AS capacity FROM dbo.ChiNhanh ORDER BY TenCN;
    SELECT MaDV AS id, TenDV AS name FROM dbo.DichVu ORDER BY TenDV;
    SELECT g.MaGoi AS id, g.TenGoi AS name, g.MaCN AS branchId, g.MaDV AS serviceId,
        g.ThoiHan AS months, g.GiaTien AS price, g.SoBuoiPT AS sessions,
        CONVERT(bit,CASE WHEN EXISTS (SELECT 1 FROM dbo.ChiTietHD_GDV WHERE MaGoi=g.MaGoi) THEN 1 ELSE 0 END) AS purchased
    FROM dbo.GoiDichVu g ORDER BY g.MaCN, g.MaDV, g.ThoiHan, g.TenGoi;
    IF @VaiTro <> 'executive' RETURN;
    EXEC dbo.sp_DanhMucSanPham;
    SELECT TenHang AS name, NguongChiTieu AS threshold FROM dbo.HangHoiVien ORDER BY NguongChiTieu;
END;
GO
