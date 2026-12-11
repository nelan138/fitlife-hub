CREATE OR ALTER PROCEDURE dbo.SaveCatalogTier @ActorId int, @Role varchar(20), @Name nvarchar(20), @Threshold decimal(12,0)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF @Role <> 'executive' THROW 50403, 'Executive access required.', 1;
    BEGIN TRANSACTION;
    DECLARE @lock int;
    EXEC @lock=sys.sp_getapplock @Resource='FitLife.LoyaltyWindow',@LockMode='Exclusive',@LockOwner='Transaction';
    IF @lock<0 THROW 50409, 'Loyalty totals are busy. Please retry.', 1;
    UPDATE dbo.HangHoiVien SET NguongChiTieu=@Threshold WHERE TenHang=@Name;
    IF @@ROWCOUNT=0 THROW 50404, 'Membership tier not found.', 1;
    IF EXISTS (SELECT 1 FROM dbo.HangHoiVien a CROSS JOIN dbo.HangHoiVien b
        WHERE ((a.TenHang='Silver' AND b.TenHang='Gold') OR (a.TenHang='Gold' AND b.TenHang='Platinum'))
        AND a.NguongChiTieu >= b.NguongChiTieu) THROW 50409, 'Thresholds must increase from Silver to Gold to Platinum.', 1;
    UPDATE m SET TenHang=(SELECT TOP (1) TenHang FROM dbo.HangHoiVien WHERE NguongChiTieu <= m.TongChiTieu12T ORDER BY NguongChiTieu DESC)
    FROM dbo.HoiVien m;
    COMMIT;
    SELECT @Name AS name;
END;
GO
GRANT EXECUTE ON dbo.SaveCatalogTier TO fitlife_app;
GO
