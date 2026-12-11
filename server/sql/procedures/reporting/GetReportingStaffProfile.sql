CREATE OR ALTER PROCEDURE dbo.GetReportingStaffProfile
    @ActorId int, @Role varchar(20), @EmployeeId int, @Month date = NULL
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.RequireReportingStaff @ActorId, @Role, 'manager,executive,trainer,sales,reception';
    DECLARE @Branch int = dbo.CurrentBranch(@ActorId);
    IF NOT EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = @EmployeeId AND
        (@Role = 'executive' OR MaNV = @ActorId OR (@Role = 'manager' AND DangLamViec = 1 AND dbo.CurrentBranch(MaNV) = @Branch)))
        THROW 50404, 'This staff profile is unavailable to your account.', 1;
    SET @Month = ISNULL(@Month, CAST(dbo.ClubNow() AS date));
    IF YEAR(@Month) = 9999 THROW 50400, 'Choose a month before the year 9999.', 1;
    SET @Month = DATEFROMPARTS(YEAR(@Month), MONTH(@Month), 1);

    SELECT n.MaNV AS id, n.HoTen AS name, n.ChucVu AS jobTitle, n.SDT AS phone, n.DangLamViec AS active,
           CASE WHEN n.DangLamViec = 1 AND (@Role = 'executive' OR @ActorId = @EmployeeId) THEN n.LuongCoBan END AS salary,
           b.MaCN AS branchId, b.TenCN AS branch, a.Email AS email
    FROM dbo.NhanVien n LEFT JOIN dbo.ChiNhanh b ON n.DangLamViec = 1 AND b.MaCN = dbo.CurrentBranch(n.MaNV)
    LEFT JOIN dbo.TaiKhoan a ON a.MaNV = n.MaNV WHERE n.MaNV = @EmployeeId;

    SELECT b.MaCN AS branchId, b.TenCN AS branch, CONVERT(char(10), a.NgayBatDau, 23) AS starts,
           CONVERT(char(10), a.NgayKetThuc, 23) AS ends
    FROM dbo.CongTac a JOIN dbo.ChiNhanh b ON b.MaCN = a.MaCN
    WHERE a.MaNV = @EmployeeId AND (@Role <> 'manager' OR @ActorId = @EmployeeId OR a.MaCN = @Branch)
    ORDER BY a.NgayBatDau DESC, b.MaCN;

    IF EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = @EmployeeId AND ChucVu = N'HLV')
    BEGIN
        SELECT COUNT(*) AS sessions, COUNT(DiemDanhGia) AS reviews, CAST(AVG(CAST(DiemDanhGia AS decimal(8,4))) AS decimal(3,2)) AS rating
        FROM dbo.LichHenPT WHERE MaNV = @EmployeeId AND TrangThai = N'Đã hoàn thành'
            AND (@Role <> 'manager' OR MaCN = @Branch);

        SELECT b.MaCN AS branchId, b.TenCN AS branch, COUNT(*) AS sessions,
               COUNT(s.DiemDanhGia) AS reviews, CAST(AVG(CAST(s.DiemDanhGia AS decimal(8,4))) AS decimal(3,2)) AS rating,
               CASE WHEN @Role <> 'manager' THEN SUM(s.commission) END AS commission
        FROM dbo.ReportingTrainerSessions(@Month) s JOIN dbo.ChiNhanh b ON b.MaCN = s.MaCN
        WHERE s.MaNV = @EmployeeId AND (@Role <> 'manager' OR s.MaCN = @Branch)
        GROUP BY b.MaCN, b.TenCN ORDER BY b.TenCN, b.MaCN;
    END
    ELSE
    BEGIN
        SELECT 0 AS sessions, 0 AS reviews, CAST(NULL AS decimal(3,2)) AS rating WHERE 1 = 0;
        SELECT 0 AS branchId WHERE 1 = 0;
    END

    SELECT MaCN AS id, TenCN AS name FROM dbo.ChiNhanh
    WHERE @Role = 'executive' AND EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = @EmployeeId AND DangLamViec = 1)
      AND (dbo.CurrentBranch(@EmployeeId) IS NULL OR MaCN <> dbo.CurrentBranch(@EmployeeId))
    ORDER BY TenCN, MaCN;
END;
GO
GRANT EXECUTE ON dbo.GetReportingStaffProfile TO fitlife_app;
GO
