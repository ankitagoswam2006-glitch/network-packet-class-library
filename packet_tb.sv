module packet_tb;
  import packet_pkg::*;

  Packet packet_queue[$];
  Packet p0;
  Packet shallow_p1;
  Packet deep_p2;
  ErrorPacket err_pkt;
  BigPacket big_pkt;
  Packet temp;

  initial begin
    $display("==================================================");
    $display("       NETWORK PACKET CLASS LIBRARY TEST");
    $display("==================================================");

    // Create one object from each class.
    p0 = new(32'h1000_0001, 32'hAAAA_5555,
             new(16'd1111, 16'd2222, 8'd6));

    err_pkt = new(32'h2000_0002, 32'hDEAD_BEEF, 1'b1,
                  new(16'd3333, 16'd4444, 8'd17));

    big_pkt = new(32'h3000_0003, 32'h1234_5678, 3,
                  new(16'd5555, 16'd6666, 8'd1));
    big_pkt.payload[0] = 8'hA1;
    big_pkt.payload[1] = 8'hB2;
    big_pkt.payload[2] = 8'hC3;

    // Store base and derived objects in a queue of Packet handles.
    packet_queue.push_back(p0);
    packet_queue.push_back(err_pkt);
    packet_queue.push_back(big_pkt);

    $display("\n--- POLYMORPHIC PRINT: QUEUE CONTENTS ---");
    foreach (packet_queue[i]) begin
      $display("\nQueue element %0d:", i);
      packet_queue[i].print();
    end

    // Demonstrate shallow copy:
    // A new Packet object is created, but its Header handle is shared.
    shallow_p1 = new(p0.addr, p0.data);
    shallow_p1.header = p0.header;

    // Demonstrate deep copy through the virtual copy() method.
    deep_p2 = p0.copy();

    $display("\n--- BEFORE HEADER MODIFICATION ---");
    $display("Original packet header:");
    p0.header.print();
    $display("Shallow copy header:");
    shallow_p1.header.print();
    $display("Deep copy header:");
    deep_p2.header.print();

    // Change the original object's nested Header.
    $display("\n--- MODIFY ORIGINAL HEADER ---");
    p0.header.src_port = 16'd9999;
    p0.header.dst_port = 16'd8888;
    p0.header.protocol = 8'd99;

    $display("\nOriginal packet after modification:");
    p0.print();

    $display("\nShallow copy after original Header modification:");
    shallow_p1.print();

    $display("\nDeep copy after original Header modification:");
    deep_p2.print();

    $display("\n--- COPY RESULT ---");
    $display("Shallow copy shares the Header handle, so its Header changes.");
    $display("Deep copy owns a separate Header object, so it stays unchanged.");

    // Demonstrate $cast with a Packet handle referring to a BigPacket.
    temp = packet_queue[2];
    if ($cast(big_pkt, temp))
      $display("\n$cast SUCCESS: queue element 2 is a BigPacket.");
    else
      $display("\n$cast FAILED: queue element 2 is not a BigPacket.");

    $display("\n==================================================");
    $display("                 TEST COMPLETED");
    $display("==================================================");
    $finish;
  end
endmodule
