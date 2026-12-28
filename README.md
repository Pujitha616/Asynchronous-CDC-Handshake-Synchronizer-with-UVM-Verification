CDC-Synchronizer-Verification-Directed-Verilog-and-UVM
A Verilog design that safely transfers an 8-bit data bus between two independent clock domains using a 4-phase request/acknowledge handshake and double flip-flop synchronizers.

Verified with both a directed Verilog testbench and a UVM-based SystemVerilog testbench.

Why this exists
Signals moving between two clocks that aren't related can cause metastability — an unpredictable, unstable output. This project shows the standard fix.

Single-bit control signals (req, ack) -> passed through a 2-flip-flop synchronizer. The 8-bit data bus -> not synchronized directly. It's held stable by the sender for the whole handshake, so the receiver can safely read it once the handshake confirms it's ready.

How the transfer works
Sender loads data, raises req, and holds both steady. req crosses into the receiver's clock domain through the synchronizer (2-cycle delay). Receiver sees req, grabs the data, raises ack. ack crosses back through a second synchronizer. Sender sees ack, drops req — everything resets and the cycle repeats for the next transfer.

Files
File	What it does
sync_2ff.v	2-flip-flop synchronizer for single-bit signals
cdc_handshake.v	Sender + receiver FSMs implementing the handshake
cdc_top.v	Top-level wrapper
tb_cdc.v	Self-checking directed Verilog testbench
uvm_tb/	UVM-based testbench (see below)
Verification — v1: Directed Verilog testbench
Verified with 2000 randomized transfers, using two clocks running at unrelated speeds — 0 errors.

Verification — v2: UVM testbench
Re-verified the same design using a UVM-based SystemVerilog testbench instead of the directed Verilog TB — moved to a class-based, uvm_component-driven setup with randomized stimulus and a self-checking queue-based checker.

Environment (uvm_component-based, no sequences/agent yet):

cdc_driver — drives randomized 8-bit data + data_valid_in on the clk_a side, respects data_ready_out handshake before asserting/deasserting valid
cdc_checker — acts as monitor + scoreboard combined. Watches the sender side and pushes every accepted value into an expected-value queue; watches the receiver side, pops the queue, and compares against data_out on every data_out_valid pulse
simple_test — uvm_test that instantiates the driver and checker directly (no sequencer/agent/env layer yet)
tb_top — generates clk_a (#5) and clk_b (#7.3, an unrelated frequency), staggers rst_a_n/rst_b_n, instantiates the DUT, connects the virtual interface via uvm_config_db, and calls run_test
What was randomized:

Data value on every transfer ($urandom_range(0,255))
Gap between transfers ($urandom_range(0,4) clk_a cycles), so transfers aren't evenly spaced
**Result:**UVM_INFO @ 0: reporter [RNTST] Running test simple_test... UVM_INFO testbench.sv(109) @ 26565000: uvm_test_top.chk [CHK] All 200 transfers checked. Matched=200 Errors=0 UVM_INFO /apps/vcsmx/vcs/X-2025.06-SP1//etc/uvm-1.2/src/base/uvm_objection.svh(1276) @ 26715000: reporter [TEST_DONE] 'run' phase is ready to proceed to the 'extract' phase UVM_INFO /apps/vcsmx/vcs/X-2025.06-SP1//etc/uvm-1.2/src/base/uvm_report_server.svh(904) @ 26715000: reporter [UVM/REPORT/SERVER] --- UVM Report Summary ---

** Report counts by severity UVM_INFO : 4 UVM_WARNING : 0 UVM_ERROR : 0 UVM_FATAL : 0 ** Report counts by id [CHK] 1 [RNTST] 1 [TEST_DONE] 1 [UVM/RELNOTES] 1

$finish called from file "/apps/vcsmx/vcs/X-2025.06-SP1//etc/uvm-1.2/src/base/uvm_root.svh", line 532. $finish at simulation time 26715000 V C S S i m u l a t i o n R e p o r t Time: 26715000 ps CPU Time: 0.500 seconds; Data structure size: 0.2Mb

Files (UVM)
Currently a single file (tb_top.sv) containing all UVM classes and the top module:

Section in file	What it does
cdc_if	Interface connecting TB to DUT (clk/rst for both domains, data signals)
cdc_driver	uvm_component — drives randomized data on the clk_a side
cdc_checker	uvm_component — monitor + scoreboard combined, self-checks via expected-value queue
simple_test	uvm_test — builds driver + checker
tb_top	Testbench top — clocks, reset, DUT instantiation, config_db, run_test
UVM TB (EDA Playground):
https://www.edaplayground.com/x/ckZ2

