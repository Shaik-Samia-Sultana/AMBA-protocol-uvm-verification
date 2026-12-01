//==================================================================
// Scoreboard
//------------------------------------------------------------------
// Reference memory keyed by the full 9-bit address (so slave1's
// addr 3 and slave2's addr 3 -- i.e. 9'd3 and 9'd259 -- are tracked
// separately, since they're physically different memories).
//
// NOTE  : slave1.v/slave2.v do not initialize their memories. A
//         read of an address that was never written returns X on
//         real hardware/sim too, so comparing it against an assumed
//         0 would be a false failure, not a real bug. We simply skip
//         the check (with an info message) until that address has
//         been written at least once.
//==================================================================

class my_scoreboard extends uvm_component;
  `uvm_component_utils(my_scoreboard)
  uvm_analysis_imp #(trans, my_scoreboard) actual_imp;
  bit [7:0] mem [bit [8:0]];

  function new(string name, uvm_component parent);
    super.new(name, parent);
    actual_imp = new("actual_imp", this);
  endfunction

  function void write(trans t);
    if (t.write) begin
      mem[t.addr] = t.wdata;
      `uvm_info("SCOREBOARD",
        $sformatf("WRITE addr=%0d (slave%0d) data=%0d", t.addr[7:0], t.addr[8] + 1, t.wdata),
        UVM_LOW)
    end
    else begin
      if (!mem.exists(t.addr))
        `uvm_info("SCOREBOARD",
          $sformatf("READ addr=%0d (slave%0d) before any write -- skipping check", t.addr[7:0], t.addr[8] + 1),
          UVM_LOW)
      else if (mem[t.addr] !== t.rdata)
        `uvm_error("SCOREBOARD",
          $sformatf("Mismatch: addr=%0d expected=%0d got=%0d", t.addr, mem[t.addr], t.rdata))
      else
        `uvm_info("SCOREBOARD",
          $sformatf("Match! addr=%0d (slave%0d) data=%0d", t.addr[7:0], t.addr[8] + 1, t.rdata),
          UVM_LOW)
    end
  endfunction
endclass
