//==================================================================
// Driver
//------------------------------------------------------------------
// NOTE: We hold the stimulus for a fixed number of clocks, long enough for the
//       master's IDLE->SETUP->ENABLE walk to finish and settle, then sample the outputs.
// NOTE: READ_WRITE polarity is flipped. In DUT READ_WRITE = 0 means WRITE and READ_WRITE = 1 means READ 
//       So we drive vif.READ_WRITE <= ~t.write.
//==================================================================

class my_driver extends uvm_driver #(trans);
  `uvm_component_utils(my_driver)
  virtual apb_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif))
      `uvm_fatal("DRV", "No virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
    trans t;
    vif.transfer <= 0;
    wait (vif.PRESETn);
    forever begin
      seq_item_port.get_next_item(t);
      @(posedge vif.PCLK);
      vif.transfer        <= 1;
      vif.READ_WRITE      <= ~t.write;          // 0 = write, 1 = read on DUT
      vif.apb_write_paddr <= t.addr;
      vif.apb_read_paddr  <= t.addr;
      vif.apb_write_data  <= t.wdata;

      repeat (4) @(posedge vif.PCLK);           // let IDLE->SETUP->ENABLE settle

      if (!t.write) t.rdata = vif.apb_read_data_out;

      vif.transfer <= 0;
      @(posedge vif.PCLK);                      // 1 idle cycle -> FSM drops back to IDLE
      seq_item_port.item_done();
    end
  endtask
endclass
