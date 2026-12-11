CREATE OR ALTER PROCEDURE dbo.GetEmployment @ActorId int, @Role varchar(20), @EmployeeId int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.RequireEmploymentExecutive @ActorId, @Role;
    IF @EmployeeId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = @EmployeeId)
        THROW 50404, 'Employee not found.', 1;
    SELECT n.MaNV AS id, n.HoTen AS name, n.SDT AS phone, a.Email AS email, n.DangLamViec AS active,
           n.ChucVu AS jobTitle
    FROM dbo.NhanVien n LEFT JOIN dbo.TaiKhoan a ON a.MaNV = n.MaNV WHERE n.MaNV = @EmployeeId;
    SELECT MaCN AS id, TenCN AS name FROM dbo.ChiNhanh WHERE @EmployeeId IS NULL ORDER BY TenCN, MaCN;
END;
GO
GRANT EXECUTE ON dbo.GetEmployment TO fitlife_app;
GO
