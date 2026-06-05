package fifo_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  typedef enum {FIFO_PUSH, FIFO_POP, FIFO_BOTH, FIFO_IDLE, FIFO_RESET} fifo_op_e;

  class fifo_item extends uvm_sequence_item;
    rand fifo_op_e op;
    rand bit [31:0] data;
    constraint op_dist {
      op dist {FIFO_PUSH := 40, FIFO_POP := 35, FIFO_BOTH := 15, FIFO_IDLE := 8, FIFO_RESET := 2};
    }
    `uvm_object_utils_begin(fifo_item)
      `uvm_field_enum(fifo_op_e, op, UVM_ALL_ON)
      `uvm_field_int(data, UVM_ALL_ON)
    `uvm_object_utils_end
    function new(string name = "fifo_item");
      super.new(name);
    endfunction
  endclass

  class fifo_random_seq extends uvm_sequence #(fifo_item);
    `uvm_object_utils(fifo_random_seq)
    rand int unsigned n_items = 250;
    function new(string name = "fifo_random_seq");
      super.new(name);
    endfunction
    task body();
      repeat (n_items) begin
        fifo_item item = fifo_item::type_id::create("item");
        start_item(item);
        assert(item.randomize());
        finish_item(item);
      end
    endtask
  endclass

  class fifo_sequencer extends uvm_sequencer #(fifo_item);
    `uvm_component_utils(fifo_sequencer)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
  endclass

  class fifo_driver extends uvm_driver #(fifo_item);
    `uvm_component_utils(fifo_driver)
    virtual fifo_if.drv vif;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(virtual fifo_if.drv)::get(this, "", "vif", vif)) begin
        `uvm_fatal("NOVIF", "fifo_driver missing virtual interface")
      end
    endfunction
    task run_phase(uvm_phase phase);
      fifo_item tr;
      vif.drv_cb.push <= 0;
      vif.drv_cb.pop <= 0;
      vif.drv_cb.wdata <= '0;
      forever begin
        seq_item_port.get_next_item(tr);
        @(vif.drv_cb);
        unique case (tr.op)
          FIFO_PUSH: begin vif.drv_cb.push <= 1; vif.drv_cb.pop <= 0; vif.drv_cb.wdata <= tr.data; end
          FIFO_POP:  begin vif.drv_cb.push <= 0; vif.drv_cb.pop <= 1; end
          FIFO_BOTH: begin vif.drv_cb.push <= 1; vif.drv_cb.pop <= 1; vif.drv_cb.wdata <= tr.data; end
          default:   begin vif.drv_cb.push <= 0; vif.drv_cb.pop <= 0; end
        endcase
        seq_item_port.item_done();
      end
    endtask
  endclass

  class fifo_observed extends uvm_sequence_item;
    bit push;
    bit pop;
    bit full;
    bit empty;
    bit [31:0] wdata;
    bit [31:0] rdata;
    `uvm_object_utils(fifo_observed)
    function new(string name = "fifo_observed");
      super.new(name);
    endfunction
  endclass

  class fifo_monitor extends uvm_component;
    `uvm_component_utils(fifo_monitor)
    virtual fifo_if.mon vif;
    uvm_analysis_port #(fifo_observed) ap;
    covergroup fifo_cg @(posedge vif.mon_cb);
      option.per_instance = 1;
      cp_push: coverpoint vif.mon_cb.push;
      cp_pop: coverpoint vif.mon_cb.pop;
      cp_count: coverpoint vif.mon_cb.count {
        bins empty = {0};
        bins low[] = {[1:3]};
        bins mid = {[4:12]};
        bins full = {16};
      }
      x_op_count: cross cp_push, cp_pop, cp_count;
    endgroup
    function new(string name, uvm_component parent);
      super.new(name, parent);
      ap = new("ap", this);
    endfunction
    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(virtual fifo_if.mon)::get(this, "", "vif", vif)) begin
        `uvm_fatal("NOVIF", "fifo_monitor missing virtual interface")
      end
      fifo_cg = new();
    endfunction
    task run_phase(uvm_phase phase);
      forever begin
        @(vif.mon_cb);
        if (vif.mon_cb.rst_n) begin
          fifo_observed obs = fifo_observed::type_id::create("obs");
          obs.push = vif.mon_cb.push;
          obs.pop = vif.mon_cb.pop;
          obs.full = vif.mon_cb.full;
          obs.empty = vif.mon_cb.empty;
          obs.wdata = vif.mon_cb.wdata;
          obs.rdata = vif.mon_cb.rdata;
          ap.write(obs);
        end
      end
    endtask
  endclass

  class fifo_scoreboard extends uvm_component;
    `uvm_component_utils(fifo_scoreboard)
    uvm_analysis_imp #(fifo_observed, fifo_scoreboard) imp;
    bit [31:0] model_q[$];
    function new(string name, uvm_component parent);
      super.new(name, parent);
      imp = new("imp", this);
    endfunction
    function void write(fifo_observed obs);
      if (obs.pop && !obs.empty) begin
        bit [31:0] expected = model_q.pop_front();
        if (obs.rdata !== expected) begin
          `uvm_error("ORDER", $sformatf("Expected 0x%08x, got 0x%08x", expected, obs.rdata))
        end
      end
      if (obs.push && !obs.full) begin
        model_q.push_back(obs.wdata);
      end
    endfunction
  endclass

  class fifo_agent extends uvm_component;
    `uvm_component_utils(fifo_agent)
    fifo_sequencer seqr;
    fifo_driver    drv;
    fifo_monitor   mon;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      seqr = fifo_sequencer::type_id::create("seqr", this);
      drv  = fifo_driver::type_id::create("drv", this);
      mon  = fifo_monitor::type_id::create("mon", this);
    endfunction
    function void connect_phase(uvm_phase phase);
      drv.seq_item_port.connect(seqr.seq_item_export);
    endfunction
  endclass

  class fifo_env extends uvm_env;
    `uvm_component_utils(fifo_env)
    fifo_agent agent;
    fifo_scoreboard sb;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      agent = fifo_agent::type_id::create("agent", this);
      sb = fifo_scoreboard::type_id::create("sb", this);
    endfunction
    function void connect_phase(uvm_phase phase);
      agent.mon.ap.connect(sb.imp);
    endfunction
  endclass

  class fifo_random_test extends uvm_test;
    `uvm_component_utils(fifo_random_test)
    fifo_env env;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      env = fifo_env::type_id::create("env", this);
    endfunction
    task run_phase(uvm_phase phase);
      fifo_random_seq seq = fifo_random_seq::type_id::create("seq");
      phase.raise_objection(this);
      seq.start(env.agent.seqr);
      phase.drop_objection(this);
    endtask
  endclass
endpackage

