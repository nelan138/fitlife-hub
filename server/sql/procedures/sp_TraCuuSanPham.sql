SET QUOTED_IDENTIFIER ON;
GO

-- Tìm sản phẩm còn trong kho của một chi nhánh, gõ tên hay loại đều được.
CREATE OR ALTER PROCEDURE sp_TraCuuSanPham
  @MaCN INT,
  @TuKhoa NVARCHAR(100)
AS
BEGIN
  SELECT S.MaSP, S.TenSP, S.LoaiSP, S.GiaBan, T.SoLuongTon
  FROM TonKho T
  JOIN SanPham S ON S.MaSP = T.MaSP
  WHERE T.MaCN = @MaCN
    AND (S.TenSP LIKE N'%' + @TuKhoa + N'%'
         OR S.LoaiSP LIKE N'%' + @TuKhoa + N'%')
  ORDER BY S.TenSP;
END;
GO
