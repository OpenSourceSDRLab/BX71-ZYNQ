module checksum(
    input [3:0]ver, //Version
    input [3:0]hdr_len,//Header length
    input [7:0]tos, //Type of service
    input [15:0]total_len,  //IP Total length
    input [15:0]id, //Fragment flags
    input [15:0]offset, //Offset
    input [7:0]ttl, //Time to live
    input [7:0]protocol, //Upper-layer protocol
    input [31:0]src_ip, //Source IP address
    input [31:0]dst_ip, //Destination IP address
    
    output [15:0]checksum_result //Checksum
);

    
    wire [31:0]suma,sumb;

    assign suma = {ver,hdr_len,tos} + total_len + id 
                        + offset + {ttl,protocol} + src_ip[31:16]
                        + src_ip[15:0] + dst_ip[31:16] + dst_ip[15:0];
    
    assign sumb = (suma[31:16] + suma[15:0]);
    
    assign checksum_result = sumb[31:16]? 
                            ~(sumb[31:16] + sumb[15:0]):
                            ~sumb[15:0];

endmodule
