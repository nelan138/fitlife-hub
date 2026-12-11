CREATE OR ALTER PROCEDURE dbo.SearchMembers
    @ActorId int, @Role varchar(20), @Query nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Role NOT IN ('reception','sales','manager') THROW 50403, 'Member search requires checkout access.', 1;
    SELECT TOP (40) MaHV AS id, HoTen AS name, SDT AS phone
    FROM dbo.HoiVien
    WHERE @Query = '' OR CONVERT(varchar(12), MaHV) = @Query OR SDT = @Query OR CCCD = @Query
       OR LEFT(HoTen, LEN(@Query)) = @Query
    ORDER BY CASE WHEN CONVERT(varchar(12), MaHV) = @Query THEN 0 ELSE 1 END, HoTen, MaHV;
END;
GO
GRANT EXECUTE ON dbo.SearchMembers TO fitlife_app;
GO
