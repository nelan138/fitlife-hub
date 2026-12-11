# TRƯỜNG ĐẠI HỌC KHOA HỌC TỰ NHIÊN

# ĐẠI HỌC QUỐC GIA TPHCM

# KHOA CÔNG NGHỆ THÔNG TIN

![Logo Trường Đại học Khoa học Tự nhiên, ĐHQG-HCM][image1]  
Cơ sở dữ liệu nâng cao \- CSC12002

---

# HỆ THỐNG QUẢN LÝ CHUỖI PHÒNG TẬP  FITLIFE HUB

---

| Sinh viên thực hiện |  | Giảng viên |
| :---- | :---- | ----- |
| 24127168 | Lê Trọng Hiếu | Nguyễn Trần Minh Thư |
| 24127455 | Lại Phan Nhật Nam | Hồ Thị Hoàng Vy |
| 24127465 | Huỳnh Trung Ngạn |  |
| 24127473 | Đào Thanh Nhân |   |

MỤC LỤC

**[1 MỞ ĐẦU	2](#1-mở-đầu)**

[1.1 Giới Thiệu Đồ Án	2](#1.1-giới-thiệu-đồ-án)

[1.1.1 Tổng quan	2](#1.1.1-tổng-quan)

[1.1.2 Mục tiêu	2](#1.1.2-mục-tiêu)

[1.2 Kế Hoạch Thực Hiện	3](#1.2-kế-hoạch-thực-hiện)

[**2 PHÂN TÍCH HỆ THỐNG	5**](#2-phân-tích-hệ-thống)

[2.1  Mô Tả Quy Trình Nghiệp Vụ	5](#2.1-mô-tả-quy-trình-nghiệp-vụ)

[2.1.1  Quy trình quản lý chi nhánh	5](#2.1.1-quy-trình-quản-lý-chi-nhánh)

[2.1.2 Quy trình quản lý nhân sự và điều chuyển	6](#2.1.2-quy-trình-quản-lý-nhân-sự-và-điều-chuyển)

[2.1.3 Quy trình đăng ký hội viên	7](#2.1.3-quy-trình-đăng-ký-hội-viên)

[2.1.4 Quy trình mua gói dịch vụ	8](#2.1.4-quy-trình-mua-gói-dịch-vụ)

[2.1.5 Quy trình check-in	9](#2.1.5-quy-trình-check-in)

[2.1.6 Quy trình đặt lịch PT 1-1	9](#2.1.6-quy-trình-đặt-lịch-pt-1-1)

[2.1.7 Quy trình đánh giá huấn luyện viên	10](#2.1.7-quy-trình-đánh-giá-huấn-luyện-viên)

[2.1.8 Quy trình bán lẻ và quản lý tồn kho	11](#2.1.8-quy-trình-bán-lẻ-và-quản-lý-tồn-kho)

[2.1.9 Quy trình thanh toán, tích điểm và xét hạng	11](#2.1.9-quy-trình-thanh-toán,-tích-điểm-và-xét-hạng)

[2.2 Danh Sách Chức Năng	12](#2.2-danh-sách-chức-năng)

[2.2.1 Hội viên	13](#2.2.1-hội-viên)

[2.2.2 Lễ tân	13](#2.2.2-lễ-tân)

[2.2.3 Huấn luyện viên (PT)	14](#2.2.3-huấn-luyện-viên-\(pt\))

[2.2.4 Nhân viên bán hàng	14](#2.2.4-nhân-viên-bán-hàng)

[2.2.5 Quản lý chi nhánh	15](#2.2.5-quản-lý-chi-nhánh)

[2.2.6 Ban giám đốc	15](#2.2.6-ban-giám-đốc)

[2.2.7 Hệ thống (tự động)	16](#2.2.7-hệ-thống-\(tự-động\))

[**3 THIẾT KẾ CƠ SỞ DỮ LIỆU	16**](#3-thiết-kế-cơ-sở-dữ-liệu)

[3.1 Thiết Kế Quan Niệm	16](#3.1-thiết-kế-quan-niệm)

[3.1.1 Business rule	16](#3.1.1-business-rule)

[3.1.2 Lược đồ thực thể kết hợp (ERD)	21](#3.1.2-lược-đồ-thực-thể-kết-hợp-\(erd\))

[3.2 Thiết Kế Logic	21](#3.2-thiết-kế-logic)

[3.2.1 Lược đồ quan hệ	21](#3.2.1-lược-đồ-quan-hệ)

[3.2.2 Phụ thuộc hàm	23](#3.2.2-phụ-thuộc-hàm)

[3.2.3 Dạng chuẩn	24](#3.2.3-dạng-chuẩn)

[3.3 Thiết Kế Vật Lý	25](#3.3-thiết-kế-vật-lý)

[3.3.1 Xác định kịch bản sử dụng	25](#3.3.1-xác-định-kịch-bản-sử-dụng)

[3.3.2 Chuyển đổi lược đồ quan hệ thành bảng	25](#3.3.2-chuyển-đổi-lược-đồ-quan-hệ-thành-bảng)

[3.3.3 Phân tích truy vấn chi tiết	25](#3.3.3-phân-tích-truy-vấn-chi-tiết)

[3.3.3.1 Kịch bản: Check-in tại cửa quay giờ cao điểm	25](#heading=h.5982xnd747vh)

[3.3.3.2 Kịch bản: Đặt lịch PT 1-1 và đánh giá HLV	25](#heading=h.7ugik86plm2b)

[3.3.3.3 Kịch bản: Mua gói, thanh toán, tích điểm và xét hạng	26](#heading=h.3gf22d2vr744)

[3.3.3.4 Kịch bản: Bán lẻ và quản lý tồn kho	26](#heading=h.r881r5y4c2zh)

[3.3.3.5 Kịch bản: Báo cáo doanh thu và tỷ lệ lấp đầy	26](#heading=h.f5zjgaakeq8g)

[3.3.3.6 Kịch bản: Điều chuyển nhân sự và tính hoa hồng PT	26](#heading=h.ej58h0jnus87)

[3.3.3.7 Kịch bản: Tra cứu và chăm sóc hội viên	26](#heading=h.2kw2xpcnldym)

[3.3.4 Xác định Index và Partition	27](#3.3.4-xác-định-index-và-partition)

[**4 TRIỂN KHAI VÀ ĐÁNH GIÁ	27**](#4-triển-khai-và-đánh-giá)

[4.1 Công Nghệ Sử Dụng	27](#4.1-công-nghệ-sử-dụng)

[4.2 Đánh Giá Kết Quả	27](#4.2-đánh-giá-kết-quả)

[4.2.1 Phương pháp đánh giá	27](#4.2.1-phương-pháp-đánh-giá)

[4.2.2 Kết quả đánh giá chi tiết	27](#4.2.2-kết-quả-đánh-giá-chi-tiết)

[4.3 Tổng Kết	27](#4.3-tổng-kết)

## 

# **1	MỞ ĐẦU** {#1-mở-đầu}

## **1.1	Giới Thiệu Đồ Án** {#1.1-giới-thiệu-đồ-án}

### 1.1.1	Tổng quan {#1.1.1-tổng-quan}

Nhu cầu luyện tập thể thao và chăm sóc sức khỏe tại các đô thị lớn ngày càng tăng, kéo theo sự phát triển của các chuỗi phòng tập đa dịch vụ. Đồ án này xây dựng cơ sở dữ liệu cho hệ thống quản lý chuỗi phòng tập **FitLife Hub**, gồm 12 chi nhánh tại các thành phố lớn.

Mỗi chi nhánh cung cấp dịch vụ phòng tập (Gym, Yoga, GroupX), huấn luyện viên cá nhân (PT 1-1), Spa/Sauna và cửa hàng bán thực phẩm bổ sung, phụ kiện tập luyện. 

Hệ thống gồm các phân hệ chính:

* Quản lý đa chi nhánh và nhân sự: quản lý thông tin chi nhánh, danh mục gói dịch vụ của từng chi nhánh, nhân viên, lịch sử điều chuyển công tác giữa các chi nhánh và tính hoa hồng cho huấn luyện viên.

* Dịch vụ tập luyện: bán gói tập theo thời hạn, kiểm soát ra vào bằng check-in tại cửa quay, đặt lịch tập PT 1-1 và đánh giá huấn luyện viên.

* Bán lẻ và tồn kho: bán thực phẩm bổ sung, phụ kiện và quản lý tồn kho theo từng chi nhánh.

* Hội viên thân thiết: tích điểm Loyalty và tự động xét hạng hội viên (Silver, Gold, Platinum) theo tổng chi tiêu 12 tháng gần nhất.

### 1.1.2	Mục tiêu {#1.1.2-mục-tiêu}

Thông qua đồ án môn **Cơ sở dữ liệu nâng cao**, nhóm hướng đến thiết kế một cơ sở dữ liệu chuẩn hóa, đảm bảo toàn vẹn dữ liệu bằng các quy tắc nghiệp vụ (Business Rules) chặt chẽ. 

Thiết kế đồng thời phải giải quyết 5 vấn đề vận hành mà đề bài nêu:

* Nghẽn check-in giờ cao điểm (17h00–20h00, hơn 10.000 lượt trên toàn hệ thống).

* Trùng lịch huấn luyện viên khi nhiều hội viên đặt cùng lúc.

* Dữ liệu log check-in tăng hơn 300.000 dòng/tháng làm báo cáo chậm.

* Tính lại hạng hội viên mỗi lần thanh toán làm chậm in hóa đơn.

* Sai lệch hoa hồng PT khi huấn luyện viên điều chuyển chi nhánh trong tháng.

## **1.2 Kế Hoạch Thực Hiện** {#1.2-kế-hoạch-thực-hiện}

| Giai đoạn | Công việc | Người phụ trách | Bắt đầu | Kết thúc | Đánh giá |
| :---- | :---- | :---- | :---- | :---- | :---- |
| Phân tích hệ thống | Mô tả quy trình nghiệp vụ 2.1.1 – 2.1.3 | Lê Trọng Hiếu | 16/10/2026 | 23/10/2026 | 100% |
|  | Mô tả quy trình nghiệp vụ 2.1.4 – 2.1.6 | Lại Phan Nhật Nam | 16/10/2026 | 23/10/2026 | 100% |
|  | Mô tả quy trình nghiệp vụ 2.1.7 – 2.1.9 | Huỳnh Trung Ngạn | 16/10/2026 | 23/10/2026 | 100% |
|  | Lập danh sách chức năng và tần suất | Đào Thanh Nhân | 16/10/2026 | 23/10/2026 | 100% |
| Thiết kế quan niệm | Viết business rule, vẽ ER cho 2.1.1 và 2.1.2 (chi nhánh, nhân sự, và điều chuyển) | Lê Trọng Hiếu | 24/10/2026 | 30/10/2026 | 100% |
|  | Viết business rule, vẽ ER cho 2.1.3 và 2.1.9 (hội viên, thanh toán \- tích điểm \- xét hạng) | Lại Phan Nhật Nam | 24/10/2026 | 30/10/2026 | 100% |
|  | Viết business rule, vẽ ER cho 2.1.4 và 2.1.5 (mua gói dịch vụ, check-in) | Huỳnh Trung Ngạn | 24/10/2026 | 30/10/2026 | 100% |
|  | Viết business rule, vẽ ER cho 2.1.6 và 2.1.8 (đặt lịch PT, đánh giá HLV, bán lẻ và tồn kho) | Đào Thanh Nhân | 24/10/2026 | 30/10/2026 | 100% |
|  | Tổng hợp ERD | Tất cả thành viên | 30/10/2026 | 30/10/2026 | 100% |
| Thiết kế logic | Chuyển lược đồ quan hệ, phụ thuộc hàm, chuẩn hóa | Tất cả thành viên | 31/10/2026 | 5/11/2026 | 100% |

# 

# **2	PHÂN TÍCH HỆ THỐNG** {#2-phân-tích-hệ-thống}

## **2.1 	Mô Tả Quy Trình Nghiệp Vụ** {#2.1-mô-tả-quy-trình-nghiệp-vụ}

### 2.1.1 	Quy trình quản lý chi nhánh {#2.1.1-quy-trình-quản-lý-chi-nhánh}

**Quy trình**: Ban giám đốc thêm mới hoặc cập nhật thông tin chi nhánh gồm tên, địa chỉ, số điện thoại, giờ mở cửa, giờ đóng cửa và sức chứa phòng tập. Mọi chi nhánh đều cung cấp đủ các dịch vụ của hệ thống (Gym, Yoga, GroupX, PT 1-1, Spa, Sauna). Mỗi chi nhánh bán một bộ gói dịch vụ riêng với giá riêng. Quản lý chi nhánh và Ban giám đốc cần các báo cáo:

* Doanh thu theo ngày/tháng/quý/năm của từng chi nhánh và toàn hệ thống, so sánh giữa các chi nhánh

* Tỷ lệ lấp đầy phòng tập theo khung giờ và chi nhánh

* Gói tập và sản phẩm bán chạy nhất; gói dịch vụ có doanh thu cao nhất trong 6 tháng gần nhất

**Dữ liệu cần lưu trữ:**

* Thông tin chi nhánh (mã, tên, địa chỉ, số điện thoại, giờ mở cửa, giờ đóng cửa, sức chứa)

* Thông tin dịch vụ (mã, tên) và danh mục gói dịch vụ do từng chi nhánh bán

* Hóa đơn (nhân viên lập, ngày lập, giảm giá,  hình thức thanh toán) và lượt check-in (chi nhánh, thời gian vào/ra)

**Ràng buộc:**

* Mỗi chi nhánh bán một hoặc nhiều gói dịch vụ; mỗi gói dịch vụ do đúng một chi nhánh bán.

* Sức chứa lớn hơn 0\.

* Doanh thu chi nhánh bằng tổng thanh toán của các hóa đơn lập tại chi nhánh trong khoảng thời gian truy vấn.

* Tỷ lệ lấp đầy của một khung giờ bằng số hội viên đang có mặt tại chi nhánh trong khung giờ đó chia cho sức chứa.

* Địa chỉ là duy nhất cho từng chi nhánh

* Giờ mở cửa phải xảy ra trước giờ đóng cửa

### 2.1.2 Quy trình quản lý nhân sự và điều chuyển {#2.1.2-quy-trình-quản-lý-nhân-sự-và-điều-chuyển}

**Quy trình**: Ban giám đốc thêm mới hoặc cập nhật thông tin nhân viên. Chức vụ gồm: Huấn luyện viên (PT), Lễ tân, Quản lý chi nhánh, Nhân viên bán hàng, và không thay đổi trong suốt thời gian làm việc và các kỳ công tác khác. Khi nhân viên được phân công hoặc điều chuyển sang chi nhánh khác, hệ thống đóng quá trình công tác hiện tại và mở quá trình mới, lưu lại:

* Nhân viên được phân công

* Chi nhánh làm việc

* Ngày bắt đầu, ngày kết thúc (để trống nếu đang hiệu lực)

Cuối tháng, hệ thống tính hoa hồng cho huấn luyện viên theo từng buổi PT đã hoàn thành, với một tỷ lệ hoa hồng chung X% áp dụng cho mọi HLV.

**Dữ liệu cần lưu trữ:**

* Thông tin nhân viên (mã, họ tên, số điện thoại, lương cơ bản, chức vụ)

* Lịch sử công tác (nhân viên, chi nhánh, ngày bắt đầu, ngày kết thúc)

**Ràng buộc:**

* Lương cơ bản của nhân viên phải lớn hơn 0\.

* Số điện thoại của nhân viên là duy nhất.

* Các quá trình công tác của một nhân viên không chồng lấn thời gian; tại mỗi thời điểm nhân viên chỉ làm tại một chi nhánh.

* Ngày kết thúc không trước ngày bắt đầu; khi điều chuyển, chi nhánh mới phải khác chi nhánh cũ.

* HLV không được điều chuyển sang chi nhánh khác khi còn lịch hẹn PT ở trạng thái Đã đặt.

* Chi nhánh hiện tại của nhân viên là chi nhánh của lần công tác chưa có ngày kết thúc.

* Hoa hồng một buổi PT \= (đơn giá của gói PT trong hóa đơn / số buổi PT của gói) × X%; hoa hồng được ghi cho chi nhánh nơi buổi PT diễn ra.

* Tỷ lệ hoa hồng X% là tham số chung của hệ thống, nằm trong khoảng 0–100%. Chỉ nhân viên có chức vụ HLV mới có hoa hồng PT.

### 2.1.3 Quy trình đăng ký hội viên {#2.1.3-quy-trình-đăng-ký-hội-viên}

**Quy trình:** Lễ tân thêm mới hoặc cập nhật thông tin hội viên gồm họ tên, số điện thoại, email, CCCD, giới tính, ngày sinh; ngày đăng ký là ngày tạo hồ sơ. Hội viên mới chưa có hạng và chưa có điểm Loyalty. Hội viên được xếp vào một trong ba hạng Silver, Gold, Platinum khi tổng chi tiêu 12 tháng gần nhất đạt ngưỡng của hạng. Mỗi hạng có thông tin:

* Tên hạng

* Ngưỡng chi tiêu tối thiểu (tổng chi tiêu 12 tháng thấp nhất để đạt hạng)

| Hạng | Tổng chi tiêu 12 tháng gần nhất (đề xuất) |
| :---- | :---- |
| Silver | Từ 2.500.000 đến dưới 5.000.000 VNĐ |
| Gold | Từ 5.000.000 đến dưới 10.000.000 VNĐ |
| Platinum | Từ 10.000.000 VNĐ trở lên |

**Dữ liệu cần lưu trữ:**

1. Thông tin hội viên và hạng hiện tại của hội viên

2. Thông tin hạng hội viên (tên, ngưỡng chi tiêu tối thiểu)

**Ràng buộc:**

* CCCD và số điện thoại của hội viên không trùng với hội viên khác; email (nếu có) không trùng.

* Ngày sinh phải trước ngày đăng ký; giới tính thuộc {Nam, Nữ, Khác}.

* Hạng hội viên

* Mỗi hội viên thuộc không hoặc một hạng (hội viên mới chưa có hạng).

* Hạng của hội viên là hạng có ngưỡng chi tiêu tối thiểu lớn nhất không vượt tổng chi tiêu 12 tháng gần nhất; chưa đạt ngưỡng Silver thì chưa có hạng.

### 2.1.4 Quy trình mua gói dịch vụ {#2.1.4-quy-trình-mua-gói-dịch-vụ}

**Quy trình:** Hội viên chọn mua một hoặc nhiều gói dịch vụ tại quầy lễ tân. Mỗi gói thuộc một dịch vụ (Gym, Yoga, PT 1-1, Spa…) và do một chi nhánh bán; gói gồm mã gói, tên gói, thời hạn (3, 6 hoặc 12 tháng), giá tiền, và gói thuộc dịch vụ PT 1-1 có thêm số buổi PT. Hội viên mua các gói trong danh mục của chi nhánh lập hóa đơn. Mỗi gói được mua là một dòng của hóa đơn gói, gồm ngày bắt đầu và đơn giá lúc mua; ngày hết hạn được tính từ ngày bắt đầu và thời hạn của gói. Gói đã mua dùng được tại bất kỳ chi nhánh nào. Việc thanh toán theo quy trình 2.1.9.

**Dữ liệu cần lưu trữ**:

* Thông tin gói dịch vụ (và số buổi với gói PT 1-1)

* Chi tiết hóa đơn gói (hóa đơn, gói, ngày bắt đầu, đơn giá)

**Ràng buộc**:

* Mỗi gói thuộc đúng một dịch vụ và do đúng một chi nhánh bán; thời hạn thuộc {3, 6, 12} tháng; giá lớn hơn 0\.

* Gói thuộc dịch vụ PT 1-1 phải có số buổi PT lớn hơn 0; các gói khác để trống số buổi.

* Ngày bắt đầu không trước ngày lập hóa đơn; ngày hết hạn \= ngày bắt đầu \+ thời hạn của gói.

* Đơn giá của gói trong hóa đơn giữ nguyên khi giá gói thay đổi sau này.

* Thời hạn và số buổi PT của gói không được sửa sau khi gói đã được mua; muốn thay đổi thì tạo gói mới.

* Mỗi dòng gói thuộc đúng một hóa đơn gói; một gói xuất hiện tối đa một lần trong một hóa đơn.

* Gói được mua phải thuộc danh mục của chi nhánh lập hóa đơn.

### 2.1.5 Quy trình check-in {#2.1.5-quy-trình-check-in}

**Quy trình:** Hội viên quét thẻ hoặc mã QR tại cửa quay của bất kỳ chi nhánh nào. Hệ thống kiểm tra hội viên có ít nhất một gói còn hạn: nếu hợp lệ thì ghi nhận lượt check-in và mở cửa, nếu không thì từ chối. Khi ra về, hội viên quét lại để ghi thời gian ra; lượt quên quét ra được hệ thống tự đóng khi chi nhánh đóng cửa. Khung 17h00–20h00 có hơn 10.000 lượt quét trên toàn hệ thống. Lịch sử tập luyện của hội viên được tổng hợp từ các lượt check-in và các buổi PT đã hoàn thành.

**Dữ liệu cần lưu trữ:**

* Lượt check-in (hội viên, chi nhánh, thời gian vào, thời gian ra, cửa kiểm soát/thiết bị trong chi nhánh)

* Các gói hội viên đã mua (để kiểm tra hạn)

**Ràng buộc:**

* Check-in chỉ hợp lệ khi hội viên có ít nhất một gói còn hạn vào thời điểm quét; gói đã mua dùng được ở mọi chi nhánh.

* Thời gian vào nằm trong giờ mở cửa của chi nhánh; thời gian ra lớn hơn thời gian vào.

* Mỗi hội viên có tối đa một lượt check-in chưa check-out tại một thời điểm.

* Lượt quét bị từ chối không được lưu vào lịch sử check-in.

### 2.1.6 Quy trình đặt lịch PT 1-1 {#2.1.6-quy-trình-đặt-lịch-pt-1-1}

**Quy trình**: Hội viên có gói PT 1-1 còn hạn và còn buổi chọn huấn luyện viên, chi nhánh và ngày giờ tập (mỗi buổi 60 phút). Hệ thống kiểm tra HLV có chức vụ HLV và đang công tác tại đúng chi nhánh đó vào ngày tập, HLV và hội viên đều rảnh khung giờ, khung giờ nằm trong giờ mở cửa; nếu hợp lệ thì tạo lịch hẹn ở trạng thái Đã đặt. Khi hai hội viên đặt cùng HLV cùng khung giờ tại cùng thời điểm, chỉ một yêu cầu được chấp nhận. Hội viên có thể hủy trước giờ tập (trạng thái Hủy, buổi được trả lại cho gói). Sau buổi tập, HLV xác nhận trạng thái Đã hoàn thành.

**Dữ liệu cần lưu trữ**:

* Lịch hẹn PT (mã lịch hẹn, gói PT đã mua, HLV phụ trách, chi nhánh, ngày giờ tập, trạng thái, điểm đánh giá)

* Thông tin gói PT đã mua (số buổi, hạn sử dụng)

* Lịch sử công tác của HLV

**Ràng buộc**:

* Lịch hẹn chỉ gắn với gói đã mua thuộc dịch vụ PT 1-1, còn hạn vào ngày tập.

* Số lịch hẹn Đã đặt hoặc Đã hoàn thành của một gói đã mua không vượt số buổi của gói.

* Một HLV không có hai lịch hẹn (không tính đã hủy) trùng khung giờ; một hội viên cũng vậy.

* HLV phải có chức vụ HLV; chi nhánh của lịch hẹn là chi nhánh HLV đang công tác vào ngày tập.

* Trạng thái chỉ chuyển từ Đã đặt sang Đã hoàn thành hoặc Hủy, không chuyển ngược.

### 2.1.7 Quy trình đánh giá huấn luyện viên {#2.1.7-quy-trình-đánh-giá-huấn-luyện-viên}

**Quy trình**: Sau mỗi buổi PT đã hoàn thành, hội viên có thể đánh giá HLV bằng điểm từ 1 đến 5\. Đánh giá được liên kết với buổi PT, qua đó biết HLV, hội viên và chi nhánh liên quan. Quản lý chi nhánh dùng điểm đánh giá trung bình và số buổi dạy để đo hiệu suất HLV.

**Dữ liệu cần lưu trữ**:

* Điểm đánh giá của lịch hẹn PT (để trống khi hội viên chưa đánh giá)

**Ràng buộc**:

* Chỉ đánh giá được lịch hẹn ở trạng thái Đã hoàn thành; mỗi lịch hẹn có tối đa một đánh giá.

* Điểm đánh giá thuộc {1, 2, 3, 4, 5}.

* Đánh giá không được chỉnh sửa sau khi gửi.

### 2.1.8 Quy trình bán lẻ và quản lý tồn kho {#2.1.8-quy-trình-bán-lẻ-và-quản-lý-tồn-kho}

**Quy trình:** Nhân viên bán hàng tư vấn sản phẩm (whey protein, bình nước, thảm yoga...), kiểm tra tồn kho tại chi nhánh và lập hóa đơn sản phẩm theo quy trình 2.1.9. Sau khi bán, tồn kho của sản phẩm tại chi nhánh giảm tương ứng. Quản lý chi nhánh nhập thêm hàng hoặc điều chỉnh tồn kho, và theo dõi báo cáo tồn kho.

**Dữ liệu cần lưu trữ**:

* Thông tin sản phẩm (mã, tên, loại, giá bán)

* Số lượng tồn của từng sản phẩm tại từng chi nhánh

* Chi tiết hóa đơn sản phẩm (hóa đơn, sản phẩm, số lượng, đơn giá)

**Ràng buộc**:

* Mỗi sản phẩm có thể có ở nhiều chi nhánh; mỗi chi nhánh có thể có nhiều sản phẩm.

* Số lượng tồn không âm; số lượng bán trong hóa đơn lớn hơn 0 và không vượt tồn kho của chi nhánh lập hóa đơn tại thời điểm bán.

* Sản phẩm trong hóa đơn phải có trong kho của chi nhánh lập hóa đơn.

* Đơn giá trong hóa đơn là giá lúc bán, không đổi khi giá sản phẩm thay đổi.

### 2.1.9 Quy trình thanh toán, tích điểm và xét hạng {#2.1.9-quy-trình-thanh-toán,-tích-điểm-và-xét-hạng}

**Quy trình:** Nhân viên lập hóa đơn tại chi nhánh cho một hội viên. Mỗi hóa đơn là hóa đơn gói (do lễ tân hoặc quản lý chi nhánh lập) hoặc hóa đơn sản phẩm (do nhân viên bán hàng hoặc quản lý chi nhánh lập), không gồm cả hai. Hóa đơn gồm:

* Mã hóa đơn, ngày lập

* Nhân viên lập (chi nhánh lập là chi nhánh nhân viên đang công tác vào ngày lập)

* Thông tin hội viên

* Danh sách gói dịch vụ (với hóa đơn gói) hoặc danh sách sản phẩm (với hóa đơn sản phẩm)

* Tổng tiền, giảm giá, tổng thanh toán

Hội viên chọn hình thức thanh toán (Tiền mặt, VNPay, Thẻ); hóa đơn được in. Sau đó hội viên được cộng điểm Loyalty (1 điểm \= 100.000 VNĐ) và hạng được xét lại theo tổng chi tiêu 12 tháng gần nhất. Mỗi ngày, hạng cũng được xét lại khi có hóa đơn ra khỏi khoảng 12 tháng, nên hạng có thể bị hạ.

**Dữ liệu cần lưu trữ**:

* Hóa đơn gói và chi tiết gói; hóa đơn sản phẩm và chi tiết sản phẩm

* Thông tin hội viên và hạng hiện tại

* Thông tin hạng hội viên, nhân viên lập và chi nhánh

**Ràng buộc**:

* Mỗi hóa đơn là đúng một trong hai loại: hóa đơn gói hoặc hóa đơn sản phẩm; mỗi hóa đơn có ít nhất một dòng.

* Tổng tiền của hóa đơn gói \= tổng đơn giá các gói; của hóa đơn sản phẩm \= tổng (số lượng × đơn giá) các sản phẩm. Tổng thanh toán \= tổng tiền – giảm giá và không âm.

* Mỗi hóa đơn thanh toán bằng đúng một hình thức thuộc {Tiền mặt, VNPay, Thẻ}.

* Điểm thưởng của hóa đơn \= phần nguyên của tổng thanh toán / 100.000.

* Hóa đơn gói do Lễ tân hoặc Quản lý chi nhánh lập; hóa đơn sản phẩm do Nhân viên bán hàng hoặc Quản lý chi nhánh lập. Nhân viên lập phải đang công tác tại chi nhánh lập hóa đơn vào ngày lập.

* Hóa đơn đã lập không được sửa hoặc xóa.

## **2.2	Danh Sách Chức Năng** {#2.2-danh-sách-chức-năng}

Tần suất dưới đây do nhóm ước lượng từ số liệu của đề (12 chi nhánh, hơn 10.000 lượt check-in trong khung 17h00–20h00 mỗi ngày, khoảng 300.000 dòng check-in mỗi tháng) và các giả định: khoảng 40.000 hội viên đang hoạt động, 12 HLV mỗi chi nhánh, khoảng 700 hóa đơn mỗi ngày trên toàn hệ thống.

### 2.2.1	Hội viên {#2.2.1-hội-viên}

| Chức năng | Tần suất sử dụng |
| :---- | :---- |
| Check-in tại cửa quay (quét thẻ/QR) | 7–8 lần / hội viên / tháng; toàn hệ thống 10.000 lượt / ngày, dồn vào 17h00–20h00 |
| Check-out tại cửa quay | Bằng số lần check-in |
| Xem thông tin cá nhân, hạng, điểm Loyalty, hạn gói | 2–5 lần / tháng |
| Xem danh sách gói dịch vụ và giá | 1–2 lần / tháng |
| Tìm chi nhánh và xem gói dịch vụ của chi nhánh | 1–2 lần / tháng |
| Xem lịch trống của HLV | 4–8 lần / tháng (hội viên có gói PT) |
| Đặt lịch PT 1-1 | 8 lần / tháng (hội viên có gói PT); toàn hệ thống khoảng 1.100 lần / ngày |
| Hủy lịch PT 1-1 | 1 lần / tháng; khoảng 15% số lịch đã đặt |
| Xem lịch sử tập luyện và lịch hẹn PT | 2–4 lần / tháng |
| Đánh giá HLV sau buổi PT | 3–4 lần / tháng (khoảng 45% số buổi hoàn thành) |
| Xem lịch sử hóa đơn | 1–2 lần / tháng |

### 2.2.2	Lễ tân {#2.2.2-lễ-tân}

| Chức năng | Tần suất sử dụng |
| :---- | :---- |
| Đăng ký hội viên mới | 4–5 lần / ngày / chi nhánh |
| Cập nhật thông tin hội viên | 2–3 lần / ngày / chi nhánh |
| Tra cứu hội viên theo mã, SĐT, CCCD | 250 lần / ngày / chi nhánh |
| Lập hóa đơn mua/gia hạn gói dịch vụ | 15–20 lần / ngày / chi nhánh |
| Đặt hoặc hủy lịch PT hộ hội viên | 20–30 lần / ngày / chi nhánh |
| Xem danh sách hội viên check-in trong ngày theo khung giờ | 10 lần / ngày / chi nhánh |

### 2.2.3	Huấn luyện viên (PT) {#2.2.3-huấn-luyện-viên-(pt)}

| Chức năng | Tần suất sử dụng |
| :---- | :---- |
| Xem lịch dạy | 3–5 lần / HLV / ngày |
| Xác nhận hoàn thành buổi PT | 6–7 lần / HLV / ngày (toàn hệ thống khoảng 900 lần / ngày) |
| Xem đánh giá của hội viên | 1 lần / HLV / tuần |
| Xem hoa hồng và lịch sử công tác của bản thân | 1–2 lần / HLV / tháng |

### 2.2.4	Nhân viên bán hàng {#2.2.4-nhân-viên-bán-hàng}

| Chức năng | Tần suất sử dụng |
| :---- | :---- |
| Tra cứu sản phẩm và tồn kho tại chi nhánh | 60–80 lần / ngày / chi nhánh |
| Lập hóa đơn bán lẻ sản phẩm | 40 lần / ngày / chi nhánh |

### 2.2.5	Quản lý chi nhánh {#2.2.5-quản-lý-chi-nhánh}

| Chức năng | Tần suất sử dụng |
| :---- | :---- |
| Xem doanh thu chi nhánh theo ngày/tháng/quý/năm | 5 lần / ngày |
| Xem tỷ lệ lấp đầy phòng tập theo khung giờ | 2 lần / ngày |
| Xem gói tập và sản phẩm bán chạy | 1 lần / ngày |
| Xem báo cáo tồn kho | 2 lần / ngày |
| Nhập hàng hoặc điều chỉnh tồn kho | 3 lần / ngày |
| Xem hiệu suất HLV (số buổi dạy, điểm đánh giá) | 1 lần / ngày |
| Xem hội viên sắp hết hạn gói hoặc lâu chưa quay lại | 1 lần / ngày |
| Tra cứu nhân viên của chi nhánh | 3–5 lần / ngày |

### 2.2.6	Ban giám đốc {#2.2.6-ban-giám-đốc}

| Chức năng | Tần suất sử dụng |
| :---- | :---- |
| Xem doanh thu toàn hệ thống và so sánh giữa các chi nhánh | 5–10 lần / ngày |
| Xem gói dịch vụ có doanh thu cao nhất trong 6 tháng gần nhất | 1–2 lần / ngày |
| Xem tỷ lệ phân bổ hạng hội viên | 1–2 lần / ngày |
| Thêm/xóa/cập nhật nhân viên, cập nhật lương | 10 lần / tháng |
| Điều chuyển nhân viên | 10 lần / tháng |
| Xem hoa hồng PT theo HLV và chi nhánh | 1 lần / ngày |
| Quản lý danh mục (chi nhánh, dịch vụ, gói dịch vụ của từng chi nhánh, sản phẩm, hạng) | 5 lần / tuần |

### 2.2.7	Hệ thống (tự động) {#2.2.7-hệ-thống-(tự-động)}

| Chức năng | Tần suất sử dụng |
| :---- | :---- |
| Cộng điểm, cộng tổng chi tiêu và xét hạng sau mỗi hóa đơn | Mỗi hóa đơn một lần, khoảng 700 lần / ngày |
| Trừ hóa đơn quá 12 tháng khỏi tổng chi tiêu và xét hạ hạng | 1 lần / đêm |
| Tự đóng lượt check-in quên check-out | 1 lần / chi nhánh / ngày (lúc đóng cửa) |
| Tính hoa hồng PT theo tháng | 1 lần / tháng, khoảng 27.000 buổi PT mỗi lần |

# **3	THIẾT KẾ CƠ SỞ DỮ LIỆU** {#3-thiết-kế-cơ-sở-dữ-liệu}

## **3.1	Thiết Kế Quan Niệm** {#3.1-thiết-kế-quan-niệm}

### 3.1.1	Business rule {#3.1.1-business-rule}

Các business rule được nhóm theo quy trình nghiệp vụ ở mục 2.1. Mỗi quan hệ trên ERD được phát biểu theo cả hai chiều; các ràng buộc ERD không vẽ được được ghi thêm ngay trong bảng của quy trình liên quan.

| 2.1.1 Quy trình quản lý chi nhánh |
| :---- |
| Mỗi chi nhánh có mã chi nhánh, và số điện thoại duy nhất; giờ mở cửa nhỏ hơn giờ đóng cửa; sức chứa lớn hơn 0\. |
| Mỗi chi nhánh bán một hoặc nhiều gói dịch vụ. Mỗi gói dịch vụ do đúng một chi nhánh bán. |
| Hệ thống có các dịch vụ Gym, Yoga, GroupX, PT 1-1, Spa, Sauna; mọi dịch vụ đều có ở mọi chi nhánh. |
| Doanh thu chi nhánh \= tổng thanh toán của các hóa đơn lập tại chi nhánh trong khoảng thời gian xét. |
| Tỷ lệ lấp đầy của một khung giờ \= số hội viên có mặt tại chi nhánh trong khung giờ đó / sức chứa của chi nhánh. |

| 2.1.2 Quy trình quản lý nhân sự và điều chuyển |
| :---- |
| Mỗi nhân viên có mã nhân viên duy nhất; lương cơ bản lớn hơn 0; chức vụ thuộc {HLV, Lễ tân, Quản lý chi nhánh, Nhân viên bán hàng} và không thay đổi trong suốt thời gian làm việc. |
| Mỗi nhân viên công tác tại một hoặc nhiều chi nhánh theo thời gian. Mỗi chi nhánh có không hoặc nhiều nhân viên công tác. Mỗi lần công tác được xác định bởi nhân viên, chi nhánh và ngày bắt đầu. |
| Các lần công tác của một nhân viên không chồng lấn thời gian; ngày kết thúc (nếu có) không trước ngày bắt đầu; mỗi nhân viên có tối đa một lần công tác chưa có ngày kết thúc. |
| Khi điều chuyển, lần công tác hiện tại được đóng và lần công tác mới được mở; chi nhánh mới phải khác chi nhánh của lần công tác liền trước. |
| HLV không được điều chuyển sang chi nhánh khác khi còn lịch hẹn PT ở trạng thái Đã đặt. |
| Chi nhánh hiện tại của nhân viên là chi nhánh của lần công tác chưa có ngày kết thúc. |
| Chỉ nhân viên có chức vụ HLV mới được tính hoa hồng. Hoa hồng một buổi PT \= (đơn giá của gói PT trong hóa đơn / số buổi PT của gói) × tỷ lệ hoa hồng chung X% của hệ thống. |
| Hoa hồng của buổi PT được ghi cho chi nhánh nơi buổi PT diễn ra. Hoa hồng tháng của HLV \= tổng hoa hồng các buổi Đã hoàn thành trong tháng. |

| 2.1.3 Quy trình đăng ký hội viên |
| :---- |
| Mỗi hội viên có mã hội viên duy nhất; CCCD và số điện thoại không trùng với hội viên khác; email (nếu có) không trùng. |
| Ngày sinh trước ngày đăng ký; giới tính thuộc {Nam, Nữ, Khác}. |
| Hệ thống có 3 hạng Silver, Gold, Platinum. Mỗi hạng có tên hạng duy nhất và ngưỡng chi tiêu tối thiểu duy nhất. Ngưỡng đề xuất: Silver 2.500.000 VNĐ, Gold 5.000.000 VNĐ, Platinum 10.000.000 VNĐ. |
| Mỗi hội viên thuộc không hoặc một hạng. Mỗi hạng có không hoặc nhiều hội viên. Hội viên mới chưa có hạng. |
| Tổng chi tiêu 12 tháng của hội viên \= tổng thanh toán các hóa đơn của hội viên lập trong 12 tháng gần nhất. Hội viên thuộc hạng có ngưỡng lớn nhất không vượt tổng chi tiêu 12 tháng; chưa đạt ngưỡng Silver thì chưa có hạng. |
| Điểm Loyalty của hội viên \= tổng điểm thưởng các hóa đơn của hội viên. |

| 2.1.4 Quy trình mua gói dịch vụ |
| :---- |
| Mỗi gói dịch vụ thuộc đúng một dịch vụ. Mỗi dịch vụ có không hoặc nhiều gói dịch vụ. |
| Mỗi gói có mã gói duy nhất; thời hạn thuộc {3, 6, 12} tháng; giá tiền lớn hơn 0\. |
| Gói thuộc dịch vụ PT 1-1 có số buổi PT lớn hơn 0; gói thuộc dịch vụ khác không có số buổi PT. |
| Mỗi hóa đơn gói gồm một hoặc nhiều gói dịch vụ. Mỗi gói dịch vụ được mua trong không hoặc nhiều hóa đơn gói. Một gói xuất hiện tối đa một lần trong một hóa đơn. |
| Mỗi dòng gói trong hóa đơn có ngày bắt đầu và đơn giá. Ngày bắt đầu không trước ngày lập hóa đơn; ngày hết hạn \= ngày bắt đầu \+ thời hạn của gói. |
| Gói được mua phải do chi nhánh lập hóa đơn bán. Sau khi mua, gói dùng được tại mọi chi nhánh. |
| Đơn giá của dòng gói là giá gói lúc mua, không đổi khi giá gói thay đổi sau này. |
| Thời hạn và số buổi PT của gói không được sửa sau khi gói đã được mua; muốn thay đổi thì tạo gói mới. |

| 2.1.5 Quy trình check-in |
| :---- |
| Mỗi hội viên check-in không hoặc nhiều lần tại các chi nhánh. Mỗi chi nhánh có không hoặc nhiều lượt check-in. Mỗi lượt check-in được xác định bởi hội viên, chi nhánh và thời gian vào. |
| Check-in chỉ hợp lệ khi hội viên có ít nhất một gói còn hạn (ngày bắt đầu ≤ ngày quét ≤ ngày hết hạn); lượt bị từ chối không được ghi nhận. |
| Thời gian vào nằm trong giờ mở cửa của chi nhánh; thời gian ra lớn hơn thời gian vào và không sau giờ đóng cửa; lượt quên quét ra được tự đóng với thời gian ra bằng giờ đóng cửa. |
| Mỗi hội viên có tối đa một lượt check-in chưa có thời gian ra. |
| Thiết bị là mã cửa quay trong chi nhánh (ví dụ CQ02); các chi nhánh khác nhau có thể dùng cùng mã thiết bị. |

| 2.1.6 Quy trình đặt lịch PT 1-1 |
| :---- |
| Mỗi dòng gói trong hóa đơn dùng cho không hoặc nhiều lịch hẹn PT. Mỗi lịch hẹn PT dùng đúng một dòng gói; gói đó thuộc dịch vụ PT 1-1 và còn hạn vào ngày tập. |
| Mỗi HLV dạy không hoặc nhiều lịch hẹn PT. Mỗi lịch hẹn PT do đúng một nhân viên có chức vụ HLV dạy. |
| Mỗi lịch hẹn PT diễn ra tại đúng một chi nhánh. Mỗi chi nhánh có không hoặc nhiều lịch hẹn PT. Chi nhánh của lịch hẹn là chi nhánh HLV đang công tác vào ngày tập. |
| Ngày giờ tập bắt đầu vào giờ tròn, mỗi buổi kéo dài 60 phút và nằm trọn trong giờ mở cửa của chi nhánh. |
| Một HLV không có hai lịch hẹn chưa hủy cùng ngày giờ tập; một hội viên cũng vậy. |
| Số lịch hẹn Đã đặt hoặc Đã hoàn thành của một dòng gói không vượt quá số buổi PT của gói. |
| Trạng thái thuộc {Đã đặt, Đã hoàn thành, Hủy}; chỉ chuyển từ Đã đặt sang Đã hoàn thành hoặc Hủy; chỉ hủy được trước giờ tập. |

| 2.1.7 Quy trình đánh giá huấn luyện viên |
| :---- |
| Mỗi lịch hẹn PT có không hoặc một điểm đánh giá. Chỉ lịch hẹn Đã hoàn thành mới được đánh giá. |
| Điểm đánh giá thuộc {1, 2, 3, 4, 5} và không được sửa sau khi gửi. |

| 2.1.8 Quy trình bán lẻ và quản lý tồn kho |
| :---- |
| Mỗi sản phẩm có mã sản phẩm duy nhất; giá bán lớn hơn 0\. |
| Mỗi chi nhánh có không hoặc nhiều sản phẩm trong kho. Mỗi sản phẩm có trong kho của không hoặc nhiều chi nhánh. Mỗi cặp chi nhánh – sản phẩm có một số lượng tồn không âm. |
| Mỗi hóa đơn sản phẩm gồm một hoặc nhiều sản phẩm. Mỗi sản phẩm được bán trong không hoặc nhiều hóa đơn sản phẩm. Một sản phẩm xuất hiện tối đa một lần trong một hóa đơn. |
| Số lượng bán lớn hơn 0 và không vượt tồn kho của chi nhánh lập hóa đơn; sản phẩm bán phải có trong kho của chi nhánh đó; bán xong thì tồn kho giảm tương ứng. |
| Đơn giá trong hóa đơn là giá bán lúc bán, không đổi khi giá sản phẩm thay đổi. |

| 2.1.9 Quy trình thanh toán, tích điểm và xét hạng |
| :---- |
| Mỗi hội viên có không hoặc nhiều hóa đơn. Mỗi hóa đơn lập cho đúng một hội viên. |
| Mỗi nhân viên lập không hoặc nhiều hóa đơn. Mỗi hóa đơn do đúng một nhân viên lập. |
| Mỗi chi nhánh có không hoặc nhiều hóa đơn. Mỗi hóa đơn lập tại đúng một chi nhánh, là chi nhánh nhân viên lập đang công tác vào ngày lập. |
| Mỗi hóa đơn là đúng một trong hai loại: hóa đơn gói hoặc hóa đơn sản phẩm. Hóa đơn gói do Lễ tân hoặc Quản lý chi nhánh lập; hóa đơn sản phẩm do Nhân viên bán hàng hoặc Quản lý chi nhánh lập. |
| Tổng tiền của hóa đơn gói \= tổng đơn giá các dòng gói; của hóa đơn sản phẩm \= tổng (số lượng × đơn giá). Giảm giá không âm và không vượt tổng tiền; tổng thanh toán \= tổng tiền – giảm giá. |
| Hình thức thanh toán thuộc {Tiền mặt, VNPay, Thẻ}. |
| Điểm thưởng của hóa đơn \= phần nguyên của tổng thanh toán / 100.000. |
| Sau mỗi hóa đơn, và mỗi ngày khi có hóa đơn ra khỏi khoảng 12 tháng, hạng của hội viên được xét lại theo quy tắc 2.1.3. |
| Hóa đơn đã lập không được sửa hoặc xóa. |

### 3.1.2 Lược đồ thực thể kết hợp (ERD) {#3.1.2-lược-đồ-thực-thể-kết-hợp-(erd)}

![][image2]

*Đường dẫn:  [Lược đồ thực thể kết hợp (ERD)](https://drive.google.com/file/d/1H4n8GnXFSV6lVjz67Xh-Rqwsjqa6gu7l/view?usp=sharing)*

## **3.2	Thiết Kế Logic** {#3.2-thiết-kế-logic}

### 3.2.1	Lược đồ quan hệ {#3.2.1-lược-đồ-quan-hệ}

**ChiNhanh** (**MaCN**, TenCN, DiaChi, SDT, GioMoCua, GioDongCua, SucChua)

**DichVu** (**MaDV**, TenDV)

**GoiDichVu** (**MaGoi**, TenGoi, ThoiHan, GiaTien, SoBuoiPT, *MaDV*, *MaCN*)

* MaDV tham chiếu đến MaDV của DichVu  
* MaCN tham chiếu đến MaCN của ChiNhanh

**HangHoiVien** (**TenHang**, NguongChiTieu)

* NguongChiTieu duy nhất trong HangHoiVien

**HoiVien** (**MaHV**, HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, *TenHang*)

* CCCD và SDT duy nhất trong HoiVien  
* TenHang tham chiếu đến TenHang của HangHoiVien (có thể null khi hội viên chưa đạt hạng)

**NhanVien** (**MaNV**, HoTen, SDT, LuongCoBan, ChucVu)

**CongTac** (***MaNV***, ***MaCN***, **NgayBatDau**, NgayKetThuc)

* MaNV tham chiếu đến MaNV của NhanVien  
* MaCN tham chiếu đến MaCN của ChiNhanh  
* NgayKetThuc có thể null khi lần công tác chưa kết thúc

**HoaDon** (**MaHD**, NgayLap, GiamGia, HinhThucTT, *MaHV*, *MaNV*, *MaCN*)

* MaHV tham chiếu đến MaHV của HoiVien  
* MaNV tham chiếu đến MaNV của NhanVien  
* MaCN tham chiếu đến MaCN của ChiNhanh

**HoaDonGoiDichVu** (***MaHD***)

* MaHD tham chiếu đến MaHD của HoaDon (hóa đơn thuộc loại gói dịch vụ)

**HoaDonSanPham** (***MaHD***)

* MaHD tham chiếu đến MaHD của HoaDon (hóa đơn thuộc loại sản phẩm)

**ChiTietHD\_GDV** (***MaHD***, ***MaGoi***, NgayBatDau, DonGia)

* MaHD tham chiếu đến MaHD của HoaDonGoiDichVu  
* MaGoi tham chiếu đến MaGoi của GoiDichVu

**SanPham** (**MaSP**, TenSP, LoaiSP, GiaBan)

**TonKho** (***MaCN***, ***MaSP***, SoLuongTon)

* MaCN tham chiếu đến MaCN của ChiNhanh  
* MaSP tham chiếu đến MaSP của SanPham

**ChiTietHD\_SP** (***MaHD***, ***MaSP***, SoLuong, DonGia)

* MaHD tham chiếu đến MaHD của HoaDonSanPham  
* MaSP tham chiếu đến MaSP của SanPham

**LichHenPT** (**MaLH**, NgayGioTap, TrangThai, DiemDanhGia, *MaHD*, *MaGoi*, *MaNV*, *MaCN*)

* (MaHD, MaGoi) tham chiếu đến (MaHD, MaGoi) của ChiTietHD\_GDV  
* MaNV tham chiếu đến MaNV của NhanVien  
* MaCN tham chiếu đến MaCN của ChiNhanh  
* DiemDanhGia có thể null (lịch chưa hoàn thành hoặc chưa được đánh giá)

**CheckIn** (***MaHV***, ***MaCN***, **ThoiGianVao**, ThoiGianRa, ThietBi)

* MaHV tham chiếu đến MaHV của HoiVien  
* MaCN tham chiếu đến MaCN của ChiNhanh  
* ThoiGianRa có thể null khi hội viên chưa quét ra

### 3.2.2 Phụ thuộc hàm {#3.2.2-phụ-thuộc-hàm}

| Lược đồ | Phụ thuộc hàm |
| :---- | :---- |
| ChiNhanh | MaCN → TenCN, DiaChi, SDT, GioMoCua, GioDongCua, SucChua |
| DichVu | MaDV → TenDV |
| GoiDichVu | MaGoi → TenGoi, ThoiHan, GiaTien, SoBuoiPT, MaDV, MaCN |
| HangHoiVien | TenHang → NguongChiTieu |
| HoiVien | MaHV → HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, TenHang |
| NhanVien | MaNV → HoTen, SDT, LuongCoBan, ChucVu |
| CongTac | MaNV, MaCN, NgayBatDau → NgayKetThuc |
| HoaDon | MaHD → NgayLap, GiamGia, HinhThucTT, MaHV, MaNV, MaCN |
| HoaDonGoiDichVu | Không có phụ thuộc hàm (lược đồ chỉ có khóa chính MaHD) |
| HoaDonSanPham | Không có phụ thuộc hàm (lược đồ chỉ có khóa chính MaHD) |
| ChiTietHD\_GDV | MaHD, MaGoi → NgayBatDau, DonGia |
| SanPham | MaSP → TenSP, LoaiSP, GiaBan |
| TonKho | MaCN, MaSP → SoLuongTon |
| ChiTietHD\_SP | MaHD, MaSP → SoLuong, DonGia |
| LichHenPT | MaLH → NgayGioTap, TrangThai, DiemDanhGia, MaHD, MaGoi, MaNV, MaCN |
| CheckIn | MaHV, MaCN, ThoiGianVao → ThoiGianRa, ThietBi |

### 3.2.3 Dạng chuẩn {#3.2.3-dạng-chuẩn}

| Lược đồ | Dạng chuẩn  | Lý do |
| :---- | :---- | :---- |
| ChiNhanh | BCNF | Chỉ có phụ thuộc hàm từ khóa chính MaCN |
| DichVu | BCNF | Chỉ có phụ thuộc hàm từ khóa chính MaDV |
| GoiDichVu | BCNF | Chỉ có phụ thuộc hàm từ khóa chính MaGoi |
| HangHoiVien | BCNF | Chỉ có phụ thuộc hàm từ khóa chính TenHang |
| HoiVien | BCNF | Chỉ có phụ thuộc hàm từ khóa chính MaHV |
| NhanVien | BCNF | Chỉ có phụ thuộc hàm từ khóa chính MaNV |
| CongTac | BCNF | Chỉ có phụ thuộc hàm từ khóa chính (MaNV, MaCN, NgayBatDau) |
| HoaDon | BCNF | Chỉ có phụ thuộc hàm từ khóa chính MaHD |
| HoaDonGoiDichVu | BCNF | Lược đồ chỉ có khóa chính MaHD, không có phụ thuộc hàm nào |
| HoaDonSanPham | BCNF | Lược đồ chỉ có khóa chính MaHD, không có phụ thuộc hàm nào |
| ChiTietHD\_GDV | BCNF | Chỉ có phụ thuộc hàm từ khóa chính (MaHD, MaGoi) |
| SanPham | BCNF | Chỉ có phụ thuộc hàm từ khóa chính MaSP |
| TonKho | BCNF | Chỉ có phụ thuộc hàm từ khóa chính MaCN, MaSP |
| ChiTietHD\_SP | BCNF | Chỉ có phụ thuộc hàm từ khóa chính MaHD, MaSP |
| LichHenPT | BCNF | Chỉ có phụ thuộc hàm từ khóa chính MaLH |
| CheckIn | BCNF | Chỉ có phụ thuộc hàm từ khóa chính (MaHV, MaCN, ThoiGianVao) |

## **3.3 Thiết Kế Vật Lý** {#3.3-thiết-kế-vật-lý}

### 3.3.1 Xác định kịch bản sử dụng {#3.3.1-xác-định-kịch-bản-sử-dụng}

Nhóm xác định 7 kịch bản có liên quan với nhau, đi theo vòng đời của một hội viên: mua gói, đến tập, đặt lịch PT, thanh toán, rồi được quản lý và báo cáo. Năm kịch bản (1, 2, 3, 5, 6\) lần lượt giải quyết 5 vấn đề vận hành của đề bài; hai kịch bản còn lại (4, 7\) là nghiệp vụ hỗ trợ có tần suất cao. Các kịch bản dùng chung dữ liệu: kịch bản 1 và 2 dựa trên gói đã mua ở kịch bản 3; kịch bản 2 dựa trên chi nhánh công tác của HLV ở kịch bản 6; kịch bản 5 tổng hợp dữ liệu sinh ra từ kịch bản 1, 3 và 4\.

**Kịch bản 1: Check-in tại cửa quay giờ cao điểm**

**Vấn đề giải quyết:** vấn đề 1 của đề (nghẽn check-in 17h00–20h00, kiểm tra quyền vào dưới 50 ms).

**Mô tả:** Hội viên quét thẻ hoặc mã QR tại cửa quay của bất kỳ chi nhánh nào. Hệ thống kiểm tra hội viên còn gói hợp lệ, ghi nhận lượt vào và ghi nhận giờ ra khi hội viên rời phòng tập. Trong khung 17h00–20h00 có hơn 10.000 lượt quét đồng thời trên toàn hệ thống.

**Các thao tác và truy vấn chính:**

* Kiểm tra quyền vào:  
  * Tìm các gói hội viên đã mua và xác định có ít nhất một gói còn hạn tại thời điểm quét (ngày hết hạn \= ngày bắt đầu \+ thời hạn của gói).  
  * Kiểm tra hội viên không còn lượt check-in nào chưa check-out.  
* Ghi nhận check-in:  
  * Thêm lượt check-in mới (hội viên, chi nhánh, thời gian vào, cửa quay). Lượt quét bị từ chối không được lưu.  
* Check-out:  
  * Cập nhật thời gian ra cho lượt check-in chưa check-out của hội viên.  
* Tự đóng lượt quên check-out khi chi nhánh đóng cửa:  
  * Cập nhật thời gian ra bằng giờ đóng cửa cho các lượt chưa check-out của chi nhánh.

**Kịch bản 2: Đặt lịch PT 1-1 và đánh giá HLV**

**Vấn đề giải quyết:** vấn đề 2 của đề (hai hội viên cùng đặt một HLV vào cùng khung giờ, cần ngăn tuyệt đối overbooking).

**Mô tả:** Hội viên có gói PT 1-1 còn hạn và còn buổi chọn HLV, chi nhánh và ngày giờ tập. Nhiều hội viên có thể đặt cùng lúc nên hệ thống không được tạo hai lịch hẹn trùng khung giờ của cùng một HLV. Sau buổi tập, HLV xác nhận hoàn thành và hội viên đánh giá HLV.

**Các thao tác và truy vấn chính:**

* Xem lịch trống của HLV:  
  * Lấy các lịch hẹn không bị hủy của HLV trong ngày; các khung giờ còn lại là lịch trống.  
* Đặt lịch PT (chống overbooking):  
  * Kiểm tra gói PT còn hạn, còn buổi, HLV đang công tác tại chi nhánh đã chọn, HLV và hội viên không trùng giờ.  
  * Tạo lịch hẹn ở trạng thái Đã đặt.  
* Hủy lịch PT:  
  * Chuyển lịch hẹn từ Đã đặt sang Hủy; buổi đó không còn bị tính vào số buổi đã dùng của gói.  
* HLV xác nhận hoàn thành buổi PT:  
  * Chuyển lịch hẹn từ Đã đặt sang Đã hoàn thành.  
* Gửi đánh giá HLV:  
  * Ghi điểm đánh giá (1–5) vào lịch hẹn Đã hoàn thành, mỗi lịch hẹn đánh giá một lần.

**Kịch bản 3: Mua gói, thanh toán, tích điểm và xét hạng**

**Vấn đề giải quyết:** vấn đề 4 của đề (tính lại tổng chi tiêu 12 tháng mỗi lần thanh toán làm chậm việc in hóa đơn).

**Mô tả:** Lễ tân lập hóa đơn gói cho hội viên mua hoặc gia hạn gói dịch vụ. Khi thanh toán, hệ thống cộng điểm Loyalty (1 điểm \= 100.000 VNĐ) và xét hạng theo tổng chi tiêu 12 tháng gần nhất. Bước thanh toán này dùng chung cho cả hóa đơn sản phẩm ở kịch bản 4 và phải đủ nhanh để không làm chậm việc in hóa đơn.

**Các thao tác và truy vấn chính:**

* Lập hóa đơn gói:  
  * Tạo hóa đơn gồm hội viên, nhân viên lập, ngày lập, giảm giá, hình thức thanh toán.  
* Thêm gói vào hóa đơn:  
  * Chọn gói thuộc danh mục của chi nhánh lập hóa đơn, ghi ngày bắt đầu và đơn giá tại thời điểm mua.  
* Thanh toán và in hóa đơn:  
  * Tính tổng thanh toán và điểm thưởng của hóa đơn, cộng điểm Loyalty cho hội viên.  
  * Cập nhật tổng chi tiêu 12 tháng gần nhất và xét nâng hạng cho hội viên.  
* Xét lại hạng khi hóa đơn quá 12 tháng (chạy tự động mỗi đêm):  
  * Loại các hóa đơn vừa quá 12 tháng khỏi tổng chi tiêu và xét hạ hạng nếu cần.

**Kịch bản 4: Bán lẻ và quản lý tồn kho**

**Vấn đề giải quyết:** không thuộc 5 vấn đề của đề. Đây là nghiệp vụ hỗ trợ có tần suất cao (khoảng 40 hóa đơn bán lẻ mỗi ngày mỗi chi nhánh).

**Mô tả:** Nhân viên bán hàng tra cứu sản phẩm, lập hóa đơn sản phẩm cho hội viên và trừ tồn kho tại chi nhánh. Quản lý chi nhánh nhập hàng, điều chỉnh và xem báo cáo tồn kho.

**Các thao tác và truy vấn chính:**

* Tra cứu sản phẩm và tồn kho tại chi nhánh:  
  * Tìm sản phẩm theo tên, loại kèm giá bán và số lượng tồn tại chi nhánh.  
* Lập hóa đơn sản phẩm:  
  * Thêm sản phẩm vào hóa đơn với số lượng không vượt tồn kho, đơn giá là giá lúc bán.  
  * Thanh toán hóa đơn theo kịch bản 3, đồng thời giảm tồn kho của chi nhánh.  
* Nhập hàng hoặc điều chỉnh tồn kho:  
  * Cập nhật số lượng tồn của sản phẩm tại chi nhánh.  
* Báo cáo tồn kho theo chi nhánh:  
  * Liệt kê sản phẩm và số lượng tồn của chi nhánh.

**Kịch bản 5: Báo cáo doanh thu và tỷ lệ lấp đầy**

**Vấn đề giải quyết:** vấn đề 3 của đề (log check-in tăng hơn 300.000 dòng/tháng, báo cáo chạy hơn 1 phút).

**Mô tả:** Quản lý chi nhánh và Ban giám đốc chạy các báo cáo tổng hợp trên lượng lớn lượt check-in và hóa đơn, thường theo ngày, tháng, quý, năm.

**Các thao tác và truy vấn chính:**

* Doanh thu chi nhánh theo ngày/tháng/quý/năm:  
  * Cộng tổng thanh toán của hóa đơn gói và hóa đơn sản phẩm lập tại chi nhánh theo kỳ.  
* Doanh thu toàn hệ thống và so sánh giữa các chi nhánh:  
  * Cộng doanh thu theo từng chi nhánh trong một kỳ rồi so sánh.  
* Tỷ lệ lấp đầy phòng tập theo khung giờ và chi nhánh:  
  * Đếm số hội viên có mặt trong từng khung giờ từ lượt check-in, chia cho sức chứa của chi nhánh.  
* Gói dịch vụ có doanh thu cao nhất trong 6 tháng gần nhất:  
  * Cộng đơn giá các gói đã bán theo gói, sắp xếp giảm dần.  
* Gói và sản phẩm bán chạy nhất tại chi nhánh:  
  * Đếm số lượng bán theo gói và theo sản phẩm tại chi nhánh.

**Kịch bản 6: Điều chuyển nhân sự và tính hoa hồng PT**

**Vấn đề giải quyết:** vấn đề 5 của đề (HLV chuyển chi nhánh giữa tháng làm hoa hồng tính sai chi nhánh).

**Mô tả:** Ban giám đốc điều chuyển nhân viên giữa các chi nhánh. Cuối tháng hệ thống tính hoa hồng cho HLV theo từng buổi PT đã hoàn thành, ghi cho chi nhánh mà HLV công tác vào ngày dạy.

**Các thao tác và truy vấn chính:**

* Điều chuyển nhân viên:  
  * Kiểm tra chi nhánh mới khác chi nhánh hiện tại và HLV không còn lịch hẹn PT ở trạng thái Đã đặt.  
  * Kết thúc quá trình công tác hiện tại và mở quá trình công tác mới tại chi nhánh mới.  
* Xác định chi nhánh của HLV tại một ngày dạy:  
  * Tìm quá trình công tác của HLV có ngày dạy nằm trong khoảng thời gian công tác.  
* Tính hoa hồng PT theo tháng (tỷ lệ X% là tham số):  
  * Với mỗi buổi PT Đã hoàn thành trong tháng: hoa hồng \= đơn giá gói PT / số buổi PT của gói × X%, ghi cho chi nhánh của HLV vào ngày dạy.  
* Xem hoa hồng PT và lịch sử công tác:  
  * Tổng hợp hoa hồng theo HLV và chi nhánh; liệt kê các quá trình công tác của HLV.

**Kịch bản 7: Tra cứu và chăm sóc hội viên**

**Vấn đề giải quyết:** không thuộc 5 vấn đề của đề. Đây là nghiệp vụ hỗ trợ có tần suất cao (lễ tân tra cứu khoảng 250 lần mỗi ngày mỗi chi nhánh).

**Mô tả:** Lễ tân và quản lý tra cứu hội viên, xem lịch sử tập luyện, theo dõi hội viên sắp hết hạn hoặc lâu chưa quay lại để chăm sóc; Ban giám đốc xem phân bổ hạng hội viên.

**Các thao tác và truy vấn chính:**

* Tra cứu hội viên theo mã, số điện thoại, CCCD:  
  * Tìm một hội viên kèm hạng và điểm Loyalty hiện tại.  
* Xem lịch sử tập luyện và lịch hẹn PT của hội viên:  
  * Liệt kê lượt check-in và lịch hẹn PT của hội viên theo thời gian.  
* Thống kê hội viên sắp hết hạn gói hoặc lâu chưa quay lại:  
  * Tìm hội viên có gói hết hạn trong khoảng sắp tới, hoặc lần check-in gần nhất đã quá một ngưỡng số ngày.  
* Tỷ lệ phân bổ hạng hội viên:  
  * Đếm số hội viên theo từng hạng và tính tỷ lệ.  
  * Xem hiệu suất làm việc của HLV:  
    * Tính số buổi dạy (lịch hẹn Đã hoàn thành) và điểm đánh giá trung bình của từng HLV trong một kỳ.  
  * Xem danh sách hội viên check-in trong ngày theo khung giờ:  
    * Liệt kê hội viên có lượt check-in tại chi nhánh trong ngày, nhóm theo khung giờ.

### 3.3.2 Chuyển đổi lược đồ quan hệ thành bảng {#3.3.2-chuyển-đổi-lược-đồ-quan-hệ-thành-bảng}

Bảng **ChiNhanh**

Lưu thông tin từng chi nhánh của FitLife Hub.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaCN | Mã chi nhánh | INT | PK |  |
| TenCN | Tên chi nhánh | NVARCHAR(100) | NOT NULL | Tên tiếng Việt, có dấu. |
| DiaChi | Địa chỉ | NVARCHAR(200) | NOT NULL | Địa chỉ đầy đủ |
| SDT | Số điện thoại | CHAR(10) | NOT NULL, UNIQUE,  CHECK (SDT LIKE REPLICATE('\[0-9\]', 10)) |  |
| GioMoCua | Giờ mở cửa | TIME(0) | NOT NULL |  |
| GioDongCua | Giờ đóng cửa | TIME(0) | NOT NULL, CHECK (GioMoCua \< GioDongCua) |  |
| SucChua | Sức chứa phòng tập | SMALLINT | NOT NULL, CHECK (SucChua \> 0\) |  |

**Các công thức tính toán:**

* DoanhThu(CN, kỳ) \= Σ TongThanhToan các hóa đơn có MaCN \= CN và NgayLap trong kỳ (tính khi truy vấn).  
* TyLeLapDay(CN, khung giờ) \= số hội viên có mặt trong khung giờ / SucChua (tính khi truy vấn từ CheckIn).

Bảng **DichVu**

Lưu danh mục dịch vụ (Gym, Yoga, GroupX, PT 1-1, Spa, Sauna).

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaDV | Mã dịch vụ | INT | PK |  |
| TenDV | Tên dịch vụ | NVARCHAR(50) | NOT NULL, UNIQUE |  |

Bảng **GoiDichVu**

Lưu các gói dịch vụ; mỗi gói thuộc một dịch vụ và do một chi nhánh bán.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaGoi | Mã gói dịch vụ | INT | PK |  |
| TenGoi | Tên gói | NVARCHAR(100) | NOT NULL |  |
| ThoiHan | Thời hạn (tháng) | TINYINT | NOT NULL, CHECK (ThoiHan IN (3, 6, 12)) |  |
| GiaTien | Giá gói | DECIMAL(12,0) | NOT NULL, CHECK (GiaTien \> 0\) |  |
| SoBuoiPT | Số buổi PT của gói | TINYINT | NULL, CHECK (SoBuoiPT IS NULL OR SoBuoiPT \> 0\) | Chỉ gói PT 1-1 có giá trị, các gói khác để NULL. |
| MaDV | Dịch vụ của gói | INT | NOT NULL, FK (DichVu) |  |
| MaCN | Chi nhánh bán gói | INT | NOT NULL, FK (ChiNhanh) | Mỗi gói do đúng một chi nhánh bán. |

Bảng **HangHoiVien**

Lưu các hạng hội viên và ngưỡng chi tiêu tối thiểu của từng hạng.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| TenHang | Tên hạng | NVARCHAR(20) | PK, CHECK (TenHang IN (N'Silver', N'Gold', N'Platinum')) |  |
| NguongChiTieu | Ngưỡng chi tiêu 12 tháng tối thiểu | DECIMAL(12,0) | NOT NULL, UNIQUE, CHECK (NguongChiTieu \> 0\) | Hạng Silver là hạng thấp nhất, để đạt mức này phải có ngưỡng chi \> 0\. |

Bảng **HoiVien**

Lưu thông tin hội viên, hạng hiện tại, tổng chi tiêu 12 tháng và điểm Loyalty.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaHV | Mã hội viên | INT | PK |  |
| HoTen | Họ tên | NVARCHAR(100) | NOT NULL |  |
| SDT | Số điện thoại | CHAR(10) | NOT NULL, UNIQUE, CHECK (SDT LIKE REPLICATE('\[0-9\]', 10)) |  |
| Email | Email | VARCHAR(100) | NULL; unique filtered index trên Email WHERE Email IS NOT NULL | Email không bắt buộc nhưng đã có thì không trùng. |
| CCCD | Số căn cước công dân | CHAR(12) | NOT NULL, UNIQUE, CHECK (CCCD LIKE REPLICATE('\[0-9\]', 12)) | CCCD có 12 chữ số, không trùng. |
| GioiTinh | Giới tính | NVARCHAR(5) | NOT NULL, CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Khác')) |  |
| NgaySinh | Ngày sinh | DATE | NOT NULL, NOT NULL, CHECK (NgaySinh \<= CAST(GETDATE() AS DATE)) |  |
| NgayDangKy | Ngày đăng ký | DATE | NOT NULL, DEFAULT CAST(GETDATE() AS DATE), CHECK (NgaySinh \< NgayDangKy) | Mặc định là ngày hiện tại; ngày sinh phải trước ngày đăng ký. |
| TenHang | Hạng hiện tại | NVARCHAR(20) | NULL, FK (HangHoiVien) | NULL khi hội viên chưa đạt ngưỡng của hạng nào. |
| TongChiTieu12T | Tổng chi tiêu 12 tháng gần nhất | DECIMAL(14,0) | NOT NULL, DEFAULT 0, CHECK (TongChiTieu12T \>= 0\) | Thuộc tính suy dẫn, lưu trong bảng (công thức ở dưới bảng). |
| DiemLoyalty | Điểm Loyalty tích lũy | INT | NOT NULL, DEFAULT 0, CHECK (DiemLoyalty \>= 0\) | Thuộc tính suy dẫn, lưu trong bảng (công thức ở dưới bảng). |

**Các thuộc tính suy dẫn:**

* TongChiTieu12T \= Σ TongThanhToan các hóa đơn của hội viên có NgayLap trong 12 tháng gần nhất. Lưu trong bảng: khi thanh toán chỉ cộng dồn, job hằng đêm trừ các hóa đơn vừa quá 12 tháng, nên không phải tính lại 12 tháng mỗi lần in hóa đơn (vấn đề 4).  
* DiemLoyalty \= Σ DiemThuong các hóa đơn của hội viên (cộng dồn trọn đời). Lưu trong bảng, cộng thêm khi thanh toán.  
* TenHang \= tên hạng có NguongChiTieu lớn nhất không vượt TongChiTieu12T; NULL nếu chưa đạt hạng nào. Cập nhật cùng lúc với TongChiTieu12T.

Bảng quy đổi giá trị thuộc tính GioiTinh

| Giá trị trong CSDL | Ý nghĩa |
| :---- | :---- |
| 0 | Nam |
| 1 | Nữ |
| 2 | Khác |

Bảng **NhanVien**

Lưu thông tin nhân viên; chi nhánh công tác được lưu ở bảng CongTac.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaNV | Mã nhân viên | INT | PK |  |
| HoTen | Họ tên | NVARCHAR(100) | NOT NULL |  |
| SDT | Số điện thoại | CHAR(10) | NOT NULL, CHECK (SDT LIKE REPLICATE('\[0-9\]', 10)) |  |
| LuongCoBan | Lương cơ bản | DECIMAL(12,0) | NOT NULL, CHECK (LuongCoBan \> 0\) |  |
| ChucVu | Chức vụ | NVARCHAR(20) | NOT NULL, CHECK (ChucVu IN (N'HLV', N'Lễ tân', N'Quản lý chi nhánh', N'Nhân viên bán hàng'))  | Chức vụ không đổi trong suốt thời gian làm việc. |

**Các thuộc tính suy dẫn:**

* Chi nhánh hiện tại \= MaCN của lần công tác (CongTac) có NgayKetThuc IS NULL (không lưu).

Bảng quy đổi giá trị thuộc tính ChucVu

| Giá trị trong CSDL | Ý nghĩa |
| :---- | :---- |
| 0 | HLV |
| 1 | Lễ tân |
| 2 | Quản lý chi nhánh |
| 3 | Nhân viên bán hàng |

Bảng **CongTac**

Lưu lịch sử công tác của nhân viên tại các chi nhánh.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaNV | Nhân viên | INT | PK, FK (NhanVien) | cùng tạo thành khóa chính |
| MaCN | Chi nhánh công tác | INT | PK, FK (ChiNhanh) |  |
| NgayBatDau | Ngày bắt đầu công tác | DATE | PK |  |
| NgayKetThuc | Ngày kết thúc công tác | DATE | NULL, CHECK (NgayKetThuc IS NULL OR NgayKetThuc \>= NgayBatDau) | NULL nghĩa là đang công tác.  Unique filtered index trên MaNV WHERE NgayKetThuc IS NULL để mỗi nhân viên có tối đa một lần công tác chưa kết thúc. |

Bảng **HoaDon**

Lưu thông tin chung của hóa đơn; mỗi hóa đơn thuộc đúng một loại (hóa đơn gói hoặc hóa đơn sản phẩm).

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaHD | Mã hóa đơn | INT | PK |  |
| NgayLap | Thời điểm lập hóa đơn | DATETIME2(0) | NOT NULL, DEFAULT SYSDATETIME() | Mặc định là thời điểm lập. |
| GiamGia | Số tiền giảm giá | DECIMAL(12,0) | NOT NULL, DEFAULT 0, CHECK (GiamGia \>= 0\) |  |
| HinhThucTT | Hình thức thanh toán | NVARCHAR(10)  | NOT NULL, CHECK (HinhThucTT IN (N'Tiền mặt', N'VNPay', N'Thẻ')) |  |
| MaHV | Hội viên | CHAR(8) | NOT NULL, FK (HoiVien) |  |
| MaNV | Nhân viên lập | CHAR(6) | NOT NULL, FK (NhanVien) |  |
| MaCN | Chi nhánh lập | CHAR(4) | NOT NULL, FK (ChiNhanh) |  |

**Các thuộc tính suy dẫn (không lưu, tính khi truy vấn):**

* TongTien: hóa đơn gói \= Σ DonGia các dòng ChiTietHD\_GDV; hóa đơn sản phẩm \= Σ (SoLuong × DonGia) các dòng ChiTietHD\_SP.  
* TongThanhToan \= TongTien − GiamGia.  
* DiemThuong \= phần nguyên của TongThanhToan / 100.000.

Bảng quy đổi giá trị thuộc tính HinhThucTT

| Giá trị trong CSDL | Ý nghĩa |
| :---- | :---- |
| 0 | Tiền mặt |
| 1 | VNPay |
| 2 | Thẻ |

Bảng **HoaDonGoiDichVu**

Bảng con của HoaDon, đánh dấu các hóa đơn gói.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaHD | Mã hóa đơn gói | INT | PK, FK (HoaDon) | Vừa là khóa chính vừa là khóa ngoại tới HoaDon. |

Bảng **HoaDonSanPham**

Bảng con của HoaDon, đánh dấu các hóa đơn sản phẩm.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaHD | Mã hóa đơn sản phẩm | INT | PK, FK (HoaDon) | Vừa là khóa chính vừa là khóa ngoại tới HoaDon. |

Bảng **ChiTietHD\_GDV**

Lưu các dòng gói của hóa đơn gói (gói đã mua).

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaHD | Hóa đơn gói | INT | PK, FK (HoaDonGoiDichVu) |  |
| MaGoi | Gói dịch vụ | INT | PK, FK (GoiDichVu) | Khóa (MaHD, MaGoi) bảo đảm một gói xuất hiện tối đa một lần trong một hóa đơn. |
| NgayBatDau | Ngày bắt đầu sử dụng gói | DATE | NOT NULL | Không trước ngày lập hóa đơn (xem ràng buộc liên bảng). |
| DonGia | Đơn giá lúc mua | DECIMAL(12,0) | NOT NULL, CHECK (DonGia \> 0\) | Lưu giá lúc mua, không đổi khi GiaTien của gói thay đổi. |

**Các thuộc tính suy dẫn:**

* NgayHetHan \= DATEADD(MONTH, GoiDichVu.ThoiHan, NgayBatDau) (không lưu).

Bảng **SanPham**

Lưu danh mục sản phẩm bán lẻ.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaSP | Mã sản phẩm | INT | PK |  |
| TenSP | Tên sản phẩm | NVARCHAR(100) | NOT NULL |  |
| LoaiSP | Loại sản phẩm | NVARCHAR(20) | NOT NULL, CHECK (LoaiSP IN (N'Thực phẩm bổ sung', N'Phụ kiện tập luyện')) |  |
| GiaBan | Giá bán hiện tại | DECIMAL(12,0) | NOT NULL, CHECK (GiaBan \> 0\) |  |

Bảng quy đổi giá trị thuộc tính LoaiSP

| Giá trị trong CSDL | Ý nghĩa |
| :---- | :---- |
| 0 | Thực phẩm bổ sung |
| 1 | Phụ kiện tập luyện |

Bảng **TonKho**

Lưu số lượng tồn của từng sản phẩm tại từng chi nhánh.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaCN | Chi nhánh | INT | PK, FK (ChiNhanh) |  |
| MaSP | Sản phẩm | INT | PK, FK (SanPham) |  |
| SoLuongTon | Số lượng tồn | INT | NOT NULL, DEFAULT 0, CHECK (SoLuongTon \>= 0\) |  |

Bảng **ChiTietHD\_SP**

Lưu các dòng sản phẩm của hóa đơn sản phẩm.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaHD | Hóa đơn sản phẩm | INT | PK, FK (HoaDonSanPham) |  |
| MaSP | Sản phẩm | INT | PK, FK (SanPham) | Một sản phẩm xuất hiện tối đa một lần trong một hóa đơn. |
| SoLuong | Số lượng bán | SMALLINT | NOT NULL, CHECK (SoLuong \> 0\) |  |
| DonGia | Đơn giá lúc bán | DECIMAL(12,0) | NOT NULL, CHECK (DonGia \> 0\) | Lưu giá lúc bán, không đổi khi GiaBan thay đổi. |

Bảng **LichHenPT**

Lưu lịch hẹn PT 1-1; điểm đánh giá HLV (nếu có) lưu ngay trong lịch hẹn.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaLH | Mã lịch hẹn | INT | PK |  |
| NgayGioTap | Ngày giờ bắt đầu buổi tập | DATETIME2(0) | NOT NULL, CHECK (DATEPART(MINUTE, NgayGioTap) \= 0 AND DATEPART(SECOND, NgayGioTap) \= 0\) | Buổi tập bắt đầu vào giờ tròn, kéo dài 60 phút. |
| TrangThai | Trạng thái lịch hẹn | NVARCHAR(20) | NOT NULL, DEFAULT N'Đã đặt', CHECK (TrangThai IN (N'Đã đặt', N'Đã hoàn thành', N'Hủy')) |  |
| DiemDanhGia | Điểm đánh giá HLV | TINYINT | NULL, CHECK (DiemDanhGia BETWEEN 1 AND 5), CHECK (DiemDanhGia IS NULL OR TrangThai \= 1\) | NULL khi chưa đánh giá; chỉ buổi Đã hoàn thành mới có điểm. |
| MaHD | Hóa đơn của dòng gói | INT | NOT NULL, FK (ChiTietHD\_GDV) | MaHD, MaGoi cùng tạo thành khóa ngoại ghép tới ChiTietHD\_GDV. |
| MaGoi | Gói PT được dùng | INT | NOT NULL, FK (ChiTietHD\_GDV) |  |
| MaNV | HLV dạy | INT | NOT NULL, FK (NhanVien) | Phải là nhân viên có chức vụ HLV (trigger). |
| MaCN | Chi nhánh diễn ra buổi tập | INT | NOT NULL, FK (ChiNhanh) |  |

**Các công thức tính toán:**

* HoaHongBuoi \= DonGia của dòng gói / SoBuoiPT của gói × X% (X% là tham số chung của hệ thống).  
* HoaHongThang(HLV) \= Σ HoaHongBuoi các buổi Đã hoàn thành trong tháng, ghi cho MaCN của từng buổi.

**Bảng quy đổi giá trị thuộc tính TrangThai**

| Giá trị trong CSDL | Ý nghĩa |
| :---- | :---- |
| 0 | Đã đặt |
| 1 | Đã hoàn thành |
| 2 | Hủy |

Bảng **CheckIn**

Lưu log các lượt check-in hợp lệ; lượt bị từ chối không lưu.

| Thuộc tính | Mô tả | Kiểu dữ liệu | Constraint | Chú thích |
| :---- | :---- | :---- | :---- | :---- |
| MaHV | Hội viên | INT | PK, FK (HoiVien) |  |
| MaCN | Chi nhánh check-in | INT | PK, FK (ChiNhanh) |  |
| ThoiGianVao | Thời điểm vào | DATETIME2(0) | PK |  |
| ThoiGianRa | Thời điểm ra | DATETIME2(0) | NULL, CHECK (ThoiGianRa IS NULL OR ThoiGianRa \> ThoiGianVao) | NULL khi chưa check-out. Unique filtered index trên MaHV WHERE ThoiGianRa IS NULL để mỗi hội viên có tối đa một lượt chưa check-out. |
| ThietBi | Mã cửa quay trong chi nhánh | VARCHAR(10) | NOT NULL | Mã cục bộ trong chi nhánh, ví dụ CQ02. |

**Các ràng buộc liên bảng**

Các ràng buộc sau không khai báo được bằng CHECK, UNIQUE hay FK trên một bảng, nên cài bằng trigger hoặc stored procedure (chi tiết ở mục 3.3.3).

| Bảng | Ràng buộc và cách cài đặt |
| :---- | :---- |
| HoaDon | Mỗi hóa đơn thuộc đúng một loại: stored procedure lập hóa đơn thêm HoaDon, bảng con và các dòng chi tiết trong một transaction; trigger trên hai bảng con chặn một MaHD xuất hiện ở cả hai. |
| HoaDon | Hóa đơn gói do Lễ tân hoặc Quản lý lập, hóa đơn sản phẩm do Nhân viên bán hàng hoặc Quản lý lập; MaCN là chi nhánh nhân viên công tác vào ngày lập (trigger). |
| HoaDon, ChiTietHD\_GDV, ChiTietHD\_SP | Hóa đơn đã lập không được sửa hoặc xóa (trigger INSTEAD OF UPDATE, DELETE). Giảm giá không vượt tổng tiền (kiểm tra trong stored procedure lập hóa đơn). |
| ChiTietHD\_GDV | NgayBatDau không trước ngày lập hóa đơn; gói phải do chi nhánh lập hóa đơn bán; DonGia bằng GiaTien của gói lúc mua (stored procedure). |
| GoiDichVu | Gói của dịch vụ PT 1-1 có SoBuoiPT \> 0, gói khác có SoBuoiPT là NULL; ThoiHan và SoBuoiPT không sửa sau khi gói đã được mua (trigger). |
| ChiTietHD\_SP, TonKho | Sản phẩm phải có trong kho của chi nhánh lập hóa đơn, SoLuong không vượt SoLuongTon, bán xong trừ tồn kho (stored procedure bán hàng). |
| CongTac | Các lần công tác của một nhân viên không chồng lấn; chi nhánh mới khác chi nhánh lần trước; HLV không chuyển chi nhánh khi còn lịch hẹn Đã đặt (trigger). |
| LichHenPT | MaNV là HLV; gói thuộc dịch vụ PT 1-1 và còn hạn vào ngày tập; MaCN là chi nhánh HLV công tác vào ngày tập; buổi tập nằm trong giờ mở cửa; số lịch Đã đặt và Đã hoàn thành không vượt SoBuoiPT; chỉ chuyển trạng thái từ Đã đặt sang Đã hoàn thành hoặc Hủy, chỉ hủy trước giờ tập; không sửa DiemDanhGia sau khi gửi (stored procedure và trigger). |
| CheckIn | Hội viên có ít nhất một gói còn hạn mới được ghi nhận; ThoiGianVao trong giờ mở cửa, ThoiGianRa không sau giờ đóng cửa; lượt quên check-out được job tự đóng bằng giờ đóng cửa (stored procedure và job). |
| HoiVien | TongChiTieu12T, DiemLoyalty, TenHang được cập nhật trong stored procedure thanh toán và job hằng đêm (mục 3.3.3.3). |

### 3.3.3 Phân tích truy vấn chi tiết {#3.3.3-phân-tích-truy-vấn-chi-tiết}

#### **3.3.3.1 Kịch bản: Check-in tại cửa quay giờ cao điểm**

| Truy vấn: Kiểm tra hội viên có gói còn hạn (mục tiêu dưới 50 ms) |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 10.000 lần/ngày Cao điểm: 15.000 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_KiemTraQuyenVao   @MaHV CHAR(8),   @CoQuyen BIT OUTPUT AS BEGIN   SET NOCOUNT ON;   DECLARE @Hom DATE \= CAST(GETDATE() AS DATE);   SET @CoQuyen \= 0;   IF EXISTS (SELECT 1              FROM HoaDon H              JOIN ChiTietHD\_GDV C ON C.MaHD \= H.MaHD              JOIN GoiDichVu G ON G.MaGoi \= C.MaGoi              WHERE H.MaHV \= @MaHV                AND C.NgayBatDau \<= @Hom                AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) \>= @Hom)      AND NOT EXISTS (SELECT 1 FROM CheckIn                      WHERE MaHV \= @MaHV AND ThoiGianRa IS NULL)     SET @CoQuyen \= 1; END; |  |  |  | Điều kiện: HoaDon.MaHV \= @MaHV; ChiTietHD\_GDV.NgayBatDau \<= hôm nay; DATEADD(MONTH, GoiDichVu.ThoiHan, NgayBatDau) \>= hôm nay; CheckIn.MaHV \= @MaHV và ThoiGianRa IS NULL Thuộc tính kết: HoaDon.MaHD \= ChiTietHD\_GDV.MaHD; ChiTietHD\_GDV.MaGoi \= GoiDichVu.MaGoi Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoaDon | R | 255.000 | 2.550.000.000 | 3.825.000.000 |
| 2 | ChiTietHD\_GDV | R | 80.000 | 800.000.000 | 1.200.000.000 |
| 3 | GoiDichVu | R | 216 | 2.160.000 | 3.240.000 |
| 4 | CheckIn | R | 1 | 10.000 | 15.000 |
| **Tổng** |  |  | 335.217 | 3.352.170.000 | 5.028.255.000 |

| Truy vấn: Ghi nhận lượt check-in |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 10.000 lần/ngày Cao điểm: 15.000 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_GhiNhanCheckIn   @MaHV CHAR(8),   @MaCN CHAR(4),   @ThietBi VARCHAR(10) AS BEGIN   SET NOCOUNT ON;   DECLARE @CoQuyen BIT;   EXEC sp\_KiemTraQuyenVao @MaHV, @CoQuyen OUTPUT;   IF @CoQuyen \= 0     THROW 50001, N'Hội viên không có gói còn hạn hoặc chưa check-out.', 1;   IF NOT EXISTS (SELECT 1 FROM ChiNhanh                  WHERE MaCN \= @MaCN                    AND CAST(SYSDATETIME() AS TIME(0)) \>= GioMoCua                    AND CAST(SYSDATETIME() AS TIME(0)) \<= GioDongCua)     THROW 50002, N'Chi nhánh đang đóng cửa.', 1;   INSERT INTO CheckIn (MaHV, MaCN, ThoiGianVao, ThietBi)   VALUES (@MaHV, @MaCN, SYSDATETIME(), @ThietBi); END; |  |  |  | Điều kiện: ChiNhanh.MaCN \= @MaCN; giờ hiện tại nằm trong \[GioMoCua, GioDongCua\] Thuộc tính kết: Không (kiểm tra quyền vào gọi sp\_KiemTraQuyenVao, đã tính ở thủ tục đó) Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Thêm 1 dòng vào CheckIn (không có cập nhật) |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | ChiNhanh | R | 1 | 10.000 | 15.000 |
| 2 | CheckIn | I | 1 | 10.000 | 15.000 |
| **Tổng** |  |  | 2 | 20.000 | 30.000 |

| Truy vấn: Check-out (cập nhật thời gian ra) |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 10.000 lần/ngày Cao điểm: 15.000 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_CheckOut   @MaHV CHAR(8) AS BEGIN   SET NOCOUNT ON;   UPDATE CheckIn   SET ThoiGianRa \= SYSDATETIME()   WHERE MaHV \= @MaHV AND ThoiGianRa IS NULL;   IF @@ROWCOUNT \= 0     THROW 50003, N'Hội viên không có lượt check-in chưa check-out.', 1; END; |  |  |  | Điều kiện: MaHV \= @MaHV và ThoiGianRa IS NULL Thuộc tính kết: Không Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: CheckIn.ThoiGianRa |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | CheckIn | U | 1 | 10.000 | 15.000 |
| **Tổng** |  |  | 1 | 10.000 | 15.000 |

| Truy vấn: Tự đóng lượt quên check-out khi chi nhánh đóng cửa |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 12 lần/ngày Cao điểm: 12 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_TuDongDongCheckIn   @MaCN CHAR(4) AS BEGIN   SET NOCOUNT ON;   DECLARE @GioDong TIME(0);   SELECT @GioDong \= GioDongCua FROM ChiNhanh WHERE MaCN \= @MaCN;   UPDATE CheckIn   SET ThoiGianRa \= DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00:00' AS TIME(0)), @GioDong),                            CAST(CAST(GETDATE() AS DATE) AS DATETIME2(0)))   WHERE MaCN \= @MaCN AND ThoiGianRa IS NULL; END; |  |  |  | Điều kiện: CheckIn.MaCN \= @MaCN và ThoiGianRa IS NULL; ChiNhanh.MaCN \= @MaCN Thuộc tính kết: Không Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: CheckIn.ThoiGianRa |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | ChiNhanh | R | 1 | 12 | 12 |
| 2 | CheckIn | U | 3.600.000 | 43.200.000 | 43.200.000 |
| **Tổng** |  |  | 3.600.001 | 43.200.012 | 43.200.012 |

#### **3.3.3.2 Kịch bản: Đặt lịch PT 1-1 và đánh giá HLV**

| Truy vấn: Xem lịch trống của HLV |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 1.100 lần/ngày Cao điểm: 1.650 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_XemLichTrongHLV   @MaNV CHAR(6),   @Ngay DATE AS BEGIN   SET NOCOUNT ON;   DECLARE @MaCN CHAR(4), @Mo INT, @Dong INT;   DECLARE @D0 DATETIME2(0) \= CAST(@Ngay AS DATETIME2(0));   SELECT @MaCN \= MaCN FROM CongTac   WHERE MaNV \= @MaNV AND NgayBatDau \<= @Ngay     AND (NgayKetThuc IS NULL OR NgayKetThuc \>= @Ngay);   SELECT @Mo \= DATEPART(HOUR, GioMoCua),          @Dong \= DATEPART(HOUR, GioDongCua)   FROM ChiNhanh WHERE MaCN \= @MaCN;   WITH KhungGio AS (     SELECT @Mo AS Gio     UNION ALL     SELECT Gio \+ 1 FROM KhungGio WHERE Gio \+ 1 \< @Dong)   SELECT K.Gio AS GioTrong   FROM KhungGio K   WHERE NOT EXISTS (SELECT 1 FROM LichHenPT L                     WHERE L.MaNV \= @MaNV AND L.TrangThai \<\> 2                       AND L.NgayGioTap \= DATEADD(HOUR, K.Gio, @D0))   ORDER BY K.Gio; END; |  |  |  | Điều kiện: CongTac.MaNV \= @MaNV, NgayBatDau \<= @Ngay, NgayKetThuc IS NULL hoặc \>= @Ngay; LichHenPT.MaNV \= @MaNV, TrangThai \<\> 2, NgayGioTap \= giờ đang xét Thuộc tính kết: Không (NOT EXISTS tương quan LichHenPT với khung giờ) Thuộc tính SX: GioTrong Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | CongTac | R | 2 | 2.200 | 3.300 |
| 2 | ChiNhanh | R | 1 | 1.100 | 1.650 |
| 3 | LichHenPT | R | 400.000 | 440.000.000 | 660.000.000 |
| **Tổng** |  |  | 400.003 | 440.003.300 | 660.004.950 |

| Truy vấn: Đặt lịch PT (chống overbooking) |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 1.100 lần/ngày Cao điểm: 1.650 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_DatLichPT   @MaLH CHAR(10), @MaHD CHAR(10), @MaGoi CHAR(6),   @MaNV CHAR(6), @MaCN CHAR(4), @NgayGioTap DATETIME2(0) AS BEGIN   SET NOCOUNT ON;   DECLARE @Ngay DATE \= CAST(@NgayGioTap AS DATE);   DECLARE @Gio TIME(0) \= CAST(@NgayGioTap AS TIME(0));   DECLARE @MaHV CHAR(8), @SoBuoiPT TINYINT, @DaDung INT;   BEGIN TRY     BEGIN TRANSACTION;     IF @NgayGioTap \<= SYSDATETIME()       THROW 50010, N'Giờ tập phải ở tương lai.', 1;     IF NOT EXISTS (SELECT 1 FROM NhanVien WHERE MaNV \= @MaNV AND ChucVu \= 0\)       THROW 50011, N'Nhân viên không phải HLV.', 1;     IF NOT EXISTS (SELECT 1 FROM CongTac                    WHERE MaNV \= @MaNV AND MaCN \= @MaCN AND NgayBatDau \<= @Ngay                      AND (NgayKetThuc IS NULL OR NgayKetThuc \>= @Ngay))       THROW 50012, N'HLV không công tác tại chi nhánh vào ngày tập.', 1;     IF NOT EXISTS (SELECT 1 FROM ChiNhanh                    WHERE MaCN \= @MaCN AND GioMoCua \<= @Gio                      AND DATEADD(HOUR, 1, @Gio) \<= GioDongCua)       THROW 50013, N'Giờ tập ngoài giờ mở cửa.', 1;     SELECT @SoBuoiPT \= G.SoBuoiPT, @MaHV \= H.MaHV     FROM ChiTietHD\_GDV C     JOIN GoiDichVu G ON G.MaGoi \= C.MaGoi     JOIN HoaDon H ON H.MaHD \= C.MaHD     WHERE C.MaHD \= @MaHD AND C.MaGoi \= @MaGoi AND G.SoBuoiPT IS NOT NULL       AND C.NgayBatDau \<= @Ngay       AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) \>= @Ngay;     IF @SoBuoiPT IS NULL       THROW 50014, N'Gói PT không hợp lệ hoặc đã hết hạn.', 1;     SELECT @DaDung \= COUNT(\*) FROM LichHenPT WITH (UPDLOCK, HOLDLOCK)     WHERE MaHD \= @MaHD AND MaGoi \= @MaGoi AND TrangThai IN (0, 1);     IF @DaDung \>= @SoBuoiPT       THROW 50015, N'Gói đã dùng hết số buổi PT.', 1;     IF EXISTS (SELECT 1                FROM LichHenPT L WITH (UPDLOCK, HOLDLOCK)                JOIN HoaDon H2 ON H2.MaHD \= L.MaHD                WHERE H2.MaHV \= @MaHV AND L.TrangThai \<\> 2                  AND L.NgayGioTap \= @NgayGioTap)       THROW 50016, N'Hội viên đã có lịch PT cùng giờ.', 1;     INSERT INTO LichHenPT (MaLH, NgayGioTap, TrangThai, MaHD, MaGoi, MaNV, MaCN)     VALUES (@MaLH, @NgayGioTap, 0, @MaHD, @MaGoi, @MaNV, @MaCN);     COMMIT TRANSACTION;   END TRY   BEGIN CATCH     IF @@TRANCOUNT \> 0 ROLLBACK TRANSACTION;     IF ERROR\_NUMBER() IN (2601, 2627\)     BEGIN       THROW 50017, N'Khung giờ đã có người đặt HLV này.', 1;     END     ELSE     BEGIN       THROW;     END   END CATCH END; |  |  |  | Điều kiện: NhanVien.MaNV \= @MaNV, ChucVu \= 0; CongTac.MaNV, MaCN, ngày tập nằm trong khoảng công tác; ChiNhanh.MaCN và giờ tập nằm trong giờ mở cửa; ChiTietHD\_GDV.MaHD, MaGoi, NgayBatDau \<= ngày tập, hạn gói \>= ngày tập, SoBuoiPT IS NOT NULL; số lịch TrangThai IN (0, 1\) của gói \< SoBuoiPT; hội viên không có lịch TrangThai \<\> 2 cùng NgayGioTap Thuộc tính kết: ChiTietHD\_GDV.MaGoi \= GoiDichVu.MaGoi; ChiTietHD\_GDV.MaHD \= HoaDon.MaHD; LichHenPT.MaHD \= HoaDon.MaHD Thuộc tính SX: Không Thuộc tính gom nhóm: COUNT(\*) các lịch của gói (so với SoBuoiPT) Thuộc tính cập nhật: Thêm 1 dòng vào LichHenPT |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | NhanVien | R | 1 | 1.100 | 1.650 |
| 2 | CongTac | R | 2 | 2.200 | 3.300 |
| 3 | ChiNhanh | R | 1 | 1.100 | 1.650 |
| 4 | ChiTietHD\_GDV | R | 1 | 1.100 | 1.650 |
| 5 | GoiDichVu | R | 1 | 1.100 | 1.650 |
| 6 | HoaDon | R | 1 | 1.100 | 1.650 |
| 7 | LichHenPT | R | 400.000 | 440.000.000 | 660.000.000 |
| 8 | LichHenPT | R | 400.000 | 440.000.000 | 660.000.000 |
| 9 | HoaDon | R | 255.000 | 280.500.000 | 420.750.000 |
| 10 | LichHenPT | I | 1 | 1.100 | 1.650 |
| **Tổng** |  |  | 1.055.008 | 1.160.508.800 | 1.740.763.200 |

| Truy vấn: Hủy lịch PT và trả buổi lại cho gói |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 165 lần/ngày Cao điểm: 248 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_HuyLichPT   @MaLH CHAR(10) AS BEGIN   SET NOCOUNT ON;   UPDATE LichHenPT   SET TrangThai \= 2   WHERE MaLH \= @MaLH AND TrangThai \= 0     AND NgayGioTap \> SYSDATETIME();   IF @@ROWCOUNT \= 0     THROW 50020, N'Chỉ hủy được lịch Đã đặt trước giờ tập.', 1; END; |  |  |  | Điều kiện: MaLH \= @MaLH, TrangThai \= 0, NgayGioTap \> thời điểm hiện tại Thuộc tính kết: Không Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: LichHenPT.TrangThai |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | LichHenPT | U | 1 | 165 | 248 |
| **Tổng** |  |  | 1 | 165 | 248 |

| Truy vấn: HLV xác nhận hoàn thành buổi PT |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 900 lần/ngày Cao điểm: 1.350 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_XacNhanHoanThanhPT   @MaLH CHAR(10),   @MaNV CHAR(6) AS BEGIN   SET NOCOUNT ON;   UPDATE LichHenPT   SET TrangThai \= 1   WHERE MaLH \= @MaLH AND MaNV \= @MaNV AND TrangThai \= 0     AND NgayGioTap \<= SYSDATETIME();   IF @@ROWCOUNT \= 0     THROW 50021, N'Không xác nhận được: sai HLV, chưa đến giờ hoặc lịch không ở trạng thái Đã đặt.', 1; END; |  |  |  | Điều kiện: MaLH \= @MaLH, MaNV \= @MaNV, TrangThai \= 0, NgayGioTap \<= thời điểm hiện tại Thuộc tính kết: Không Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: LichHenPT.TrangThai |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | LichHenPT | U | 1 | 900 | 1.350 |
| **Tổng** |  |  | 1 | 900 | 1.350 |

| Truy vấn: Gửi đánh giá HLV |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 405 lần/ngày Cao điểm: 608 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_DanhGiaHLV   @MaLH CHAR(10),   @Diem TINYINT AS BEGIN   SET NOCOUNT ON;   UPDATE LichHenPT   SET DiemDanhGia \= @Diem   WHERE MaLH \= @MaLH AND TrangThai \= 1 AND DiemDanhGia IS NULL;   IF @@ROWCOUNT \= 0     THROW 50022, N'Chỉ đánh giá được buổi Đã hoàn thành và chưa đánh giá.', 1; END; |  |  |  | Điều kiện: MaLH \= @MaLH, TrangThai \= 1, DiemDanhGia IS NULL (CHECK của bảng bảo đảm điểm từ 1 đến 5\) Thuộc tính kết: Không Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: LichHenPT.DiemDanhGia |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | LichHenPT | U | 1 | 405 | 608 |
| **Tổng** |  |  | 1 | 405 | 608 |

#### **3.3.3.3 Kịch bản: Mua gói, thanh toán, tích điểm và xét hạng**

| Truy vấn: Lập hóa đơn |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 700 lần/ngày Cao điểm: 1.050 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_LapHoaDon   @MaHD CHAR(10), @MaHV CHAR(8), @MaNV CHAR(6), @MaCN CHAR(4),   @LoaiHD TINYINT,            \-- 0: hóa đơn gói, 1: hóa đơn sản phẩm   @GiamGia DECIMAL(12,0), @HinhThucTT TINYINT AS BEGIN   SET NOCOUNT ON;   DECLARE @Hom DATE \= CAST(GETDATE() AS DATE);   IF @LoaiHD NOT IN (0, 1\)     THROW 50030, N'Loại hóa đơn không hợp lệ.', 1;   IF NOT EXISTS (SELECT 1                  FROM NhanVien NV                  JOIN CongTac CT ON CT.MaNV \= NV.MaNV                  WHERE NV.MaNV \= @MaNV AND CT.MaCN \= @MaCN                    AND CT.NgayBatDau \<= @Hom                    AND (CT.NgayKetThuc IS NULL OR CT.NgayKetThuc \>= @Hom)                    AND ((@LoaiHD \= 0 AND NV.ChucVu IN (1, 2))                      OR (@LoaiHD \= 1 AND NV.ChucVu IN (2, 3))))     THROW 50031, N'Nhân viên không được lập loại hóa đơn này tại chi nhánh.', 1;   BEGIN TRANSACTION;   INSERT INTO HoaDon (MaHD, GiamGia, HinhThucTT, MaHV, MaNV, MaCN)   VALUES (@MaHD, @GiamGia, @HinhThucTT, @MaHV, @MaNV, @MaCN);   IF @LoaiHD \= 0     INSERT INTO HoaDonGoiDichVu (MaHD) VALUES (@MaHD);   ELSE     INSERT INTO HoaDonSanPham (MaHD) VALUES (@MaHD);   COMMIT TRANSACTION; END; |  |  |  | Điều kiện: NhanVien.MaNV \= @MaNV và ChucVu phù hợp loại hóa đơn; CongTac.MaNV \= @MaNV, MaCN \= @MaCN, ngày hôm nay nằm trong khoảng công tác Thuộc tính kết: NhanVien.MaNV \= CongTac.MaNV Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Thêm 1 dòng vào HoaDon và 1 dòng vào bảng con (HoaDonGoiDichVu hoặc HoaDonSanPham) |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | NhanVien | R | 1 | 700 | 1.050 |
| 2 | CongTac | R | 2 | 1.400 | 2.100 |
| 3 | HoaDon | I | 1 | 700 | 1.050 |
| 4 | HoaDonGoiDichVu hoặc HoaDonSanPham | I | 1 | 700 | 1.050 |
| **Tổng** |  |  | 5 | 3.500 | 5.250 |

| Truy vấn: Thêm đăng ký gói vào hóa đơn |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 220 lần/ngày Cao điểm: 330 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_ThemGoiVaoHoaDon   @MaHD CHAR(10),   @MaGoi CHAR(6),   @NgayBatDau DATE AS BEGIN   SET NOCOUNT ON;   INSERT INTO ChiTietHD\_GDV (MaHD, MaGoi, NgayBatDau, DonGia)   SELECT H.MaHD, G.MaGoi, @NgayBatDau, G.GiaTien   FROM HoaDon H   JOIN GoiDichVu G ON G.MaCN \= H.MaCN   WHERE H.MaHD \= @MaHD AND G.MaGoi \= @MaGoi     AND @NgayBatDau \>= CAST(H.NgayLap AS DATE);   IF @@ROWCOUNT \= 0     THROW 50032, N'Gói không thuộc chi nhánh lập hóa đơn hoặc ngày bắt đầu không hợp lệ.', 1; END; |  |  |  | Điều kiện: HoaDon.MaHD \= @MaHD; GoiDichVu.MaGoi \= @MaGoi; GoiDichVu.MaCN \= HoaDon.MaCN; @NgayBatDau \>= ngày lập hóa đơn Thuộc tính kết: GoiDichVu.MaCN \= HoaDon.MaCN Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Thêm 1 dòng vào ChiTietHD\_GDV (DonGia lấy từ GoiDichVu.GiaTien lúc mua) |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoaDon | R | 1 | 220 | 330 |
| 2 | GoiDichVu | R | 1 | 220 | 330 |
| 3 | ChiTietHD\_GDV | I | 1 | 220 | 330 |
| **Tổng** |  |  | 3 | 660 | 990 |

| Truy vấn: Thêm chi tiết sản phẩm vào hóa đơn |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 960 lần/ngày Cao điểm: 1.440 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_ThemSanPhamVaoHoaDon   @MaHD CHAR(10),   @MaSP CHAR(6),   @SoLuong SMALLINT AS BEGIN   SET NOCOUNT ON;   INSERT INTO ChiTietHD\_SP (MaHD, MaSP, SoLuong, DonGia)   SELECT H.MaHD, S.MaSP, @SoLuong, S.GiaBan   FROM HoaDon H   JOIN TonKho T ON T.MaCN \= H.MaCN AND T.MaSP \= @MaSP   JOIN SanPham S ON S.MaSP \= T.MaSP   WHERE H.MaHD \= @MaHD AND T.SoLuongTon \>= @SoLuong;   IF @@ROWCOUNT \= 0     THROW 50033, N'Sản phẩm không có trong kho chi nhánh hoặc số lượng vượt tồn kho.', 1; END; |  |  |  | Điều kiện: HoaDon.MaHD \= @MaHD; TonKho.MaCN \= HoaDon.MaCN, MaSP \= @MaSP; TonKho.SoLuongTon \>= @SoLuong Thuộc tính kết: HoaDon.MaCN \= TonKho.MaCN; TonKho.MaSP \= SanPham.MaSP Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Thêm 1 dòng vào ChiTietHD\_SP (DonGia lấy từ SanPham.GiaBan lúc bán); việc trừ tồn kho làm ở sp\_GiamTonKho |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoaDon | R | 1 | 960 | 1.440 |
| 2 | TonKho | R | 1 | 960 | 1.440 |
| 3 | SanPham | R | 1 | 960 | 1.440 |
| 4 | ChiTietHD\_SP | I | 1 | 960 | 1.440 |
| **Tổng** |  |  | 4 | 3.840 | 5.760 |

| Truy vấn: Thanh toán (cộng điểm Loyalty, cộng dồn tổng chi tiêu 12 tháng, xét lại hạng) |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 700 lần/ngày Cao điểm: 1.050 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_ThanhToan   @MaHD CHAR(10) AS BEGIN   SET NOCOUNT ON;   SET XACT\_ABORT ON;   DECLARE @MaHV CHAR(8), @GiamGia DECIMAL(12,0);   DECLARE @TongTien DECIMAL(14,0), @TongThanhToan DECIMAL(14,0);   DECLARE @Diem INT, @TongMoi DECIMAL(14,0);   SELECT @MaHV \= MaHV, @GiamGia \= GiamGia FROM HoaDon WHERE MaHD \= @MaHD;   IF @MaHV IS NULL     THROW 50034, N'Hóa đơn không tồn tại.', 1;   SET @TongTien \=       ISNULL((SELECT SUM(DonGia) FROM ChiTietHD\_GDV WHERE MaHD \= @MaHD), 0\)     \+ ISNULL((SELECT SUM(SoLuong \* DonGia) FROM ChiTietHD\_SP WHERE MaHD \= @MaHD), 0);   IF @GiamGia \> @TongTien     THROW 50035, N'Giảm giá vượt tổng tiền.', 1;   SET @TongThanhToan \= @TongTien \- @GiamGia;   SET @Diem \= FLOOR(@TongThanhToan / 100000);   BEGIN TRANSACTION;   SELECT @TongMoi \= TongChiTieu12T \+ @TongThanhToan   FROM HoiVien WITH (UPDLOCK) WHERE MaHV \= @MaHV;   UPDATE HoiVien   SET DiemLoyalty \= DiemLoyalty \+ @Diem,       TongChiTieu12T \= @TongMoi,       TenHang \= (SELECT TOP 1 G.TenHang FROM HangHoiVien G                  WHERE G.NguongChiTieu \<= @TongMoi                  ORDER BY G.NguongChiTieu DESC)   WHERE MaHV \= @MaHV;   COMMIT TRANSACTION;   SELECT @TongThanhToan AS TongThanhToan, @Diem AS DiemThuong,          TongChiTieu12T, DiemLoyalty, TenHang   FROM HoiVien WHERE MaHV \= @MaHV; END; |  |  |  | Điều kiện: HoaDon.MaHD \= @MaHD; ChiTietHD\_GDV.MaHD \= @MaHD; ChiTietHD\_SP.MaHD \= @MaHD; HoiVien.MaHV; HangHoiVien.NguongChiTieu \<= tổng chi tiêu mới Thuộc tính kết: Không (các bảng được đọc riêng theo MaHD) Thuộc tính SX: HangHoiVien.NguongChiTieu giảm dần (lấy TOP 1\) Thuộc tính gom nhóm: SUM(DonGia), SUM(SoLuong \* DonGia) theo MaHD Thuộc tính cập nhật: HoiVien.DiemLoyalty, TongChiTieu12T, TenHang |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoaDon | R | 1 | 700 | 1.050 |
| 2 | ChiTietHD\_GDV | R | 1 | 700 | 1.050 |
| 3 | ChiTietHD\_SP | R | 2 | 1.400 | 2.100 |
| 4 | HoiVien | R | 1 | 700 | 1.050 |
| 5 | HangHoiVien | R | 3 | 2.100 | 3.150 |
| 6 | HoiVien | U | 1 | 700 | 1.050 |
| **Tổng** |  |  | 9 | 6.300 | 9.450 |

| Truy vấn: Trừ hóa đơn quá 12 tháng khỏi tổng chi tiêu và xét hạ hạng (job hằng đêm) |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 1 lần/ngày Cao điểm: 1 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_TruHoaDonQuaHan AS BEGIN   SET NOCOUNT ON;   SET XACT\_ABORT ON;   DECLARE @Hom DATE \= CAST(GETDATE() AS DATE);   DECLARE @Cuoi DATE \= DATEADD(MONTH, \-12, @Hom);   \-- hóa đơn từ ngày này còn trong cửa sổ   DECLARE @Dau DATE \= DATEADD(DAY, \-1, @Cuoi);      \-- ngày vừa rời khỏi cửa sổ   BEGIN TRANSACTION;   WITH TruDi AS (     SELECT H.MaHV, SUM(T.TongTien \- H.GiamGia) AS SoTien     FROM HoaDon H     JOIN (SELECT MaHD, SUM(DonGia) AS TongTien           FROM ChiTietHD\_GDV GROUP BY MaHD           UNION ALL           SELECT MaHD, SUM(SoLuong \* DonGia)           FROM ChiTietHD\_SP GROUP BY MaHD) T ON T.MaHD \= H.MaHD     WHERE H.NgayLap \>= @Dau AND H.NgayLap \< @Cuoi     GROUP BY H.MaHV)   UPDATE HV   SET TongChiTieu12T \= CASE WHEN HV.TongChiTieu12T \- X.SoTien \< 0 THEN 0                             ELSE HV.TongChiTieu12T \- X.SoTien END   FROM HoiVien HV   JOIN TruDi X ON X.MaHV \= HV.MaHV;   UPDATE HoiVien   SET TenHang \= (SELECT TOP 1 G.TenHang FROM HangHoiVien G                  WHERE G.NguongChiTieu \<= HoiVien.TongChiTieu12T                  ORDER BY G.NguongChiTieu DESC)   WHERE MaHV IN (SELECT MaHV FROM HoaDon                  WHERE NgayLap \>= @Dau AND NgayLap \< @Cuoi);   COMMIT TRANSACTION; END; |  |  |  | Điều kiện: HoaDon.NgayLap \>= @Dau và \< @Cuoi (hóa đơn lập đúng ngày cách đây 12 tháng); HangHoiVien.NguongChiTieu \<= TongChiTieu12T mới Thuộc tính kết: HoaDon.MaHD \= ChiTietHD\_GDV.MaHD hoặc ChiTietHD\_SP.MaHD; HoaDon.MaHV \= HoiVien.MaHV Thuộc tính SX: HangHoiVien.NguongChiTieu giảm dần (lấy TOP 1\) Thuộc tính gom nhóm: MaHD (tổng tiền mỗi hóa đơn), MaHV (tổng tiền trừ đi mỗi hội viên) Thuộc tính cập nhật: HoiVien.TongChiTieu12T, TenHang |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoaDon | R | 255.000 | 255.000 | 255.000 |
| 2 | ChiTietHD\_GDV | R | 80.000 | 80.000 | 80.000 |
| 3 | ChiTietHD\_SP | R | 350.000 | 350.000 | 350.000 |
| 4 | HoiVien | U | 700 | 700 | 700 |
| 5 | HoaDon | R | 255.000 | 255.000 | 255.000 |
| 6 | HoiVien | U | 700 | 700 | 700 |
| 7 | HangHoiVien | R | 2.100 | 2.100 | 2.100 |
| **Tổng** |  |  | 943.500 | 943.500 | 943.500 |

#### **3.3.3.4 Kịch bản: Bán lẻ và quản lý tồn kho**

| Truy vấn: Tra cứu sản phẩm và tồn kho tại chi nhánh |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 840 lần/ngày Cao điểm: 1.260 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_TraCuuSanPham   @MaCN CHAR(4),   @TuKhoa NVARCHAR(100) \= NULL,   @LoaiSP TINYINT \= NULL AS BEGIN   SET NOCOUNT ON;   SELECT S.MaSP, S.TenSP, S.LoaiSP, S.GiaBan, T.SoLuongTon   FROM TonKho T   JOIN SanPham S ON S.MaSP \= T.MaSP   WHERE T.MaCN \= @MaCN     AND (@TuKhoa IS NULL OR S.TenSP LIKE N'%' \+ @TuKhoa \+ N'%')     AND (@LoaiSP IS NULL OR S.LoaiSP \= @LoaiSP)   ORDER BY S.TenSP; END; |  |  |  | Điều kiện: TonKho.MaCN \= @MaCN; SanPham.TenSP LIKE N'%@TuKhoa%' (nếu có); SanPham.LoaiSP \= @LoaiSP (nếu có) Thuộc tính kết: TonKho.MaSP \= SanPham.MaSP Thuộc tính SX: SanPham.TenSP Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | TonKho | R | 100 | 84.000 | 126.000 |
| 2 | SanPham | R | 100 | 84.000 | 126.000 |
| **Tổng** |  |  | 200 | 168.000 | 252.000 |

| Truy vấn: Giảm tồn kho khi bán |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 960 lần/ngày Cao điểm: 1.440 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_GiamTonKho   @MaCN CHAR(4),   @MaSP CHAR(6),   @SoLuong SMALLINT AS BEGIN   SET NOCOUNT ON;   UPDATE TonKho   SET SoLuongTon \= SoLuongTon \- @SoLuong   WHERE MaCN \= @MaCN AND MaSP \= @MaSP AND SoLuongTon \>= @SoLuong;   IF @@ROWCOUNT \= 0     THROW 50040, N'Không đủ tồn kho để bán.', 1; END; |  |  |  | Điều kiện: MaCN \= @MaCN, MaSP \= @MaSP, SoLuongTon \>= @SoLuong (cập nhật và kiểm tra trong một câu lệnh nên không bán vượt tồn khi nhiều người bán cùng lúc) Thuộc tính kết: Không Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: TonKho.SoLuongTon |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | TonKho | U | 1 | 960 | 1.440 |
| **Tổng** |  |  | 1 | 960 | 1.440 |

| Truy vấn: Nhập hàng hoặc điều chỉnh tồn kho |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 36 lần/ngày Cao điểm: 54 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_NhapHangDieuChinhTon   @MaCN CHAR(4),   @MaSP CHAR(6),   @SoLuongThem INT        \-- số dương: nhập hàng; số âm: điều chỉnh giảm AS BEGIN   SET NOCOUNT ON;   UPDATE TonKho   SET SoLuongTon \= SoLuongTon \+ @SoLuongThem   WHERE MaCN \= @MaCN AND MaSP \= @MaSP     AND SoLuongTon \+ @SoLuongThem \>= 0;   IF @@ROWCOUNT \= 0   BEGIN     IF EXISTS (SELECT 1 FROM TonKho WHERE MaCN \= @MaCN AND MaSP \= @MaSP)       THROW 50041, N'Điều chỉnh làm tồn kho âm.', 1;     IF @SoLuongThem \< 0       THROW 50042, N'Sản phẩm chưa có trong kho chi nhánh.', 1;     INSERT INTO TonKho (MaCN, MaSP, SoLuongTon)     VALUES (@MaCN, @MaSP, @SoLuongThem);   END END; |  |  |  | Điều kiện: MaCN \= @MaCN, MaSP \= @MaSP, SoLuongTon \+ @SoLuongThem \>= 0 Thuộc tính kết: Không Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: TonKho.SoLuongTon (hoặc thêm dòng mới khi sản phẩm lần đầu vào kho chi nhánh) |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | TonKho | U | 1 | 36 | 54 |
| **Tổng** |  |  | 1 | 36 | 54 |

| Truy vấn: Báo cáo tồn kho theo chi nhánh |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 24 lần/ngày Cao điểm: 36 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_BaoCaoTonKho   @MaCN CHAR(4) AS BEGIN   SET NOCOUNT ON;   SELECT S.MaSP, S.TenSP, S.LoaiSP, T.SoLuongTon   FROM TonKho T   JOIN SanPham S ON S.MaSP \= T.MaSP   WHERE T.MaCN \= @MaCN   ORDER BY T.SoLuongTon ASC; END; |  |  |  | Điều kiện: TonKho.MaCN \= @MaCN Thuộc tính kết: TonKho.MaSP \= SanPham.MaSP Thuộc tính SX: TonKho.SoLuongTon tăng dần (hàng sắp hết đứng đầu) Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | TonKho | R | 100 | 2.400 | 3.600 |
| 2 | SanPham | R | 100 | 2.400 | 3.600 |
| **Tổng** |  |  | 200 | 4.800 | 7.200 |

#### **3.3.3.5 Kịch bản: Báo cáo doanh thu và tỷ lệ lấp đầy**

| Truy vấn: Doanh thu chi nhánh theo ngày/tháng/quý/năm |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 60 lần/ngày Cao điểm: 90 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_DoanhThuChiNhanh   @MaCN CHAR(4),   @TuNgay DATE,   @DenNgay DATE AS BEGIN   SET NOCOUNT ON;   WITH TongTienHD AS (     SELECT MaHD, SUM(DonGia) AS TongTien     FROM ChiTietHD\_GDV GROUP BY MaHD     UNION ALL     SELECT MaHD, SUM(SoLuong \* DonGia)     FROM ChiTietHD\_SP GROUP BY MaHD)   SELECT SUM(T.TongTien \- H.GiamGia) AS DoanhThu   FROM HoaDon H   JOIN TongTienHD T ON T.MaHD \= H.MaHD   WHERE H.MaCN \= @MaCN     AND H.NgayLap \>= @TuNgay     AND H.NgayLap \< DATEADD(DAY, 1, @DenNgay); END; |  |  |  | Điều kiện: HoaDon.MaCN \= @MaCN; HoaDon.NgayLap trong \[@TuNgay, @DenNgay\] Thuộc tính kết: HoaDon.MaHD \= TongTienHD.MaHD (tổng tiền từ ChiTietHD\_GDV và ChiTietHD\_SP) Thuộc tính SX: Không Thuộc tính gom nhóm: MaHD (tổng tiền mỗi hóa đơn) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoaDon | R | 255.000 | 15.300.000 | 22.950.000 |
| 2 | ChiTietHD\_GDV | R | 80.000 | 4.800.000 | 7.200.000 |
| 3 | ChiTietHD\_SP | R | 350.000 | 21.000.000 | 31.500.000 |
| **Tổng** |  |  | 685.000 | 41.100.000 | 61.650.000 |

| Truy vấn: Doanh thu toàn hệ thống và so sánh giữa các chi nhánh |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 8 lần/ngày Cao điểm: 12 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_DoanhThuHeThong   @TuNgay DATE,   @DenNgay DATE AS BEGIN   SET NOCOUNT ON;   WITH TongTienHD AS (     SELECT MaHD, SUM(DonGia) AS TongTien     FROM ChiTietHD\_GDV GROUP BY MaHD     UNION ALL     SELECT MaHD, SUM(SoLuong \* DonGia)     FROM ChiTietHD\_SP GROUP BY MaHD)   SELECT C.MaCN, C.TenCN, SUM(T.TongTien \- H.GiamGia) AS DoanhThu   FROM HoaDon H   JOIN TongTienHD T ON T.MaHD \= H.MaHD   JOIN ChiNhanh C ON C.MaCN \= H.MaCN   WHERE H.NgayLap \>= @TuNgay     AND H.NgayLap \< DATEADD(DAY, 1, @DenNgay)   GROUP BY C.MaCN, C.TenCN   ORDER BY DoanhThu DESC; END; |  |  |  | Điều kiện: HoaDon.NgayLap trong \[@TuNgay, @DenNgay\] Thuộc tính kết: HoaDon.MaHD \= TongTienHD.MaHD; HoaDon.MaCN \= ChiNhanh.MaCN Thuộc tính SX: DoanhThu giảm dần Thuộc tính gom nhóm: ChiNhanh.MaCN, TenCN (doanh thu mỗi chi nhánh); MaHD (tổng tiền mỗi hóa đơn) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoaDon | R | 255.000 | 2.040.000 | 3.060.000 |
| 2 | ChiTietHD\_GDV | R | 80.000 | 640.000 | 960.000 |
| 3 | ChiTietHD\_SP | R | 350.000 | 2.800.000 | 4.200.000 |
| 4 | ChiNhanh | R | 12 | 96 | 144 |
| **Tổng** |  |  | 685.012 | 5.480.096 | 8.220.144 |

| Truy vấn: Tỷ lệ lấp đầy phòng tập theo khung giờ và chi nhánh |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 24 lần/ngày Cao điểm: 36 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_TyLeLapDay   @MaCN CHAR(4),   @Ngay DATE AS BEGIN   SET NOCOUNT ON;   DECLARE @Mo INT, @Dong INT, @SucChua SMALLINT;   DECLARE @D0 DATETIME2(0) \= CAST(@Ngay AS DATETIME2(0));   SELECT @Mo \= DATEPART(HOUR, GioMoCua), @Dong \= DATEPART(HOUR, GioDongCua),          @SucChua \= SucChua   FROM ChiNhanh WHERE MaCN \= @MaCN;   WITH KhungGio AS (     SELECT @Mo AS Gio     UNION ALL     SELECT Gio \+ 1 FROM KhungGio WHERE Gio \+ 1 \< @Dong)   SELECT K.Gio AS KhungGio,          COUNT(C.MaHV) AS SoHoiVien,          CAST(COUNT(C.MaHV) \* 100.0 / @SucChua AS DECIMAL(5,2)) AS TyLeLapDay   FROM KhungGio K   LEFT JOIN CheckIn C          ON C.MaCN \= @MaCN         AND C.ThoiGianVao \>= @D0         AND C.ThoiGianVao \< DATEADD(DAY, 1, @D0)         AND C.ThoiGianVao \< DATEADD(HOUR, K.Gio \+ 1, @D0)         AND (C.ThoiGianRa IS NULL OR C.ThoiGianRa \> DATEADD(HOUR, K.Gio, @D0))   GROUP BY K.Gio   ORDER BY K.Gio; END; |  |  |  | Điều kiện: CheckIn.MaCN \= @MaCN; ThoiGianVao trong ngày @Ngay; hội viên có mặt trong khung giờ: ThoiGianVao \< cuối khung giờ và (ThoiGianRa IS NULL hoặc ThoiGianRa \> đầu khung giờ) Thuộc tính kết: KhungGio.Gio với CheckIn (điều kiện thời gian); ChiNhanh theo MaCN Thuộc tính SX: KhungGio Thuộc tính gom nhóm: KhungGio (đếm số hội viên có mặt, chia SucChua) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | ChiNhanh | R | 1 | 24 | 36 |
| 2 | CheckIn | R | 3.600.000 | 86.400.000 | 129.600.000 |
| **Tổng** |  |  | 3.600.001 | 86.400.024 | 129.600.036 |

| Truy vấn: Gói dịch vụ có doanh thu cao nhất trong 6 tháng gần nhất |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 2 lần/ngày Cao điểm: 3 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_GoiDoanhThuCaoNhat AS BEGIN   SET NOCOUNT ON;   SELECT TOP 5 G.MaGoi, G.TenGoi, SUM(C.DonGia) AS DoanhThu   FROM ChiTietHD\_GDV C   JOIN HoaDon H ON H.MaHD \= C.MaHD   JOIN GoiDichVu G ON G.MaGoi \= C.MaGoi   WHERE H.NgayLap \>= DATEADD(MONTH, \-6, GETDATE())   GROUP BY G.MaGoi, G.TenGoi   ORDER BY DoanhThu DESC; END; |  |  |  | Điều kiện: HoaDon.NgayLap \>= thời điểm cách đây 6 tháng Thuộc tính kết: ChiTietHD\_GDV.MaHD \= HoaDon.MaHD; ChiTietHD\_GDV.MaGoi \= GoiDichVu.MaGoi Thuộc tính SX: DoanhThu giảm dần (lấy TOP 5\) Thuộc tính gom nhóm: GoiDichVu.MaGoi, TenGoi (tổng DonGia mỗi gói) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | ChiTietHD\_GDV | R | 80.000 | 160.000 | 240.000 |
| 2 | HoaDon | R | 255.000 | 510.000 | 765.000 |
| 3 | GoiDichVu | R | 216 | 432 | 648 |
| **Tổng** |  |  | 335.216 | 670.432 | 1.005.648 |

| Truy vấn: Gói tập và sản phẩm bán chạy nhất tại chi nhánh |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 12 lần/ngày Cao điểm: 18 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_BanChayChiNhanh   @MaCN CHAR(4),   @TuNgay DATE,   @DenNgay DATE AS BEGIN   SET NOCOUNT ON;   SELECT TOP 5 G.MaGoi, G.TenGoi, COUNT(\*) AS SoLuongBan   FROM HoaDon H   JOIN ChiTietHD\_GDV C ON C.MaHD \= H.MaHD   JOIN GoiDichVu G ON G.MaGoi \= C.MaGoi   WHERE H.MaCN \= @MaCN AND H.NgayLap \>= @TuNgay     AND H.NgayLap \< DATEADD(DAY, 1, @DenNgay)   GROUP BY G.MaGoi, G.TenGoi   ORDER BY SoLuongBan DESC;   SELECT TOP 5 S.MaSP, S.TenSP, SUM(D.SoLuong) AS SoLuongBan   FROM HoaDon H   JOIN ChiTietHD\_SP D ON D.MaHD \= H.MaHD   JOIN SanPham S ON S.MaSP \= D.MaSP   WHERE H.MaCN \= @MaCN AND H.NgayLap \>= @TuNgay     AND H.NgayLap \< DATEADD(DAY, 1, @DenNgay)   GROUP BY S.MaSP, S.TenSP   ORDER BY SoLuongBan DESC; END; |  |  |  | Điều kiện: HoaDon.MaCN \= @MaCN; HoaDon.NgayLap trong \[@TuNgay, @DenNgay\] Thuộc tính kết: HoaDon.MaHD \= ChiTietHD\_GDV.MaHD; ChiTietHD\_GDV.MaGoi \= GoiDichVu.MaGoi; HoaDon.MaHD \= ChiTietHD\_SP.MaHD; ChiTietHD\_SP.MaSP \= SanPham.MaSP Thuộc tính SX: SoLuongBan giảm dần (lấy TOP 5\) Thuộc tính gom nhóm: GoiDichVu.MaGoi, TenGoi (COUNT); SanPham.MaSP, TenSP (SUM SoLuong) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoaDon | R | 255.000 | 3.060.000 | 4.590.000 |
| 2 | ChiTietHD\_GDV | R | 80.000 | 960.000 | 1.440.000 |
| 3 | GoiDichVu | R | 216 | 2.592 | 3.888 |
| 4 | HoaDon | R | 255.000 | 3.060.000 | 4.590.000 |
| 5 | ChiTietHD\_SP | R | 350.000 | 4.200.000 | 6.300.000 |
| 6 | SanPham | R | 100 | 1.200 | 1.800 |
| **Tổng** |  |  | 940.316 | 11.283.792 | 16.925.688 |

#### **3.3.3.6 Kịch bản: Điều chuyển nhân sự và tính hoa hồng PT**

| Truy vấn: Điều chuyển nhân viên (đóng quá trình công tác cũ, mở quá trình mới) |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 0,33 lần/ngày Cao điểm: 0,5 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_DieuChuyenNhanVien   @MaNV CHAR(6),   @MaCNMoi CHAR(4),   @NgayChuyen DATE AS BEGIN   SET NOCOUNT ON;   DECLARE @MaCNCu CHAR(4), @NgayBDCu DATE;   BEGIN TRY     BEGIN TRANSACTION;     SELECT @MaCNCu \= MaCN, @NgayBDCu \= NgayBatDau     FROM CongTac WITH (UPDLOCK, HOLDLOCK)     WHERE MaNV \= @MaNV AND NgayKetThuc IS NULL;     IF @MaCNCu IS NULL       THROW 50050, N'Nhân viên không đang công tác.', 1;     IF @MaCNCu \= @MaCNMoi       THROW 50051, N'Chi nhánh mới trùng chi nhánh hiện tại.', 1;     IF @NgayChuyen \<= @NgayBDCu       THROW 50052, N'Ngày chuyển phải sau ngày bắt đầu công tác hiện tại.', 1;     IF EXISTS (SELECT 1 FROM LichHenPT WHERE MaNV \= @MaNV AND TrangThai \= 0\)       THROW 50053, N'HLV còn lịch hẹn Đã đặt, chưa thể điều chuyển.', 1;     UPDATE CongTac     SET NgayKetThuc \= DATEADD(DAY, \-1, @NgayChuyen)     WHERE MaNV \= @MaNV AND MaCN \= @MaCNCu AND NgayBatDau \= @NgayBDCu;     INSERT INTO CongTac (MaNV, MaCN, NgayBatDau, NgayKetThuc)     VALUES (@MaNV, @MaCNMoi, @NgayChuyen, NULL);     COMMIT TRANSACTION;   END TRY   BEGIN CATCH     IF @@TRANCOUNT \> 0 ROLLBACK TRANSACTION;     THROW;   END CATCH END; |  |  |  | Điều kiện: CongTac.MaNV \= @MaNV, NgayKetThuc IS NULL; LichHenPT.MaNV \= @MaNV, TrangThai \= 0; @MaCNMoi khác chi nhánh hiện tại; @NgayChuyen \> NgayBatDau hiện tại Thuộc tính kết: Không Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: CongTac.NgayKetThuc (đóng quá trình cũ); thêm 1 dòng CongTac (quá trình mới) |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | CongTac | R | 1 | 0,33 | 0,50 |
| 2 | LichHenPT | R | 400.000 | 133.333 | 200.000 |
| 3 | CongTac | U | 1 | 0,33 | 0,50 |
| 4 | CongTac | I | 1 | 0,33 | 0,50 |
| **Tổng** |  |  | 400.003 | 133.334 | 200.002 |

| Truy vấn: Xác định chi nhánh của HLV tại một ngày dạy |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 1.100 lần/ngày Cao điểm: 1.650 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_XacDinhChiNhanhHLV   @MaNV CHAR(6),   @NgayDay DATE AS BEGIN   SET NOCOUNT ON;   SELECT MaCN   FROM CongTac   WHERE MaNV \= @MaNV     AND NgayBatDau \<= @NgayDay     AND (NgayKetThuc IS NULL OR NgayKetThuc \>= @NgayDay); END; |  |  |  | Điều kiện: MaNV \= @MaNV; NgayBatDau \<= @NgayDay; NgayKetThuc IS NULL hoặc \>= @NgayDay Thuộc tính kết: Không Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | CongTac | R | 2 | 2.200 | 3.300 |
| **Tổng** |  |  | 2 | 2.200 | 3.300 |

| Truy vấn: Tính hoa hồng PT theo tháng |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 0,03 lần/ngày Cao điểm: 1 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_TinhHoaHongThang   @Thang INT,   @Nam INT,   @TyLe DECIMAL(5,2)          \-- X% là tham số AS BEGIN   SET NOCOUNT ON;   DECLARE @Dau DATE \= DATEFROMPARTS(@Nam, @Thang, 1);   DECLARE @Cuoi DATE \= DATEADD(MONTH, 1, @Dau);   SELECT L.MaNV, CT.MaCN,          COUNT(\*) AS SoBuoi,          SUM(C.DonGia / G.SoBuoiPT \* @TyLe / 100\) AS HoaHong   FROM LichHenPT L   JOIN ChiTietHD\_GDV C ON C.MaHD \= L.MaHD AND C.MaGoi \= L.MaGoi   JOIN GoiDichVu G ON G.MaGoi \= C.MaGoi   JOIN CongTac CT ON CT.MaNV \= L.MaNV                  AND CAST(L.NgayGioTap AS DATE) \>= CT.NgayBatDau                  AND (CT.NgayKetThuc IS NULL                       OR CAST(L.NgayGioTap AS DATE) \<= CT.NgayKetThuc)   WHERE L.TrangThai \= 1     AND L.NgayGioTap \>= @Dau AND L.NgayGioTap \< @Cuoi   GROUP BY L.MaNV, CT.MaCN   ORDER BY L.MaNV, CT.MaCN; END; |  |  |  | Điều kiện: LichHenPT.TrangThai \= 1; NgayGioTap trong tháng \[@Dau, @Cuoi); ngày dạy nằm trong khoảng NgayBatDau đến NgayKetThuc của CongTac Thuộc tính kết: LichHenPT.(MaHD, MaGoi) \= ChiTietHD\_GDV.(MaHD, MaGoi); ChiTietHD\_GDV.MaGoi \= GoiDichVu.MaGoi; LichHenPT.MaNV \= CongTac.MaNV (kèm điều kiện ngày) Thuộc tính SX: MaNV, MaCN Thuộc tính gom nhóm: MaNV, MaCN (đếm buổi, cộng hoa hồng: DonGia / SoBuoiPT x X%) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | LichHenPT | R | 400.000 | 13.333 | 400.000 |
| 2 | ChiTietHD\_GDV | R | 80.000 | 2.667 | 80.000 |
| 3 | GoiDichVu | R | 216 | 7,20 | 216 |
| 4 | CongTac | R | 250 | 8,33 | 250 |
| **Tổng** |  |  | 480.466 | 16.016 | 480.466 |

| Truy vấn: Xem hoa hồng và lịch sử công tác theo HLV và chi nhánh |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 8 lần/ngày Cao điểm: 12 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_XemHoaHongVaCongTac   @MaNV CHAR(6),   @Thang INT,   @Nam INT,   @TyLe DECIMAL(5,2) AS BEGIN   SET NOCOUNT ON;   DECLARE @Dau DATE \= DATEFROMPARTS(@Nam, @Thang, 1);   DECLARE @Cuoi DATE \= DATEADD(MONTH, 1, @Dau);   SELECT CT.MaCN, COUNT(\*) AS SoBuoi,          SUM(C.DonGia / G.SoBuoiPT \* @TyLe / 100\) AS HoaHong   FROM LichHenPT L   JOIN ChiTietHD\_GDV C ON C.MaHD \= L.MaHD AND C.MaGoi \= L.MaGoi   JOIN GoiDichVu G ON G.MaGoi \= C.MaGoi   JOIN CongTac CT ON CT.MaNV \= L.MaNV                  AND CAST(L.NgayGioTap AS DATE) \>= CT.NgayBatDau                  AND (CT.NgayKetThuc IS NULL                       OR CAST(L.NgayGioTap AS DATE) \<= CT.NgayKetThuc)   WHERE L.MaNV \= @MaNV AND L.TrangThai \= 1     AND L.NgayGioTap \>= @Dau AND L.NgayGioTap \< @Cuoi   GROUP BY CT.MaCN;   SELECT CT.MaCN, C.TenCN, CT.NgayBatDau, CT.NgayKetThuc   FROM CongTac CT   JOIN ChiNhanh C ON C.MaCN \= CT.MaCN   WHERE CT.MaNV \= @MaNV   ORDER BY CT.NgayBatDau; END; |  |  |  | Điều kiện: LichHenPT.MaNV \= @MaNV, TrangThai \= 1, NgayGioTap trong tháng; CongTac.MaNV \= @MaNV Thuộc tính kết: Như sp\_TinhHoaHongThang; CongTac.MaCN \= ChiNhanh.MaCN Thuộc tính SX: CongTac.NgayBatDau Thuộc tính gom nhóm: CongTac.MaCN (đếm buổi, cộng hoa hồng) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | LichHenPT | R | 400.000 | 3.200.000 | 4.800.000 |
| 2 | ChiTietHD\_GDV | R | 80.000 | 640.000 | 960.000 |
| 3 | GoiDichVu | R | 216 | 1.728 | 2.592 |
| 4 | CongTac | R | 2 | 16 | 24 |
| 5 | CongTac | R | 2 | 16 | 24 |
| 6 | ChiNhanh | R | 12 | 96 | 144 |
| **Tổng** |  |  | 480.232 | 3.841.856 | 5.762.784 |

#### **3.3.3.7 Kịch bản: Tra cứu và chăm sóc hội viên**

| Truy vấn: Tra cứu hội viên theo mã, số điện thoại, CCCD |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 3.000 lần/ngày Cao điểm: 4.500 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_TraCuuHoiVien   @MaHV CHAR(8) \= NULL,   @SDT CHAR(10) \= NULL,   @CCCD CHAR(12) \= NULL AS BEGIN   SET NOCOUNT ON;   IF @MaHV IS NOT NULL     SELECT MaHV, HoTen, SDT, CCCD, TenHang, DiemLoyalty, TongChiTieu12T     FROM HoiVien WHERE MaHV \= @MaHV;   ELSE IF @SDT IS NOT NULL     SELECT MaHV, HoTen, SDT, CCCD, TenHang, DiemLoyalty, TongChiTieu12T     FROM HoiVien WHERE SDT \= @SDT;   ELSE IF @CCCD IS NOT NULL     SELECT MaHV, HoTen, SDT, CCCD, TenHang, DiemLoyalty, TongChiTieu12T     FROM HoiVien WHERE CCCD \= @CCCD; END; |  |  |  | Điều kiện: HoiVien.MaHV \= @MaHV, hoặc SDT \= @SDT, hoặc CCCD \= @CCCD (chỉ một điều kiện được dùng) Thuộc tính kết: Không Thuộc tính SX: Không Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoiVien | R | 1 | 3.000 | 4.500 |
| **Tổng** |  |  | 1 | 3.000 | 4.500 |

| Truy vấn: Xem lịch sử tập luyện và lịch hẹn PT của một hội viên |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 4.000 lần/ngày Cao điểm: 6.000 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_XemLichSuHoiVien   @MaHV CHAR(8) AS BEGIN   SET NOCOUNT ON;   SELECT TOP 50 MaCN, ThoiGianVao, ThoiGianRa   FROM CheckIn   WHERE MaHV \= @MaHV   ORDER BY ThoiGianVao DESC;   SELECT TOP 50 L.MaLH, L.NgayGioTap, L.TrangThai, L.DiemDanhGia, L.MaNV, L.MaCN   FROM LichHenPT L   JOIN HoaDon H ON H.MaHD \= L.MaHD   WHERE H.MaHV \= @MaHV   ORDER BY L.NgayGioTap DESC; END; |  |  |  | Điều kiện: CheckIn.MaHV \= @MaHV; HoaDon.MaHV \= @MaHV Thuộc tính kết: LichHenPT.MaHD \= HoaDon.MaHD Thuộc tính SX: CheckIn.ThoiGianVao giảm dần; LichHenPT.NgayGioTap giảm dần (lấy 50 dòng mới nhất) Thuộc tính gom nhóm: Không Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | CheckIn | R | 90 | 360.000 | 540.000 |
| 2 | LichHenPT | R | 400.000 | 1.600.000.000 | 2.400.000.000 |
| 3 | HoaDon | R | 255.000 | 1.020.000.000 | 1.530.000.000 |
| **Tổng** |  |  | 655.090 | 2.620.360.000 | 3.930.540.000 |

| Truy vấn: Thống kê hội viên sắp hết hạn gói hoặc lâu chưa quay lại |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 12 lần/ngày Cao điểm: 18 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_HoiVienCanChamSoc   @MaCN CHAR(4),   @SoNgayHetHan INT,        \-- gói hết hạn trong N ngày tới   @SoNgayVang INT           \-- chưa quay lại quá N ngày AS BEGIN   SET NOCOUNT ON;   DECLARE @Hom DATE \= CAST(GETDATE() AS DATE);   \-- (a) hội viên có gói của chi nhánh sắp hết hạn   SELECT H.MaHV, MAX(DATEADD(MONTH, G.ThoiHan, C.NgayBatDau)) AS NgayHetHan   FROM HoaDon H   JOIN ChiTietHD\_GDV C ON C.MaHD \= H.MaHD   JOIN GoiDichVu G ON G.MaGoi \= C.MaGoi   WHERE G.MaCN \= @MaCN   GROUP BY H.MaHV   HAVING MAX(DATEADD(MONTH, G.ThoiHan, C.NgayBatDau))          BETWEEN @Hom AND DATEADD(DAY, @SoNgayHetHan, @Hom);   \-- (b) hội viên còn gói của chi nhánh nhưng lâu chưa check-in   SELECT D.MaHV, MAX(K.ThoiGianVao) AS LanVaoCuoi   FROM (SELECT DISTINCT H.MaHV         FROM HoaDon H         JOIN ChiTietHD\_GDV C ON C.MaHD \= H.MaHD         JOIN GoiDichVu G ON G.MaGoi \= C.MaGoi         WHERE G.MaCN \= @MaCN AND C.NgayBatDau \<= @Hom           AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) \>= @Hom) D   LEFT JOIN CheckIn K ON K.MaHV \= D.MaHV   GROUP BY D.MaHV   HAVING MAX(K.ThoiGianVao) IS NULL       OR MAX(K.ThoiGianVao) \< DATEADD(DAY, \-@SoNgayVang, @Hom); END; |  |  |  | Điều kiện: GoiDichVu.MaCN \= @MaCN; ngày hết hạn trong \[hôm nay, hôm nay \+ @SoNgayHetHan\]; (b) gói còn hạn và lần check-in gần nhất trước hôm nay \- @SoNgayVang hoặc chưa từng check-in Thuộc tính kết: HoaDon.MaHD \= ChiTietHD\_GDV.MaHD; ChiTietHD\_GDV.MaGoi \= GoiDichVu.MaGoi; (b) thêm D.MaHV \= CheckIn.MaHV Thuộc tính SX: Không Thuộc tính gom nhóm: MaHV (ngày hết hạn muộn nhất, lần vào gần nhất) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoaDon | R | 255.000 | 3.060.000 | 4.590.000 |
| 2 | ChiTietHD\_GDV | R | 80.000 | 960.000 | 1.440.000 |
| 3 | GoiDichVu | R | 216 | 2.592 | 3.888 |
| 4 | HoaDon | R | 255.000 | 3.060.000 | 4.590.000 |
| 5 | ChiTietHD\_GDV | R | 80.000 | 960.000 | 1.440.000 |
| 6 | GoiDichVu | R | 216 | 2.592 | 3.888 |
| 7 | CheckIn | R | 3.600.000 | 43.200.000 | 64.800.000 |
| **Tổng** |  |  | 4.270.432 | 51.245.184 | 76.867.776 |

| Truy vấn: Tỷ lệ phân bổ hạng hội viên |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 2 lần/ngày Cao điểm: 3 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_TyLePhanBoHang AS BEGIN   SET NOCOUNT ON;   SELECT ISNULL(TenHang, N'Chưa có hạng') AS Hang,          COUNT(\*) AS SoHoiVien,          CAST(COUNT(\*) \* 100.0 / SUM(COUNT(\*)) OVER () AS DECIMAL(5,2)) AS TyLe   FROM HoiVien   GROUP BY TenHang   ORDER BY SoHoiVien DESC; END; |  |  |  | Điều kiện: Không (tính trên toàn bộ hội viên) Thuộc tính kết: Không (TenHang lưu sẵn trong HoiVien) Thuộc tính SX: SoHoiVien giảm dần Thuộc tính gom nhóm: HoiVien.TenHang (đếm hội viên mỗi hạng) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | HoiVien | R | 40.000 | 80.000 | 120.000 |
| **Tổng** |  |  | 40.000 | 80.000 | 120.000 |

| Truy vấn: Xem hiệu suất làm việc của HLV (số buổi dạy, điểm đánh giá) |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 12 lần/ngày Cao điểm: 18 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_HieuSuatHLV   @MaCN CHAR(4),   @TuNgay DATE,   @DenNgay DATE AS BEGIN   SET NOCOUNT ON;   SELECT L.MaNV, N.HoTen,          COUNT(\*) AS SoBuoiDay,          AVG(CAST(L.DiemDanhGia AS DECIMAL(3,2))) AS DiemTrungBinh   FROM LichHenPT L   JOIN NhanVien N ON N.MaNV \= L.MaNV   WHERE L.MaCN \= @MaCN AND L.TrangThai \= 1     AND L.NgayGioTap \>= @TuNgay     AND L.NgayGioTap \< DATEADD(DAY, 1, @DenNgay)   GROUP BY L.MaNV, N.HoTen   ORDER BY SoBuoiDay DESC; END; |  |  |  | Điều kiện: LichHenPT.MaCN \= @MaCN, TrangThai \= 1, NgayGioTap trong \[@TuNgay, @DenNgay\] Thuộc tính kết: LichHenPT.MaNV \= NhanVien.MaNV Thuộc tính SX: SoBuoiDay giảm dần Thuộc tính gom nhóm: MaNV, HoTen (đếm buổi, AVG điểm đánh giá) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | LichHenPT | R | 400.000 | 4.800.000 | 7.200.000 |
| 2 | NhanVien | R | 204 | 2.448 | 3.672 |
| **Tổng** |  |  | 400.204 | 4.802.448 | 7.203.672 |

| Truy vấn: Xem danh sách hội viên check-in trong ngày theo khung giờ |  |  |  |  |  |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **Tần suất truy vấn:** Trung bình: 120 lần/ngày Cao điểm: 180 lần/ngày |  |  |  |  |  |
| CREATE OR ALTER PROCEDURE sp\_CheckInTrongNgay   @MaCN CHAR(4),   @Ngay DATE AS BEGIN   SET NOCOUNT ON;   SELECT DATEPART(HOUR, C.ThoiGianVao) AS KhungGio,          C.MaHV, H.HoTen, C.ThoiGianVao, C.ThoiGianRa   FROM CheckIn C   JOIN HoiVien H ON H.MaHV \= C.MaHV   WHERE C.MaCN \= @MaCN     AND C.ThoiGianVao \>= @Ngay     AND C.ThoiGianVao \< DATEADD(DAY, 1, @Ngay)   ORDER BY KhungGio, C.ThoiGianVao; END; |  |  |  | Điều kiện: CheckIn.MaCN \= @MaCN; ThoiGianVao trong ngày @Ngay Thuộc tính kết: CheckIn.MaHV \= HoiVien.MaHV Thuộc tính SX: KhungGio, ThoiGianVao Thuộc tính gom nhóm: Không (danh sách được sắp theo khung giờ) Thuộc tính cập nhật: Không |  |
| **Truy xuất** | **Quan hệ** | **Loại truy xuất** | **Thông tin truy xuất** |  |  |
|  |  |  | **Trên truy vấn** | **Trung bình/ngày** | **Cao điểm/ngày** |
| 1 | CheckIn | R | 3.600.000 | 432.000.000 | 648.000.000 |
| 2 | HoiVien | R | 40.000 | 4.800.000 | 7.200.000 |
| **Tổng** |  |  | 3.640.000 | 436.800.000 | 655.200.000 |

### 3.3.4 Xác định Index và Partition {#3.3.4-xác-định-index-và-partition}

Bảng tổng hợp gồm: bảng, loại (clustered, non-clustered, covering, filtered, unique, partition), thuộc tính và giải thích, đối chiếu với các truy vấn ở mục 3.3.3.

# **4 TRIỂN KHAI VÀ ĐÁNH GIÁ** {#4-triển-khai-và-đánh-giá}

## **4.1 Công Nghệ Sử Dụng** {#4.1-công-nghệ-sử-dụng}

## **4.2 Đánh Giá Kết Quả** {#4.2-đánh-giá-kết-quả}

### 4.2.1 Phương pháp đánh giá {#4.2.1-phương-pháp-đánh-giá}

### 4.2.2 Kết quả đánh giá chi tiết {#4.2.2-kết-quả-đánh-giá-chi-tiết}

Mỗi truy vấn gồm: câu lệnh tạo index, câu lệnh SQL, execution plan trước và sau khi có index, bảng so sánh số liệu (chiến thuật, Logical Reads, Physical Reads, CPU Time, Elapsed Time, Cost), phân tích và đánh giá.

* Truy vấn số 1: Kiểm tra hội viên có gói còn hạn khi check-in  
* Truy vấn số 2: Đặt lịch PT và kiểm tra trùng lịch HLV  
* Truy vấn số 3: Thanh toán và xét hạng hội viên  
* Truy vấn số 4: Xác định chi nhánh của HLV khi tính hoa hồng  
* Truy vấn số 5: Báo cáo doanh thu theo chi nhánh và thời gian  
* Truy vấn số 6: Tỷ lệ lấp đầy theo khung giờ (có và không có partition)  
* Truy vấn số 7: Hội viên sắp hết hạn gói hoặc lâu chưa quay lại

## **4.3 Tổng Kết** {#4.3-tổng-kết}

[image1]: <data:image/png;base64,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>

[image2]: <data:image/png;base64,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>