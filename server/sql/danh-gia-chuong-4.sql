-- Chương 4: đo 5 truy vấn trước và sau khi có index, partition
--
-- Cả chương 4 nằm trong file này: đếm số dòng, bỏ index để có trạng thái trước,
-- đo, tạo index và partition (giống server/sql/index-partition.sql), rồi đo lại.
--
-- Mở trong SSMS, chọn DB FitLifeHub, bấm Ctrl+M để có Execution plan.
-- Chạy lần lượt từ trên xuống, mỗi lần bôi đen một khối (từ dòng tên khối tới
-- chữ GO cuối khối) rồi F5. Đừng F5 cả file.
-- Khối ghi "xóa cache" chỉ chạy một lần. Khối ghi "cache nóng" chạy hai lần
-- liền nhau, lấy số của lần sau.
-- File chỉ thêm, bỏ index và partition. Hai khối thử đặt lịch trùng đều ROLLBACK,
-- dữ liệu giữ nguyên. Chạy hết bước 6 là DB về đúng trạng thái của mục 3.3.4,
-- web dùng tiếp được.
USE FitLifeHub;
SET QUOTED_IDENTIFIER ON;
GO


-- Bước 1. Đếm số dòng

-- Khối 1.0. Số dòng của 5 bảng, chụp tab Results cho mục 4.1
SELECT 'HoaDon' AS Bang, COUNT(*) AS SoDong FROM HoaDon
UNION ALL SELECT 'ChiTietHD_GDV', COUNT(*) FROM ChiTietHD_GDV
UNION ALL SELECT 'ChiTietHD_SP', COUNT(*) FROM ChiTietHD_SP
UNION ALL SELECT 'LichHenPT', COUNT(*) FROM LichHenPT
UNION ALL SELECT 'CheckIn', COUNT(*) FROM CheckIn;
GO


-- Bước 2. Đưa DB về trạng thái trước
-- Bôi đen cả khối 2.0 và 2.1 rồi F5 một lần. Bước này bỏ 5 index của 3.3.4
-- và mấy index phụ của bản web cũ, đưa CheckIn về bảng không chia vùng.
-- Các unique index có lọc vẫn giữ, vì đó là luật nghiệp vụ.

-- Khối 2.0. Bỏ index và partition. Mất vài giây vì phải dựng lại khóa chính CheckIn
DROP INDEX IF EXISTS IX_HoaDon_MaHV              ON HoaDon;
DROP INDEX IF EXISTS IX_HoaDon_MaCN_NgayLap      ON HoaDon;
DROP INDEX IF EXISTS IX_CheckIn_MaCN_ThoiGianVao ON CheckIn;
DROP INDEX IF EXISTS IX_LichHenPT_HoanThanh      ON LichHenPT;
DROP INDEX IF EXISTS IX_CongTac_Branch   ON CongTac;     -- từ dòng này là index phụ của bản web cũ
DROP INDEX IF EXISTS IX_HoaDon_Member    ON HoaDon;
DROP INDEX IF EXISTS IX_HoaDon_Branch    ON HoaDon;
DROP INDEX IF EXISTS IX_LichHenPT_Plan   ON LichHenPT;
DROP INDEX IF EXISTS IX_LichHenPT_Branch ON LichHenPT;
DROP INDEX IF EXISTS IX_CheckIn_Branch   ON CheckIn;
GO
-- CheckIn đang chia vùng thì dựng lại khóa chính trên PRIMARY rồi bỏ partition
IF EXISTS (SELECT 1 FROM sys.indexes i JOIN sys.partition_schemes ps ON ps.data_space_id = i.data_space_id
           WHERE i.object_id = OBJECT_ID('CheckIn') AND i.index_id = 1)
BEGIN
  DECLARE @pk SYSNAME = (SELECT name FROM sys.key_constraints
                         WHERE parent_object_id = OBJECT_ID('CheckIn') AND type = 'PK');
  EXEC('ALTER TABLE CheckIn DROP CONSTRAINT ' + @pk);
  ALTER TABLE CheckIn ADD CONSTRAINT PK_CheckIn PRIMARY KEY CLUSTERED (MaHV, MaCN, ThoiGianVao) ON [PRIMARY];
END;
IF EXISTS (SELECT 1 FROM sys.partition_schemes WHERE name = 'ps_CheckIn_Thang')
  DROP PARTITION SCHEME ps_CheckIn_Thang;
IF EXISTS (SELECT 1 FROM sys.partition_functions WHERE name = 'pf_CheckIn_Thang')
  DROP PARTITION FUNCTION pf_CheckIn_Thang;
GO
-- Xem lại: chỉ còn khóa chính và các unique index của 3.3.2
SELECT OBJECT_NAME(object_id) AS Bang, name AS TenIndex, type_desc AS Loai
FROM sys.indexes
WHERE object_id IN (OBJECT_ID('HoaDon'), OBJECT_ID('LichHenPT'), OBJECT_ID('CheckIn')) AND index_id > 0
ORDER BY Bang, TenIndex;
GO

-- Khối 2.1. Unique index có lọc của 3.3.2
-- DB dựng từ repo có thể chưa có mấy index này. Có rồi thì khối này bỏ qua.
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('HoiVien') AND name = 'UX_HoiVien_Email')
  CREATE UNIQUE INDEX UX_HoiVien_Email ON HoiVien(Email) WHERE Email IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('CongTac') AND name = 'UX_CongTac_DangLam')
  CREATE UNIQUE INDEX UX_CongTac_DangLam ON CongTac(MaNV) WHERE NgayKetThuc IS NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('CheckIn') AND name = 'UX_CheckIn_ChuaRa')
  CREATE UNIQUE INDEX UX_CheckIn_ChuaRa ON CheckIn(MaHV) WHERE ThoiGianRa IS NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE object_id = OBJECT_ID('LichHenPT') AND is_unique = 1 AND has_filter = 1)
  CREATE UNIQUE INDEX UX_LichHenPT_HLV_Gio ON LichHenPT(MaNV, NgayGioTap) WHERE TrangThai <> N'Hủy';
GO


-- Bước 3. Đo khi chưa có index
-- Mỗi khối chụp tab Messages (logical reads, CPU time, elapsed time) và
-- Execution plan của câu SELECT chính. Trong plan, ghi tên toán tử đọc bảng
-- và Estimated Subtree Cost (rê chuột lên ô SELECT ngoài cùng bên trái).

-- Khối 3.1. Truy vấn 1, sp_KiemTraQuyenHoiVien (xóa cache)
-- Chụp plan Query 2. Query 1 chỉ là câu lấy mã hội viên.
DECLARE @MaHV INT = (SELECT TOP 1 MaHV FROM HoaDon GROUP BY MaHV ORDER BY COUNT(*) DESC, MaHV);
-- Xóa cache để lần đo nào cũng bắt đầu từ đĩa
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
DBCC FREEPROCCACHE;
SET STATISTICS IO, TIME ON;

-- Gộp thành một câu cho Messages chỉ in một lần thời gian. Kết quả giống IF EXISTS trong thủ tục
SELECT @MaHV AS MaHV,
       CASE WHEN EXISTS (SELECT 1
                         FROM HoaDon H
                         JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
                         JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
                         WHERE H.MaHV = @MaHV
                           AND C.NgayBatDau <= CAST(GETDATE() AS DATE)
                           AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) >= CAST(GETDATE() AS DATE))
            THEN 1 ELSE 0 END AS CoQuyen;

SET STATISTICS IO, TIME OFF;
GO

-- Khối 3.2. Truy vấn 1 khi cache nóng (chạy hai lần, lấy số lần sau)
-- Số này để so với mục tiêu dưới 50 ms của đề.
DECLARE @MaHV INT = (SELECT TOP 1 MaHV FROM HoaDon GROUP BY MaHV ORDER BY COUNT(*) DESC, MaHV);
SET STATISTICS IO, TIME ON;

-- Gộp thành một câu cho Messages chỉ in một lần thời gian. Kết quả giống IF EXISTS trong thủ tục
SELECT @MaHV AS MaHV,
       CASE WHEN EXISTS (SELECT 1
                         FROM HoaDon H
                         JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
                         JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
                         WHERE H.MaHV = @MaHV
                           AND C.NgayBatDau <= CAST(GETDATE() AS DATE)
                           AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) >= CAST(GETDATE() AS DATE))
            THEN 1 ELSE 0 END AS CoQuyen;

SET STATISTICS IO, TIME OFF;
GO

-- Khối 3.3. Truy vấn 2, sp_DatLichPT, khi chưa có unique index
-- Tab Results ra 2 dòng cùng HLV, cùng giờ. Cuối khối ROLLBACK nên index và dữ liệu như cũ.
-- Tạm bỏ unique index trong transaction, chèn thêm một lịch đúng giờ HLV đã có lịch
BEGIN TRAN;
DECLARE @Ten SYSNAME = (SELECT name FROM sys.indexes
                        WHERE object_id = OBJECT_ID('LichHenPT') AND is_unique = 1 AND has_filter = 1);
EXEC('DROP INDEX ' + @Ten + ' ON LichHenPT');

DECLARE @MaNV INT, @MaCN INT, @Gio DATETIME2(0), @MaLH INT;
SELECT TOP 1 @MaLH = MaLH, @MaNV = MaNV, @MaCN = MaCN, @Gio = NgayGioTap
FROM LichHenPT WHERE TrangThai = N'Đã đặt' ORDER BY MaLH;

INSERT INTO LichHenPT (NgayGioTap, TrangThai, MaHD, MaGoi, MaNV, MaCN)
SELECT TOP 1 @Gio, N'Đã đặt', MaHD, MaGoi, @MaNV, @MaCN
FROM LichHenPT
WHERE TrangThai = N'Đã đặt' AND MaCN = @MaCN
  AND MaHD <> (SELECT MaHD FROM LichHenPT WHERE MaLH = @MaLH)
ORDER BY MaLH;

SELECT MaLH, MaNV, NgayGioTap, TrangThai, MaHD          -- ra 2 dòng: HLV bị đặt 2 lịch cùng giờ
FROM LichHenPT
WHERE MaNV = @MaNV AND NgayGioTap = @Gio AND TrangThai <> N'Hủy';
ROLLBACK;                                                -- index và dữ liệu quay về như cũ
GO

-- Khối 3.4. Truy vấn 3, sp_DoanhThuChiNhanh, tháng 11/2026 (xóa cache)
-- Chụp plan Query 2.
DECLARE @MaCN INT = (SELECT MIN(MaCN) FROM ChiNhanh),
        @TuNgay DATE = '2026-11-01', @DenNgay DATE = '2026-11-30';
-- Xóa cache để lần đo nào cũng bắt đầu từ đĩa
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
DBCC FREEPROCCACHE;
SET STATISTICS IO, TIME ON;

-- Cộng bằng DECIMAL(18,0) cho tổng khỏi tràn INT, giống trong thủ tục
SELECT SUM(CAST(T.SoTien AS DECIMAL(18,0))) AS DoanhThu
FROM (SELECT MaHD, DonGia AS SoTien FROM ChiTietHD_GDV
      UNION ALL
      SELECT MaHD, SoLuong * DonGia FROM ChiTietHD_SP
      UNION ALL
      SELECT MaHD, -GiamGia FROM HoaDon) T
JOIN HoaDon H ON H.MaHD = T.MaHD
WHERE H.MaCN = @MaCN
  AND CAST(H.NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay;

SET STATISTICS IO, TIME OFF;
GO

-- Khối 3.5. Truy vấn 4, sp_TyLeLapDay, ngày 16/11/2026 (xóa cache)
-- Đây là lần đo khi chưa có index lẫn partition. Chụp plan Query 2.
DECLARE @MaCN INT = (SELECT MIN(MaCN) FROM ChiNhanh), @Ngay DATE = '2026-11-16';
-- Xóa cache để lần đo nào cũng bắt đầu từ đĩa
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
DBCC FREEPROCCACHE;
SET STATISTICS IO, TIME ON;

SELECT K.Gio AS KhungGio,
       COUNT(CI.MaHV) AS SoHoiVien,
       COUNT(CI.MaHV) * 100.0 / C.SucChua AS TyLeLapDay
FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),
             (12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22),(23)) AS K(Gio)
JOIN ChiNhanh C ON C.MaCN = @MaCN
LEFT JOIN CheckIn CI ON CI.MaCN = @MaCN
                    AND CI.ThoiGianVao >= @Ngay AND CI.ThoiGianVao < DATEADD(DAY, 1, @Ngay)
                    AND DATEPART(HOUR, CI.ThoiGianVao) <= K.Gio
                    AND (CI.ThoiGianRa IS NULL OR DATEPART(HOUR, CI.ThoiGianRa) >= K.Gio)
WHERE K.Gio >= DATEPART(HOUR, C.GioMoCua)
  AND K.Gio < DATEPART(HOUR, C.GioDongCua)
GROUP BY K.Gio, C.SucChua
ORDER BY K.Gio;

SET STATISTICS IO, TIME OFF;
GO

-- Khối 3.6. Truy vấn 5, sp_TinhHoaHongThang, tháng 11/2026 (xóa cache)
-- Khối này không có câu lấy tham số, nên chụp plan Query 1.
DECLARE @Thang INT = 11, @Nam INT = 2026, @TyLe INT = 10;
-- Xóa cache để lần đo nào cũng bắt đầu từ đĩa
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
DBCC FREEPROCCACHE;
SET STATISTICS IO, TIME ON;

SELECT L.MaNV, L.MaCN,
       COUNT(*) AS SoBuoi,
       SUM(C.DonGia * @TyLe / 100 / G.SoBuoiPT) AS HoaHong
FROM LichHenPT L
JOIN ChiTietHD_GDV C ON C.MaHD = L.MaHD AND C.MaGoi = L.MaGoi
JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
WHERE L.TrangThai = N'Đã hoàn thành'
  AND L.NgayGioTap >= DATEFROMPARTS(@Nam, @Thang, 1)
  AND L.NgayGioTap < DATEADD(MONTH, 1, DATEFROMPARTS(@Nam, @Thang, 1))
GROUP BY L.MaNV, L.MaCN
ORDER BY L.MaNV, L.MaCN;

SET STATISTICS IO, TIME OFF;
GO


-- Bước 4. Truy vấn 4 khi chỉ có index
-- Đo thêm lần này để biết index giúp bao nhiêu, partition giúp bao nhiêu.

-- Khối 4.1. Tạo index cho CheckIn, chưa chia vùng
DROP INDEX IF EXISTS IX_CheckIn_MaCN_ThoiGianVao ON CheckIn;
CREATE INDEX IX_CheckIn_MaCN_ThoiGianVao ON CheckIn(MaCN, ThoiGianVao) INCLUDE (ThoiGianRa) ON [PRIMARY];
GO

-- Khối 4.2. Truy vấn 4 khi chỉ có index (xóa cache)
DECLARE @MaCN INT = (SELECT MIN(MaCN) FROM ChiNhanh), @Ngay DATE = '2026-11-16';
-- Xóa cache để lần đo nào cũng bắt đầu từ đĩa
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
DBCC FREEPROCCACHE;
SET STATISTICS IO, TIME ON;

SELECT K.Gio AS KhungGio,
       COUNT(CI.MaHV) AS SoHoiVien,
       COUNT(CI.MaHV) * 100.0 / C.SucChua AS TyLeLapDay
FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),
             (12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22),(23)) AS K(Gio)
JOIN ChiNhanh C ON C.MaCN = @MaCN
LEFT JOIN CheckIn CI ON CI.MaCN = @MaCN
                    AND CI.ThoiGianVao >= @Ngay AND CI.ThoiGianVao < DATEADD(DAY, 1, @Ngay)
                    AND DATEPART(HOUR, CI.ThoiGianVao) <= K.Gio
                    AND (CI.ThoiGianRa IS NULL OR DATEPART(HOUR, CI.ThoiGianRa) >= K.Gio)
WHERE K.Gio >= DATEPART(HOUR, C.GioMoCua)
  AND K.Gio < DATEPART(HOUR, C.GioDongCua)
GROUP BY K.Gio, C.SucChua
ORDER BY K.Gio;

SET STATISTICS IO, TIME OFF;
GO


-- Bước 5. Tạo index và partition của mục 3.3.4
-- Nội dung giống server/sql/index-partition.sql. Bôi đen từ khối 5.1 tới hết
-- khối 5.2, F5 một lần. CheckIn có khoảng 1 triệu dòng nên có thể mất vài phút.

-- Khối 5.1. Unique index có lọc, thiếu cái nào thì tạo cái đó
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('HoiVien') AND name = 'UX_HoiVien_Email')
  CREATE UNIQUE INDEX UX_HoiVien_Email ON HoiVien(Email) WHERE Email IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('CongTac') AND name = 'UX_CongTac_DangLam')
  CREATE UNIQUE INDEX UX_CongTac_DangLam ON CongTac(MaNV) WHERE NgayKetThuc IS NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('CheckIn') AND name = 'UX_CheckIn_ChuaRa')
  CREATE UNIQUE INDEX UX_CheckIn_ChuaRa ON CheckIn(MaHV) WHERE ThoiGianRa IS NULL;
GO


-- Khối 5.2. Index và partition của mục 3.3.4
-- Bỏ mấy index phụ của bản web cũ nếu còn
DROP INDEX IF EXISTS IX_CongTac_Branch   ON CongTac;
DROP INDEX IF EXISTS IX_HoaDon_Member    ON HoaDon;
DROP INDEX IF EXISTS IX_HoaDon_Branch    ON HoaDon;
DROP INDEX IF EXISTS IX_LichHenPT_Plan   ON LichHenPT;
DROP INDEX IF EXISTS IX_LichHenPT_Branch ON LichHenPT;
DROP INDEX IF EXISTS IX_CheckIn_Branch   ON CheckIn;
GO

-- Chặn đặt trùng giờ HLV (vấn đề 2). Bản web cũ có thể đã tạo với tên UX_LichHenPT_TrainerSlot,
-- nên chỉ tạo khi LichHenPT chưa có unique index có lọc nào
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE object_id = OBJECT_ID('LichHenPT') AND is_unique = 1 AND has_filter = 1)
  CREATE UNIQUE INDEX UX_LichHenPT_HLV_Gio ON LichHenPT(MaNV, NgayGioTap) WHERE TrangThai <> N'Hủy';
GO

-- Chia CheckIn theo tháng (vấn đề 3), mỗi tháng một vùng, tất cả nằm trên PRIMARY
IF NOT EXISTS (SELECT 1 FROM sys.partition_functions WHERE name = 'pf_CheckIn_Thang')
  CREATE PARTITION FUNCTION pf_CheckIn_Thang (DATETIME2(0))
  AS RANGE RIGHT FOR VALUES (
    '2025-01-01','2025-02-01','2025-03-01','2025-04-01','2025-05-01','2025-06-01',
    '2025-07-01','2025-08-01','2025-09-01','2025-10-01','2025-11-01','2025-12-01',
    '2026-01-01','2026-02-01','2026-03-01','2026-04-01','2026-05-01','2026-06-01',
    '2026-07-01','2026-08-01','2026-09-01','2026-10-01','2026-11-01','2026-12-01',
    '2027-01-01');
GO
IF NOT EXISTS (SELECT 1 FROM sys.partition_schemes WHERE name = 'ps_CheckIn_Thang')
  CREATE PARTITION SCHEME ps_CheckIn_Thang AS PARTITION pf_CheckIn_Thang ALL TO ([PRIMARY]);
GO
-- Dựng lại khóa chính CheckIn trên partition scheme.
-- UX_CheckIn_ChuaRa không có cột ThoiGianVao nên không chia vùng được, nó vẫn ở PRIMARY.
IF NOT EXISTS (SELECT 1 FROM sys.indexes i JOIN sys.partition_schemes ps ON ps.data_space_id = i.data_space_id
               WHERE i.object_id = OBJECT_ID('CheckIn') AND i.index_id = 1)
BEGIN
  DECLARE @pk SYSNAME = (SELECT name FROM sys.key_constraints
                         WHERE parent_object_id = OBJECT_ID('CheckIn') AND type = 'PK');
  EXEC('ALTER TABLE CheckIn DROP CONSTRAINT ' + @pk);
  ALTER TABLE CheckIn ADD CONSTRAINT PK_CheckIn
    PRIMARY KEY CLUSTERED (MaHV, MaCN, ThoiGianVao) ON ps_CheckIn_Thang(ThoiGianVao);
END;
GO

-- Bốn index tăng tốc
-- Vấn đề 1: quét thẻ thì sp_KiemTraQuyenHoiVien tìm hóa đơn theo hội viên
DROP INDEX IF EXISTS IX_HoaDon_MaHV ON HoaDon;
CREATE INDEX IX_HoaDon_MaHV ON HoaDon(MaHV);

-- Vấn đề 3: sp_DoanhThuChiNhanh lọc hóa đơn theo chi nhánh và khoảng ngày
DROP INDEX IF EXISTS IX_HoaDon_MaCN_NgayLap ON HoaDon;
CREATE INDEX IX_HoaDon_MaCN_NgayLap ON HoaDon(MaCN, NgayLap) INCLUDE (GiamGia, MaHV);

-- Vấn đề 3: sp_TyLeLapDay lọc check-in theo chi nhánh và ngày, index chia vùng giống bảng
DROP INDEX IF EXISTS IX_CheckIn_MaCN_ThoiGianVao ON CheckIn;
CREATE INDEX IX_CheckIn_MaCN_ThoiGianVao ON CheckIn(MaCN, ThoiGianVao) INCLUDE (ThoiGianRa)
  ON ps_CheckIn_Thang(ThoiGianVao);

-- Vấn đề 5: sp_TinhHoaHongThang chỉ cần các buổi PT đã hoàn thành
DROP INDEX IF EXISTS IX_LichHenPT_HoanThanh ON LichHenPT;
CREATE INDEX IX_LichHenPT_HoanThanh ON LichHenPT(NgayGioTap)
  INCLUDE (MaNV, MaCN, MaHD, MaGoi, DiemDanhGia)
  WHERE TrangThai = N'Đã hoàn thành';
GO


-- Khối 5.3. Xem lại danh sách index và số dòng mỗi vùng của CheckIn, chụp lại
SELECT OBJECT_NAME(object_id) AS Bang, name AS TenIndex, type_desc AS Loai, has_filter AS CoLoc
FROM sys.indexes
WHERE object_id IN (OBJECT_ID('HoaDon'), OBJECT_ID('LichHenPT'), OBJECT_ID('CheckIn')) AND index_id > 0
ORDER BY Bang, TenIndex;
SELECT partition_number AS Vung, rows AS SoDong
FROM sys.partitions
WHERE object_id = OBJECT_ID('CheckIn') AND index_id = 1 AND rows > 0
ORDER BY partition_number;
GO


-- Bước 6. Đo lại khi đã có index và partition
-- Chụp giống bước 3.

-- Khối 6.1. Truy vấn 1 (xóa cache)
DECLARE @MaHV INT = (SELECT TOP 1 MaHV FROM HoaDon GROUP BY MaHV ORDER BY COUNT(*) DESC, MaHV);
-- Xóa cache để lần đo nào cũng bắt đầu từ đĩa
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
DBCC FREEPROCCACHE;
SET STATISTICS IO, TIME ON;

-- Gộp thành một câu cho Messages chỉ in một lần thời gian. Kết quả giống IF EXISTS trong thủ tục
SELECT @MaHV AS MaHV,
       CASE WHEN EXISTS (SELECT 1
                         FROM HoaDon H
                         JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
                         JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
                         WHERE H.MaHV = @MaHV
                           AND C.NgayBatDau <= CAST(GETDATE() AS DATE)
                           AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) >= CAST(GETDATE() AS DATE))
            THEN 1 ELSE 0 END AS CoQuyen;

SET STATISTICS IO, TIME OFF;
GO

-- Khối 6.2. Truy vấn 1 khi cache nóng (chạy hai lần, lấy số lần sau)
DECLARE @MaHV INT = (SELECT TOP 1 MaHV FROM HoaDon GROUP BY MaHV ORDER BY COUNT(*) DESC, MaHV);
SET STATISTICS IO, TIME ON;

-- Gộp thành một câu cho Messages chỉ in một lần thời gian. Kết quả giống IF EXISTS trong thủ tục
SELECT @MaHV AS MaHV,
       CASE WHEN EXISTS (SELECT 1
                         FROM HoaDon H
                         JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
                         JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
                         WHERE H.MaHV = @MaHV
                           AND C.NgayBatDau <= CAST(GETDATE() AS DATE)
                           AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) >= CAST(GETDATE() AS DATE))
            THEN 1 ELSE 0 END AS CoQuyen;

SET STATISTICS IO, TIME OFF;
GO

-- Khối 6.3. Truy vấn 2 khi đã có unique index
-- Tab Messages báo Msg 2601 (Cannot insert duplicate key row), tab Results còn 1 dòng.
-- Chèn lịch trùng giờ lần nữa, lần này SQL Server từ chối
BEGIN TRAN;
DECLARE @MaNV INT, @MaCN INT, @Gio DATETIME2(0), @MaLH INT;
SELECT TOP 1 @MaLH = MaLH, @MaNV = MaNV, @MaCN = MaCN, @Gio = NgayGioTap
FROM LichHenPT WHERE TrangThai = N'Đã đặt' ORDER BY MaLH;

INSERT INTO LichHenPT (NgayGioTap, TrangThai, MaHD, MaGoi, MaNV, MaCN)
SELECT TOP 1 @Gio, N'Đã đặt', MaHD, MaGoi, @MaNV, @MaCN
FROM LichHenPT
WHERE TrangThai = N'Đã đặt' AND MaCN = @MaCN
  AND MaHD <> (SELECT MaHD FROM LichHenPT WHERE MaLH = @MaLH)
ORDER BY MaLH;

SELECT MaLH, MaNV, NgayGioTap, TrangThai, MaHD          -- còn 1 dòng
FROM LichHenPT
WHERE MaNV = @MaNV AND NgayGioTap = @Gio AND TrangThai <> N'Hủy';
ROLLBACK;
GO

-- Khối 6.4. Truy vấn 3 (xóa cache)
DECLARE @MaCN INT = (SELECT MIN(MaCN) FROM ChiNhanh),
        @TuNgay DATE = '2026-11-01', @DenNgay DATE = '2026-11-30';
-- Xóa cache để lần đo nào cũng bắt đầu từ đĩa
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
DBCC FREEPROCCACHE;
SET STATISTICS IO, TIME ON;

-- Cộng bằng DECIMAL(18,0) cho tổng khỏi tràn INT, giống trong thủ tục
SELECT SUM(CAST(T.SoTien AS DECIMAL(18,0))) AS DoanhThu
FROM (SELECT MaHD, DonGia AS SoTien FROM ChiTietHD_GDV
      UNION ALL
      SELECT MaHD, SoLuong * DonGia FROM ChiTietHD_SP
      UNION ALL
      SELECT MaHD, -GiamGia FROM HoaDon) T
JOIN HoaDon H ON H.MaHD = T.MaHD
WHERE H.MaCN = @MaCN
  AND CAST(H.NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay;

SET STATISTICS IO, TIME OFF;
GO

-- Khối 6.5. Truy vấn 4 khi có cả index và partition (xóa cache)
-- Bấm vào Index Seek của CheckIn trong plan, nhấn F4, chụp dòng Actual Partition Count (phải là 1).
DECLARE @MaCN INT = (SELECT MIN(MaCN) FROM ChiNhanh), @Ngay DATE = '2026-11-16';
-- Xóa cache để lần đo nào cũng bắt đầu từ đĩa
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
DBCC FREEPROCCACHE;
SET STATISTICS IO, TIME ON;

SELECT K.Gio AS KhungGio,
       COUNT(CI.MaHV) AS SoHoiVien,
       COUNT(CI.MaHV) * 100.0 / C.SucChua AS TyLeLapDay
FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),
             (12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22),(23)) AS K(Gio)
JOIN ChiNhanh C ON C.MaCN = @MaCN
LEFT JOIN CheckIn CI ON CI.MaCN = @MaCN
                    AND CI.ThoiGianVao >= @Ngay AND CI.ThoiGianVao < DATEADD(DAY, 1, @Ngay)
                    AND DATEPART(HOUR, CI.ThoiGianVao) <= K.Gio
                    AND (CI.ThoiGianRa IS NULL OR DATEPART(HOUR, CI.ThoiGianRa) >= K.Gio)
WHERE K.Gio >= DATEPART(HOUR, C.GioMoCua)
  AND K.Gio < DATEPART(HOUR, C.GioDongCua)
GROUP BY K.Gio, C.SucChua
ORDER BY K.Gio;

SET STATISTICS IO, TIME OFF;
GO

-- Khối 6.6. Truy vấn 5 (xóa cache)
DECLARE @Thang INT = 11, @Nam INT = 2026, @TyLe INT = 10;
-- Xóa cache để lần đo nào cũng bắt đầu từ đĩa
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
DBCC FREEPROCCACHE;
SET STATISTICS IO, TIME ON;

SELECT L.MaNV, L.MaCN,
       COUNT(*) AS SoBuoi,
       SUM(C.DonGia * @TyLe / 100 / G.SoBuoiPT) AS HoaHong
FROM LichHenPT L
JOIN ChiTietHD_GDV C ON C.MaHD = L.MaHD AND C.MaGoi = L.MaGoi
JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
WHERE L.TrangThai = N'Đã hoàn thành'
  AND L.NgayGioTap >= DATEFROMPARTS(@Nam, @Thang, 1)
  AND L.NgayGioTap < DATEADD(MONTH, 1, DATEFROMPARTS(@Nam, @Thang, 1))
GROUP BY L.MaNV, L.MaCN
ORDER BY L.MaNV, L.MaCN;

SET STATISTICS IO, TIME OFF;
GO

-- Xong. DB giờ có đủ index và partition của 3.3.4, cứ để vậy cho web dùng.
