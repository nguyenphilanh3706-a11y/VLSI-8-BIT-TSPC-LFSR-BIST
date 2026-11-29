# Cell cơ bản: INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, AOI21_X1

Các cell này không phải đối tượng so sánh của bài, nhưng có mặt trong mọi testbench (đệm, tải) và trong ZERO7, CFSR_FB_CMOS.
Netlist: `cells/INV_X1`, `cells/NAND2_X1`, `cells/NOR2_X1`, `cells/NOR3_X1`, `cells/AOI21_X1`. Schematic: lib `TV3_CELLS` (`cadence/TV3_CELLS`).
Quay lại hướng dẫn chung: [../HUONG_DAN_TEST.md](../HUONG_DAN_TEST.md)

## 1. Công thức vào / ra

| Cell | Chân | Hàm | Transistor |
|---|---|---|---|
| INV_X1 | A → Y | Y = ¬A | 2 |
| NAND2_X1 | A, B → Y | Y = ¬(A·B) | 4 |
| NOR2_X1 | A, B → Y | Y = ¬(A + B) | 4 |
| NOR3_X1 | A, B, C → Y | Y = ¬(A + B + C) | 6 |
| AOI21_X1 | A1, A2, B → Y | Y = ¬(A1·A2 + B) | 6 |

Bảng sự thật NOR3_X1 (Y = 1 chỉ khi cả 3 vào bằng 0):

| A B C | 000 | 001 | 010 | 011 | 100 | 101 | 110 | 111 |
|---|---|---|---|---|---|---|---|---|
| Y | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

## 2. Cấu trúc và vì sao chọn kích thước như vậy

| Cell | Mạng kéo xuống (NMOS) | Mạng kéo lên (PMOS) | W NMOS / PMOS |
|---|---|---|---|
| INV_X1 | 1 MOS | 1 MOS | 0,12 / 0,24 µm |
| NAND2_X1 | 2 nối tiếp | 2 song song | 0,24 / 0,24 µm |
| NOR2_X1 | 2 song song | 2 nối tiếp | 0,12 / 0,48 µm |
| NOR3_X1 | 3 song song | 3 nối tiếp | 0,12 / 0,48 µm |
| AOI21_X1 | (A1 nối tiếp A2) song song B | (A1 ∥ A2) nối tiếp B | A1, A2: 0,24; B: 0,12 / 0,48 µm |

- Mạng kéo xuống là đối ngẫu của mạng kéo lên: nối tiếp ↔ song song. Vì vậy với mọi tổ hợp vào, đúng một mạng dẫn: ngõ ra luôn nối cứng tới VDD hoặc VSS, mức ra đủ 0 V / 1,2 V (cổng phục hồi mức).
- PMOS rộng gấp 2 NMOS vì μ_p ≈ μ_n / 2: dòng kéo lên ≈ dòng kéo xuống.
- MOS nối tiếp k cái có điện trở tương đương gấp k lần, nên phải rộng gấp k lần. NAND2: NMOS 0,24 (2 nối tiếp). NOR2: PMOS 0,48 (2 nối tiếp, ×2 mobility).
- NOR3 để PMOS 0,48 (không phải 0,72) cho đỡ diện tích; kéo lên chậm hơn kéo xuống. Chấp nhận được vì trong ZERO7 nó nằm ở nhánh không quyết định trễ.

Ngưỡng đảo của inverter (điểm V_in = V_out):

```
V_M = (VDD − |V_tp| + V_tn · r) / (1 + r),     r = √(β_n / β_p),  β = μ·C_ox·W/L
```

β_n ≈ β_p (nhờ W_p = 2·W_n), nên V_M ≈ VDD/2 = 0,6 V. Vì vậy ngưỡng đọc logic trong testbench là 0,6 V.

Bảng sự thật AOI21_X1 (Y = 0 khi B = 1 hoặc A1 = A2 = 1):

| A1 A2 B | 000 | 001 | 010 | 011 | 100 | 101 | 110 | 111 |
|---|---|---|---|---|---|---|---|---|
| Y | 1 | 0 | 1 | 0 | 1 | 0 | 0 | 0 |

AOI21 là "AND-OR-INVERT" gộp trong một cổng CMOS: nhánh NMOS A1–A2 nối tiếp cho tích A1·A2, song song với B cho phép cộng;
mạng PMOS đối ngẫu. Rẻ hơn AND2 + NOR2 rời (6T thay cho 10T) và chỉ một tầng trễ. CFSR_FB_OPT dùng nó để tính ¬W (xem [CFSR_FB_OPT.md](CFSR_FB_OPT.md)).

## 3. Test

Mỗi cell có testbench riêng `TB_<CELL>` (từ `cells/<CELL>/tb_<CELL>.scs`): nguồn PWL trực tiếp vào chân (không đệm), Y tải 4 INV_X1,
mỗi vector 500 ps, sườn 20 ps, chế độ STRICT (mức ra phải cách ray ≤ 10 % VDD) tại (k+1)·500 ps − 10 ps.

| Testbench | Vector (thứ tự) |
|---|---|
| TB_INV_X1 | A: 0 1 0 |
| TB_NAND2_X1, TB_NOR2_X1 | AB: 00 10 00 01 11 10 11 01 00 |
| TB_NOR3_X1 | ABC: 000 100 110 010 011 111 101 001 000 |
| TB_AOI21_X1 | A1 A2 B: 000 100 110 010 011 111 101 001 000 |

Dãy vector đi qua mọi tổ hợp và mỗi lần chỉ đổi một ngõ vào, nên đo được trễ của từng chân.

Chạy trong ADE L:
1. Mở `TV3_CELLS / TB_NOR3_X1 / schematic`, Launch > ADE L, Load State `ade_NN`; CIW `load("~/TSPC_TV3/tb_ade/tb_ade.il")`; Run.
2. Outputs: `SO VECTOR DUNG` = 9, `tre lon nhat (ps)`, `cong suat TB (uW)` (nguồn `Vvdd`), các dòng `vNN` = 1.
3. Tự kiểm bằng Calculator: `value(VT("/Y") 0.49n)` (vector 0), `value(VT("/Y") 0.99n)` (vector 1), …; trễ xuống:
   `delay(?wf1 VT("/A") ?value1 0.6 ?edge1 "rising" ?nth1 1 ?wf2 VT("/Y") ?value2 0.6 ?edge2 "falling" ?nth2 1)`.
- Đường đặc tuyến truyền (VTC) của INV_X1: Analyses > dc, quét nguồn A từ 0 tới 1,2 V, vẽ `VS("/Y")`. Đọc V_M (giao với đường y = x), V_OH, V_OL.
