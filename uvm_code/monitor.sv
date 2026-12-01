//==================================================================
// Monitor
//------------------------------------------------------------------
// COVERAGE:
//   cp_slave    : which slave was addressed (addr[8])
//                   slave1 -> addr[8] == 0,  slave2 -> addr[8] == 1
//   cp_rw       : transfer direction (our convention: write=1, read=0)
//   cx_slave_rw : cross -> slave1_write, slave1_read,
//                          slave2_write, slave2_read
//==================================================================

class my_monitor extends uvm_component;
  `uvm_component_utils(my_monitor)
  uvm_analysis_port #(trans) ap;
  virtual apb_if vif;

  // ---- coverage sample variables ----
  bit cov_slave;   // 0 = slave1, 1 = slave2
  bit cov_rw;      // 1 = write,  0 = read

  covergroup apb_cg;
    option.per_instance = 1;  //reports coverage of every transaction
    option.name         = "apb_cg";

    cp_slave : coverpoint cov_slave {
      bins slave1 = {1'b0};
      bins slave2 = {1'b1};
    }

    cp_rw : coverpoint cov_rw {
      bins write = {1'b1};
      bins read  = {1'b0};
    }

    cx_slave_rw : cross cp_slave, cp_rw;
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap     = new("ap", this);
    apb_cg = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif))
      `uvm_fatal("MON", "No virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
    trans t;
    forever begin
      @(posedge vif.transfer);                  // a new transaction just started
      repeat (4) @(posedge vif.PCLK);            // same settle time as the driver

      t = trans::type_id::create("t", this);
      t.write  = ~vif.READ_WRITE;                // back to our own write=1/read=0 convention
      t.addr   = vif.READ_WRITE ? vif.apb_read_paddr : vif.apb_write_paddr;
      t.wdata  = vif.apb_write_data;
      t.rdata  = vif.apb_read_data_out;

      // ---- sample functional coverage ----
      cov_slave = t.addr[8];
      cov_rw    = t.write;
      apb_cg.sample();

      ap.write(t);

      @(negedge vif.transfer);                   // don't re-trigger on the same transfer
    end
  endtask

  // Print coverage numbers at the end of simulation
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("COV",
      $sformatf("Overall apb_cg coverage = %0.2f%%", apb_cg.get_inst_coverage()),
      UVM_LOW)
    `uvm_info("COV",
      $sformatf("  cp_slave    = %0.2f%%", apb_cg.cp_slave.get_inst_coverage()),
      UVM_LOW)
    `uvm_info("COV",
      $sformatf("  cp_rw       = %0.2f%%", apb_cg.cp_rw.get_inst_coverage()),
      UVM_LOW)
    `uvm_info("COV",
      $sformatf("  cx_slave_rw = %0.2f%%", apb_cg.cx_slave_rw.get_inst_coverage()),
      UVM_LOW)
  endfunction
endclass
