CREATE OR ALTER PROCEDURE dbo.GetBranchVisits @ActorId int, @Role varchar(20), @Hour int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @branch int = dbo.CurrentBranch(@ActorId), @day date = dbo.ClubNow();
    IF @Role <> 'reception' OR @branch IS NULL THROW 50201, 'No current reception branch is assigned.', 1;
    IF @Hour NOT BETWEEN 0 AND 23 THROW 50223, 'Choose an hour from 0 to 23.', 1;
    EXEC dbo.CloseExpiredVisits @ActorId, @Role;
    DECLARE @from datetime2(0) = DATEADD(hour, COALESCE(@Hour, 0), CONVERT(datetime2(0), @day));
    DECLARE @until datetime2(0) = DATEADD(hour, CASE WHEN @Hour IS NULL THEN 24 ELSE 1 END, @from);
    SELECT TenCN AS branch, CONVERT(char(10), @day, 23) AS day FROM dbo.ChiNhanh WHERE MaCN = @branch;
    SELECT v.MaHV AS memberId, h.HoTen AS member, v.ThietBi AS gate, CONVERT(char(23), CONVERT(datetime2(3), v.ThoiGianVao), 121) AS entered,
           CONVERT(char(23), CONVERT(datetime2(3), v.ThoiGianRa), 121) AS exited
    FROM dbo.CheckIn v JOIN dbo.HoiVien h ON h.MaHV = v.MaHV
    WHERE v.MaCN = @branch AND v.ThoiGianVao >= @from AND v.ThoiGianVao < @until
    ORDER BY v.ThoiGianVao DESC, v.MaHV;
END;
GO
GRANT EXECUTE ON dbo.GetBranchVisits TO fitlife_app;
GO
