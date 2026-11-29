# Tài liệu tham khảo (TV3: XOR2, XORTAP8, CFSR)

Danh sách theo chuẩn APA (bản 7), xếp theo tên tác giả. Chỉ gồm sách và bài báo. File PDF không đưa vào repo
vì thuộc bản quyền của tác giả và nhà xuất bản; bài báo arXiv tải miễn phí theo đường dẫn DOI, sách mượn ở thư viện.

Chang, Z., Ezerman, M. F., Ling, S., & Wang, H. (2016). *On binary de Bruijn sequences from LFSRs with arbitrary
characteristic polynomials* [Preprint]. arXiv. https://doi.org/10.48550/arXiv.1611.10088

Li, N., & Dubrova, E. (2013). *Embedding of deterministic test data for in-field testing* [Preprint]. arXiv.
https://doi.org/10.48550/arXiv.1302.6454

Nobach, H. (2024). *Pseudo-random generators using linear feedback shift registers with output extraction* [Preprint].
arXiv. https://doi.org/10.48550/arXiv.2404.12011

Weste, N. H. E., & Harris, D. M. (2011). *CMOS VLSI design: A circuits and systems perspective* (4th ed.).
Addison-Wesley.

Zhu, Y., Chang, Z., Ezerman, M. F., & Wang, Q. (2020). *An efficiently generated family of binary de Bruijn sequences*
[Preprint]. arXiv. https://doi.org/10.48550/arXiv.2003.09095

## Đoạn lấy từ mỗi tài liệu và lý do

### Weste và Harris (2011)

| Vị trí | Nội dung lấy | Vì sao lấy, dùng ở đâu trong TV3 |
|---|---|---|
| Mục 15.6, Hình 15.19b, tr. 685 | LFSR n bit thành CFSR bằng cổng NOR n - 1 ngõ vào nối mọi bit trừ bit cuối; từ 0...01 sang 0...00, từ 0...00 sang 10...0, các trạng thái khác giữ nguyên. | Đây là sơ đồ gốc của đề bài. Khối ZERO7 (NOR của Q0 đến Q6) và XOR cuối trong CFSR_FB làm đúng việc này, nên vòng kín đi qua đủ 256 trạng thái (`docs/huong_dan/CFSR_LOOP.md`). |
| Mục 11.5.4, tr. 466 | LFSR n bit có đa thức đặc trưng chọn đúng đi qua 2^n - 1 trạng thái rồi lặp lại. | Giải thích vì sao LFSR 8 bit thuần chỉ có 255 trạng thái và thiếu 00000000, là lý do cần CFSR. |
| Mục 9.2.5, tr. 349-350 | Mạch nhiều XOR làm gọn được bằng cổng truyền, nhưng với logic chung CMOS tĩnh thường tốt hơn về tốc độ, công suất, diện tích. | Cơ sở để so sánh XOR2_X1 (CMOS 12T) với XOR2_TG (8T) và XOR2_TG6 (6T), và để chỉ dùng XOR 6T ở tầng đầu của XORTAP8. |
| Mục 2.5, tr. 87 | Transistor truyền bị sụt một ngưỡng khi truyền mức không thuận (nMOS truyền mức 1, pMOS truyền mức 0). | Giải thích vì sao XOR cổng truyền không phục hồi mức logic về ray, nên tầng cuối giữ XOR CMOS (`docs/KET_QUA_TV3.md` mục 15.2). |
| Mục 4.3, Ví dụ 4.4, Hình 4.14, tr. 151 | Định nghĩa trễ cổng đảo tải bốn (FO4). | Tải FO4 dùng trong testbench `tb_XOR2_*_cmp`. |
| Mục 5.2, Phương trình 5.10, tr. 185 | Công suất chuyển mạch P = α·C·VDD²·f, α là hệ số hoạt động. | Công thức năng lượng mỗi phép tính E = P/f dùng trong `docs/HUONG_DAN_TEST.md`. |

### Nobach (2024)

| Vị trí | Nội dung lấy | Vì sao lấy, dùng ở đâu trong TV3 |
|---|---|---|
| Mục 4, Hình 3 | LFSR mở rộng (eLFSR): thêm một cổng XOR và một cổng NAND n - 1 ngõ vào thì chu kỳ thành 2^n; trạng thái toàn 0 chèn giữa trạng thái chỉ có flip-flop cuối bằng 1 và trạng thái chỉ có flip-flop đầu bằng 1. | Một cách mạch khác cho cùng ý CFSR, xác nhận thứ tự trạng thái mà testbench vòng kín kiểm (00000001 sang 00000000 sang 10000000). Bản NAND tương ứng với ZERO7 dùng NOR3, NAND2, NOR2 thay cho NOR 7 ngõ vào. |

### Chang, Ezerman, Ling và Wang (2016)

| Vị trí | Nội dung lấy | Vì sao lấy, dùng ở đâu trong TV3 |
|---|---|---|
| Mục I | Dãy de Bruijn bậc n có chu kỳ 2^n và mỗi bộ n bit xuất hiện đúng một lần trong một chu kỳ. | Dãy ra của CFSR 8 bit là dãy de Bruijn bậc 8: 256 trạng thái, mỗi trạng thái đúng một lần. Đây là tiêu chí kiểm của `tb_CFSR_loop` (258/258). |
| Mục III | Với đa thức nguyên thủy, tập dãy của LFSR chỉ gồm chu trình toàn 0 và một dãy m (dãy dài cực đại). | Giải thích về mặt toán vì sao LFSR thuần tách rời trạng thái 0 khỏi các trạng thái còn lại. |

### Zhu, Chang, Ezerman và Wang (2020)

| Vị trí | Nội dung lấy | Vì sao lấy, dùng ở đâu trong TV3 |
|---|---|---|
| Mục 2 | Phương pháp nối chu trình: hai trạng thái liên hợp ở hai chu trình khác nhau, đổi trạng thái kế tiếp của chúng thì hai chu trình nối thành một. | CFSR chính là phép nối chu trình toàn 0 với chu trình dãy m tại cặp liên hợp 00000001 và 00000000. Đây là lý do toán học để chỉ cần đảo FB đúng ở hai trạng thái đó. |

### Li và Dubrova (2013)

| Vị trí | Nội dung lấy | Vì sao lấy, dùng ở đâu trong TV3 |
|---|---|---|
| Mục I | BIST dùng mẫu giả ngẫu nhiên từ LFSR; độ phủ lỗi chỉ bằng mẫu giả ngẫu nhiên có thể chỉ khoảng 65 %. | Bối cảnh của đề tài 8-bit TSPC-LFSR BIST: vì sao bộ tạo mẫu cần đi qua đủ trạng thái, kể cả 00000000. |
| Mục I | Hàm hồi tiếp có độ sâu logic nhỏ hơn thì trễ lan truyền nhỏ hơn. | Cùng hướng với việc rút gọn mạng hồi tiếp từ CFSR_FB xuống CFSR_FB_OPT để giảm trễ. |
