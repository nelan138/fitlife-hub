CREATE OR ALTER PROCEDURE dbo.RequireReportingStaff
    @ActorId int, @Role varchar(20), @AllowedRoles varchar(80)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (
        SELECT 1 FROM dbo.NhanVien
        WHERE MaNV = @ActorId AND DangLamViec = 1
          AND CHARINDEX(',' + @Role + ',', ',' + @AllowedRoles + ',') > 0
          AND @Role = CASE ChucVu
              WHEN N'Lễ tân' THEN 'reception'
              WHEN N'HLV' THEN 'trainer'
              WHEN N'Nhân viên bán hàng' THEN 'sales'
              WHEN N'Quản lý chi nhánh' THEN 'manager'
              WHEN N'Ban giám đốc' THEN 'executive'
          END
    )
        THROW 50403, 'You do not have permission to access this report or action.', 1;
END;
GO
