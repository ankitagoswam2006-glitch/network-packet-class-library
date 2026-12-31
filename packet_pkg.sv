package packet_pkg;

  // Header is a separate class used as a nested object inside Packet.
  class Header;
    bit [15:0] src_port;
    bit [15:0] dst_port;
    bit [7:0]  protocol;

    function new(bit [15:0] src_port = 16'd1000,
                 bit [15:0] dst_port = 16'd2000,
                 bit [7:0] protocol = 8'd6);
      this.src_port = src_port;
      this.dst_port = dst_port;
      this.protocol = protocol;
    endfunction

    function Header copy();
      Header h;
      h = new(this.src_port, this.dst_port, this.protocol);
      return h;
    endfunction

    function void print();
      $display("    Header: src_port=%0d dst_port=%0d protocol=%0d",
               src_port, dst_port, protocol);
    endfunction
  endclass


  // Base class
  class Packet;
    bit [31:0] addr;
    bit [31:0] data;
    Header header;

    function new(bit [31:0] addr = 32'h0000_0000,
                 bit [31:0] data = 32'h0000_0000,
                 Header header = null);
      this.addr = addr;
      this.data = data;

      if (header == null)
        this.header = new();
      else
        this.header = header;
    endfunction

    virtual function void print();
      $display("Packet:");
      $display("  addr=0x%08h data=0x%08h", addr, data);
      if (header != null)
        header.print();
      else
        $display("    Header: null");
    endfunction

    // Returns an independent base Packet with a deep-copied Header.
    virtual function Packet copy();
      Packet p;
      p = new(this.addr, this.data);
      if (this.header != null)
        p.header = this.header.copy();
      return p;
    endfunction
  endclass


  // Derived class 1
  class ErrorPacket extends Packet;
    bit error_flag;

    function new(bit [31:0] addr = 32'h0000_0000,
                 bit [31:0] data = 32'h0000_0000,
                 bit error_flag = 1'b1,
                 Header header = null);
      super.new(addr, data, header);
      this.error_flag = error_flag;
    endfunction

    virtual function void print();
      $display("ErrorPacket:");
      super.print();
      $display("  error_flag=%0b", error_flag);
    endfunction

    virtual function Packet copy();
      ErrorPacket ep;
      ep = new(this.addr, this.data, this.error_flag);
      if (this.header != null)
        ep.header = this.header.copy();
      return ep;
    endfunction
  endclass


  // Derived class 2
  class BigPacket extends Packet;
    bit [7:0] payload[];

    function new(bit [31:0] addr = 32'h0000_0000,
                 bit [31:0] data = 32'h0000_0000,
                 int unsigned payload_size = 4,
                 Header header = null);
      super.new(addr, data, header);
      payload = new[payload_size];
      foreach (payload[i])
        payload[i] = i;
    endfunction

    virtual function void print();
      $display("BigPacket:");
      super.print();
      $display("  payload_size=%0d", payload.size());
      foreach (payload[i])
        $display("  payload[%0d]=0x%02h", i, payload[i]);
    endfunction

    virtual function Packet copy();
      BigPacket bp;
      bp = new(this.addr, this.data, 0);
      if (this.header != null)
        bp.header = this.header.copy();

      bp.payload = new[this.payload.size()];
      foreach (this.payload[i])
        bp.payload[i] = this.payload[i];

      return bp;
    endfunction
  endclass

endpackage
