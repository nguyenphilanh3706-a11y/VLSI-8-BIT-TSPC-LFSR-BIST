# Schematic các phiên bản CFSR

Ảnh chụp từ Virtuoso. V1..V7: thư viện TV3_CELLS; V8..V38: thư viện TV3_VER (cell CFSR_FB_V<số>).

## V1 (74T), tên cũ CFSR_FB_CMOS

![V1](V1.png)

- Công thức: FB = (Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7) ⊕ Z, Z = (Q0+Q1+…+Q6)'; 3 XOR2 CMOS + cây NOR/NAND, XOR2 CMOS cuối
- Khác bản trước: Bản đối chứng CMOS tĩnh
- tpd 131,55 ps, cả đường 167,66 ps

## V2 (56T), tên cũ CFSR_FB

![V2](V2.png)

- Công thức: FB = (Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7) ⊕ Z, Z = (Q0+Q1+…+Q6)'; 2 XOR đầu là XOR2_TG6, Z bằng ZERO7
- Khác bản trước: XOR cổng truyền 6T, ZERO7
- tpd 135,38 ps, cả đường 170,78 ps

## V3 (50T), tên cũ CFSR_FB_6T3

![V3](V3.png)

- Công thức: FB = (Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7) ⊕ Z, Z = (Q0+Q1+…+Q6)'; 3 XOR của tap là XOR2_TG6
- Khác bản trước: Thêm 1 XOR cổng truyền
- tpd 130,17 ps, cả đường 165,50 ps

## V4 (44T), tên cũ CFSR_FB_6T4

![V4](V4.png)

- Công thức: FB = (Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7) ⊕ Z, Z = (Q0+Q1+…+Q6)'; cả 4 XOR là XOR2_TG6
- Khác bản trước: XOR cuối cũng là cổng truyền
- tpd 118,76 ps, cả đường 154,09 ps

## V5 (42T), tên cũ CFSR_FB_OPT

![V5](V5.png)

- Công thức: t05 = Q0 ⊕ Q5, n012 = (Q0+Q1+Q2)', n346 = (Q3+Q4+Q6)', wn = (t05 + n012·n346)', t67 = Q6 ⊕ Q7, FB = (t67 ⊕ wn)'
- Khác bản trước: Rút gọn công thức, 3 tầng
- tpd 110,82 ps, cả đường 148,21 ps
- Đột phá: Rút gọn đại số: tách FB thành t67 ⊕ (t05 + Z) để tính song song t05, t67, n012, n346. Đường dài nhất từ 4 tầng còn 3 tầng, số transistor từ 74 còn 42.

## V6 (38T), tên cũ CFSR_FB_OPT2

![V6](V6.png)

- Công thức: t05 = Q0 ⊕ Q5, n012 = (Q0+Q1+Q2)', n346 = (Q3+Q4+Q6)', wn = (t05 + n012·n346)', FB = XNOR2_TG(t67, wn): t67 chọn, wn qua 1 cổng truyền
- Khác bản trước: Tầng cuối cổng truyền
- tpd 89,21 ps, cả đường 121,83 ps
- Đột phá: Tầng cuối đổi sang cổng truyền: t67 đến sớm làm tín hiệu chọn, wn đến muộn chỉ đi qua 1 cổng truyền thay vì 1 cổng CMOS đầy đủ.

## V7 (36T), tên cũ CFSR_FB_OPT3

![V7](V7.png)

- Công thức: t05 = Q0 ⊕ Q5, n012 = (Q0+Q1+Q2)', n346 = (Q3+Q4+Q6)', wn = (t05 + n012·n346)', t67n = (Q6 ⊕ Q7)', FB = t67n ⊕ wn (XOR2_TG6B)
- Khác bản trước: Đảo cực t67, NOR3 pMOS 0,30
- tpd 86,67 ps, cả đường 117,40 ps

## V8 (38T), tên cũ CFSR_FB_OPT4

![V8](V8.png)

- Công thức: Như V7, FB = XOR2_C2TG(t67n, wn), wn bằng AOI21_R
- Khác bản trước: Tầng cuối C2MOS + cổng truyền
- tpd 90,62 ps, cả đường 122,67 ps

## V9 (40T), tên cũ CFSR_FB_OPT5

![V9](V9.png)

- Công thức: Như V8, n01, n23, n46 bằng NOR2, wn = (n01·n23·n46 + t05)' bằng AOI31
- Khác bản trước: NOR3 tách thành NOR2
- tpd 93,50 ps, cả đường 126,42 ps

## V10 (35T), tên cũ CFSR_FB_OPT6

![V10](V10.png)

- Công thức: Như V8, Q0n và Q6n đảo chung, NOR3_S5, FB = XOR2_7T(t67n, wn)
- Khác bản trước: Dùng chung bộ đảo vào
- tpd 92,61 ps, cả đường 121,61 ps

## V11 (33T), tên cũ CFSR_FB_OPT7_goc

![V11](V11.png)

- Công thức: t05n = (Q0 ⊕ Q5)', m012 = NAND3(Q0n,Q1n,Q2n) = Q0+Q1+Q2, m346 = NAND3(Q3n,Q4n,Q6n), W = OAI21 = ((m012+m346)·t05n)', t67 = Q6 ⊕ Q7, FB = t67 ⊕ W
- Khác bản trước: Dùng Q và QB của DFF
- tpd 75,06 ps, cả đường 104,86 ps
- Đột phá: Dùng cả Q và QB của DFF: bỏ hết bộ đảo vào, NOR3 (3 pMOS nối tiếp, chậm) đổi thành NAND3 trên Qn, AOI21 đổi thành OAI21.

## V12 (33T), tên cũ CFSR_FB_OPT7

![V12](V12.png)

- Công thức: Như V11, XOR2_7T pMOS x1,25
- Khác bản trước: Chỉnh W tầng cuối
- tpd 76,47 ps, cả đường 106,27 ps

## V13 (33T), tên cũ CFSR_FB_OPT8A

![V13](V13.png)

- Công thức: Như V11, t05n và t67 bằng DPL (4T)
- Khác bản trước: XOR tầng 1 kiểu DPL
- tpd 75,84 ps, cả đường 103,06 ps

## V14 (32T), tên cũ CFSR_FB_OPT8B

![V14](V14.png)

- Công thức: Như V13, t67n = (Q6 ⊕ Q7)', FB = (t67n ⊕ W)' bằng XNOR2_TG6
- Khác bản trước: 32T, tầng cuối 6T
- tpd 80,06 ps, cả đường 107,17 ps

## V15 (33T), tên cũ CFSR_FB_OPT8

![V15](V15.png)

- Công thức: Như V13, pMOS OAI21 và nMOS XOR2_7T x1,5
- Khác bản trước: Chỉnh W, cân bằng sườn
- tpd 72,67 ps, cả đường 100,44 ps

## V16 (33T), tên cũ CFSR_FB_OPT9A

![V16](V16.png)

- Công thức: Như V15, XOR tầng 1 chỉ nhận Q0n, Q6n (XOR4_EARLY), NAND3_LO
- Khác bản trước: Đón sớm Qn
- tpd 82,74 ps, cả đường 110,93 ps

## V17 (34T), tên cũ CFSR_FB_OPT9B

![V17](V17.png)

- Công thức: Như V16, FB = XOR2_C2TG(t67, W)
- Khác bản trước: Tầng cuối 8T
- tpd 83,20 ps, cả đường 111,49 ps

## V18 (33T), tên cũ CFSR_FB_OPT9C

![V18](V18.png)

- Công thức: Như V13, W theo V16
- Khác bản trước: Bản đối chứng W
- tpd 86,26 ps, cả đường 113,12 ps

## V19 (34T), tên cũ CFSR_FB_OPT10A

![V19](V19.png)

- Công thức: t56 = Q5 ⊕ Q6, t056n = MUX(t56n; Q0, Q0n), U = OAI21(m012, m346, t056n), FB = Q7 ⊕ U
- Khác bản trước: Đẳng thức mới FB = Q7 ⊕ U
- tpd 65,55 ps, cả đường 99,09 ps

## V20 (33T), tên cũ CFSR_FB_OPT10B

![V20](V20.png)

- Công thức: Như V15, W bất đối xứng (OAI21 pMOS x1,4)
- Khác bản trước: Chỉnh W
- tpd 67,97 ps, cả đường 95,39 ps

## V21 (33T), tên cũ CFSR_FB_OPT10

![V21](V21.png)

- Công thức: Như V20, W khác
- Khác bản trước: Chỉnh W
- tpd 68,92 ps, cả đường 96,34 ps

## V22 (35T), tên cũ CFSR_FB_OPT11A

![V22](V22.png)

- Công thức: t56 = Q5 ⊕ Q6, t56n = t56', t056n = t56 ⊕ Q0n, U = OAI21 = ((m012+m346)·t056n)', FB = Q7 ⊕ U (W gốc)
- Khác bản trước: XOR2_5T thay MUX, bỏ Q0
- tpd 57,17 ps, cả đường 88,42 ps

## V23 (33T), tên cũ CFSR_FB_OPT11B

![V23](V23.png)

- Công thức: Như V21, nMOS t05n trong OAI21 đưa lên sát ngõ ra
- Khác bản trước: Đổi thứ tự chân OAI21
- tpd 65,54 ps, cả đường 95,86 ps

## V24 (35T), tên cũ CFSR_FB_OPT11

![V24](V24.png)

- Công thức: t56 = Q5 ⊕ Q6, t56n = t56', t056n = t56 ⊕ Q0n, U = OAI21 = ((m012+m346)·t056n)', FB = Q7 ⊕ U; OAI21 nMOS x1,1, C2TG pMOS x1,75
- Khác bản trước: Chỉnh W, layout O11
- tpd 59,16 ps, cả đường 91,74 ps
- Đột phá: Đẳng thức mới FB = Q7 ⊕ U (thử ở V19, hoàn thiện ở V24): Q7 vào thẳng tầng cuối, Q0n vào XOR2_5T với t56 nên không còn chờ Q0; tpd giảm từ 72,67 xuống 59,16 ps (18,6 %). V22 nhanh hơn nhưng lệch 21,6 %, bị loại.

## V25 (35T), tên cũ CFSR_FB_OPT12A

![V25](V25.png)

- Công thức: U = Q0 + Z = OAI21(m123, m456, Q0n), FB = U ⊕ Q5 ⊕ Q6 ⊕ Q7, m123 = Q1+Q2+Q3, m456 = Q4+Q5+Q6
- Khác bản trước: Q0n vào thẳng OAI21
- tpd 67,94 ps, cả đường 100,20 ps

## V26 (34T), tên cũ CFSR_FB_OPT12B

![V26](V26.png)

- Công thức: Như V24, t56n bằng DPL_XNOR + INV, t056n bằng XOR2_4T_P
- Khác bản trước: 34T
- tpd 77,52 ps, cả đường 107,85 ps

## V27 (35T), tên cũ CFSR_FB_OPT13_goc

![V27](V27.png)

- Công thức: Như V24, MPE0 0,84, C2TG không nhân pMOS
- Khác bản trước: Mở nút t056n
- tpd 54,39 ps, cả đường 89,12 ps

## V28 (35T), tên cũ CFSR_FB_OPT13

![V28](V28.png)

- Công thức: Như V27, nMOS C2MOS x1,25
- Khác bản trước: Chỉnh W, layout O13
- tpd 53,57 ps, cả đường 87,50 ps

## V29 (40T), tên cũ CFSR_FB_OPT14

![V29](V29.png)

- Công thức: U = Q0 + Z = OAI21(m123, m456, Q0n), FB = U ⊕ Q5 ⊕ Q6 ⊕ Q7; t56 CMOS 8T, P = Q7 ⊕ t56, FB = P ⊕ U
- Khác bản trước: 3 tầng, 40T
- tpd 96,58 ps, cả đường 129,02 ps

## V30 (35T), tên cũ CFSR_FB_OPT15_goc

![V30](V30.png)

- Công thức: Như V28, m125 = NAND3(Q5n,Q1n,Q2n) = Q1+Q2+Q5 thay m012
- Khác bản trước: Bỏ tải NAND3 khỏi Q0n
- tpd 57,72 ps, cả đường 87,90 ps

## V31 (35T), tên cũ CFSR_FB_OPT15

![V31](V31.png)

- Công thức: Như V30, C2TG pMOS x1,15
- Khác bản trước: Chỉnh W, layout O15
- tpd 57,91 ps, cả đường 88,09 ps

## V32 (35T), tên cũ CFSR_FB_OPT16_goc

![V32](V32.png)

- Công thức: Như V31, MPE0 0,90, NAND3 pMOS bất đối xứng
- Khác bản trước: Chỉnh W
- tpd 55,70 ps, cả đường 86,31 ps

## V33 (35T), tên cũ CFSR_FB_OPT16_k115

![V33](V33.png)

- Công thức: Như V32, nMOS C2MOS x1,15
- Khác bản trước: Chỉnh W
- tpd 55,06 ps, cả đường 85,66 ps

## V34 (35T), tên cũ CFSR_FB_OPT16

![V34](V34.png)

- Công thức: t56 = Q5 ⊕ Q6, t056n = t56 ⊕ Q0n, m125 = Q1+Q2+Q5, m346 = Q3+Q4+Q6, U = ((m125+m346)·t056n)', FB = Q7 ⊕ U; nMOS C2MOS x1,3
- Khác bản trước: Bản chọn, layout O16
- tpd 54,47 ps, cả đường 85,07 ps
- Đột phá: Chỉnh W và đổi chân: mở nút t056n (MPE0 0,90 µm), m125 = NAND3(Q5n,Q1n,Q2n) bỏ tải khỏi Q0n, nMOS C2MOS x1,3. Lệch hai sườn còn 2,3 %.

## V35 (35T), tên cũ CFSR_FB_OPT17

![V35](V35.png)

- Công thức: Như V34, INV và C2TG mở rộng bất đối xứng
- Khác bản trước: Tải t56 nặng hơn
- tpd 64,52 ps, cả đường 103,81 ps

## V36 (35T), tên cũ CFSR_FB_OPT18_goc

![V36](V36.png)

- Công thức: Như V34, đổi W 5 transistor hai tầng cuối
- Khác bản trước: Chỉnh W
- tpd 55,56 ps, cả đường 86,77 ps

## V37 (35T), tên cũ CFSR_FB_OPT18

![V37](V37.png)

- Công thức: Như V36, kxe = 1,3
- Khác bản trước: Ngang V34 (0,13 %)
- tpd 54,27 ps, cả đường 84,96 ps

## V38 (44T), tên cũ CFSR_FB_OPT19

![V38](V38.png)

- Công thức: U = Q0 + Z (m125, m346, Q0n), t67 = Q6 ⊕ Q7, P = Q5 ⊕ t67, FB = U ⊕ P
- Khác bản trước: 44T, 4 tầng
- tpd 58,60 ps, cả đường 93,03 ps
