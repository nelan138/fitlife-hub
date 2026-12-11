CREATE OR ALTER PROCEDURE dbo.CloseExpiredVisits @ActorId int, @Role varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role NOT IN ('system','member','reception') THROW 50213, 'Gate access is unavailable for this account.', 1;
    DECLARE @now datetime2 = dbo.ClubNow(), @branch int = dbo.CurrentBranch(@ActorId);
    -- Use each entry's date so an offline night never extends a visit into the following day.
    UPDATE v SET ThoiGianRa = deadline.closes
    FROM dbo.CheckIn v JOIN dbo.ChiNhanh b ON b.MaCN = v.MaCN
    CROSS APPLY (VALUES (DATEADD(second, DATEDIFF(second, CAST('00:00' AS time), b.GioDongCua),
                                        CONVERT(datetime2(0), CONVERT(date, v.ThoiGianVao))))) deadline(closes)
    WHERE v.ThoiGianRa IS NULL AND deadline.closes <= @now
      AND (@Role = 'system' OR (@Role = 'member' AND v.MaHV = @ActorId) OR (@Role = 'reception' AND v.MaCN = @branch));
END;
GO
GRANT EXECUTE ON dbo.CloseExpiredVisits TO fitlife_app;
GO
