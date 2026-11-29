# Bài học từ bài mẫu 9 điểm

Cập nhật 3/10/2026. Bản trực tuyến: https://claude.ai/code/artifact/c7459493-5057-4cea-b29d-83f6d38f20b6

## Bối cảnh

Bài mẫu là báo cáo đề Shopee của nhóm CC03, năm học 2025 đến 2026, cùng thầy Dương Huỳnh Anh Đức. Bài được 9 điểm cho cả BTL1 lẫn BTL2. File gốc là `materials/SAMPLE.pdf` trong thư mục dự án.

Note này làm hai việc: ghi lại những gì thầy đã chấp nhận để nhóm làm theo, và liệt kê những lỗi nhiều khả năng đã làm bài mất 1 điểm để nhóm tránh. Thầy không công bố chi tiết điểm trừ, nên mỗi lỗi được gắn một trong hai mức. **Chắc chắn** nghĩa là sai so với slide môn học hoặc tự mâu thuẫn trong chính bài. **Có thể** nghĩa là lệch cách làm chuẩn nhưng thầy có thể đã bỏ qua.

Mục tiêu của nhóm là 9.5 đến 10, nên mọi lỗi mức Chắc chắn đều phải tránh bằng được.

## Những gì thầy đã chấp nhận

Các cách làm dưới đây đã qua tay thầy và vẫn được 9 điểm, nên nhóm cứ làm theo, không cần tranh luận lại.

| Hạng mục | Bài mẫu làm thế nào | Nhóm mình áp dụng |
| --- | --- | --- |
| Hình thức | LaTeX, tiếng Anh, trang bìa có danh sách thành viên, mục Task Assignment có bảng phần trăm đóng góp | Viết tiếng Anh như DOC, giữ bảng đóng góp |
| Khảo sát hệ thống | Tên và link, một đoạn phân tích nghiệp vụ, danh sách tính năng, 8 ảnh chụp theo hành trình người dùng | Bản nháp 1.1 đã có 25 hình, dư so với mức thầy chấp nhận |
| Mô tả thực thể | Văn xuôi kiểu COMPANY, liệt kê thuộc tính ngay trong câu | Làm theo cho 1.2.2 |
| Ràng buộc ngữ nghĩa | Danh sách gạch đầu dòng, 17 ràng buộc | Được dùng bullet ở 1.3, lệnh cấm bullet chỉ áp cho 1.2 |
| EERD | Một hình khổ lớn, ký hiệu Elmasri giống slide, nhiều khả năng vẽ bằng draw.io | Vẽ bằng draw.io theo style của file `lab2-eerd.drawio` |
| Lược đồ quan hệ | Một hình, mỗi bảng là một hàng ô, khóa chính gạch chân, mũi tên từ khóa ngoại trỏ về khóa chính | Vẽ theo style của file `lab3-relational.drawio` |
| Thành phần tùy chọn | Không có union type, không có quan hệ bậc ba | Không bắt buộc, nhưng nên thêm nếu nghiệp vụ Udemy sinh ra tự nhiên, để có biên an toàn |

## Bài mẫu so với Shopee thật

Bài mẫu không clone đủ Shopee: họ bỏ nhiều tính năng thấy rõ trên chính ảnh chụp của mình, không khai báo phạm vi ở đâu, mà vẫn được 9 điểm. Vậy thầy chấp nhận làm một tập con của hệ thống gốc.

| Loại | Tính năng | Bằng chứng trong bài mẫu | Trong thiết kế của họ |
| --- | --- | --- | --- |
| Thiếu | Flash Sale có đồng hồ đếm ngược | Hình 3, Hình 5 | Không có |
| Thiếu | Trả hàng miễn phí 15 ngày | Hình 3 | Không có trả hàng, hoàn tiền |
| Thiếu | Lượt thích, mục "Đã thích" | Hình 3, Hình 5 | Không có |
| Thiếu | Đánh giá kèm nhiều ảnh, video, lọc theo số sao | Hình 4 | Review chỉ có một Image_url, và chỉ có trên EERD |
| Thiếu | Lời nhắn cho người bán, quà tặng kèm, bảo hiểm thiết bị | Hình 6 | Không có |
| Thiếu | Lịch sử trạng thái đơn hàng và các mốc vận chuyển có giờ | Hình 8 | Chỉ một Order_status, một Shipping_status và hai mốc ngày |
| Thiếu | Chat với người bán | Nút Chat ở Hình 2, Hình 6 | Không có |
| Thiếu | Quản trị viên, trả góp | Chính mục 2.1 của họ có nhắc | Không có |
| Tùy biến | Thuộc tính nội bộ không hiển thị trên Shopee: trạng thái giỏ hàng, phí ship ước tính trong giỏ, cờ xác minh khách, tổng chi tiêu | Không có trên ảnh | Hợp lý, không mâu thuẫn với Shopee |
| Khác | Vận chuyển gắn với từng món hàng | Hình 8 cho thấy một mã vận đơn chung cho cả đơn | Mâu thuẫn với bằng chứng của chính họ |

Quy tắc cho nhóm: thiếu tính năng thì được, nhưng tính năng nào có trong ảnh ở 1.1 mà không làm thì ghi một câu "out of scope" trong 1.2.1. Tùy biến thì được nếu có lý do và được mô tả trong 1.2. Riêng loại "khác", tức mâu thuẫn với chính bằng chứng của mình, thì phải tránh hẳn.

## Lỗi ở phần phân tích yêu cầu

Lỗi nặng nhất nằm ở mục ràng buộc ngữ nghĩa: trong 17 ràng buộc chỉ có 8 cái đúng loại và viết trọn vẹn, thấp hơn mức tối thiểu 10 của nhóm 5 người. Mục này chiếm 1 điểm, nên đây là ứng viên số một cho chỗ mất điểm.

| Lỗi | Bằng chứng trong bài mẫu | Mức | Nhóm mình làm gì |
| --- | --- | --- | --- |
| Không có phần người dùng và chức năng | Mục 2.2 mở đầu bằng thực thể Account, không có đoạn nào nói ai dùng hệ thống và dùng để làm gì, dù rubric tách riêng mục này 0.5 điểm | Chắc chắn | Viết riêng mục 1.2.1 bằng văn xuôi, nêu đủ vai trò và chức năng chính của từng vai |
| Nhắc tới admin nhưng thiết kế không có | Mục 2.1 nói hệ thống có "platform administrator" nhưng không có thực thể hay vai trò admin nào | Chắc chắn | Mỗi vai nhắc tới ở 1.1 và 1.2.1 phải có chỗ đứng trên EERD, kể cả admin |
| Liệt kê khóa ngoại như thuộc tính | Address có Customer_Account_ID, Payment có Order_ID và PaymentMethod_ID, Category có Parent_category_ID | Chắc chắn | Ở mức khái niệm, liên kết giữa hai thực thể chỉ mô tả bằng mối quan hệ, không ghi cột ID của thực thể kia |
| Lớp con có khóa riêng | Văn bản ghi Customer_ID và Seller_ID, nhưng EERD không có và lược đồ lại dùng ACCOUNT_ID | Chắc chắn | Lớp con thừa kế khóa của lớp cha, không tự đặt khóa mới |
| Tên thuộc tính lệch giữa văn bản và EERD | Văn bản ghi Min_order_amount, EERD ghi Min_amount_required. Category có Is_active trong văn bản nhưng EERD không có. EERD có customer_rating và OrderItem_status nhưng văn bản không nhắc | Chắc chắn | Dùng script đối chiếu tự động tên thực thể và thuộc tính giữa 1.2.2 và file draw.io |
| Hai cách phân loại Discount chồng nhau | Chuyên biệt hóa theo phần trăm và số tiền, nhưng Discount_type lại mang giá trị Shop, Platform, Freeship | Có thể | Mỗi tiêu chí phân loại nói rõ nó ứng với chuyên biệt hóa hay với một thuộc tính |
| Mô tả nước đôi | "Stock_quantity is typically a derived attribute" | Có thể | Thuộc tính hoặc là dẫn xuất hoặc không, viết dứt khoát |
| Khảo sát chỉ một hệ thống | Chỉ Shopee, ảnh chụp không ghi ứng với thực thể nào | Có thể | Bản nháp 1.1 đã có Udemy, Coursera, freeCodeCamp và bảng truy vết hình sang thực thể |

### Phân loại 17 ràng buộc của bài mẫu

| Nhóm | Số thứ tự trong bài | Vì sao không được tính |
| --- | --- | --- |
| Đúng loại, viết trọn vẹn (8) | 4, 5, 7, 8, 10, 11, 13, 14 | Được tính. Riêng 4 và 5 chỉ là ràng buộc miền giá trị, khá mỏng |
| EERD đã vẽ được (4) | 1, 2, 9, 17 | Phải có tài khoản mới đặt hàng và phải có shop mới đăng sản phẩm là tham gia toàn phần. Email duy nhất là khóa, EERD đã gạch chân. Mỗi địa chỉ thuộc một khách là tỉ số 1:N |
| Tham chiếu thuộc tính không tồn tại (1) | 16 | Nói tới số ShopeeCoins dùng trong đơn hàng, nhưng Order không có thuộc tính nào lưu con số này |
| Ràng buộc trên thuộc tính dẫn xuất (1) | 15 | Công thức Final_amount là định nghĩa của thuộc tính dẫn xuất. Công thức còn dùng Subtotal và số xu đã dùng, hai thứ Order không có |
| Không phải ràng buộc dữ liệu (2) | 3, 12 | Số 3 là phân quyền thao tác. Số 12 là một hành động (trừ tồn kho), không phải điều kiện dữ liệu phải thỏa |
| Viết mơ hồ (1) | 6 | "A voucher may require a minimum order value" chỉ mô tả một thuộc tính, không có điều kiện phải đúng |

Quy tắc cho mục 1.3 của nhóm: mỗi ràng buộc phải là điều EERD không vẽ được, viết dạng "phải" hoặc "không được", và chỉ gọi tên thuộc tính có thật trên EERD. Mỗi ràng buộc đánh mã C01, C02 và tiếp tục như vậy, để sang BTL2 truy được trigger nào cài ràng buộc nào. Nhắm ít nhất 12 ràng buộc hợp lệ để còn dư nếu thầy loại bớt.

## Lỗi ở sơ đồ EERD

EERD của bài mẫu đủ mọi thành phần bắt buộc và đúng ký hiệu ở phần lớn chỗ: khóa riêng phần của bốn thực thể yếu đều gạch chân nét đứt, quan hệ định danh là hình thoi đôi, có cả chuyên biệt hóa giao nhau lẫn rời nhau. Lỗi nằm ở một chỗ sai ký hiệu và hai chỗ nối lệch với văn bản.

| Lỗi | Bằng chứng trong bài mẫu | Mức | Nhóm mình làm gì |
| --- | --- | --- | --- |
| Quan hệ đệ quy thiếu tên vai trò | "Is parent category of" trên Category chỉ ghi 1 và N, không ghi nhánh nào là cha, nhánh nào là con. Tài liệu ôn tập của môn ghi rõ quan hệ đệ quy bắt buộc đặt tên vai trò cho mỗi lần tham gia | Chắc chắn | Ghi tên vai trò trên cả hai nhánh của mọi quan hệ đệ quy |
| Shipment nối sai thực thể | EERD nối Shipment với OrderItem theo tỉ số 1:1, trong khi văn bản và lược đồ đều gắn Shipment với Order qua Order_ID | Chắc chắn | Rà từng mối quan hệ: hai thực thể hai đầu phải trùng nhau ở cả văn bản, EERD và lược đồ |
| CartItem và OrderItem chỉ nối với ProductVariant | Theo EERD, sản phẩm không có biến thể không thể vào giỏ hay vào đơn. Văn bản và lược đồ lại có cả Product_ID lẫn Variant_ID | Chắc chắn | Mỗi tình huống nghiệp vụ mà văn bản cho phép phải đi được trên sơ đồ |
| Tám quan hệ cùng tên "Has" | Address, ShoppingCart, CartItem, OrderItem, Review, Shipment, Payment và Discount đều nối qua một hình thoi tên "Has" | Có thể | Mỗi quan hệ một động từ riêng nói đúng nghiệp vụ, không trùng tên, để lúc mapping và thuyết trình gọi được từng quan hệ |
| Văn bản nói có quan hệ nhưng sơ đồ không vẽ | Văn bản nói mỗi Review do đúng một Customer viết, nhưng EERD không có đường nối Review với Customer | Có thể | Nếu một liên kết suy ra được qua đường khác (Review qua OrderItem tới Order tới Customer) thì văn bản phải nói rõ là suy ra |
| Sơ đồ khó đọc khi in | Ảnh 2471 nhân 2901 pixel ép vào một trang A4, chữ nhỏ, nhiều đường dài cắt ngang như đường từ Shop vòng xuống Discount | Có thể | Xuất SVG hoặc PDF vector, xếp thực thể theo cụm nghiệp vụ để ít đường cắt nhau |

## Lỗi ở ánh xạ sang lược đồ quan hệ

Mục mapping của bài mẫu chỉ có một hình 21 bảng, không có dòng giải thích nào, và có ít nhất bốn lỗi sai so với các bước ánh xạ trong slide 3A. Mục này chiếm 2.5 điểm nên là ứng viên số hai cho chỗ mất điểm.

| Lỗi | Bằng chứng trong bài mẫu | Mức | Nhóm mình làm gì |
| --- | --- | --- | --- |
| Khóa chính của thực thể yếu sai | PRODUCT_IMAGE chỉ gạch chân PRODUCT_ID, không gạch IMAGE_ID. Như vậy mỗi sản phẩm chỉ có được một ảnh, trái với tỉ số 1:N trên EERD | Chắc chắn | Bước 2: khóa chính của bảng thực thể yếu luôn gồm khóa chủ sở hữu cộng khóa riêng phần |
| Thiếu bảng cho quan hệ N:M | Quan hệ Follows giữa Customer và Shop không có bảng nào. Đến BTL2 nhóm mới thêm CUSTOMER_FOLLOWS_SHOP vào DDL | Chắc chắn | Bước 5: mỗi quan hệ N:M sinh đúng một bảng |
| Thiếu khóa ngoại cho quan hệ 1:N | Quan hệ Belongs to giữa Order và Shop không sinh ra cột SHOP_ID trong ORDERS | Chắc chắn | Bước 4: mỗi quan hệ 1:N sinh một khóa ngoại ở phía N |
| Thuộc tính dẫn xuất xử lý không thống nhất | Bỏ Total_spent, Total_orders, Shop_rating, Total_sales nhưng giữ STOCK_QUANTITY của PRODUCT và SUBTOTAL của ORDER_ITEM, dù cả hai đều vẽ nét đứt trên EERD. Sang DDL lại thêm Total_spent và Total_orders vào CUSTOMER | Chắc chắn | Chốt một quy tắc chung cho thuộc tính dẫn xuất, ghi ra trong bài, và giữ đúng quy tắc đó tới BTL2 |
| Khóa ngoại trỏ vào một phần khóa ghép | VARIANT_ID trong CART_ITEM và ORDER_ITEM có mũi tên riêng trỏ về VARIANT_ID của PRODUCT_VARIANT, trong khi khóa chính của PRODUCT_VARIANT là cặp PRODUCT_ID và VARIANT_ID | Có thể | Khóa ngoại tham chiếu khóa ghép phải gồm đủ các cột và vẽ thành một mũi tên |
| Chuyên biệt hóa gộp một bảng nhưng không có cột phân loại | DISCOUNT gộp cả hai lớp con (kiểu 8C) nhưng DISCOUNT_TYPE lại mang ý nghĩa Shop, Platform, Freeship chứ không phải phần trăm hay số tiền | Có thể | Khi chọn phương án 8A, 8B, 8C hay 8D thì ghi rõ đã chọn cái nào và vì sao |
| Không biện luận bảng nào được tính | Mục 4 chỉ có một hình, không có chữ. Đề yêu cầu bảng sinh từ quan hệ 1:1 hay 1:N phải được biện luận mới được tính | Chắc chắn | Kèm hình lược đồ một bảng truy vết: mỗi thành phần EERD, bước ánh xạ đã dùng, bảng hoặc cột sinh ra, có được tính vào chỉ tiêu 15 bảng hay không |

## Lỗi kéo sang BTL2

Bài học lớn nhất ở BTL2 là lược đồ BTL1 của bài mẫu không cài được nguyên trạng: DDL có 25 bảng so với 21 bảng trong hình, và 5 trên 17 ràng buộc ngữ nghĩa không được cài ở đâu cả. Vì BTL2 của nhóm xây thẳng trên BTL1, các lỗi này phải chặn từ bây giờ.

| Lỗi | Bằng chứng trong bài mẫu | Mức | Bài học cho nhóm |
| --- | --- | --- | --- |
| Lược đồ BTL1 phải sửa khi cài | DDL thêm 5 bảng (CUSTOMER_FOLLOWS_SHOP, PRODUCT_CATEGORY, SHOP_VOUCHER, PERCENTAGE_DISCOUNT, AMOUNT_DISCOUNT), thêm cột Shop_ID và ShopeeCoins_used vào ORDERS, bỏ PRODUCT_TAGS, đổi Product với Category sang N:M | Chắc chắn | Lược đồ BTL1 phải đủ để cài. Nếu BTL2 cần sửa thì sửa ngược cả EERD và lược đồ |
| Khóa thay thế không duy nhất | Cart_ID bằng 1 cho mọi khách, mọi dòng của REVIEW, SHIPMENT và PAYMENT đều có ID bằng 1, nên phải ghép thêm cột vào khóa | Chắc chắn | Khóa thay thế phải duy nhất trên toàn bảng, không đánh số lại theo từng cha |
| Ràng buộc không được cài | Các ràng buộc 10, 11, 12, 13, 16 không có CHECK, trigger hay thủ tục nào. Các ràng buộc 6, 8, 14 chỉ được kiểm trong một hàm chỉ đọc | Chắc chắn | Mỗi mã C01 trở đi phải chỉ ra được cái CHECK, trigger hoặc thủ tục cài nó |
| Trigger kiểm sai điều kiện | Trigger review kiểm OrderItem_status thay vì trạng thái đơn. Ca thử với đơn đang Pending vẫn chèn được review | Chắc chắn | Mỗi trigger có cả ca chạy đúng lẫn ca bị chặn, chụp lại kết quả |
| Thuộc tính dẫn xuất không được duy trì | Không có code cập nhật Product_rating, Sold_quantity, Follower_count. Dữ liệu mẫu ghi Total_orders bằng 10 trong khi khách chỉ có 2 đơn | Chắc chắn | Thuộc tính dẫn xuất nào được giữ lại trong lược đồ thì phải có trigger duy trì |
| Cập nhật giả để kích trigger | "SET Total_amount = Total_amount" chỉ để ép tính lại. Số tiền giảm của voucher nhập tay, không tính từ voucher | Có thể | Tính giá trị dẫn xuất ngay trong trigger của bảng gây ra thay đổi |
| Dữ liệu mẫu bỏ qua khóa ngoại | Nạp với FOREIGN_KEY_CHECKS = 0, có review trỏ tới order item không tồn tại, khoảng 5 dòng mỗi bảng | Chắc chắn | Nạp dữ liệu khi khóa ngoại đang bật, đủ dòng để truy vấn thống kê có ý nghĩa |
| Báo lỗi bằng số âm | Hàm trả về -5, -6, -7, -8 thay vì SIGNAL. Hai hàm khai báo DETERMINISTIC dù đọc bảng và thời gian hiện tại | Có thể | Báo lỗi bằng SIGNAL kèm thông điệp rõ ràng |
| Ca thử không chạm tới nhánh cần thử | Ca thử dùng mã 'BEAUTY50' trong khi mã thật là 'BEAUTY50K', nên nhánh voucher số tiền cố định và voucher shop chưa lần nào chạy đúng | Chắc chắn | Mỗi nhánh logic có một ca thử cho thấy nó chạy đúng |
| Ứng dụng chỉ demo ca thành công | Không ảnh nào cho thấy lỗi bị chặn. Nút đặt hàng ghi "Tính năng đang phát triển" nên app không kích trigger nào. Thủ tục thống kê không được demo. Dữ liệu trong app khác dữ liệu mẫu của báo cáo | Chắc chắn | Mỗi thủ tục, trigger, hàm có ít nhất một màn hình demo, có cả ca lỗi |
| Kết luận nói quá | Kết luận nói có quản lý tồn kho và bảo mật nhưng không có code tương ứng, không nêu hạn chế | Có thể | Chỉ kết luận điều đã làm được, có đoạn hạn chế |
| Hình thức cẩu thả | Mã môn viết "C02014" bằng số 0. "Mục lục", "Bảng 1" bằng tiếng Việt trong bài tiếng Anh. Chân trang ghi "Assignment 2" cả ở phần BTL1. Nhiều chú thích hình sai nội dung | Chắc chắn | Đặt ngôn ngữ tài liệu là tiếng Anh, rà lại chân trang và từng chú thích trước khi xuất PDF |

## Checklist trước khi nộp

Mỗi dòng dưới đây chặn đúng một lỗi bài mẫu đã mắc. Người rà không được là người viết phần đó.

| # | Điều phải đúng | Mục |
| --- | --- | --- |
| 1 | Có đoạn riêng nói ai dùng hệ thống và dùng để làm gì. Mọi vai được nhắc tới, kể cả admin, đều có chỗ đứng trên EERD | 1.1, 1.2.1 |
| 2 | Mô tả thực thể không ghi khóa ngoại như thuộc tính, lớp con không có khóa riêng | 1.2.2 |
| 3 | Tên thực thể, thuộc tính và quan hệ khớp tuyệt đối giữa 1.2.2, EERD và lược đồ, đã chạy script đối chiếu | 1.2.2, EERD, mapping |
| 4 | Mỗi tình huống nghiệp vụ văn bản cho phép đều đi được trên sơ đồ, mỗi liên kết văn bản nhắc tới đều được vẽ hoặc ghi rõ là suy ra | 1.2.2, EERD |
| 5 | Mỗi quan hệ có tên động từ riêng, không trùng. Mỗi quan hệ đệ quy có tên vai trò ở cả hai nhánh | EERD |
| 6 | Mỗi ràng buộc ngữ nghĩa không vẽ được trên EERD, không dựa vào thuộc tính dẫn xuất, viết dạng phải hoặc không được, chỉ dùng thuộc tính có thật, có mã C01 trở đi, ít nhất 12 cái hợp lệ, và cài được bằng CHECK, trigger hoặc thủ tục | 1.3 |
| 7 | Bảng thực thể yếu có khóa chính ghép, mỗi N:M có một bảng, mỗi 1:N có một khóa ngoại, khóa ngoại tới khóa ghép gồm đủ cột | Mapping |
| 8 | Có một quy tắc chung cho thuộc tính dẫn xuất, ghi ra trong bài, và phương án ánh xạ chuyên biệt hóa đã chọn có lý do | Mapping |
| 9 | Có bảng truy vết mapping và biện luận đếm bảng, số bảng được tính từ 15 trở lên | Mapping |
| 10 | EERD và lược đồ xuất dạng vector, in A4 vẫn đọc được chữ | EERD, mapping |
| 11 | Lược đồ BTL1 dùng được nguyên cho BTL2, không phải thêm bảng hay cột về sau | Mapping |
| 12 | Mọi khóa thay thế duy nhất trên toàn bảng, không đánh số lại theo từng bản ghi cha | Mapping |
| 13 | Tài liệu toàn tiếng Anh kể cả nhãn mục lục và bảng, chân trang đúng tên bài, số trang đúng, mỗi chú thích đúng với hình | Toàn bài |
