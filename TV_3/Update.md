# Cập nhật tuần 3 (11/12/2026): khối hồi tiếp CFSR, V8 (OPT4) đến V38 (OPT19)

## 1. Thay đổi so với tuần 2
- Thêm 31 netlist khối hồi tiếp mới trong `blocks/CFSR_FB_OPT4.scs` đến `blocks/CFSR_FB_OPT19.scs`. Mỗi file là một subckt, chân `Q0..Q7 Q0n..Q7n FB VDD GND`; bản có cell con thì kèm luôn cell con.
- Thêm 31 mạch thử `tb/tb_CFSR_FB_<bản>_1ns.scs`, mỗi file chạy độc lập bằng Spectre.
- Từ V12 (OPT7) trở đi, khối dùng cả ngõ Q và ngõ đảo QB của flip-flop TSPC_DFF_R (TV2). Cell của TV2 giữ nguyên, chỉ lấy chân QB có sẵn.
- Tên bản: `_goc` là bản trước khi chỉnh W, bản không hậu tố là bản đã chỉnh W và được chọn. Giữ mọi bản cũ để đối chiếu.
- Đã có layout 4 bản tốt nhất (mục 7). Chưa đưa năng lượng vào báo cáo.

## 2. Mạch thử
- Q0..Q7 đếm đủ 256 trạng thái, 1 ns mỗi trạng thái. Mỗi ngõ vào qua 2 INV_X1 đệm. Qn lấy tại nút giữa hai INV, giống chân QB của TSPC_DFF_R.
- FB tải 2 INV_X1 (ngõ D của một flip-flop). Khối chạy trên nguồn riêng VVDDD.
- tp đo tại 0,6 V, lấy sườn chậm nhất trên 256 trạng thái; tpd = (tpHL + tpLH)/2. "Cả đường" tính từ nguồn, qua 2 INV đệm, tới FB.
- Điều kiện chọn: đúng 256/256 trạng thái, lệch tpHL và tpLH không quá 5 % của tpd, rồi lấy cả đường nhỏ nhất.

## 3. Kết quả (Spectre, NN, trước layout, ps)
| Phiên bản | T | tpHL | tpLH | lệch | tpd | cả đường | đúng |
|---|---|---|---|---|---|---|---|
| V7 (CFSR_FB_OPT3) | 36 | 87,92 | 85,42 | 2,50 (2,9 %) | 86,67 | 117,40 | 256/256 |
| V8 (CFSR_FB_OPT4) | 38 | 90,49 | 90,75 | 0,25 (0,3 %) | 90,62 | 122,67 | 256/256 |
| V9 (CFSR_FB_OPT5) | 40 | 94,41 | 92,58 | 1,83 (2,0 %) | 93,50 | 126,42 | 256/256 |
| V10 (CFSR_FB_OPT6) | 35 | 91,78 | 93,44 | 1,66 (1,8 %) | 92,61 | 121,61 | 256/256 |
| V11 (CFSR_FB_OPT7_goc) | 33 | 72,13 | 78,00 | 5,87 (7,8 %) | 75,06 | 104,86 | 256/256 |
| V12 (CFSR_FB_OPT7) | 33 | 76,21 | 76,72 | 0,50 (0,7 %) | 76,47 | 106,27 | 256/256 |
| V13 (CFSR_FB_OPT8A) | 33 | 81,44 | 70,24 | 11,21 (14,8 %) | 75,84 | 103,06 | 256/256 |
| V14 (CFSR_FB_OPT8B) | 32 | 89,26 | 70,85 | 18,41 (23,0 %) | 80,06 | 107,17 | 256/256 |
| V15 (CFSR_FB_OPT8) | 33 | 72,48 | 72,86 | 0,38 (0,5 %) | 72,67 | 100,44 | 256/256 |
| V16 (CFSR_FB_OPT9A) | 33 | 77,30 | 88,17 | 10,87 (13,1 %) | 82,74 | 110,93 | 256/256 |
| V17 (CFSR_FB_OPT9B) | 34 | 76,88 | 89,51 | 12,62 (15,2 %) | 83,20 | 111,49 | 256/256 |
| V18 (CFSR_FB_OPT9C) | 33 | 78,48 | 94,05 | 15,57 (18,1 %) | 86,26 | 113,12 | 256/256 |
| V19 (CFSR_FB_OPT10A) | 34 | 67,05 | 64,06 | 2,99 (4,6 %) | 65,55 | 99,09 | 256/256 |
| V20 (CFSR_FB_OPT10B) | 33 | 72,71 | 63,22 | 9,50 (14,0 %) | 67,97 | 95,39 | 256/256 |
| V21 (CFSR_FB_OPT10) | 33 | 69,50 | 68,33 | 1,16 (1,7 %) | 68,92 | 96,34 | 256/256 |
| V22 (CFSR_FB_OPT11A) | 35 | 51,00 | 63,34 | 12,34 (21,6 %) | 57,17 | 88,42 | 256/256 |
| V23 (CFSR_FB_OPT11B) | 33 | 70,16 | 60,92 | 9,24 (14,1 %) | 65,54 | 95,86 | 256/256 |
| V24 (CFSR_FB_OPT11) | 35 | 58,57 | 59,75 | 1,18 (2,0 %) | 59,16 | 91,74 | 256/256 |
| V25 (CFSR_FB_OPT12A) | 35 | 61,12 | 74,76 | 13,64 (20,1 %) | 67,94 | 100,20 | 256/256 |
| V26 (CFSR_FB_OPT12B) | 34 | 78,81 | 76,23 | 2,58 (3,3 %) | 77,52 | 107,85 | 256/256 |
| V27 (CFSR_FB_OPT13_goc) | 35 | 55,08 | 53,70 | 1,38 (2,5 %) | 54,39 | 89,12 | 256/256 |
| V28 (CFSR_FB_OPT13) | 35 | 52,24 | 54,90 | 2,66 (5,0 %) | 53,57 | 87,50 | 256/256 |
| V29 (CFSR_FB_OPT14) | 40 | 93,69 | 99,46 | 5,76 (6,0 %) | 96,58 | 129,02 | 256/256 |
| V30 (CFSR_FB_OPT15_goc) | 35 | 55,74 | 59,71 | 3,97 (6,9 %) | 57,72 | 87,90 | 256/256 |
| V31 (CFSR_FB_OPT15) | 35 | 57,15 | 58,66 | 1,51 (2,6 %) | 57,91 | 88,09 | 256/256 |
| V32 (CFSR_FB_OPT16_goc) | 35 | 58,15 | 53,26 | 4,90 (8,8 %) | 55,70 | 86,31 | 256/256 |
| V33 (CFSR_FB_OPT16_k115) | 35 | 55,92 | 54,19 | 1,74 (3,2 %) | 55,06 | 85,66 | 256/256 |
| V34 (CFSR_FB_OPT16) | 35 | 53,83 | 55,11 | 1,28 (2,3 %) | 54,47 | 85,07 | 256/256 |
| V35 (CFSR_FB_OPT17) | 35 | 54,96 | 74,08 | 19,12 (29,6 %) | 64,52 | 103,81 | 256/256 |
| V36 (CFSR_FB_OPT18_goc) | 35 | 58,96 | 52,16 | 6,80 (12,2 %) | 55,56 | 86,77 | 256/256 |
| V37 (CFSR_FB_OPT18) | 35 | 54,95 | 53,60 | 1,36 (2,5 %) | 54,27 | 84,96 | 256/256 |
| V38 (CFSR_FB_OPT19) | 44 | 64,44 | 52,75 | 11,69 (19,9 %) | 58,60 | 93,03 | 256/256 |

## 4. Xếp hạng (cả đường, lệch ≤ 5 %)
1. V34 (CFSR_FB_OPT16): 85,07 ps, 35T. V37 (CFSR_FB_OPT18) (chỉnh W 5 transistor của V34 (OPT16)) đạt 84,96 ps, chỉ nhanh hơn 0,13 %, nên coi là ngang nhau.
2. V28 (CFSR_FB_OPT13): 87,50 ps, 35T.
3. V31 (CFSR_FB_OPT15): 88,09 ps, 35T.
4. V24 (CFSR_FB_OPT11): 91,74 ps, 35T.

So với V7 (OPT3) tuần 2 (117,40 ps ở cùng mạch thử 1 ns), V34 (OPT16) nhanh hơn 27,5 %.

## 5. Hàm logic của nhóm nhanh nhất
- FB = Q7 ⊕ U, với U = OAI21(m012, m346, t056n).
- t56 = Q5 ⊕ Q6 (XOR 4 transistor dùng cả Q và Qn); t056n = t56 ⊕ Q0n (XOR2_5T).
- m012 = NAND3(Q0n, Q1n, Q2n) = Q0 + Q1 + Q2; m346 = NAND3(Q3n, Q4n, Q6n) = Q3 + Q4 + Q6.
- V31 (OPT15), V34 (OPT16), V37 (OPT18) thay m012 bằng m125 = NAND3(Q5n, Q1n, Q2n) = Q1 + Q2 + Q5.
- Tầng cuối là XOR 6T không có cổng đảo trong (dùng Q7 và Q7n).
- Mọi bản đã kiểm đủ 256/256 tổ hợp bằng bảng chân trị và bằng mô phỏng.

## 6. Các bước đột phá
| Bước | Bản | T | Cả đường (ps) | Giảm | Ý tưởng |
|---|---|---|---|---|---|
| 0 | V1 (CFSR_FB_CMOS) | 74 | 168,99 | | Đối chứng CMOS, 4 tầng (mạch thử 2 ns) |
| 1 | V5 (CFSR_FB_OPT) | 42 | 149,66 | -11,4 % | Rút gọn công thức: t05 ⊕ Z = t05 + Z, bỏ Q5 khỏi nhánh phát hiện 0, gộp AOI21; còn 3 tầng |
| 2 | V6 (CFSR_FB_OPT2) | 38 | 123,04 | -17,8 % | Tầng cuối cổng truyền, tín hiệu muộn chỉ qua 1 cổng truyền |
| 3 | V7 (CFSR_FB_OPT3) | 36 | 118,87 | -3,4 % | XOR/XNOR 6T, W theo tải thật |
| 3 | V7 (CFSR_FB_OPT3) | 36 | 117,40 | | Đo lại ở mạch thử 1 ns, dùng Q và QB |
| 4 | V12 (CFSR_FB_OPT7) | 33 | 106,27 | -9,5 % | Dùng QB của flip-flop: NOR3 thành NAND3, gộp OAI21 |
| 5 | V15 (CFSR_FB_OPT8) | 33 | 100,44 | -5,5 % | XOR tầng đầu DPL 4T, chỉnh W |
| 6 | V21 (CFSR_FB_OPT10) | 33 | 96,34 | -4,1 % | Chỉnh W bất đối xứng trên cấu trúc V15 (OPT8) |
| 7 | V24 (CFSR_FB_OPT11) | 35 | 91,74 | -4,8 % | Tách lại hàm FB = Q7 ⊕ U, XOR2_5T chỉ cần Q0n |
| 8 | V28 (CFSR_FB_OPT13) | 35 | 87,50 | -4,6 % | Chỉnh W XOR2_5T và tầng cuối |
| 9 | V34 (CFSR_FB_OPT16) | 35 | 85,07 | -2,8 % | m125 thay m012, chỉnh W |

CMOS lên V7 (OPT3): giảm 29,7 %, transistor từ 74 còn 36. V7 (OPT3) lên V34 (OPT16): giảm 27,5 %.

## 7. Layout 4 bản tốt nhất (V34 (OPT16), V28 (OPT13), V31 (OPT15), V24 (OPT11))
- Cell lá vẽ mới trong thư viện `TV3_L4`, khung 2,76 µm, bước cột 0,27 µm. 20 cell, W lấy đúng từ netlist đã chỉnh (`blocks/CFSR_FB_OPT*.scs`); transistor W lớn chia 2 ngón song song.
  - Dùng chung cho V34 (OPT16), V28 (OPT13), V31 (OPT15): `DPL_XOR_O16`, `INV_O16`. Riêng từng bản: `XOR2_5T_<bản>`, `NAND3_<bản>`, `OAI21_<bản>`, `XOR2_C2TG_NOINV_<bản>`. V24 (OPT11) có `DPL_XOR_O11`, `INV_O11` riêng.
  - Cả 20 cell sạch Assura DRC, LVS khớp với `layout/cdl/<cell>.cdl`.
- Khối `CFSR_FB_<bản>` đặt và đi dây bằng Encounter: 7 cell, vòng nguồn M3/M2, đi dây M2 trở lên. Hai cách xếp, giữ cả hai:
  - 1 hàng (UTIL 0,85): `layout/gds/CFSR_FB_<bản>.gds`, khung 25,89 x 8,95 µm (V24 (OPT11): 25,25 x 8,95).
  - 3 hàng (UTIL 0,6): `layout/gds/CFSR_FB_<bản>_3H.gds`, khung 15,49 x 14,47 µm (V24 (OPT11): 15,19 x 14,47).
  - Cả 8 khối: DRC 0 lỗi, LVS khớp (`layout/assura/`). Ký sinh RCX trong `layout/rcx/CFSR_FB_<bản>_rcx.scs` và `_3H_rcx.scs`.
- Mạch thử sau layout: `tb/tb_CFSR_FB_<bản>_PL_1ns.scs` (1 hàng), `tb/tb_CFSR_FB_<bản>_3H_PL_1ns.scs` (3 hàng). Cùng mạch thử B, chỉ thay khối bằng netlist RCX.

Kết quả (Spectre, NN, ps, 256/256 trạng thái đúng ở mọi bản):

| Bản | tpd trước layout | tpd 1 hàng | lệch 1 hàng | cả đường 1 hàng | tpd 3 hàng | lệch 3 hàng | cả đường 3 hàng |
|---|---|---|---|---|---|---|---|
| V34 (OPT16) | 54,47 | **82,02** | 0,99 | **134,50** | 91,18 | 9,49 | 143,82 |
| V28 (OPT13) | 53,57 | 90,42 | 1,89 | 151,00 | 87,15 | 1,20 | 143,60 |
| V31 (OPT15) | 57,91 | 87,13 | 4,53 | 133,84 | 91,16 | 16,63 | 142,01 |
| V24 (OPT11) | 59,16 | 95,15 | 5,22 | 145,57 | 92,23 | 5,29 | 142,43 |

- V34 (OPT16) xếp 1 hàng vẫn tốt nhất: tpd 82,02 ps, lệch 1,2 %, cả đường 134,50 ps. V31 (OPT15) 1 hàng có cả đường thấp hơn một chút (133,84 ps) nhưng lệch 5,2 %, vượt ngưỡng 5 %.
- Sau layout tpd tăng khoảng 50 %. Chạy lại V34 (OPT16) bằng netlist RCX bỏ hết tụ ký sinh thì tpd còn 52,17 ps, nên phần tăng là do tụ dây (1 đến 2 fF mỗi net, lớn hơn nhiều lần tải cổng của các transistor 0,2 µm).
- Xếp 1 hàng cho dây ngắn hơn theo chiều tín hiệu: V34 (OPT16) giảm từ 91,18 xuống 82,02 ps. Việc tiếp theo: chỉnh lại W theo tải dây thật và thử đặt cell bằng tay theo thứ tự tín hiệu.

# Cập nhật tuần 2 (10/12/2026): tối ưu tpd

## 1. Thay đổi trong thư viện TV3_CELLS
- Thêm 11 cell `<CELL>_W` (INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, AOI21_X1, XOR2_X1, XNOR2_X1, XOR2_TG, XNOR2_TG, XOR2_TG6, XNOR2_TG6). Mạch giống cell gốc, nhưng W là biểu thức của biến thiết kế: `k` nhân chung, `s_N`, `s_P`, ... theo nhóm transistor.
- Thêm 11 testbench `TB_<CELL>_TPD`. Mỗi testbench có 2 state:
  - `ade_goc`: kích thước gốc (mọi hệ số = 1).
  - `ade_toi_uu`: kích thước đã chọn.
- Cách chạy: mở TB, ADE L chọn Session, Load State, rồi bấm Run. Bảng Outputs hiện tpHL, tpLH, tpd, lệch và tpd cả đường; ViVA vẽ nguồn, chân vào DUT và Y.
- So sánh W: Tools, Parametric Analysis, chọn biến `k` hoặc `s_P`.
- Cell gốc và các phiên bản cũ giữ nguyên.

## 2. Thay đổi trong `cadence/tb_ade.il` (mục "toi uu tpd")
- `tbWVar`: tạo cell `_W` từ cell gốc.
- `tbTpAde`: dựng ADE L cho testbench TPD và lưu state.
- `tbTpW`, `tbTpAt`, `tbTp`: đo tp tại 0,6 V. Mốc vào là lần cắt 0,6 V gần nhất của chân vào. Kết quả lấy sườn chậm nhất trên mọi vector. Khi chạy Parametric, `tbTp` trả về đồ thị trễ theo biến quét.
- `tbTpView`: vẽ chân vào và Y quanh sườn chậm nhất, đặt H1 = 0,6 V, V1 ở ngõ vào, V2 ở ngõ ra, rồi lưu ảnh.
- `tbTpSweepView`: vẽ tpHL, tpLH, tpd và tpd cả đường theo biến quét, in từng điểm ra CIW (`TB_TPPT`). Vạch V1 là điểm có tpd cả đường nhỏ nhất trong các điểm lệch ≤ 5 %; V2 là điểm nhỏ nhất khi bỏ điều kiện cân bằng.

## 3. Testbench netlist
`tb/tb_<CELL>_TPD.scs` và `.exp` cho 11 cell. Mạch thử: nguồn qua 2 INV_X1 đệm vào DUT, tải 4 INV_X1. Chuỗi vector đi qua mọi cạnh của khối lập phương n chiều. as/ad/ps/pd tính theo CDF gpdk090.

## 4. Kết quả chọn W (NN, ps)
| Cell | Hệ số chọn | tpd gốc | tpd chọn | Cả đường chọn |
|---|---|---|---|---|
| INV_X1 | N 1,75; P 2 | 25,36 | 18,21 | 44,78 |
| NAND2_X1 | N 1,15; P 1,725 | 29,05 | 24,24 | 50,84 |
| NOR2_X1 | N 1,71; P 1,51 | 33,62 | 27,45 | 56,96 |
| NOR3_X1 | N 1,312; P 1,5 | 45,39 | 41,20 | 69,92 |
| AOI21_X1 | S 1,156; B 1; P 1,25 | 35,83 | 34,72 | 62,73 |
| XOR2_X1 | I 1,725; N 0,85; P 0,925 | 49,68 | 45,57 | 79,28 |
| XNOR2_X1 | I 1,725; N 1; P 1 | 54,81 | 48,98 | 80,74 |
| XOR2_TG | IA 1; IB 1,5; TN 0,9; TP 0,45 | 45,98 | 34,88 | 62,09 |
| XNOR2_TG | IA 1; IB 1,65; TN 4; TP 1,35 | 42,98 | 35,32 | 66,50 |
| XOR2_TG6 | I 0,9; BN 0,9; BP 1; TN 1; TP 0,5 | 44,31 | 42,46 | 69,00 |
| XNOR2_TG6 | I 2; BN 0,9; BP 1,1; TN 1; TP 0,5 | 47,15 | 37,94 | 68,77 |

Mọi cell có tpHL và tpLH lệch ≤ 5 %. Ở XNOR2_TG và XOR2_TG6, điểm k = 0,75 nhanh hơn một chút nhưng có transistor dưới 0,12 µm, nên bị loại.

## 5. CFSR (tải thật 2 INV_X1, tpd cả đường, 256/256 trạng thái đúng)
| Phiên bản | Cả đường (ps) |
|---|---|
| V1 (CFSR_FB_CMOS) | 168,99 |
| V2 (CFSR_FB) | 171,84 |
| V3 (CFSR_FB_6T3) | 166,50 |
| V4 (CFSR_FB_6T4) | 155,17 |
| V5 (CFSR_FB_OPT) | 149,66 |
| V6 (CFSR_FB_OPT2) | 123,04 |
| V7 (CFSR_FB_OPT3) | 118,87 |

- Thay các cell lá bằng bản đã chọn W giúp CMOS, FB và OPT nhanh hơn. Ngược lại, V6 (OPT2) và V7 (OPT3) chậm hơn, vì XOR/XNOR to hơn làm tăng tải lên các tầng đệm.
- Đã quét 36 điểm kích thước ngay trong khối V7 (OPT3) (pMOS NOR3, pMOS AOI21, cổng truyền XOR cuối, chân B của XOR t05). Điểm tốt nhất trùng kích thước hiện tại, nên chọn V7 (CFSR_FB_OPT3) giữ nguyên.

Báo cáo đầy đủ nằm ở nhánh `report`: `REPORT/Báo cáo Kết quả Tuần 2 - TV3 XOR CFSR.pdf`.

## 8. Đặt tên V1..V38 và ghép với TV2, TV5

- Mỗi phiên bản mang một số duy nhất V1..V38 (bảng `docs/TEN_PHIEN_BAN.md`); tài liệu ghi V<số> kèm tên cũ, file netlist và cell giữ tên cũ.
- Báo cáo ngắn so sánh V1..V38, các bước đột phá và schematic kèm công thức: nhánh `report`, `REPORT/Vo_Minh_Tam/`.
- TV2 (nhánh `cell/TSPC_DFF(2)`, commit 636c131, f823716): chọn TSPC_DFF_R_OPT và TSPC_DFF_S_OPT, có chân QB. Đo với tải V34: clk→Q lớn nhất 56,03 ps, clk→QB 37,08 ps, QB đủ mức nên không cần tầng lái thêm. Layout TSPC_DFF_R_OPT: DRC 0 lỗi, LVS khớp, RCX; tpd sau layout 57,95 ps (bản gốc 63,10 ps). S_OPT chưa có layout.
- TV5 (nhánh `module/BILBO-MISR(5)`, commit 3ef8e6b): BILBO dùng khối hồi tiếp V34 (lấy Q0n..Q7n từ QB) và TSPC_DFF_R_OPT; P&R lại, DRC 0 lỗi, LVS khớp, RCX; ADE L NN/SS/FF trước và sau layout đều đúng 256 trạng thái.

## 9. Thư viện TV3_L4, Monte Carlo, góc SS/FF

- `cadence/TV3_L4`: GDS sau P&R của 4 khối 1 hàng và 20 cell lá, thêm schematic, symbol, av_extracted; LVS khớp 24/24. Ghép top-level dùng `CFSR_FB_O16` (V34).
- Monte Carlo ADE XL 100 điểm cho 6 cell lá và V34, ảnh histogram trong `anh/monte_carlo/`.
- Góc SS/FF sau layout cho V34, V28, V31, V24: `docs/KET_QUA_TV3.md` mục 23.
