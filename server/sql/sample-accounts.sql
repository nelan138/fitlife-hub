-- Local demo accounts only. Each login owns one sample profile.
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
BEGIN TRANSACTION;
IF EXISTS (SELECT 1 FROM dbo.LocalDemoSeeds WITH (UPDLOCK, HOLDLOCK) WHERE Name = 'accounts-v1')
BEGIN
    COMMIT;
    RETURN;
END;
DECLARE @samples TABLE (
    Email varchar(100), HoTen nvarchar(100), SDT char(10), ChucVu nvarchar(20), PasswordHash varchar(512)
);
INSERT @samples VALUES
    ('member@fitlife.test', N'Demo member', '0900000000', NULL, '$scrypt$n=16384,r=8,p=1$FjTug+XnU4f05dHbSCbt5w$lBgD1khMudk5ZH+PW9k+Wew9y/K/rqq0NZO9h3byxLTtNbSUAtAAXKd7Kv6FHC8Sqfb2e4f12deUaBbySdXvkg'),
    ('reception@fitlife.test', N'Demo reception', '0900000001', N'Lễ tân', '$scrypt$n=16384,r=8,p=1$LQtCL7BcVcYk2JwYrDVJhw$IBl9jm3HkVhgow4aMykrQ2qxbTXYdkadN3x1tUONLki0+5hAmRUJEmdN/jhSZMe1wqP1iliX0O1P3jGTWGTqMQ'),
    ('trainer@fitlife.test', N'Demo trainer', '0900000002', N'HLV', '$scrypt$n=16384,r=8,p=1$iLnbGadQuv2EUOcTz4797A$nX05gQ0xLFymy6zDF96T3KZ5e9buMcJKpYZcmIl4l50A9eVKoi7JJkR97PNOYvfIlyDNTdFjxsjrdIksOEsmaA'),
    ('sales@fitlife.test', N'Demo sales', '0900000003', N'Nhân viên bán hàng', '$scrypt$n=16384,r=8,p=1$KKble3kZPBaGIIRQkJCAxA$yCl37GoOq3bWBcUf6MvP78MAmW+ro3t5KDoGkLD39A3mCdhxlNQyqV/EomSZykCJaBRG0EkH7Zj0RcjInCxCFA'),
    ('manager@fitlife.test', N'Demo manager', '0900000004', N'Quản lý chi nhánh', '$scrypt$n=16384,r=8,p=1$MFfodcjWRdhcK5vOy6NGtQ$6QnKDcp8eC/FkA2AM3YRt4fc3zOfjb/18/ak3X3RHu+DmlKAmLkDRTL5eSbAVtMZq40E6vjkD4fIgO0EDS0NWQ'),
    ('executive@fitlife.test', N'Demo executive', '0900000005', N'Ban giám đốc', '$scrypt$n=16384,r=8,p=1$uBIavnWdkORZzwW3jPMJlw$dx9d7MU43uIt+Qp+ovj8rhd8qh3YvltfRTGd/Jv3wgiRSS9qLqNScL/0ftqkdMQNBzDaBcXq7aBH3vyx2HUwcQ');

DECLARE @email varchar(100), @name nvarchar(100), @phone char(10), @title nvarchar(20), @hash varchar(512);
DECLARE samples CURSOR LOCAL FAST_FORWARD FOR
    SELECT Email, HoTen, SDT, ChucVu, PasswordHash FROM @samples;
OPEN samples;
FETCH NEXT FROM samples INTO @email, @name, @phone, @title, @hash;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan WITH (UPDLOCK) WHERE Email = @email)
    BEGIN
        IF @title IS NULL
        BEGIN
            INSERT dbo.HoiVien (HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh)
            VALUES (@name, @phone, @email, '000000000001', N'Khác', '20000101');
            INSERT dbo.TaiKhoan (MaHV, Email, PasswordHash) VALUES (SCOPE_IDENTITY(), @email, @hash);
        END
        ELSE
        BEGIN
            INSERT dbo.NhanVien (HoTen, SDT, LuongCoBan, ChucVu)
            VALUES (@name, @phone, 10000000, @title);
            INSERT dbo.TaiKhoan (MaNV, Email, PasswordHash) VALUES (SCOPE_IDENTITY(), @email, @hash);
        END;
    END;
    FETCH NEXT FROM samples INTO @email, @name, @phone, @title, @hash;
END;
CLOSE samples;
DEALLOCATE samples;
INSERT dbo.LocalDemoSeeds VALUES ('accounts-v1');
COMMIT;
