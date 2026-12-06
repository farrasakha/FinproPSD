# Virtual Pet FPGA - Zybo Z7-10

Final project Perancangan Sistem Digital. Hewan peliharaan digital yang seluruh logika game-nya ditulis dalam VHDL di PL, dengan tampilan terminal dari PS (ARM) lewat AXI-Lite.

## Struktur

```
rtl/          modul VHDL (pet_pkg, life_fsm, stat_unit, ..., pet_core, pet_top)
ip/           pet_axi.vhd, AXI-Lite slave yang membungkus pet_core
tb/           testbench self-checking tiap modul + tb_pet_core
constraints/  zybo_z7_10_plonly.xdc dan zybo_z7_10_ps.xdc
vitis/src/    program C untuk PS (main.c, display.c, pet_regs.h)
vitis/mock/   versi laptop tampilan terminal dengan data palsu
docs/         regmap.md, naskah demo
report/       laporan, gambar, screenshot waveform
```

## Kontrol di board

| Input | Fungsi |
| --- | --- |
| BTN0 / BTN1 / BTN2 / BTN3 | Makan / Main / Tidur-Bangun / Obat |
| SW0 | Reset (naikkan lalu turunkan) |
| SW1 | Mode cepat x10 |
| SW2 | Pause |
| LD0-LD3 | Kenyang / Senang / Energi / Kesehatan di bawah 30 |
| LD6 (RGB) | Kuning telur, biru tidur, mati kabur; saat bangun: hijau senang, cyan normal, merah sedih |

## Build versi PL-only

1. Vivado: buat project untuk `xc7z010clg400-1`, tambahkan semua file `rtl/` (pet_pkg.vhd lebih dulu).
2. Tambahkan `constraints/zybo_z7_10_plonly.xdc`. Top module: `pet_top`.
3. Generate Bitstream, lalu program lewat Hardware Manager.

## Build versi PS+PL

1. Package `ip/pet_axi.vhd` + semua file `rtl/` sebagai custom IP.
2. Block design: Zynq PS + pet_axi + AXI Interconnect + Processor System Reset. Port `btn`, `sw`, `led`, `rgb` dijadikan external.
3. Tambahkan `constraints/zybo_z7_10_ps.xdc`, buat HDL wrapper, Generate Bitstream, Export Hardware (include bitstream).
4. Vitis: platform dari file .xsa, aplikasi standalone kosong, salin isi `vitis/src/`, build, lalu Run.
5. Buka PuTTY/Tera Term di port COM board, baud 115200.

## Simulasi

Setiap testbench di `tb/` memakai `assert` dan mencetak `... finished` di akhir. Tidak ada pesan `Error` berarti lolos. Testbench memakai `CLK_FREQ => 10` sehingga 1 detik permainan = 10 clock.

## Tampilan terminal di laptop

```
cd vitis/mock
gcc -I../src ../src/display.c mock_main.c -o mock
./mock
```
