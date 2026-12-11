CREATE OR ALTER PROCEDURE dbo.GetLoginAccount @Email varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.PasswordHash, COALESCE(a.MaHV, a.MaNV) AS ProfileId,
           COALESCE(m.HoTen, e.HoTen) AS DisplayName,
           CASE WHEN a.MaHV IS NOT NULL THEN 'member' ELSE
               CASE e.ChucVu
                   WHEN N'Lễ tân' THEN 'reception'
                   WHEN N'HLV' THEN 'trainer'
                   WHEN N'Nhân viên bán hàng' THEN 'sales'
                   WHEN N'Quản lý chi nhánh' THEN 'manager'
                   WHEN N'Ban giám đốc' THEN 'executive'
               END
           END AS AccountRole
    FROM dbo.TaiKhoan a
    LEFT JOIN dbo.HoiVien m ON m.MaHV = a.MaHV
    LEFT JOIN dbo.NhanVien e ON e.MaNV = a.MaNV
    WHERE a.Email = @Email AND (a.MaHV IS NOT NULL OR e.DangLamViec = 1);
END;
GO
GRANT EXECUTE ON dbo.GetLoginAccount TO fitlife_app;
GO
