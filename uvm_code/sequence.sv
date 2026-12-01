//==================================================================
// Sequence
//------------------------------------------------------------------
// Offsets kept to [0:7] so random reads have a good chance of landing on an address that was already written
//==================================================================

class my_sequence extends uvm_sequence #(trans);
  `uvm_object_utils(my_sequence)

  function new(string name = "my_sequence");
    super.new(name);
  endfunction

  task body();
    trans t;
    repeat (40) begin
      t = trans::type_id::create("t");
      start_item(t);
      if (!t.randomize() with { addr[7:0] inside {[0:7]}; })
        `uvm_error("SEQ", "Randomization failed")
      finish_item(t);
    end
  endtask
endclass
