CREATE OR ALTER PROCEDURE dbo.GetTrainingBranches @ActorId int, @Role varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role NOT IN ('member', 'reception') THROW 50200, 'This account cannot browse training branches.', 1;
    DECLARE @localBranch int = dbo.CurrentBranch(@ActorId);
    IF @Role = 'reception' AND @localBranch IS NULL THROW 50201, 'No current reception branch is assigned.', 1;
    SELECT CONVERT(char(10), dbo.ClubNow(), 23) AS today;
    SELECT MaCN AS id, TenCN AS name, CONVERT(char(5), GioMoCua, 108) AS opens,
           CONVERT(char(5), GioDongCua, 108) AS closes
    FROM dbo.ChiNhanh WHERE @Role = 'member' OR MaCN = @localBranch
    ORDER BY TenCN, MaCN;
END;
GO
GRANT EXECUTE ON dbo.GetTrainingBranches TO fitlife_app;
GO
