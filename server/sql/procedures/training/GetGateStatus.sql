CREATE OR ALTER PROCEDURE dbo.GetGateStatus @ActorId int, @Role varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role <> 'member' THROW 50213, 'Gate access is unavailable for this account.', 1;
    EXEC dbo.CloseExpiredVisits @ActorId, @Role;
    SELECT v.MaCN AS branchId, b.TenCN AS branch, CONVERT(char(23), CONVERT(datetime2(3), v.ThoiGianVao), 121) AS entered
    FROM dbo.CheckIn v JOIN dbo.ChiNhanh b ON b.MaCN = v.MaCN
    WHERE v.MaHV = @ActorId AND v.ThoiGianRa IS NULL;
END;
GO
GRANT EXECUTE ON dbo.GetGateStatus TO fitlife_app;
GO
