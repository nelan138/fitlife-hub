CREATE OR ALTER PROCEDURE dbo.ReadClubCatalog @ActorId int, @Role varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role NOT IN ('member','executive') THROW 50403, 'Catalog access is unavailable for this role.', 1;
    SELECT MaCN AS id, TenCN AS name, DiaChi AS address, SDT AS phone,
        CONVERT(char(5),GioMoCua,108) AS opens, CONVERT(char(5),GioDongCua,108) AS closes,
        SucChua AS capacity FROM dbo.ChiNhanh ORDER BY TenCN;
    SELECT MaDV AS id, TenDV AS name FROM dbo.DichVu ORDER BY TenDV;
    SELECT g.MaGoi AS id, g.TenGoi AS name, g.MaCN AS branchId, g.MaDV AS serviceId,
        g.ThoiHan AS months, g.GiaTien AS price, g.SoBuoiPT AS sessions,
        CONVERT(bit,CASE WHEN EXISTS (SELECT 1 FROM dbo.ChiTietHD_GDV WHERE MaGoi=g.MaGoi) THEN 1 ELSE 0 END) AS purchased
    FROM dbo.GoiDichVu g ORDER BY g.MaCN, g.MaDV, g.ThoiHan, g.TenGoi;
    IF @Role <> 'executive' RETURN;
    SELECT MaSP AS id, TenSP AS name, LoaiSP AS category, GiaBan AS price FROM dbo.SanPham ORDER BY TenSP;
    SELECT MaCN AS branchId, MaSP AS productId, GiaBan AS price FROM dbo.TonKho;
    SELECT TenHang AS name, NguongChiTieu AS threshold FROM dbo.HangHoiVien ORDER BY NguongChiTieu;
END;
GO
GRANT EXECUTE ON dbo.ReadClubCatalog TO fitlife_app;
GO
