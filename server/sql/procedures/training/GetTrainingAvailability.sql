CREATE OR ALTER PROCEDURE dbo.GetTrainingAvailability
    @ActorId int, @Role varchar(20), @MemberId int = NULL, @BranchId int, @Day date
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @subject int = dbo.TrainingMemberId(@ActorId, @Role, @MemberId), @now datetime2 = dbo.ClubNow();
    IF @subject IS NULL THROW 50202, 'Choose a member available to this account.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.ChiNhanh WHERE MaCN = @BranchId
        AND (@Role = 'member' OR MaCN = dbo.CurrentBranch(@ActorId)))
        THROW 50203, 'Choose a branch available to this account.', 1;
    IF @Day IS NULL OR @Day < CONVERT(date, @now) THROW 50204, 'Choose today or a future date.', 1;

    SELECT invoiceId, planId, name, CONVERT(char(10), expires, 23) AS expires, remaining
    FROM dbo.AvailableTrainingPlans(@subject, @Day) ORDER BY expires, invoiceId, planId;
    SELECT trainerId, trainer, slotHour FROM dbo.AvailableTrainingSlots(@BranchId, @Day, @subject, @now, NULL)
    ORDER BY trainer, trainerId, slotHour;
END;
GO
GRANT EXECUTE ON dbo.GetTrainingAvailability TO fitlife_app;
GO
