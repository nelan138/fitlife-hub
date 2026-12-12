/* =====================================================================
   FitLife Hub - TĂNG BẢNG CheckIn LÊN ~1.000.000 DÒNG
   ---------------------------------------------------------------------
   Chạy sau sample-bulk.sql. Chạy được cả khi CheckIn đã hoặc chưa partition.
   Thêm lượt vào cho đến khi mỗi ngày trong khoảng ngày đã có check-in
   có khoảng 1.000.000 / số ngày lượt (~2.740 lượt/ngày, ~83.000 lượt/tháng).
   Chạy lại lần nữa thì gần như không thêm gì, vì ngày nào đủ chỉ tiêu thì bỏ qua.

   Giữ đúng các quy tắc của check-bulk.sql:
   - Chỉ sinh lượt vào ngày hội viên có gói còn hạn (quy tắc 2).
   - Giờ vào/ra nằm trong giờ mở cửa của chi nhánh, ra cùng ngày (quy tắc 3).
   - Mỗi hội viên tối đa 1 lượt/ngày, không trùng ngày với lượt cũ,
     nên không chồng lượt và không trùng khóa chính (quy tắc 4).
   - Mọi lượt đều đã quét ra, nên không đụng UX_CheckIn_ChuaRa.
   Phân bố như sample-bulk.sql: 40% vào 3 giờ cao điểm cuối ngày,
   1/5 lượt tập ở chi nhánh khác chi nhánh của gói, tập 60..119 phút.
   ===================================================================== */
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

DECLARE @MucTieu int = 1000000;
DECLARE @TuNgay date = (SELECT CAST(MIN(ThoiGianVao) AS date) FROM dbo.CheckIn);
DECLARE @DenNgay date = (SELECT CAST(MAX(ThoiGianVao) AS date) FROM dbo.CheckIn);
DECLARE @SoNgay int = DATEDIFF(DAY, @TuNgay, @DenNgay) + 1;
DECLARE @MoiNgay int = @MucTieu / @SoNgay + 1;
DECLARE @SoCN int = (SELECT COUNT(*) FROM dbo.ChiNhanh);

/* ---------- 1. Các ngày trong khoảng và số lượt còn thiếu mỗi ngày ---------- */
CREATE TABLE #Ngay (Ngay date PRIMARY KEY, ConThieu int);
INSERT #Ngay (Ngay, ConThieu)
SELECT n.Ngay, @MoiNgay - (SELECT COUNT(*) FROM dbo.CheckIn
                           WHERE ThoiGianVao >= n.Ngay AND ThoiGianVao < DATEADD(DAY, 1, n.Ngay))
FROM (SELECT TOP (@SoNgay) DATEADD(DAY, ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1, @TuNgay) AS Ngay
      FROM sys.all_columns) n;

/* ---------- 2. Chi nhánh đánh số 1..@SoCN để chọn chi nhánh khác ---------- */
SELECT ROW_NUMBER() OVER (ORDER BY MaCN) AS CN, MaCN, GioMoCua,
       DATEDIFF(MINUTE, GioMoCua, GioDongCua) - 120 AS SoPhutVao   -- giờ vào trễ nhất để tập đủ 119 phút
INTO #CN
FROM dbo.ChiNhanh;

/* ---------- 3. Cặp (hội viên, ngày) có gói còn hạn và chưa có lượt nào ---------- */
CREATE TABLE #UngVien (MaHV int, Ngay date, CN int, h int, PRIMARY KEY (Ngay, MaHV));
INSERT #UngVien (MaHV, Ngay, CN, h)
SELECT h.MaHV, n.Ngay, MIN(c.CN), ABS(CHECKSUM(h.MaHV, n.Ngay))
FROM dbo.HoaDon h
JOIN dbo.ChiTietHD_GDV ct ON ct.MaHD = h.MaHD
JOIN dbo.GoiDichVu g ON g.MaGoi = ct.MaGoi
JOIN #CN c ON c.MaCN = g.MaCN
JOIN #Ngay n ON n.Ngay BETWEEN ct.NgayBatDau AND DATEADD(MONTH, g.ThoiHan, ct.NgayBatDau)
WHERE n.ConThieu > 0
  AND NOT EXISTS (SELECT 1 FROM dbo.CheckIn ci
                  WHERE ci.MaHV = h.MaHV
                    AND ci.ThoiGianVao >= n.Ngay AND ci.ThoiGianVao < DATEADD(DAY, 1, n.Ngay))
GROUP BY h.MaHV, n.Ngay;

/* ---------- 4. Mỗi ngày chọn đủ số lượt còn thiếu rồi thêm vào CheckIn ---------- */
BEGIN TRANSACTION;

WITH Chon AS (
    SELECT u.*, ROW_NUMBER() OVER (PARTITION BY u.Ngay ORDER BY CHECKSUM(u.Ngay, u.MaHV)) AS r
    FROM #UngVien u
),
LuotVao AS (
    SELECT ch.MaHV, ch.h, c.MaCN,
           DATEADD(MINUTE,
                   DATEDIFF(MINUTE, '00:00', c.GioMoCua)
                   + CASE WHEN ch.h % 5 < 2 THEN c.SoPhutVao - 180 + ch.h / 5 % 180   -- 3 giờ cao điểm
                          ELSE ch.h / 5 % (c.SoPhutVao - 180) END,
                   CAST(ch.Ngay AS datetime2(0))) AS Vao
    FROM Chon ch
    JOIN #Ngay n ON n.Ngay = ch.Ngay
    JOIN #CN c ON c.CN = CASE WHEN ch.h / 7 % 5 = 0 THEN ch.CN % @SoCN + 1 ELSE ch.CN END
    WHERE ch.r <= n.ConThieu
)
INSERT dbo.CheckIn (MaHV, MaCN, ThoiGianVao, ThoiGianRa, ThietBi)
SELECT MaHV, MaCN, Vao, DATEADD(MINUTE, 60 + h / 11 % 60, Vao), CONCAT('CQ0', 1 + h / 13 % 4)
FROM LuotVao
ORDER BY Vao;

COMMIT;

/* ---------- 5. Tự kiểm tra nhanh (chạy check-bulk.sql để kiểm tra đủ quy tắc) ---------- */
SELECT COUNT(*) AS TongCheckIn,
       SUM(CASE WHEN ThoiGianRa IS NULL THEN 1 ELSE 0 END) AS ChuaQuetRa
FROM dbo.CheckIn;

SELECT COUNT(*) AS SoNgayThieuUngVien
FROM #Ngay n
WHERE n.ConThieu > (SELECT COUNT(*) FROM #UngVien u WHERE u.Ngay = n.Ngay);

SELECT FORMAT(ThoiGianVao, 'yyyy-MM') AS Thang, COUNT(*) AS SoLuotCheckIn
FROM dbo.CheckIn GROUP BY FORMAT(ThoiGianVao, 'yyyy-MM') ORDER BY Thang;
