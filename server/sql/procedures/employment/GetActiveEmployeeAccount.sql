CREATE OR ALTER PROCEDURE dbo.GetActiveEmployeeAccount @ActorId int, @Role varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT n.HoTen AS name
    FROM dbo.NhanVien n JOIN dbo.TaiKhoan a ON a.MaNV = n.MaNV
    WHERE n.MaNV = @ActorId AND n.DangLamViec = 1
      AND n.ChucVu = CASE @Role WHEN 'trainer' THEN N'HLV' WHEN 'reception' THEN N'Lễ tân'
                    WHEN 'sales' THEN N'Nhân viên bán hàng' WHEN 'manager' THEN N'Quản lý chi nhánh'
                    WHEN 'executive' THEN N'Ban giám đốc' END;
END;
GO
GRANT EXECUTE ON dbo.GetActiveEmployeeAccount TO fitlife_app;
GO
