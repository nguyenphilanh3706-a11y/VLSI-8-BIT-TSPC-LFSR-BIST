# Chương 3 (phần TV3): Mạng hồi tiếp đa thức, cổng XOR và cơ chế chống kẹt trạng thái 0

Phần này trình bày mạng hồi tiếp tuyến tính của bộ LFSR 8 bit, ba cấu trúc cổng XOR2 được thiết kế và so sánh,
mạch chống kẹt trạng thái toàn 0 (CFSR) cùng layout và kết quả kiểm tra DRC/LVS trên công nghệ gpdk090
(VDD = 1,2 V, L = 0,1 µm). Số liệu mô phỏng lấy từ Spectre ở 27 °C với ba góc công nghệ NN, SS, FF.

## 3.x.1 Mạng hồi tiếp đa thức

Bộ LFSR 8 bit dùng đa thức nguyên thủy P(x) = 1 + x + x⁶ + x⁷ + x⁸ [1, Mục 11.5.4]. Với thanh ghi dịch Q0 → Q7,
giá trị hồi tiếp về ngõ vào D0 là

  FB = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7.

Vì P(x) nguyên thủy, chuỗi trạng thái có chu kỳ cực đại 2⁸ − 1 = 255 và đi qua mọi trạng thái khác 00000000.
Mô hình chuẩn của LFSR xác nhận 255 trạng thái khác nhau; bảng giá trị mong đợi của các testbench
được sinh từ cùng công thức này.

Bốn tín hiệu được XOR theo cây hai tầng (khối XORTAP8): tầng 1 gồm XOR(Q0, Q5) và XOR(Q6, Q7), tầng 2 XOR hai kết quả.
Cây hai tầng có độ trễ bằng hai cổng XOR thay vì ba cổng nếu nối tiếp.

## 3.x.2 Cổng XOR2

Ba cấu trúc được thiết kế (Bảng 3.1). Kích thước nhỏ nhất: nMOS 0,12 µm, pMOS 0,24 µm; nhánh nối tiếp được nhân đôi
bề rộng để giữ dòng kéo tương đương inverter chuẩn.

Bảng 3.1. Ba cấu trúc cổng XOR2

| Cell | Cấu trúc | Số transistor | Tổng W | Diện tích layout |
|---|---|---|---|---|
| XOR2_X1 | CMOS tĩnh: 2 inverter + cổng phức Y = !(A·B + Ā·B̄) | 12 | 3,60 µm | 13,41 µm² |
| XOR2_TG | 2 inverter + 2 cổng truyền (A = 0 cho B qua, A = 1 cho B̄ qua) | 8 | 2,16 µm | 8,94 µm² |
| XOR2_TG6 | 1 inverter + 1 cổng truyền + cặp đảo B lấy nguồn từ A/Ā | 6 | 1,44 µm | 7,45 µm² |

Ở XOR2_TG6, khi A = 0 cổng truyền (nMOS cổng Ā, pMOS cổng A) đưa B ra Y; khi A = 1 cặp MP1/MN1 hoạt động như
inverter cấp nguồn bởi A và Ā, cho Y = B̄. Cặp này được làm rộng gấp đôi (0,24/0,48 µm) để kéo Y nhanh; quét 8 bộ kích
thước cho thấy làm rộng hơn nữa (0,36/0,72 µm) không giảm trễ mà tăng năng lượng.

Bảng 3.2 so sánh ba cổng khi ngõ vào đi qua 2 inverter đệm (giống ngõ ra flip-flop), ngõ ra tải 4 inverter (FO4),
duyệt cả 9 cạnh chuyển của hai ngõ vào. Số "sau layout" dùng netlist trích ký sinh R và C bằng Assura RCX.

Bảng 3.2. Trễ lớn nhất và năng lượng mỗi phép của cổng XOR2 (FO4)

| Cell | NN trước layout | NN sau layout | SS sau layout | FF sau layout | Năng lượng NN sau layout |
|---|---|---|---|---|---|
| XOR2_X1 | 81,9 ps | 100,1 ps | 139,9 ps | 78,9 ps | 0,0125 pJ |
| XOR2_TG | 75,1 ps | 91,6 ps | 127,2 ps | 72,8 ps | 0,0134 pJ |
| XOR2_TG6 | 72,3 ps | 90,8 ps | 127,7 ps | 70,9 ps | 0,0117 pJ |

Số đo bằng Virtuoso ADE L: trước layout từ schematic (diện tích, chu vi cực nguồn, máng tính theo W qua callback CDF của gpdk090),
sau layout từ view av_extracted (Assura RCX, R + C). Trễ sau layout lớn hơn trước layout 20 đến 25 % do thêm tụ và điện trở dây.

Để đánh giá trong bộ 8 bit, ngõ ra được tải 8 inverter (FO8), tương đương 8 ngõ vào D của thanh ghi (Bảng 3.3).

Bảng 3.3. Cổng XOR2 với tải 8 cổng, sau layout

| Cell | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|
| XOR2_X1 | 118,3 ps | 165,4 ps | 93,5 ps | 0,0213 pJ |
| XOR2_TG | 116,0 ps | 160,7 ps | 92,5 ps | 0,0253 pJ |
| XOR2_TG6 | 115,2 ps | 159,9 ps | 91,9 ps | 0,0241 pJ |

Nhận xét: sau layout ba cấu trúc có trễ gần bằng nhau ở tải 8 cổng (chênh dưới 4 ps ở NN, dưới 7 ps ở SS); ở tải FO4 hai cổng truyền nhanh hơn CMOS khoảng 9 %. XOR2_TG6 dùng ít hơn
50 % transistor và nhỏ hơn 44 % diện tích so với CMOS 12T. XOR2_X1 tốn ít năng lượng nhất khi tải lớn và luôn phục hồi
mức logic về ray. Hai cổng cổng truyền không phục hồi mức về ray; đo bằng ADE L, bản ba XOR 6T nối tiếp (XORTAP8_6T) có trễ
116,9 ps so với 120,0 ps của XORTAP8 ở NN, tức không chậm hơn ở mức khối. Để giữ mức logic đủ ray cho XOR cuối, XORTAP8 dùng XOR2_TG6 ở tầng 1 (ngõ vào lấy từ flip-flop) và XOR2_X1 ở tầng 2.

Bảng 3.4. Mạng hồi tiếp XORTAP8 (16 tổ hợp, sau layout)

| Khối | Transistor | Diện tích cell | Trễ NN | Trễ SS | Năng lượng NN |
|---|---|---|---|---|---|
| XORTAP8_CMOS (3 XOR CMOS) | 36 | 40,2 µm² | 174,8 ps | 247,1 ps | 0,0213 pJ |
| XORTAP8 (2 XOR 6T + 1 XOR CMOS) | 24 | 28,3 µm² | 171,4 ps | 244,1 ps | 0,0186 pJ |

## 3.x.3 Cơ chế chống kẹt trạng thái 0 (CFSR)

LFSR thuần không bao giờ đi vào trạng thái 00000000; nếu vì nhiễu hoặc khởi tạo sai mà rơi vào trạng thái này,
FB = 0 và thanh ghi kẹt mãi. Theo Hình 15.19b (Weste & Harris, 2011), hồi tiếp được bổ sung một nhánh NOR của các bit Q0…Q6:

  FB = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7 ⊕ NOR(Q0, Q1, …, Q6).

Khi Q0…Q6 đều bằng 0, nhánh NOR bằng 1 và đảo giá trị hồi tiếp, chèn trạng thái 00000000 vào chuỗi. Bộ đếm trở thành
thanh ghi hồi tiếp đầy đủ với 2⁸ = 256 trạng thái và tự thoát khỏi trạng thái toàn 0. Mô hình chuẩn xác nhận 256 trạng thái.

NOR 7 ngõ vào trực tiếp cần 7 pMOS nối tiếp, rất chậm. Khối ZERO7 thực hiện cùng hàm bằng cây
Z = NOR(NAND(NOR3(Q0,Q1,Q2), NOR3(Q3,Q4,Q5)), Q6), chỉ 20 transistor, tối đa 3 pMOS nối tiếp. Khối V2 (CFSR_FB) gồm
XORTAP8 + ZERO7 + một XOR2_X1 cuối. Bản đối chứng V1 (CFSR_FB_CMOS) dùng XOR CMOS và cây NOR2/NAND2/INV.

Bảng 3.5. Khối hồi tiếp đầy đủ CFSR (256 tổ hợp ngõ vào, sau layout)

| Khối | Transistor | Diện tích cell | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|
| V1 (CFSR_FB_CMOS) | 74 | 83,5 µm² | 259,5 ps | 367,8 ps | 202,1 ps | 0,0367 pJ |
| V2 (CFSR_FB) | 56 | 62,6 µm² | 251,9 ps | 356,6 ps | 196,7 ps | 0,0334 pJ |

V2 (CFSR_FB) đúng cả 256/256 tổ hợp ở ba góc công nghệ, giảm 24 % transistor, 25 % diện tích, 9 % năng lượng và nhanh hơn
3 % so với bản CMOS. Trễ 356,6 ps ở SS là phần tổ hợp giữa hai flip-flop của bộ LFSR.

## 3.x.4 Layout và kiểm tra DRC/LVS

Cell lá dùng chung một khuôn: cao 2,76 µm, bước cột 0,27 µm, hàng nMOS tâm y = 0,64 µm, hàng pMOS tâm y = 2,00 µm,
ray GND và VDD bằng Metal1 ở hai biên để các cell xếp liền hàng dùng chung ray (Hình 3.1, Hình 3.2). MOS nối tiếp dùng
chung vùng khuếch tán; dây nội bộ chạy Metal1 dọc theo cột và Metal2 theo hàng. Các khối ghép được đặt và đi dây tự động
bằng Encounter từ các cell lá, có vòng nguồn Metal2/Metal3 (Hình 3.3). Kết quả kiểm tra bằng Assura 4.1 với bộ luật
gpdk090 cho ở Bảng 3.6.

Bảng 3.6. Kết quả layout

| Cell / khối | Kích thước | Diện tích | DRC | LVS |
|---|---|---|---|---|
| INV_X1 | 1,08 × 2,76 µm | 2,98 µm² | 0 lỗi | Match |
| NAND2_X1 | 1,62 × 2,76 µm | 4,47 µm² | 0 lỗi | Match |
| NOR2_X1 | 1,62 × 2,76 µm | 4,47 µm² | 0 lỗi | Match |
| NOR3_X1 | 2,16 × 2,76 µm | 5,96 µm² | 0 lỗi | Match |
| XOR2_X1 | 4,86 × 2,76 µm | 13,41 µm² | 0 lỗi | Match |
| XOR2_TG | 3,24 × 2,76 µm | 8,94 µm² | 0 lỗi | Match |
| XOR2_TG6 | 2,70 × 2,76 µm | 7,45 µm² | 0 lỗi | Match |
| XORTAP8 | 14,74 × 11,71 µm (cả vòng nguồn) | 28,3 µm² cell | 0 lỗi | Match |
| ZERO7 | 12,49 × 11,71 µm | 20,9 µm² cell | 0 lỗi | Match |
| V2 (CFSR_FB) | 18,79 × 14,47 µm | 62,6 µm² cell | 0 lỗi | Match |

![Hình 3.1](../layout/hinh/XOR2_TG6.png)
Hình 3.1. Layout XOR2_TG6 (6 transistor).

![Hình 3.2](../layout/hinh/XOR2_X1.png)
Hình 3.2. Layout XOR2_X1 (CMOS 12 transistor).

![Hình 3.3](../layout/hinh/CFSR_FB.png)
Hình 3.3. Layout khối V2 (CFSR_FB) sau đặt và đi dây.

## 3.x.5 Tối ưu khối hồi tiếp (V5 (CFSR_FB_OPT))

Hàm hồi tiếp được rút gọn thêm dựa trên quan hệ giữa các số hạng. Khi Z = NOR(Q0, …, Q6) = 1 thì Q0 = Q5 = Q6 = 0,
do đó (Q0 ⊕ Q5) và Z không bao giờ cùng bằng 1 và phép ⊕ giữa chúng tương đương phép OR. Ngoài ra, khi Q0 ⊕ Q5 = 0 và
Q0 = 0 thì Q5 = 0, nên nhánh phát hiện 0 không cần xét Q5:

  FB = (Q6 ⊕ Q7) ⊕ W,  W = (Q0 ⊕ Q5) + NOR3(Q0, Q1, Q2) · NOR3(Q3, Q4, Q6).

Giá trị !W được tạo bằng một cổng AOI21 (6 transistor), thay cho NAND2, NOR2 và một XOR CMOS của V2 (CFSR_FB). Tầng cuối
dùng XNOR2 CMOS để phục hồi mức logic khi lái ngõ D: FB = XNOR(Q6 ⊕ Q7, !W). Mạch còn 42 transistor và 3 tầng trên
đường dài nhất (V2 (CFSR_FB): 56 transistor, 4 tầng); mô hình chuẩn và mô phỏng ở ba góc công nghệ đều cho 256/256 tổ hợp đúng.
Năm phương án thu nhỏ hoặc tăng kích thước AOI21, NOR3, XNOR2 đều chậm hơn từ 1 đến 6 % mà năng lượng gần như không đổi (đo bằng netlist trước đây), nên
khối giữ kích thước của các cell gốc.

Về layout, cell XOR2_X1 được sắp lại thứ tự transistor để chỉ còn một chỗ đứt vùng khuếch tán: bề rộng giảm từ 17 xuống
15 cột (4,86 → 4,32 µm, 11 %) mà trễ và năng lượng sau layout không đổi (Hình 3.4). Khối V5 (CFSR_FB_OPT) được đặt và đi dây
với mật độ lõi 0,9 và vòng nguồn Metal2/Metal3 rộng 0,3 µm (Hình 3.5); với cấu hình này V2 (CFSR_FB) chiếm 123,8 µm², còn
V5 (CFSR_FB_OPT) chiếm 99,2 µm². Bảng 3.7 và Bảng 3.8 tổng hợp kết quả.

Bảng 3.7. Layout các cell và khối của bản tối ưu

| Cell / khối | Transistor | Kích thước | Diện tích | DRC | LVS |
|---|---|---|---|---|---|
| AOI21_X1 | 6 | 2,16 × 2,76 µm | 5,96 µm² | 0 lỗi | Match |
| XNOR2_X1 | 12 | 4,32 × 2,76 µm | 11,92 µm² | 0 lỗi | Match |
| XOR2_X1 (bản nén) | 12 | 4,32 × 2,76 µm | 11,92 µm² | 0 lỗi | Match |
| V5 (CFSR_FB_OPT) | 42 | 11,85 × 8,37 µm (cả vòng nguồn) | 44,7 µm² cell | 0 lỗi | Match |

Bảng 3.8. So sánh các khối hồi tiếp đầy đủ (256 tổ hợp, sau layout)

| Khối | Transistor | Diện tích cell | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|
| V1 (CFSR_FB_CMOS) | 74 | 83,5 µm² | 259,5 ps | 367,8 ps | 202,1 ps | 0,0367 pJ |
| V2 (CFSR_FB) | 56 | 62,6 µm² | 251,9 ps | 356,6 ps | 196,7 ps | 0,0334 pJ |
| V5 (CFSR_FB_OPT) | 42 | 44,7 µm² | 220,6 ps | 316,2 ps | 169,9 ps | 0,0292 pJ |
| V3 (CFSR_FB_6T3) | 50 | 56,6 µm² | 261,7 ps | 371,1 ps | 203,9 ps | 0,0321 pJ |
| V4 (CFSR_FB_6T4) | 44 | 50,7 µm² | 291,7 ps | 416,0 ps | 227,0 ps | 0,0391 pJ |

So với V2 (CFSR_FB), V5 (CFSR_FB_OPT) giảm 25 % transistor, 29 % diện tích cell, 11 % trễ ở góc SS và 13 % năng lượng; tích
diện tích × trễ × năng lượng giảm 45 % (so với bản CMOS: 64 %). Hai phương án dùng nhiều XOR 6T đặt và đi dây cùng cấu hình với V2 (CFSR_FB) (mật độ lõi 0,6, DRC 0 lỗi, LVS Match, khung 17,59 × 14,47 µm và 16,39 × 14,47 µm). Sau layout V3 (CFSR_FB_6T3) chậm hơn V2 (CFSR_FB) 4 % và ít hơn 4 % năng lượng; V4 (CFSR_FB_6T4) chậm hơn 16 % và tốn thêm 17 % năng lượng.

Bảng 3.8b. Năm phương án khối hồi tiếp, gồm hai phương án dùng nhiều XOR 6T (256 tổ hợp, trước layout, ADE L)

| Khối | Transistor | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|
| V1 (CFSR_FB_CMOS) | 74 | 182,3 ps | 256,2 ps | 143,5 ps | 0,0271 pJ |
| V2 (CFSR_FB) | 56 | 174,2 ps | 244,1 ps | 138,4 ps | 0,0247 pJ |
| V3 (CFSR_FB_6T3) (XOR 6T ở XORTAP8) | 50 | 175,8 ps | 247,4 ps | 138,2 ps | 0,0235 pJ |
| V4 (CFSR_FB_6T4) (cả 4 XOR là 6T) | 44 | 192,2 ps | 274,7 ps | 150,0 ps | 0,0274 pJ |
| V5 (CFSR_FB_OPT) | 42 | 160,8 ps | 228,8 ps | 124,6 ps | 0,0223 pJ |

Nhận xét: thay thêm XOR 6T không cải thiện khối. V3 (CFSR_FB_6T3) bớt 6 transistor, có trễ ngang V2 (CFSR_FB) (+1 %) và ít hơn 5 % năng lượng; V4 (CFSR_FB_6T4) bớt 12 transistor nhưng chậm hơn 10 % và tốn thêm 11 % năng lượng vì XOR cuối là cổng truyền lái tải ngõ ra. Cả hai đều kém V5 (CFSR_FB_OPT) (42 transistor, nhanh hơn V2 (CFSR_FB) 8 %, ít hơn 10 % năng lượng), nên được giữ làm đối chứng.

![Hình 3.4](../layout/hinh/XOR2_X1_OPT.png)
Hình 3.4. Layout XOR2_X1 bản nén 15 cột (so với 17 cột ở Hình 3.2).

![Hình 3.5](../layout/hinh/CFSR_FB_OPT.png)
Hình 3.5. Layout khối V5 (CFSR_FB_OPT) sau đặt và đi dây.

Bản V6 (CFSR_FB_OPT2) (38 transistor) tối ưu tiếp V5 (CFSR_FB_OPT) ở mức schematic rồi mới làm layout. Tầng XNOR CMOS 12T ở ngõ
ra được thay bằng XNOR cổng truyền 8T (XNOR2_TG), trong đó x2 = Q6 ⊕ Q7 đến sớm làm tín hiệu chọn, còn ngõ ra AOI21 đến
muộn chỉ đi qua một cổng truyền; AOI21 và hai NOR3 dùng pMOS 0,36 µm. Kích thước được chọn bằng quét từng cổng ở NN và
SS theo tích năng lượng × trễ (Bảng 3.8c, Hình 3.5b).

Bảng 3.8c. V6 (CFSR_FB_OPT2) so với V5 (CFSR_FB_OPT) (256 tổ hợp, ADE L, trước / sau layout)

| Khối | Transistor | Diện tích cell | Khung layout | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|---|
| V5 (CFSR_FB_OPT) | 42 | 44,7 µm² | 99,2 µm² | 160,8 / 220,6 ps | 228,8 / 316,2 ps | 124,6 / 169,9 ps | 0,0223 / 0,0292 pJ |
| V6 (CFSR_FB_OPT2) | 38 | 41,7 µm² | 94,2 µm² | 138,0 / 203,8 ps | 195,3 / 290,5 ps | 107,8 / 157,5 ps | 0,0208 / 0,0285 pJ |

Sau layout, V6 (CFSR_FB_OPT2) nhanh hơn V5 (CFSR_FB_OPT) 8 % ở góc SS, ít hơn 2 % năng lượng, ít hơn 4 transistor và nhỏ hơn
5 % diện tích khung; DRC 0 lỗi, LVS Match.

![Hình 3.5b](../layout/hinh/CFSR_FB_OPT2.png)
Hình 3.5b. Layout khối V6 (CFSR_FB_OPT2) sau đặt và đi dây.

Bản V7 (CFSR_FB_OPT3) (36 transistor) tối ưu tiếp theo tải thật của FB: trong thanh ghi của nhóm, FB chỉ nối vào ngõ D của
một flip-flop TSPC (tương đương khoảng 2 cổng đảo). x2 được tạo ở dạng đảo bằng XNOR 6T, tầng cuối là XOR 6T có cổng
đảo trong cỡ 2, hai cổng NOR3 dùng pMOS 0,30 µm; chiều dài kênh giữ 100 nm vì tăng L ở bất kỳ cổng nào đều làm chậm
khối mà không giảm năng lượng (Bảng 3.8d, Hình 3.5c).

Bảng 3.8d. V7 (CFSR_FB_OPT3) so với V6 (CFSR_FB_OPT2) ở tải thật (2 cổng đảo, 256 tổ hợp, ADE L, trước / sau layout)

| Khối | Transistor | Khung layout | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|
| V6 (CFSR_FB_OPT2) | 38 | 94,2 µm² | 125,1 / 192,3 ps | 176,1 / 274,5 ps | 97,8 / 148,5 ps | 0,0162 / 0,0232 pJ |
| V7 (CFSR_FB_OPT3) | 36 | 91,7 µm² | 119,1 / 177,6 ps | 170,8 / 256,5 ps | 93,7 / 138,3 ps | 0,0154 / 0,0217 pJ |

Sau layout, V7 (CFSR_FB_OPT3) nhanh hơn V6 (CFSR_FB_OPT2) 6,6 % ở góc SS và 7,6 % ở NN, ít hơn 6,5 % năng lượng; DRC 0 lỗi,
LVS Match.

![Hình 3.5c](../layout/hinh/CFSR_FB_OPT3.png)
Hình 3.5c. Layout khối V7 (CFSR_FB_OPT3) sau đặt và đi dây.

Sáu cell mới dùng trong V6 (CFSR_FB_OPT2) và V7 (CFSR_FB_OPT3) (NOR3_LP, AOI21_LP, XNOR2_TG, XNOR2_TG6, XOR2_TG6B, NOR3_LP30)
cũng được mô phỏng riêng trước và sau layout với tải FO4 (Bảng 3.8e). Cả sáu cell đúng 9/9 vector ở NN, SS và FF; trễ NN
sau layout tăng 7,8 % (NOR3_LP) đến 22,5 % (XOR2_TG6B), XOR2_TG6B vẫn là cell nhanh nhất (33,8 ps).

Bảng 3.8e. Sáu cell mới của V6 (CFSR_FB_OPT2) và V7 (CFSR_FB_OPT3) (tải FO4, ADE L, trước / sau layout)

| Cell | Trễ NN (ps) | Trễ SS (ps) | Trễ FF (ps) | Năng lượng NN (pJ) | Tăng trễ NN | Vector đúng |
|---|---|---|---|---|---|---|
| NOR3_LP | 46,1 / 49,7 | 65,2 / 70,4 | 36,3 / 39,0 | 0,0020 / 0,0021 | 7,8 % | 9/9 |
| AOI21_LP | 39,3 / 44,1 | 54,1 / 60,8 | 31,5 / 35,3 | 0,0030 / 0,0033 | 12,2 % | 9/9 |
| XNOR2_TG | 43,7 / 49,4 | 59,7 / 67,9 | 35,3 / 39,7 | 0,0054 / 0,0062 | 13,0 % | 9/9 |
| XNOR2_TG6 | 49,7 / 60,4 | 68,2 / 83,5 | 40,2 / 48,4 | 0,0046 / 0,0052 | 21,5 % | 9/9 |
| XOR2_TG6B | 27,6 / 33,8 | 38,2 / 46,9 | 21,9 / 26,6 | 0,0031 / 0,0036 | 22,5 % | 9/9 |
| NOR3_LP30 | 54,7 / 59,1 | 77,5 / 83,9 | 43,0 / 46,3 | 0,0021 / 0,0022 | 8,0 % | 9/9 |

## 3.x.6 Kiểm chứng chức năng và công suất

Sơ đồ nguyên lý của hai cổng XOR được so sánh và của khối hồi tiếp tối ưu được cho ở Hình 3.6, Hình 3.7 và Hình 3.8.
Dạng sóng ở Hình 3.9 cho thấy ngõ ra của ba cấu trúc XOR2 cùng đúng bảng chân trị khi tải 8 cổng. Bảng 3.9 tổng hợp
trễ và công suất sau layout.

Bảng 3.9. Trễ và công suất trung bình của cổng XOR2 sau layout

| Cổng | Tải | Trễ NN | Trễ SS | Trễ FF | Công suất NN | Công suất SS | Công suất FF |
|---|---|---|---|---|---|---|---|
| XOR2_X1 (CMOS 12T) | FO4 | 100,1 ps | 139,9 ps | 78,9 ps | 12,50 µW | 11,83 µW | 13,34 µW |
| XOR2_TG (8T) | FO4 | 91,6 ps | 127,2 ps | 72,8 ps | 13,35 µW | 12,47 µW | 14,42 µW |
| XOR2_TG6 (6T) | FO4 | 90,8 ps | 127,7 ps | 70,9 ps | 11,74 µW | 11,01 µW | 12,63 µW |
| XOR2_X1 (CMOS 12T) | 8 cổng | 118,3 ps | 165,4 ps | 93,5 ps | 21,25 µW | 19,89 µW | 22,86 µW |
| XOR2_TG (8T) | 8 cổng | 116,0 ps | 160,7 ps | 92,5 ps | 25,35 µW | 23,39 µW | 27,61 µW |
| XOR2_TG6 (6T) | 8 cổng | 115,2 ps | 159,9 ps | 91,9 ps | 24,08 µW | 22,35 µW | 26,04 µW |

Công suất là công suất trung bình lấy từ nguồn VDD của cả testbench (cổng, inverter đệm và tải) khi mỗi vector kéo dài
1 ns. Tính cả bộ đệm vì cổng truyền lấy một phần dòng từ ngõ vào.

![Hình 3.6](../anh/schematic/XOR2_X1.png)
Hình 3.6. Sơ đồ nguyên lý XOR2_X1 (CMOS 12 transistor).

![Hình 3.7](../anh/schematic/XOR2_TG6.png)
Hình 3.7. Sơ đồ nguyên lý XOR2_TG6 (cổng truyền 6 transistor).

![Hình 3.8](../anh/schematic/CFSR_FB_OPT.png)
Hình 3.8. Sơ đồ nguyên lý khối V5 (CFSR_FB_OPT).

![Hình 3.9](../anh/dang_song/XOR2_FO8.png)
Hình 3.9. Dạng sóng ba cổng XOR2 với tải 8 cổng.

Cơ chế chống kẹt được kiểm trong vòng kín: khối hồi tiếp sau layout nối với tám flip-flop mẫu lý tưởng, xung nhịp 1 GHz
(Bảng 3.10, Hình 3.10). Phép kiểm này xác nhận chức năng; tần số cực đại của hệ thống phụ thuộc flip-flop TSPC thực tế.

Bảng 3.10. Kết quả mô phỏng vòng kín

| Thanh ghi | Trạng thái đầu | Kết quả sau 258 chu kỳ 1 GHz (NN, SS, FF) |
|---|---|---|
| LFSR thuần (XORTAP8) | 00000000 | kẹt ở 00000000 |
| LFSR thuần (XORTAP8) | 00000001 | 255 trạng thái, không qua 00000000, lặp lại ở chu kỳ 255 |
| V1 (CFSR_FB_CMOS) | 00000000 | tự thoát, 256 trạng thái, về 00000000 ở chu kỳ 256 |
| V2 (CFSR_FB) | 00000000 | tự thoát, 256 trạng thái, về 00000000 ở chu kỳ 256 |
| V5 (CFSR_FB_OPT) | 00000000 | tự thoát, 256 trạng thái, về 00000000 ở chu kỳ 256 |

![Hình 3.10](../anh/dang_song/CFSR_loop.png)
Hình 3.10. V5 (CFSR_FB_OPT) tự thoát trạng thái toàn 0 (P0 đến P7); LFSR thuần vẫn ở mức 0 (L0, trục tính bằng µV).

Hình 3.11 và Hình 3.12 là stick diagram của hai cổng XOR2, rút ra từ layout. Hình 3.13 và Hình 3.14 là ảnh chụp layout
trong Virtuoso cùng kết quả Assura: số luật DRC vi phạm bằng 0 và LVS khớp với netlist xuất từ schematic.

![Hình 3.11](../anh/stick/XOR2_X1.png)
Hình 3.11. Stick diagram XOR2_X1.

![Hình 3.12](../anh/stick/XOR2_TG6.png)
Hình 3.12. Stick diagram XOR2_TG6.

![Hình 3.13](../anh/drc_lvs/XOR2_TG6.png)
Hình 3.13. Kết quả DRC và LVS của XOR2_TG6.

![Hình 3.14](../anh/drc_lvs/CFSR_FB_OPT.png)
Hình 3.14. Kết quả DRC và LVS của V5 (CFSR_FB_OPT).

Quan hệ vào/ra của ba cổng XOR2 được chứng minh như sau. Với XOR2_X1, mạng kéo xuống dẫn khi A·B + Ā·B̄ nên
Y = !(A·B + Ā·B̄) = A·B̄ + Ā·B = A ⊕ B; mạng kéo lên dẫn khi (A + B)·(Ā + B̄) = A ⊕ B, nên ở trạng thái tĩnh luôn có
đúng một mạng dẫn. Với XOR2_TG, A = 0 mở cổng truyền đưa B ra Y, A = 1 mở cổng truyền đưa B̄ ra Y, nên Y = Ā·B + A·B̄ = A ⊕ B;
mỗi nhánh có cả nMOS và pMOS nên Y đạt đủ 0 V và VDD. Với XOR2_TG6, A = 0 mở cổng truyền MN2/MP2 đưa B ra Y; A = 1 khóa
cổng truyền, cặp MP1/MN1 lấy nguồn từ A = 1 và Ā = 0 đảo B ra Y, nên cũng có Y = A ⊕ B. Bảng 3.11 cho thấy ở mọi tổ hợp,
Y của XOR2_TG6 đều nối với một nhánh truyền mức thuận nên đủ mức ở trạng thái tĩnh; tuy vậy ở 3 trong 4 tổ hợp, Y lấy
thẳng từ chân A hoặc B mà không qua tầng khuếch đại, nên XORTAP8 phục hồi mức bằng XOR2_X1 ở tầng 2 và V7 (CFSR_FB_OPT3) chỉ
cho tối đa 2 transistor truyền nối tiếp từ Q tới FB.

Bảng 3.11. Nhánh nối với Y của XOR2_TG6 ở trạng thái tĩnh

| A | B | Nhánh nối với Y | Y |
|---|---|---|---|
| 0 | 0 | Cổng truyền đưa B = 0 (MN2 kéo đủ); MP1 nối Y với A = 0 nhưng VSG = 0, không dẫn | 0 V |
| 0 | 1 | Cổng truyền đưa B = 1 (MP2 kéo đủ); MN1 nối Y với Ā = 1 nhưng VGS = 0, không dẫn | VDD |
| 1 | 0 | MP1 đưa A = 1: pMOS truyền mức 1, không sụt | VDD |
| 1 | 1 | MN1 đưa Ā = 0: nMOS truyền mức 0, không sụt | 0 V |

Hiện tượng sụt áp khi truyền mức không thuận (Weste & Harris, 2011, mục 2.5) được kiểm bằng Spectre (`tb/tb_tg_sut_ap.scs`:
nMOS 0,24/0,1 µm, pMOS 0,48/0,1 µm, tải INV_X1 + 2 fF, góc NN). Theo mô hình nghịch đảo mạnh, nMOS truyền 1 chỉ nạp Y tới
VDD − Vtn(VSB = VY), trong đó hiệu ứng thân làm Vtn = Vt0 + γ(√(2φF + VSB) − √(2φF)) tăng theo VY; pMOS truyền 0 chỉ xả Y
tới |Vtp|; cổng truyền luôn có một transistor dẫn mạnh nên đạt đúng ray. Nghiệm của C·dVY/dt = (k/2)(a − VY)² với
a = VDD − Vtn là VY(t) = a − a / (1 + k·a·t / 2C), chỉ tiệm cận a. Hình 3.15, Hình 3.16 và Bảng 3.12 là giá trị đọc ở
marker 1 ns của ViVA.

![Hình 3.15](../anh/tg_drop/tg_muc_ra.png)
Hình 3.15. Mức ra Y khi truyền qua nMOS, pMOS, cổng truyền và đường VDD − Vtn(t), |Vtp(t)|.

![Hình 3.16](../anh/tg_drop/tg_dong_tinh.png)
Hình 3.16. Dòng nguồn của INV_X1 tầng sau theo mức nhận được.

Bảng 3.12. Mức truyền qua transistor đơn và cổng truyền tại 1 ns (Spectre, NN)

| Trường hợp | VY tại 1 ns | Mức theo mô hình | Dòng nguồn INV tầng sau |
|---|---|---|---|
| nMOS truyền 1 | 0,957 V | VDD − Vtn = 0,889 V | 0,955 µA |
| pMOS truyền 0 | 0,308 V | \|Vtp\| = 0,372 V | 9,31 µA |
| Cổng truyền, truyền 1 | 1,200 V | VDD = 1,2 V | 0,026 µA |
| Cổng truyền, truyền 0 | 1,8 µV | 0 V | 0,059 µA |

Tại 1 ns, Y của transistor đơn nằm gần VDD − Vtn và |Vtp|, lệch 64 đến 68 mV vì dòng dưới ngưỡng vẫn nạp, xả tiếp rất
chậm; cổng truyền đạt đúng ray. Inverter tầng sau nhận mức sụt có dòng nguồn tĩnh 0,955 µA (mức 1 sụt) và 9,31 µA (mức 0 sụt),
còn khi nhận mức đủ chỉ dưới 0,1 µA. Đây là lý do mạng hồi tiếp không nối nhiều tầng truyền đơn liên tiếp.

## 3.x.7 Kết luận phần

Phần TV3 đã xây dựng thư viện cổng INV, NAND2, NOR2, NOR3, AOI21, XNOR2, ba cấu trúc XOR2 và khối hồi tiếp CFSR 8 bit
với đủ schematic, symbol, layout và view trích ký sinh; mọi cell và khối đạt DRC 0 lỗi, LVS khớp. So với bản dùng toàn
cổng CMOS, khối V2 (CFSR_FB) giảm 24 % transistor và 25 % diện tích, nhanh hơn 3 % và tốn ít hơn 9 % năng lượng. Bản tối ưu
V5 (CFSR_FB_OPT) rút gọn hàm hồi tiếp bằng quan hệ loại trừ giữa các số hạng, giảm tiếp 25 % transistor, 29 % diện tích cell,
12 % trễ và 13 % năng lượng so với V2 (CFSR_FB), đồng thời vẫn bảo đảm thanh ghi không kẹt ở trạng thái toàn 0. Bản V6 (CFSR_FB_OPT2) thay tầng XNOR CMOS ở ngõ ra bằng XNOR cổng truyền 8T, còn 38 transistor, nhanh hơn V5 (CFSR_FB_OPT) 8 % ở góc SS sau layout, ít hơn 2 % năng lượng và nhỏ hơn 5 % diện tích khung. Bản V7 (CFSR_FB_OPT3) (36 transistor) tối ưu theo tải thật nhanh thêm 6,6 % ở góc SS và ít hơn 6,5 % năng lượng sau layout. V7 (CFSR_FB_OPT3) là phiên bản tốt nhất: trong mọi phiên bản, nó có ít transistor nhất, diện tích cell và khung nhỏ nhất (40,2 µm², 91,7 µm²), trễ thấp nhất ở cả ba góc (sau layout, tải 4 cổng đảo: 193,8 ps NN, 277,1 ps SS, 151,6 ps FF) và năng lượng thấp nhất (0,0267 pJ); sáu cell mới của nó đều đúng chức năng sau layout.
Hướng tiếp theo: ghép V7 (CFSR_FB_OPT3) với flip-flop TSPC của TV2 thành TSPC_LFSR_8bit và đo trễ trên đường hồi tiếp thực tế.

## Tài liệu tham khảo

Chang, Z., Ezerman, M. F., Ling, S., & Wang, H. (2016). *On binary de Bruijn sequences from LFSRs with arbitrary characteristic polynomials* [Preprint]. arXiv. https://doi.org/10.48550/arXiv.1611.10088

Li, N., & Dubrova, E. (2013). *Embedding of deterministic test data for in-field testing* [Preprint]. arXiv. https://doi.org/10.48550/arXiv.1302.6454

Nobach, H. (2024). *Pseudo-random generators using linear feedback shift registers with output extraction* [Preprint]. arXiv. https://doi.org/10.48550/arXiv.2404.12011

Weste, N. H. E., & Harris, D. M. (2011). *CMOS VLSI design: A circuits and systems perspective* (4th ed.). Addison-Wesley.

Zhu, Y., Chang, Z., Ezerman, M. F., & Wang, Q. (2020). *An efficiently generated family of binary de Bruijn sequences* [Preprint]. arXiv. https://doi.org/10.48550/arXiv.2003.09095

Bảng dưới ghi đoạn lấy từ mỗi tài liệu và lý do lấy. Danh sách và giải thích chi tiết hơn ở docs/TAI_LIEU_THAM_KHAO.md.

| Tài liệu, vị trí | Nội dung lấy | Vì sao lấy |
|---|---|---|
| Weste & Harris (2011), mục 15.6, Hình 15.19b, tr. 685 | LFSR n bit thành CFSR bằng cổng NOR n - 1 ngõ vào nối mọi bit trừ bit cuối; 0...01 sang 0...00, 0...00 sang 10...0. | Sơ đồ gốc của đề bài; ZERO7 và XOR cuối của V2 (CFSR_FB) làm đúng việc này, vòng kín đi đủ 256 trạng thái. |
| Weste & Harris (2011), mục 11.5.4, tr. 466 | LFSR n bit đi qua 2^n - 1 trạng thái rồi lặp lại. | Giải thích vì sao LFSR 8 bit thuần thiếu trạng thái 00000000. |
| Weste & Harris (2011), mục 9.2.5, tr. 349-350 | Mạch nhiều XOR làm gọn được bằng cổng truyền; với logic chung, CMOS tĩnh thường tốt hơn. | Cơ sở so sánh XOR2_X1, XOR2_TG, XOR2_TG6 và chỉ dùng XOR 6T ở tầng đầu XORTAP8. |
| Weste & Harris (2011), mục 2.5, tr. 87 | Transistor truyền bị sụt một ngưỡng khi truyền mức không thuận. | Lý do XOR cổng truyền không phục hồi mức về ray, nên tầng cuối giữ XOR CMOS. |
| Weste & Harris (2011), mục 4.3, Hình 4.14, tr. 151; mục 5.2, Pt. 5.10, tr. 185 | Định nghĩa trễ FO4; công suất chuyển mạch P = α·C·VDD²·f. | Tải FO4 của testbench so sánh XOR; công thức năng lượng mỗi phép tính. |
| Nobach (2024), mục 4, Hình 3 | Thêm một XOR và một NAND n - 1 ngõ vào thì LFSR có chu kỳ 2^n; trạng thái toàn 0 chèn giữa trạng thái chỉ có bit cuối bằng 1 và trạng thái chỉ có bit đầu bằng 1. | Xác nhận thứ tự trạng thái mà testbench vòng kín kiểm; tương ứng ZERO7 ghép từ NOR3, NAND2, NOR2. |
| Chang và cộng sự (2016), mục I và III | Dãy de Bruijn bậc n có chu kỳ 2^n, mỗi bộ n bit xuất hiện đúng một lần; LFSR đa thức nguyên thủy chỉ có chu trình toàn 0 và một dãy m. | Dãy ra của CFSR 8 bit là dãy de Bruijn bậc 8, là tiêu chí kiểm của tb_CFSR_loop (258/258). |
| Zhu và cộng sự (2020), mục 2 | Đổi trạng thái kế tiếp của hai trạng thái liên hợp thì hai chu trình nối thành một. | CFSR nối chu trình toàn 0 với dãy m tại cặp 00000001 và 00000000; lý do chỉ cần đảo FB ở hai trạng thái đó. |
| Li & Dubrova (2013), mục I | Độ phủ lỗi chỉ bằng mẫu giả ngẫu nhiên có thể chỉ khoảng 65 %; hàm hồi tiếp nông hơn thì trễ nhỏ hơn. | Bối cảnh BIST của đề tài; cùng hướng với rút gọn V2 (CFSR_FB) thành V5 (CFSR_FB_OPT). |
