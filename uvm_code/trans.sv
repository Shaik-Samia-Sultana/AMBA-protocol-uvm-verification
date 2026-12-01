`include "uvm_macros.svh"
import uvm_pkg::*;

//==================================================================
// Transaction Class
//------------------------------------------------------------------
// NOTE 1: address is 9 bits here, not 8. Bit[8] of the address is
//         the slave select (0 -> slave1, 1 -> slave2); bits[7:0] are
//         the offset inside that slave's 64-word memory.

class trans extends uvm_sequence_item;
  rand bit       write;     // 1 = write, 0 = read  
  rand bit [8:0] addr;      // bit[8] = slave select, bits[7:0] = offset
  rand bit [7:0] wdata;     // data to write
  bit [7:0]      rdata;     // data read back (read from slave)

  `uvm_object_utils_begin(trans)
    `uvm_field_int(write,  UVM_ALL_ON)
    `uvm_field_int(addr,   UVM_ALL_ON)
    `uvm_field_int(wdata,  UVM_ALL_ON)
    `uvm_field_int(rdata,  UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "trans");
    super.new(name);
  endfunction
endclass
