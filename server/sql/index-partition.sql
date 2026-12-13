-- Index và partition của mục 3.3.4. Chạy sau khi đã có bảng, thủ tục và dữ liệu. Chạy lại không sao.
--
-- Mấy unique index có lọc này là luật nghiệp vụ, các thủ tục cần tới.
-- create-tables.sql chưa tạo nên tạo ở đây, có rồi thì bỏ qua.
SET QUOTED_IDENTIFIER ON;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('HoiVien') AND name = 'UX_HoiVien_Email')
  CREATE UNIQUE INDEX UX_HoiVien_Email ON HoiVien(Email) WHERE Email IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('CongTac') AND name = 'UX_CongTac_DangLam')
  CREATE UNIQUE INDEX UX_CongTac_DangLam ON CongTac(MaNV) WHERE NgayKetThuc IS NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('CheckIn') AND name = 'UX_CheckIn_ChuaRa')
  CREATE UNIQUE INDEX UX_CheckIn_ChuaRa ON CheckIn(MaHV) WHERE ThoiGianRa IS NULL;
GO

SET QUOTED_IDENTIFIER ON;
GO

-- Bỏ mấy index phụ của bản web cũ nếu còn, để chỉ còn đúng các index của 3.3.4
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

-- Xem lại danh sách index và số dòng mỗi vùng của CheckIn
SELECT OBJECT_NAME(object_id) AS Bang, name AS TenIndex, type_desc AS Loai, has_filter AS CoLoc
FROM sys.indexes
WHERE object_id IN (OBJECT_ID('HoaDon'), OBJECT_ID('LichHenPT'), OBJECT_ID('CheckIn')) AND index_id > 0
ORDER BY Bang, TenIndex;
SELECT partition_number AS Vung, rows AS SoDong
FROM sys.partitions
WHERE object_id = OBJECT_ID('CheckIn') AND index_id = 1 AND rows > 0
ORDER BY partition_number;
GO
