-- Web dùng: sửa ngưỡng chi tiêu của hạng rồi xếp hạng lại hội viên.
CREATE OR ALTER PROCEDURE dbo.sp_LuuHangHoiVien @TenHang nvarchar(20), @NguongChiTieu int
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    DECLARE @KetQuaKhoa int;
    EXEC @KetQuaKhoa=sys.sp_getapplock @Resource='FitLife.LoyaltyWindow',@LockMode='Exclusive',@LockOwner='Transaction';
    IF @KetQuaKhoa<0 THROW 50000, 'Loyalty totals are busy. Please retry.', 1;
    UPDATE dbo.HangHoiVien SET NguongChiTieu=@NguongChiTieu WHERE TenHang=@TenHang;
    IF @@ROWCOUNT=0 INSERT dbo.HangHoiVien (TenHang,NguongChiTieu) VALUES (@TenHang,@NguongChiTieu);
    IF EXISTS (SELECT 1 FROM dbo.HangHoiVien a CROSS JOIN dbo.HangHoiVien b
        WHERE ((a.TenHang='Silver' AND b.TenHang='Gold') OR (a.TenHang IN ('Silver','Gold') AND b.TenHang='Platinum'))
        AND a.NguongChiTieu >= b.NguongChiTieu) THROW 50000, 'Thresholds must increase from Silver to Gold to Platinum.', 1;
    UPDATE m SET TenHang=(SELECT TOP (1) TenHang FROM dbo.HangHoiVien WHERE NguongChiTieu <= m.TongChiTieu12T ORDER BY NguongChiTieu DESC)
    FROM dbo.HoiVien m;
    COMMIT;
    SELECT @TenHang AS name;
END;
GO
