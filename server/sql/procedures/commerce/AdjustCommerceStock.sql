CREATE OR ALTER PROCEDURE dbo.AdjustCommerceStock
    @ActorId int, @Role varchar(20), @ProductId int, @Kind varchar(10), @Delta int, @RequestId uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Role IS NULL OR @Role <> 'manager' THROW 50117, 'Only a branch manager can change stock.', 1;
    IF @Kind IS NULL OR @Kind NOT IN ('receive','adjust') OR @Delta IS NULL OR @Delta = 0 OR (@Kind = 'receive' AND @Delta < 1) OR @RequestId IS NULL
        THROW 50118, 'Enter a nonzero stock change. Receipts require a positive quantity.', 1;
    BEGIN TRANSACTION;
    DECLARE @branch int, @now datetime2(0) = dbo.ClubNow(), @new bigint, @stock int, @price decimal(12,0);
    SELECT @branch = ct.MaCN FROM dbo.CongTac ct WITH (HOLDLOCK)
    WHERE ct.MaNV = @ActorId AND ct.MaCN = dbo.CurrentBranch(@ActorId)
      AND ct.NgayBatDau <= CAST(@now AS date) AND (ct.NgayKetThuc IS NULL OR ct.NgayKetThuc >= CAST(@now AS date));
    IF @branch IS NULL THROW 50101, 'Your account has no current branch assignment.', 1;
    DECLARE @lock int, @resource nvarchar(255) = CONCAT('FitLife.StockMovement.', @RequestId);
    EXEC @lock = sys.sp_getapplock @Resource = @resource, @LockMode = 'Exclusive', @LockOwner = 'Transaction';
    IF @lock < 0 THROW 50119, 'This stock change is busy. Please try again.', 1;
    IF EXISTS (SELECT 1 FROM dbo.StockMovement WHERE RequestId = @RequestId)
    BEGIN
        SELECT @new = Result FROM dbo.StockMovement WHERE RequestId = @RequestId AND MaNV = @ActorId
            AND MaCN = @branch AND MaSP = @ProductId AND Kind = @Kind AND Delta = @Delta;
        IF @new IS NULL THROW 50120, 'This reference belongs to another stock change.', 1;
    END
    ELSE
    BEGIN
        SELECT @price = GiaBan FROM dbo.SanPham WHERE MaSP = @ProductId;
        IF @price IS NULL THROW 50121, 'Product unavailable.', 1;
        SELECT @stock = SoLuongTon FROM dbo.TonKho WITH (UPDLOCK, HOLDLOCK) WHERE MaCN = @branch AND MaSP = @ProductId;
        SET @new = CAST(COALESCE(@stock, 0) AS bigint) + @Delta;
        IF @new < 0 OR @new > 2147483647 THROW 50122, 'The resulting stock count is outside the allowed range.', 1;
        IF @stock IS NULL
            INSERT dbo.TonKho (MaCN, MaSP, SoLuongTon, GiaBan) VALUES (@branch, @ProductId, @new, @price);
        ELSE
            UPDATE dbo.TonKho SET SoLuongTon = @new WHERE MaCN = @branch AND MaSP = @ProductId;
        INSERT dbo.StockMovement (RequestId, MaNV, MaCN, MaSP, Kind, Delta, Result, RecordedAt)
        VALUES (@RequestId, @ActorId, @branch, @ProductId, @Kind, @Delta, @new, @now);
    END;
    COMMIT;
    SELECT @ProductId AS id, CONVERT(int, @new) AS stock;
END;
GO
GRANT EXECUTE ON dbo.AdjustCommerceStock TO fitlife_app;
GO
