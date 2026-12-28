`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// 1. Interface
// ============================================================
interface cdc_if (
  input logic clk_a, input logic rst_a_n,
  input logic clk_b, input logic rst_b_n
);
  logic [7:0] data_in;
  logic       data_valid_in;
  logic       data_ready_out;
  logic [7:0] data_out;
  logic       data_out_valid;
endinterface

// ============================================================
// 2. Driver class — sends random data on clk_a side
// ============================================================
class cdc_driver extends uvm_component;
  `uvm_component_utils(cdc_driver)

  virtual cdc_if vif;
  int num_transfers = 200; // start small for first run

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    if (!uvm_config_db#(virtual cdc_if)::get(this, "", "vif", vif))
      `uvm_fatal("DRV", "Didn't get virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
  phase.raise_objection(this);

  vif.data_valid_in <= 0;

  wait (vif.rst_a_n == 1);
  @(posedge vif.clk_a);

  repeat (num_transfers) begin
    repeat ($urandom_range(0,4)) @(posedge vif.clk_a);

    @(posedge vif.clk_a);
    wait (vif.data_ready_out);
    vif.data_in       <= $urandom_range(0, 255);
    vif.data_valid_in <= 1;

    @(posedge vif.clk_a);
    vif.data_valid_in <= 0;

    wait (vif.data_ready_out);
  end

  #200;
  phase.drop_objection(this);
endtask
endclass

// ============================================================
// 3. Checker class — watches both sides, compares
// ============================================================
class cdc_checker extends uvm_component;
  `uvm_component_utils(cdc_checker)

  virtual cdc_if vif;
  int num_transfers = 200; // must match driver's num_transfers

  bit [7:0] expected_q[$];
  int matched = 0;
  int errors  = 0;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    if (!uvm_config_db#(virtual cdc_if)::get(this, "", "vif", vif))
      `uvm_fatal("CHK", "Didn't get virtual interface")
  endfunction

  task watch_sender();
    forever begin
      @(posedge vif.clk_a);
      if (vif.data_valid_in && vif.data_ready_out) begin
        expected_q.push_back(vif.data_in);
      end
    end
  endtask

  task watch_receiver();
    bit [7:0] exp_val;
    int received = 0;
    forever begin
      @(posedge vif.clk_b);
      if (vif.data_out_valid) begin
        exp_val = expected_q.pop_front();
        if (vif.data_out !== exp_val) begin
          `uvm_error("CHK", $sformatf("MISMATCH: expected %0h, got %0h", exp_val, vif.data_out))
          errors++;
        end else begin
          matched++;
        end
        received++;
        if (received == num_transfers)
          `uvm_info("CHK", $sformatf("All %0d transfers checked. Matched=%0d Errors=%0d",
                     num_transfers, matched, errors), UVM_LOW)
      end
    end
  endtask

  task run_phase(uvm_phase phase);
    fork
      watch_sender();
      watch_receiver();
    join_none
  endtask
endclass

// ============================================================
// 4. Test class — creates driver + checker
// ============================================================
class simple_test extends uvm_test;
  `uvm_component_utils(simple_test)

  cdc_driver  drv;
  cdc_checker chk;

  function new(string name = "simple_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    drv = cdc_driver::type_id::create("drv", this);
    chk = cdc_checker::type_id::create("chk", this);
  endfunction
endclass

// ============================================================
// 5. Top module — clocks, reset, DUT instantiation, UVM launch
// ============================================================
module tb_top;
  logic clk_a = 0, clk_b = 0;
  logic rst_a_n = 0, rst_b_n = 0;

  always #5.0 clk_a = ~clk_a;
  always #7.3 clk_b = ~clk_b;

  cdc_if intf (clk_a, rst_a_n, clk_b, rst_b_n);

  cdc_top #(.DATA_WIDTH(8)) dut (
    .clk_a          (clk_a),
    .rst_a_n        (rst_a_n),
    .data_in        (intf.data_in),
    .data_valid_in  (intf.data_valid_in),
    .data_ready_out (intf.data_ready_out),
    .clk_b          (clk_b),
    .rst_b_n        (rst_b_n),
    .data_out       (intf.data_out),
    .data_out_valid (intf.data_out_valid)
  );

  initial begin
    rst_a_n = 0;
    rst_b_n = 0;
    #23 rst_a_n = 1;
    #31 rst_b_n = 1;
  end

  initial begin
    uvm_config_db#(virtual cdc_if)::set(null, "*", "vif", intf);
    run_test("simple_test");
  end
endmodule