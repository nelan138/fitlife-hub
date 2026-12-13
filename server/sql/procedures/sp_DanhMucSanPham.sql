-- Web dùng: danh sách sản phẩm cho trang danh mục.
CREATE OR ALTER PROCEDURE dbo.sp_DanhMucSanPham
AS
BEGIN
  SET NOCOUNT ON;
  SELECT MaSP AS id, TenSP AS name, LoaiSP AS category, GiaBan AS price
  FROM SanPham ORDER BY TenSP, MaSP;
END;
GO
