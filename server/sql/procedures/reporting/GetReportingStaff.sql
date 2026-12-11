CREATE OR ALTER PROCEDURE dbo.GetReportingStaff
    @ActorId int, @Role varchar(20), @Month date = NULL
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.RequireReportingStaff @ActorId, @Role, 'manager,executive';
    DECLARE @Branch int = dbo.CurrentBranch(@ActorId);
    IF @Role = 'manager' AND @Branch IS NULL THROW 51002, 'Your staff profile has no current branch assignment.', 1;
    SET @Month = ISNULL(@Month, CAST(dbo.ClubNow() AS date));
    IF YEAR(@Month) = 9999 THROW 50400, 'Choose a month before the year 9999.', 1;
    SET @Month = DATEFROMPARTS(YEAR(@Month), MONTH(@Month), 1);

    SELECT n.MaNV AS id, n.HoTen AS name, n.ChucVu AS jobTitle, n.SDT AS phone, n.DangLamViec AS active,
           b.MaCN AS branchId, b.TenCN AS branch
    FROM dbo.NhanVien n LEFT JOIN dbo.ChiNhanh b ON n.DangLamViec = 1 AND b.MaCN = dbo.CurrentBranch(n.MaNV)
    WHERE @Role = 'executive' OR b.MaCN = @Branch ORDER BY n.HoTen, n.MaNV;

    SELECT MaCN AS id, TenCN AS name FROM dbo.ChiNhanh
    WHERE @Role = 'executive' OR MaCN = @Branch ORDER BY TenCN, MaCN;

    IF @Role = 'executive'
    BEGIN
        SELECT MaNV, MaCN, COUNT(*) AS sessions, SUM(commission) AS commission
        INTO #Earnings FROM dbo.ReportingTrainerSessions(@Month) GROUP BY MaNV, MaCN;

        SELECT b.MaCN AS id, b.TenCN AS name, ISNULL(SUM(e.sessions), 0) AS sessions,
               ISNULL(SUM(e.commission), 0) AS commission
        FROM dbo.ChiNhanh b LEFT JOIN #Earnings e ON e.MaCN = b.MaCN
        GROUP BY b.MaCN, b.TenCN ORDER BY commission DESC, b.TenCN, b.MaCN;

        SELECT n.MaNV AS trainerId, n.HoTen AS trainer, b.MaCN AS branchId, b.TenCN AS branch,
               e.sessions, e.commission
        FROM #Earnings e JOIN dbo.NhanVien n ON n.MaNV = e.MaNV JOIN dbo.ChiNhanh b ON b.MaCN = e.MaCN
        ORDER BY e.commission DESC, n.HoTen, n.MaNV, b.MaCN;
    END
END;
GO
GRANT EXECUTE ON dbo.GetReportingStaff TO fitlife_app;
GO
