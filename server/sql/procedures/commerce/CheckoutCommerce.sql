CREATE OR ALTER PROCEDURE dbo.CheckoutCommerce
    @ActorId int, @Role varchar(20), @Kind varchar(10), @MemberId int, @Payment nvarchar(10),
    @Discount decimal(12,0), @RequestId uniqueidentifier, @Lines nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @Kind IS NULL OR @Role IS NULL OR NOT ((@Kind = 'plan' AND @Role IN ('reception','manager'))
       OR (@Kind = 'retail' AND @Role IN ('sales','manager')))
        THROW 50104, 'You cannot issue this type of invoice.', 1;
    IF @Payment IS NULL OR @Payment NOT IN (N'Tiền mặt', N'VNPay', N'Thẻ') OR @Discount IS NULL OR @Discount < 0
        THROW 50105, 'Choose a payment method and a nonnegative discount.', 1;
    IF @RequestId IS NULL OR ISNULL(ISJSON(@Lines, ARRAY), 0) = 0 THROW 50106, 'Invalid invoice request.', 1;

    DECLARE @items TABLE (id int, quantity int, starts date, quotedPrice decimal(12,0), price decimal(12,0));
    INSERT @items (id, quantity, starts, quotedPrice)
    SELECT id, quantity, starts, quotedPrice FROM OPENJSON(@Lines) WITH (
        id int, quantity int, starts date, quotedPrice decimal(12,0)
    );
    IF NOT EXISTS (SELECT 1 FROM @items) OR EXISTS (SELECT 1 FROM @items GROUP BY id HAVING COUNT(*) > 1)
       OR EXISTS (SELECT 1 FROM @items WHERE id IS NULL OR id <= 0 OR quantity IS NULL OR quotedPrice IS NULL OR quotedPrice <= 0
                  OR (@Kind = 'retail' AND (quantity NOT BETWEEN 1 AND 32767 OR starts IS NOT NULL))
                  OR (@Kind = 'plan' AND (quantity <> 1 OR starts IS NULL)))
        THROW 50107, 'Check the invoice items, quantities and start dates.', 1;

    BEGIN TRANSACTION;
    DECLARE @lock int, @resource nvarchar(255) = CONCAT('FitLife.Checkout.', @RequestId);
    EXEC @lock = sys.sp_getapplock @Resource = @resource, @LockMode = 'Exclusive', @LockOwner = 'Transaction';
    IF @lock < 0 THROW 50108, 'This checkout is busy. Please try again.', 1;
    DECLARE @now datetime2(0) = dbo.ClubNow(), @branch int, @invoice int;
    -- Hold the current assignment until commit so a concurrent transfer cannot move this sale.
    SELECT @branch = ct.MaCN FROM dbo.CongTac ct WITH (HOLDLOCK)
    WHERE ct.MaNV = @ActorId AND ct.MaCN = dbo.CurrentBranch(@ActorId)
      AND ct.NgayBatDau <= CAST(@now AS date) AND (ct.NgayKetThuc IS NULL OR ct.NgayKetThuc >= CAST(@now AS date));
    IF @branch IS NULL THROW 50101, 'Your account has no current branch assignment.', 1;

    SELECT @invoice = MaHD FROM dbo.HoaDon WHERE MaYeuCau = @RequestId;
    IF @invoice IS NOT NULL
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.HoaDon h JOIN dbo.InvoiceTotals t ON t.MaHD = h.MaHD
                       WHERE h.MaHD = @invoice AND h.MaNV = @ActorId AND h.MaCN = @branch AND h.MaHV = @MemberId
                         AND h.HinhThucTT = @Payment AND h.GiamGia = @Discount AND t.Loai = @Kind)
            THROW 50109, 'This payment reference belongs to another checkout.', 1;
        DECLARE @saved TABLE (id int, quantity int, starts date, price decimal(12,0));
        IF @Kind = 'plan'
            INSERT @saved SELECT MaGoi, 1, NgayBatDau, DonGia FROM dbo.ChiTietHD_GDV WHERE MaHD = @invoice;
        ELSE
            INSERT @saved SELECT MaSP, SoLuong, NULL, DonGia FROM dbo.ChiTietHD_SP WHERE MaHD = @invoice;
        IF (SELECT COUNT(*) FROM @items) <> (SELECT COUNT(*) FROM @saved)
           OR EXISTS (SELECT id, quantity, starts, quotedPrice FROM @items EXCEPT SELECT id, quantity, starts, price FROM @saved)
            THROW 50109, 'This payment reference belongs to another checkout.', 1;
        EXEC dbo.GetCommerceReceipt @ActorId, @Role, @invoice;
        COMMIT;
        RETURN;
    END;

    DECLARE @cutoff date = DATEADD(month, -12, CAST(@now AS date));
    DECLARE @lockMode varchar(10) = CASE WHEN EXISTS (SELECT 1 FROM dbo.ClubLoyaltyWindow WHERE IncludedFrom = @cutoff)
                                         THEN 'Shared' ELSE 'Exclusive' END;
    EXEC @lock = sys.sp_getapplock @Resource = 'FitLife.LoyaltyWindow', @LockMode = @lockMode, @LockOwner = 'Transaction';
    IF @lock < 0 THROW 50100, 'Loyalty totals are being updated. Please try again.', 1;
    IF @lockMode = 'Exclusive' EXEC dbo.RefreshClubLoyalty;

    DECLARE @rolling decimal(14,0), @lifetime int, @subtotal decimal(38,0), @paid decimal(38,0), @count int = (SELECT COUNT(*) FROM @items);
    SELECT @rolling = TongChiTieu12T, @lifetime = DiemLoyalty FROM dbo.HoiVien WITH (UPDLOCK, HOLDLOCK) WHERE MaHV = @MemberId;
    IF @rolling IS NULL THROW 50110, 'Choose an existing member.', 1;
    IF @Kind = 'plan'
    BEGIN
        IF EXISTS (SELECT 1 FROM @items i JOIN dbo.GoiDichVu g ON g.MaGoi = i.id
                   WHERE i.starts < CAST(@now AS date) OR i.starts > DATEADD(month, -g.ThoiHan, CAST('99991231' AS date)))
            THROW 50111, 'The plan must start on or after the invoice date and have a valid end date.', 1;
        UPDATE i SET price = g.GiaTien FROM @items i JOIN dbo.GoiDichVu g WITH (HOLDLOCK) ON g.MaGoi = i.id AND g.MaCN = @branch;
        IF @@ROWCOUNT <> @count THROW 50112, 'A selected plan is unavailable at your branch.', 1;
    END
    ELSE
    BEGIN
        UPDATE i SET price = t.GiaBan FROM @items i JOIN dbo.TonKho t WITH (UPDLOCK, HOLDLOCK)
          ON t.MaCN = @branch AND t.MaSP = i.id AND t.SoLuongTon >= i.quantity;
        IF @@ROWCOUNT <> @count THROW 50113, 'A product has insufficient stock at this branch. Refresh the catalog and check the quantities.', 1;
    END;
    IF EXISTS (SELECT 1 FROM @items WHERE price <> quotedPrice)
        THROW 50114, 'A price has changed. Refresh the catalog and review the invoice.', 1;
    SELECT @subtotal = SUM(price * quantity) FROM @items;
    IF @Discount > @subtotal THROW 50115, 'Discount cannot exceed the subtotal.', 1;
    SET @paid = @subtotal - @Discount;
    IF @rolling + @paid > 99999999999999 OR FLOOR(@paid / 100000) + @lifetime > 2147483647
        THROW 50116, 'This checkout would exceed the supported member loyalty totals.', 1;

    INSERT dbo.HoaDon (NgayLap, GiamGia, HinhThucTT, MaHV, MaNV, MaCN, MaYeuCau)
    VALUES (@now, @Discount, @Payment, @MemberId, @ActorId, @branch, @RequestId);
    SET @invoice = CONVERT(int, SCOPE_IDENTITY());
    IF @Kind = 'plan'
    BEGIN
        INSERT dbo.HoaDonGoiDichVu (MaHD) VALUES (@invoice);
        INSERT dbo.ChiTietHD_GDV (MaHD, MaGoi, NgayBatDau, DonGia) SELECT @invoice, id, starts, price FROM @items;
    END
    ELSE
    BEGIN
        INSERT dbo.HoaDonSanPham (MaHD) VALUES (@invoice);
        INSERT dbo.ChiTietHD_SP (MaHD, MaSP, SoLuong, DonGia) SELECT @invoice, id, quantity, price FROM @items;
        UPDATE t SET SoLuongTon = t.SoLuongTon - i.quantity
        FROM dbo.TonKho t JOIN @items i ON i.id = t.MaSP WHERE t.MaCN = @branch;
    END;
    UPDATE dbo.HoiVien SET TongChiTieu12T = @rolling + @paid,
        DiemLoyalty = DiemLoyalty + CAST(FLOOR(@paid / 100000) AS int),
        TenHang = (SELECT TOP (1) TenHang FROM dbo.HangHoiVien WHERE NguongChiTieu <= @rolling + @paid ORDER BY NguongChiTieu DESC)
    WHERE MaHV = @MemberId;
    EXEC dbo.GetCommerceReceipt @ActorId, @Role, @invoice;
    COMMIT;
END;
GO
GRANT EXECUTE ON dbo.CheckoutCommerce TO fitlife_app;
GO
