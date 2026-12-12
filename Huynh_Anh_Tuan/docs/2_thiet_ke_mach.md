# 2. Thiết kế mạch: cell, khối, chân

[← 1. Golden model](1_golden_model.md) · [README](../README.md) · [3. Mô phỏng →](3_mo_phong.md)

Công nghệ gpdk090 (`gpdk090_nmos1v`, `gpdk090_pmos1v`), VDD 1,2 V, L = 0,1 µm cho mọi transistor. Chân nguồn thống nhất của nhóm: `VDD`, `GND`.
Mỗi cell là một file Spectre (`subckt`), ghép theo thứ tự include: model → cell TV3 → flip-flop TV2 → `cells/cells.scs` → `blocks/`.

## 2.1. Cell của TV4 (`cells/`)

| Cell | Chân | Chức năng | T |
|---|---|---|---:|
| `INV_CLK` | A Y VDD GND | inverter gấp 4 lần INV_X1 (N 0,48 / P 0,96 µm): đệm clock, tạo CLKB | 2 |
| `AND2_T` | A B Y VDD GND | NAND2_X1 + INV_X1, tính a_i trong LT-RTPG | 6 |
| `MUX2_N` | A B S SB Y VDD GND | Y = S ? B : A bằng 3 NAND2_X1; SB đưa từ ngoài vào để 8 mux dùng chung một inverter | 12 |
| `DFF_MS_TMP` | D CLK CLKB SET RST Q VDD GND | flip-flop master-slave cổng truyền tạm của TV4, 4 TG + 4 NOR2 (NOR làm luôn SET/RST); không còn dùng (netlist MS dùng cell TV1 từ 24/11, layout từ 06/12) | 24 |
| `DFF_TSPC_TMP` | D CLK SET RST Q VDD GND | flip-flop TSPC 9T (Yuan–Svensson) kích cạnh lên + SET/RST, chưa có keeper; **không còn dùng** từ 22/11 (netlist và layout dải TSPC đều dùng cell TV2), giữ lại để đối chiếu | 17 |
| `DFF_MS` | như DFF_MS_TMP | **lớp chuyển đổi**: khối MS chỉ gọi tên này; từ 24/11/2026 trỏ tới `MS_DFF_SetReset` của TV1 ([`depend/tv1/`](../depend/tv1/NGUON.md), 26T) | – |

SET/RST tích cực mức cao, bất đồng bộ. Từ 22/11/2026 các khối TSPC dùng flip-flop thật của TV2 (mục 2.2); từ 24/11/2026 khối MS dùng flip-flop thật của TV1 (`MS_DFF_SetReset`: 4 NOR2 + 4 cổng truyền + inverter ra Q_bar, chân `D CLK CLKB SET RESET Q Q_bar VDD GND`, CLKB lấy từ inverter ngoài cell).

**DFF_TSPC_TMP**: tầng 1 p-C2MOS (X = D̅ khi CLK = 0), tầng 2 n-precharge (Y = 1 khi CLK = 0, Y = X̅ khi CLK = 1), tầng 3 n-C2MOS ra QB, cộng một inverter ra Q. pMOS SET đặt sát VDD, nMOS RST̅ đặt sát GND để tránh chia sẻ điện tích vào nút QB khi nhả SET/RST (lỗi này từng làm Q0 chỉ lên ~0,75 V, đã sửa). MN1 (tầng 1) để 0,12 µm: với 0,24 µm, mô phỏng hậu layout ở corner FF bị race khi D đổi ngay sau cạnh clock ([5. Layout](5_layout.md#lỗi-race-tìm-thấy-ở-hậu-layout-của-bản-flip-flop-tạm-2111-và-cách-sửa)).

## 2.2. Flip-flop TSPC của TV2 (`depend/tv2/`)

| Cell | Chân | Chức năng | T |
|---|---|---|---:|
| `TSPC_DFF_R` | D CLK RST Q QB VDD GND | TSPC kích cạnh lên, Reset bất đồng bộ (RST = 1 → Q = 0); tầng 2 có pMOS/nMOS reset; 2 keeper yếu (L 0,4 µm) giữ QB và Y | 15 |
| `TSPC_DFF_S` | D CLK SET Q QB VDD GND | như trên nhưng Set bất đồng bộ (SET = 1 → Q = 1), đặt ở tầng 3 | 15 |
| **`TSPC_DFF_R_OPT`**, **`TSPC_DFF_S_OPT`** | như hai cell trên | bản tối ưu tpd của TV2 (commit `eb113b4`): M9 (và MSP ở S_OPT) rộng hơn, M7, M8 0,29 µm, tầng ra MP/MN rộng hơn; cùng chân, cùng 15T. **Đang dùng** từ 12/12/2026 trong TSPC_LFSR_8bit, LT_RTPG_8bit, TSPC_CFSR_8bit | 15 |

Bản sao lấy từ branch `cell/TSPC_DFF(2)`, commit `25fc686` (22/11/2026; bản OPT: `eb113b4`, 12/12/2026), không sửa ([`depend/tv2/NGUON.md`](../depend/tv2/NGUON.md)). Quy tắc của TV2: chỉ nhả SET khi CLK = 0 (testbench của TV4 nhả RST ở 0,5T, trước cạnh clock đầu tiên); QB là nút động bên trong, để hở.

## 2.3. Cell của TV3 dùng lại (`depend/tv3/`)

INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, AOI21_X1, XOR2_X1 (CMOS 12T), XNOR2_X1 (CMOS 12T), XOR2_TG6 (6T), NOR3_LP30, AOI21_LP, XNOR2_TG6, XOR2_TG6B (cell của CFSR_FB_OPT3), DPL_XOR_O16, INV_O16, XOR2_5T_O16, NAND3_O16, OAI21_O16, XOR2_C2TG_NOINV_O16 (cell của V34) và các khối:

| Khối | Chức năng | T |
|---|---|---:|
| `XORTAP8` | D0 = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7: tầng 1 hai XOR2_TG6, tầng 2 XOR2_X1 phục hồi mức | 24 |
| `XORTAP8_CMOS` | cùng hàm, 3 XOR2_X1 (đối chứng) | 36 |
| `CFSR_FB_OPT3` | D0 = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7 ⊕ NOR(Q0..Q6), thêm trạng thái 0x00; rút gọn thành (Q6 ⊕ Q7) ⊕ [(Q0 ⊕ Q5) + NOR3(Q0,Q1,Q2)·NOR3(Q3,Q4,Q6)]: XOR2_TG6 (Q0 ⊕ Q5) + XNOR2_TG6 (cho !(Q6 ⊕ Q7)) + 2 NOR3_LP30 + AOI21_LP + XOR2_TG6B ở tầng cuối; TV3 tối ưu theo tải thật là ngõ D của TSPC_DFF_R. Dùng trong TSPC_CFSR_8bit 04/12–11/12/2026, nay ở bản so sánh `TSPC_CFSR_8bit_OPT3` | 36 |
| `CFSR_FB_O16` (V34) | cùng hàm; dùng cả Q và QB (Q0n..Q7n) của flip-flop: DPL_XOR (Q5 ⊕ Q6), XOR 5T, 2 NAND3 thay NOR3, OAI21, XOR cổng truyền ở tầng cuối. TV3 chốt bản này cho top-level. **Dùng trong TSPC_CFSR_8bit từ 12/12/2026** | 35 |
| `CFSR_FB_OPT` | cùng hàm, 2 XOR2_TG6 + 2 NOR3 + AOI21 + XNOR2 (dùng tới 03/12/2026) | 42 |
| `CFSR_FB` | bản cũ, XORTAP8 ⊕ ZERO7 (TV3 giữ để so sánh, TV4 không dùng nữa) | 56 |

Bản sao lấy từ branch `cell/XOR-CFSR-LOGIC(3)`, commit `435f6f0` (PR #2, chưa gộp vào `main`; bản `195bacb` ngày 22/11 có netlist giống hệt); CFSR_FB_OPT3 và các cell NOR3_LP30, AOI21_LP, XNOR2_TG6, XOR2_TG6B lấy từ commit `9e64f25` (02/12/2026); V34 (`CFSR_FB_O16` và 6 cell lá O16) lấy từ thư viện `TV3_L4` (commit `6ce0f07`, 11/12/2026), không sửa ([`depend/tv3/NGUON.md`](../depend/tv3/NGUON.md)).

## 2.4. Khối của TV4 (`blocks/`)

| Khối | Chân | Cấu tạo | T | MOS nối clock |
|---|---|---|---:|---:|
| `MS_LFSR_8bit` | CLK RST Q0..Q7 VDD GND | 8 DFF_MS (MS_DFF_SetReset của TV1) + XORTAP8 + INV_CLK tạo CLKB dùng chung | 234 | 66 |
| `TSPC_LFSR_8bit` | CLK RST Q0..Q7 VDD GND | 1 TSPC_DFF_S_OPT + 7 TSPC_DFF_R_OPT (TV2) + XORTAP8, chỉ một pha clock | 144 | 32 |
| `TSPC_LFSR_8bit_CMOS` | như trên | như trên nhưng XORTAP8_CMOS (đối chứng mạng hồi tiếp) | 156 | 32 |
| `TSPC_CFSR_8bit` | như trên | 8 TSPC_DFF_R_OPT (TV2) + CFSR_FB_O16 (V34 của TV3, lấy cả Q và QB), reset về 0x00, 256 trạng thái | 155 | 32 |
| `LT_RTPG_8bit` | Q0..Q7 CLK RST LP V0..V7 VDD GND | mỗi bit: AND2_T + XOR2_X1 + TSPC_DFF_R_OPT (T-FF) + MUX2_N; 1 INV_X1 tạo LPB | 362 | 32 |

Nối dây LFSR (giống nhau ở cả 4 khối):

```text
FF0: D = D0 (từ XORTAP8),  SET = RST, RST = GND   → nạp 1
FF1: D = Q0,               SET = GND, RST = RST   → nạp 0
...
FF7: D = Q6,               SET = GND, RST = RST   → nạp 0
XORTAP8: (Q0, Q5, Q6, Q7) → D0
```

Seed 0x01 nạp bằng chân SET của FF0 (TSPC_DFF_S_OPT ở bản TSPC, MS_DFF_SetReset ở bản MS), nên không cần mạch nạp seed riêng. CFSR không cần seed: reset cả 8 FF về 0, nhánh phát hiện 0 trong CFSR_FB_OPT3 tự đưa chuỗi ra khỏi 0x00.

LT-RTPG: T-FF reset về 0 cùng RST của LFSR. LP = 0 thì V = Q (LFSR thường), LP = 1 thì V = tq (chuỗi ít lật). Ngõ ra V[7:0] đi tới CUT của TV6.

Số transistor và MOS nối clock đếm tự động từ netlist: `python3 scripts/count_tx.py` → [`docs/so_transistor.md`](so_transistor.md).

## 2.5. Thay flip-flop tạm

**TSPC (TV2) – đã thay ngày 22/11/2026.** TV2 nộp hai cell riêng (chỉ Reset, chỉ Set) thay vì một cell có cả SET/RST, nên các khối gọi thẳng `TSPC_DFF_S` (FF0) và `TSPC_DFF_R` (các FF còn lại), bỏ lớp chuyển đổi `DFF_TSPC`. Layout của TV2 (commit `ac228bf`) đã thay vào dải `TSPC_LFSR_8bit` cùng ngày ([5. Layout](5_layout.md)). Khi TV2 cập nhật: chép lại `depend/tv2/`, chạy lại mô phỏng, `build_layout.py`, Assura và mô phỏng hậu layout. Ngày 12/12/2026 đã làm như vậy để đổi sang `TSPC_DFF_S_OPT` / `TSPC_DFF_R_OPT` (`eb113b4`): trong thư viện `tv4` đổi master của các instance flip-flop, netlist khối sửa tên cell, layout sinh lại (`FF_S`, `FF_R`, `FF_LT` trong `build_layout*.py` chọn cell).

**MS (TV1) – đã thay netlist ngày 24/11/2026, layout ngày 06/12/2026.** TV1 nộp `MS_DFF_SetReset` (branch `cell/MS_DFF(1)`, commit `fa999e9`, chỉ có thư viện Virtuoso). TV4 xuất netlist từ schematic bằng OCEAN, chép vào [`depend/tv1/`](../depend/tv1/NGUON.md) và đổi dòng `X0` của [`cells/DFF_MS/DFF_MS.scs`](../cells/DFF_MS/DFF_MS.scs) sang cell này (RESET của TV1 tích cực cao, nối thẳng RST; Q_bar để hở). Khối MS, testbench và golden model không đổi. Ngày 06/12/2026 cập nhật thân pMOS `PM1` của NOR nối VDD (schematic TV1 sửa ở commit `069a482`) và thay dải layout MS bằng các cell con trong layout của TV1 (commit `2d9711a`, [5. Layout](5_layout.md)).

Khi TV1 cập nhật cell (hoặc có layout):

1. Xuất lại netlist, chép đè `depend/tv1/cells/MS_DFF_SetReset/MS_DFF_SetReset.scs`.
2. Nếu đổi thứ tự hay tên chân, sửa dòng `X0` trong `cells/DFF_MS/DFF_MS.scs`.
3. Chạy lại `count_tx.py` và các file OCEAN trong `ade/batch/` ([3. Mô phỏng](3_mo_phong.md#34-chạy-hàng-loạt-bằng-ocean)); cập nhật [`4_ket_qua.md`](4_ket_qua.md).
4. Chạy lại `scripts/cadence/ve_dep/` và vẽ lại thư viện `tv4`.
5. Layout: chép GDS cell con của TV1 (đổi tên `TV1_*`) và CDL vào `depend/tv1/layout/`, chạy `python3 scripts/layout/build_layout_2.py MS` (hàm `ms`, vị trí chân trong bảng `M1PINS`), rồi chạy lại Assura và mô phỏng hậu layout.

Khối, testbench và golden model giữ nguyên.

## 2.6. Ảnh schematic trong Virtuoso

Toàn bộ schematic và symbol của TV4 vẽ lại ngày 07/12/2026 bằng [`scripts/cadence/ve_dep/`](../scripts/cadence/ve_dep/README.md) (Python đọc netlist gốc → SKILL `ve_dep.il`). Cổng logic dùng ký hiệu chuẩn (INV, AND, NOR, cổng truyền TG, MUX), khối dùng hình chữ nhật, chân clock có tam giác, CLKB có vòng tròn. Instance xếp thành hàng; nguồn VDD/GND là ray ngang; mỗi chân đi ra bằng đoạn ngắn rồi xuống kênh dây giữa các hàng; mọi kết nối là dây thật (không nối bằng nhãn), tên net được giữ. Kết quả: 15 cell và 3 testbench schCheck 0 lỗi 0 cảnh báo; netlist xuất từ Virtuoso khớp netlist gốc. Ảnh xuất trực tiếp từ cửa sổ Virtuoso bằng `hiExportImage` (tắt lưới, cắt vừa nội dung), giữ nguyên nền đen như trên màn hình.

**TSPC_LFSR_8bit** (1 TSPC_DFF_S_OPT + 7 TSPC_DFF_R_OPT của TV2, XORTAP8 của TV3):

![TSPC_LFSR_8bit](images/sch_TSPC_LFSR_8bit.png)

**TSPC_CFSR_8bit** (8 TSPC_DFF_R_OPT, CFSR_FB_O16; nối QB của mỗi flip-flop vào Q0n..Q7n):

![TSPC_CFSR_8bit](images/sch_TSPC_CFSR_8bit.png)

<details>
<summary>TSPC_LFSR_8bit_CMOS (đối chứng XORTAP8_CMOS)</summary>

![TSPC_LFSR_8bit_CMOS](images/sch_TSPC_LFSR_8bit_CMOS.png)

</details>

**MS_LFSR_8bit** (8 DFF_MS dùng flip-flop của TV1, XORTAP8; INV_CLK tạo CLKB):

![MS_LFSR_8bit](images/sch_MS_LFSR_8bit.png)

<details>
<summary>DFF_MS và MS_DFF_SetReset (flip-flop của TV1: 4 cổng truyền, 4 NOR, 1 INV)</summary>

![DFF_MS](images/sch_DFF_MS.png)

![MS_DFF_SetReset](images/sch_MS_DFF_SetReset.png)

</details>

**LT_RTPG_8bit** (mỗi cột một bit: AND2_T, XOR2_X1, TSPC_DFF_R_OPT làm T-FF, MUX2_N; INV_X1 tạo LPB):

![LT_RTPG_8bit](images/sch_LT_RTPG_8bit.png)

**Symbol** (dùng khi ghép vào hệ thống BIST):

| TSPC_LFSR_8bit | TSPC_CFSR_8bit | LT_RTPG_8bit | MS_LFSR_8bit |
|---|---|---|---|
| ![](images/sym_TSPC_LFSR_8bit.png) | ![](images/sym_TSPC_CFSR_8bit.png) | ![](images/sym_LT_RTPG_8bit.png) | ![](images/sym_MS_LFSR_8bit.png) |

| INV_CLK | AND2_T | MUX2_N | DFF_MS |
|---|---|---|---|
| ![](images/sym_INV_CLK.png) | ![](images/sym_AND2_T.png) | ![](images/sym_MUX2_N.png) | ![](images/sym_DFF_MS.png) |

| TV1_NOR | TV1_TG | TV1_INV_QB | MS_DFF_SetReset |
|---|---|---|---|
| ![](images/sym_TV1_NOR.png) | ![](images/sym_TV1_TG.png) | ![](images/sym_TV1_INV_QB.png) | ![](images/sym_MS_DFF_SetReset.png) |

**Testbench schematic** (dùng để đo bằng ADE L, [3. Mô phỏng](3_mo_phong.md): nguồn riêng cho DUT `VDD`, clock `VDDCK`, tải `VDDL`; clock qua 2 INV_CLK; mỗi Q tải 1 INV_X1, mỗi V tải 4 INV_X1; biến thiết kế `tclk`, `trf`, `lp`):

![tb_TSPC_LFSR_8bit](images/sch_tb_TSPC_LFSR_8bit.png)

<details>
<summary>tb_TSPC_CFSR_8bit và tb_LT_RTPG_8bit</summary>

![tb_TSPC_CFSR_8bit](images/sch_tb_TSPC_CFSR_8bit.png)

![tb_LT_RTPG_8bit](images/sch_tb_LT_RTPG_8bit.png)

</details>

## 2.7. Thư viện Virtuoso `tv4`

Thư viện `tv4` (gắn gpdk090) có 40 cell (bản sao cell TV1, TV2, TV3; cell TV4; các khối trên và biến thể dùng để so sánh) và 14 testbench schematic dùng cho ADE L. Cell của TV4 và bản sao cell TV1 vẽ tự động từ chính các netlist đã mô phỏng (mục 2.6, [3. Mô phỏng, mục 3.6](3_mo_phong.md#36-virtuoso-thư-viện-tv4)); cell của TV2, TV3 chép nguyên từ thư viện của hai bạn. Kết quả 07/12/2026: 15 cell của TV4 và 3 testbench schCheck 0 lỗi 0 cảnh báo, netlist khớp netlist gốc.
