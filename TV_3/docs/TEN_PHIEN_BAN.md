# Tên phiên bản CFSR

Từ tuần 3 mọi phiên bản mang một số duy nhất V1..V38. File netlist và cell Virtuoso giữ tên cũ (các thành viên khác đang dùng), bảng dưới để đối chiếu.

| Bản | Tên cũ | Khác bản trước |
|---|---|---|
| V1 | CFSR_FB_CMOS | Bản đối chứng CMOS tĩnh |
| V2 | CFSR_FB | XOR cổng truyền 6T, ZERO7 |
| V3 | CFSR_FB_6T3 | Thêm 1 XOR cổng truyền |
| V4 | CFSR_FB_6T4 | XOR cuối cũng là cổng truyền |
| V5 | CFSR_FB_OPT | Rút gọn công thức, 3 tầng |
| V6 | CFSR_FB_OPT2 | Tầng cuối cổng truyền |
| V7 | CFSR_FB_OPT3 | Đảo cực t67, NOR3 pMOS 0,30 |
| V8 | CFSR_FB_OPT4 | Tầng cuối C2MOS + cổng truyền |
| V9 | CFSR_FB_OPT5 | NOR3 tách thành NOR2 |
| V10 | CFSR_FB_OPT6 | Dùng chung bộ đảo vào |
| V11 | CFSR_FB_OPT7_goc | Dùng Q và QB của DFF |
| V12 | CFSR_FB_OPT7 | Chỉnh W tầng cuối |
| V13 | CFSR_FB_OPT8A | XOR tầng 1 kiểu DPL |
| V14 | CFSR_FB_OPT8B | 32T, tầng cuối 6T |
| V15 | CFSR_FB_OPT8 | Chỉnh W, cân bằng sườn |
| V16 | CFSR_FB_OPT9A | Đón sớm Qn |
| V17 | CFSR_FB_OPT9B | Tầng cuối 8T |
| V18 | CFSR_FB_OPT9C | Bản đối chứng W |
| V19 | CFSR_FB_OPT10A | Đẳng thức mới FB = Q7 ⊕ U |
| V20 | CFSR_FB_OPT10B | Chỉnh W |
| V21 | CFSR_FB_OPT10 | Chỉnh W |
| V22 | CFSR_FB_OPT11A | XOR2_5T thay MUX, bỏ Q0 |
| V23 | CFSR_FB_OPT11B | Đổi thứ tự chân OAI21 |
| V24 | CFSR_FB_OPT11 | Chỉnh W, layout O11 |
| V25 | CFSR_FB_OPT12A | Q0n vào thẳng OAI21 |
| V26 | CFSR_FB_OPT12B | 34T |
| V27 | CFSR_FB_OPT13_goc | Mở nút t056n |
| V28 | CFSR_FB_OPT13 | Chỉnh W, layout O13 |
| V29 | CFSR_FB_OPT14 | 3 tầng, 40T |
| V30 | CFSR_FB_OPT15_goc | Bỏ tải NAND3 khỏi Q0n |
| V31 | CFSR_FB_OPT15 | Chỉnh W, layout O15 |
| V32 | CFSR_FB_OPT16_goc | Chỉnh W |
| V33 | CFSR_FB_OPT16_k115 | Chỉnh W |
| V34 | CFSR_FB_OPT16 | Bản chọn, layout O16 |
| V35 | CFSR_FB_OPT17 | Tải t56 nặng hơn |
| V36 | CFSR_FB_OPT18_goc | Chỉnh W |
| V37 | CFSR_FB_OPT18 | Ngang V34 (0,13 %) |
| V38 | CFSR_FB_OPT19 | 44T, 4 tầng |
