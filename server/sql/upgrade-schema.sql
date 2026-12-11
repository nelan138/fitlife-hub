-- Upgrade tables created by the earlier local launcher to the physical design in §3.3.2.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
DECLARE @constraint sysname, @ddl nvarchar(1000);

SELECT @constraint = k.name FROM sys.key_constraints k
WHERE k.parent_object_id = OBJECT_ID('dbo.CongTac') AND k.type = 'PK'
  AND INDEX_COL('dbo.CongTac', k.unique_index_id, 1) = 'MaNV'
  AND INDEX_COL('dbo.CongTac', k.unique_index_id, 2) = 'NgayBatDau'
  AND INDEX_COL('dbo.CongTac', k.unique_index_id, 3) IS NULL;
IF @constraint IS NOT NULL
BEGIN
    SET @ddl = N'ALTER TABLE dbo.CongTac DROP CONSTRAINT ' + QUOTENAME(@constraint);
    EXEC sys.sp_executesql @ddl;
    ALTER TABLE dbo.CongTac ADD CONSTRAINT PK_CongTac PRIMARY KEY (MaNV, MaCN, NgayBatDau);
END;

SELECT @constraint = d.name FROM sys.default_constraints d
JOIN sys.columns c ON c.object_id = d.parent_object_id AND c.column_id = d.parent_column_id
WHERE d.parent_object_id = OBJECT_ID('dbo.HoaDon') AND c.name = 'NgayLap' AND d.definition LIKE '%ClubNow%';
IF @@ROWCOUNT > 0
BEGIN
    SET @ddl = N'ALTER TABLE dbo.HoaDon DROP CONSTRAINT ' + QUOTENAME(@constraint);
    EXEC sys.sp_executesql @ddl;
    ALTER TABLE dbo.HoaDon ADD CONSTRAINT DF_HoaDon_NgayLap DEFAULT SYSDATETIME() FOR NgayLap;
END;

IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.CheckIn') AND name = 'ThoiGianVao' AND scale = 3)
BEGIN
    -- A precision change is lossless only when every historical scan is already on a whole second.
    IF EXISTS (SELECT 1 FROM dbo.CheckIn WITH (TABLOCKX, HOLDLOCK)
               WHERE DATEPART(millisecond, ThoiGianVao) <> 0 OR DATEPART(millisecond, ThoiGianRa) <> 0)
        PRINT 'Historical scans contain milliseconds. Keeping their precision. New scans are recorded in whole seconds.';
    ELSE
    BEGIN
        DROP INDEX IF EXISTS UX_CheckIn_Open ON dbo.CheckIn;
        DROP INDEX IF EXISTS IX_CheckIn_Branch ON dbo.CheckIn;

        SELECT @constraint = name FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID('dbo.CheckIn') AND type = 'PK';
        SET @ddl = N'ALTER TABLE dbo.CheckIn DROP CONSTRAINT ' + QUOTENAME(@constraint);
        EXEC sys.sp_executesql @ddl;

        SELECT @constraint = name FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.CheckIn')
            AND definition IN ('([ThoiGianRa]>[ThoiGianVao])','([ThoiGianRa]>=[ThoiGianVao])');
        IF @@ROWCOUNT > 0
        BEGIN
            SET @ddl = N'ALTER TABLE dbo.CheckIn DROP CONSTRAINT ' + QUOTENAME(@constraint);
            EXEC sys.sp_executesql @ddl;
        END;

        ALTER TABLE dbo.CheckIn ALTER COLUMN ThoiGianVao datetime2(0) NOT NULL;
        ALTER TABLE dbo.CheckIn ALTER COLUMN ThoiGianRa datetime2(0) NULL;
        ALTER TABLE dbo.CheckIn ADD CONSTRAINT PK_CheckIn PRIMARY KEY (MaHV, MaCN, ThoiGianVao);
        ALTER TABLE dbo.CheckIn ADD CONSTRAINT CK_CheckIn_Exit CHECK (ThoiGianRa > ThoiGianVao);
        CREATE UNIQUE INDEX UX_CheckIn_Open ON dbo.CheckIn(MaHV) WHERE ThoiGianRa IS NULL;
        CREATE INDEX IX_CheckIn_Branch ON dbo.CheckIn(MaCN, ThoiGianVao) INCLUDE (MaHV, ThoiGianRa);
    END;
END;

COMMIT;
GO
