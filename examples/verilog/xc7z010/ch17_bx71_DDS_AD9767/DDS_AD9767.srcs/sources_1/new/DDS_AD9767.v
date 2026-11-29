`timescale 1ns / 1ps

//`define sim

module DDS_AD9767(
    Clk,
    Reset_n,
    DataA,
    ClkA,
    WRTA,
    DataB,
    WRTB,
    ClkB
);
    input Clk;
    input Reset_n;
    output [13:0]DataA;
    output ClkA;
    output WRTA;
    output [13:0]DataB;
    output ClkB;
    output WRTB;
    
    wire CLK125M;
    assign ClkA = CLK125M;
    assign ClkB = CLK125M;
    assign WRTA = ClkA;
    assign WRTB = ClkB;  
    
    reg [31:0]FwordA,FwordB;
    reg [11:0]PwordA,PwordB;
    reg [1:0]Mode_SelA;
    reg [1:0]Mode_SelB;
    reg [2:0]CHA_Fword_Sel;
    reg [2:0]CHB_Fword_Sel;
    
    reg [2:0]CHA_Pword_Sel;
    reg [2:0]CHB_Pword_Sel;
   
    ila_0 your_instance_name (
        .clk(Clk), // input wire clk
        .probe0(DataA), // input wire [13:0] probe0
        .probe1(DataB) // input wire [13:0] probe1	
    );
   
    MMCM MMCM(
        .clk_out1(CLK125M),
        .resetn(Reset_n), 
        .locked(),
        .clk_in1(Clk)
    );
   
    DDS_Module DDS_ModuleA(
        .Clk(CLK125M),
        .Reset_n(Reset_n),
        .Mode_Sel(Mode_SelA),
        .Fword(FwordA),
        .Pword(PwordA),
        .Data(DataA)
    );
    
    DDS_Module DDS_ModuleB(
        .Clk(CLK125M),
        .Reset_n(Reset_n),
        .Mode_Sel(Mode_SelB),
        .Fword(FwordB),
        .Pword(PwordB),
        .Data(DataB)
    ); 
    
    wire CHA_Fword_flag;
    wire CHB_Fword_flag;
    wire CHA_Pword_flag;
    wire CHB_Pword_flag;
    wire Mode_SelA_flag;
    wire Mode_SelB_flag;
    
    vio_0 vio (
        .clk(CLK125M),                // input wire clk
        .probe_out0(CHA_Fword_flag),  // output wire [0 : 0] probe_out0
        .probe_out1(CHB_Fword_flag),  // output wire [0 : 0] probe_out1
        .probe_out2(CHA_Pword_flag),  // output wire [0 : 0] probe_out2
        .probe_out3(CHB_Pword_flag),  // output wire [0 : 0] probe_out3
        .probe_out4(Mode_SelA_flag),  // output wire [0 : 0] probe_out4
        .probe_out5(Mode_SelB_flag)  // output wire [0 : 0] probe_out5
    );
    
    //��flag�źŴ����ģ����������ؼ��
    reg CHA_Fword_flag_reg0,CHA_Fword_flag_reg1;
    reg CHB_Fword_flag_reg0,CHB_Fword_flag_reg1;
    reg CHA_Pword_flag_reg0,CHA_Pword_flag_reg1;
    reg CHB_Pword_flag_reg0,CHB_Pword_flag_reg1;
    reg Mode_SelA_flag_reg0,Mode_SelA_flag_reg1;
    reg Mode_SelB_flag_reg0,Mode_SelB_flag_reg1;
    
    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)begin
        CHA_Fword_flag_reg0 <= 0;
        CHA_Fword_flag_reg1 <= 0;
    end
    else begin
        CHA_Fword_flag_reg0 <= CHA_Fword_flag;
        CHA_Fword_flag_reg1 <= CHA_Fword_flag_reg0;
    end
    
    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)begin
        CHB_Fword_flag_reg0 <= 0;
        CHB_Fword_flag_reg1 <= 0;
    end
    else begin
        CHB_Fword_flag_reg0 <= CHB_Fword_flag;
        CHB_Fword_flag_reg1 <= CHB_Fword_flag_reg0;
    end
    
    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)begin
        CHA_Pword_flag_reg0 <= 0;
        CHA_Pword_flag_reg1 <= 0;
    end
    else begin
        CHA_Pword_flag_reg0 <= CHA_Pword_flag;
        CHA_Pword_flag_reg1 <= CHA_Pword_flag_reg0;
    end   
    
    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)begin
        CHB_Pword_flag_reg0 <= 0;
        CHB_Pword_flag_reg1 <= 0;
    end
    else begin
        CHB_Pword_flag_reg0 <= CHB_Pword_flag;
        CHB_Pword_flag_reg1 <= CHB_Pword_flag_reg0;
    end      

    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)begin
        Mode_SelA_flag_reg0 <= 0;
        Mode_SelA_flag_reg1 <= 0;
    end
    else begin    
        Mode_SelA_flag_reg0 <= Mode_SelA_flag;
        Mode_SelA_flag_reg1 <= Mode_SelA_flag_reg0;
    end       
    
    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)begin
        Mode_SelB_flag_reg0 <= 0;
        Mode_SelB_flag_reg1 <= 0;
    end
    else begin
        Mode_SelB_flag_reg0 <= Mode_SelB_flag;
        Mode_SelB_flag_reg1 <= Mode_SelB_flag_reg0;
    end 
 
    wire CHA_Fword_posedge;
    wire CHB_Fword_posedge;
    wire CHA_Pword_posedge;
    wire CHB_Pword_posedge;
    wire Mode_SelA_posedge;
    wire Mode_SelB_posedge;
    //�����ؼ��   
    assign CHA_Fword_posedge = (!CHA_Fword_flag_reg1) & CHA_Fword_flag_reg0;
    assign CHB_Fword_posedge = (!CHB_Fword_flag_reg1) & CHB_Fword_flag_reg0;
    assign CHA_Pword_posedge = (!CHA_Pword_flag_reg1) & CHA_Pword_flag_reg0;
    assign CHB_Pword_posedge = (!CHB_Pword_flag_reg1) & CHB_Pword_flag_reg0;
    assign Mode_SelA_posedge = (!Mode_SelA_flag_reg1) & Mode_SelA_flag_reg0;
    assign Mode_SelB_posedge = (!Mode_SelB_flag_reg1) & Mode_SelB_flag_reg0;
    
    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)
        `ifdef sim
            CHA_Fword_Sel <= 4;//����ʱ����
        `else
            CHA_Fword_Sel <= 0; //�.��֤ʱ����
        `endif
    else if(CHA_Fword_posedge)
        CHA_Fword_Sel <= CHA_Fword_Sel + 1'd1;
    else
        CHA_Fword_Sel <= CHA_Fword_Sel;
        
    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)
        `ifdef sim
            CHB_Fword_Sel <= 4;//����ʱ����
        `else
            CHB_Fword_Sel <= 0;  //�.��֤ʱ���� 
         `endif
    else if(CHB_Fword_posedge)
        CHB_Fword_Sel <= CHB_Fword_Sel + 1'd1;
    else
        CHB_Fword_Sel <= CHB_Fword_Sel;

    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)
        `ifdef sim
            CHA_Pword_Sel <= 0;//����ʱʹ��
        `else
            CHA_Pword_Sel <= 0;//�.��֤ʱʹ��
        `endif      
    else if(CHA_Pword_posedge)
        CHA_Pword_Sel <= CHA_Pword_Sel + 1'd1;
    else
        CHA_Pword_Sel <= CHA_Pword_Sel;
        
    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)
        CHB_Pword_Sel <= 0;//�.��֤ʱʹ��
    else if(CHB_Pword_posedge)
        CHB_Pword_Sel <= CHB_Pword_Sel + 1'd1;
    else
        CHB_Pword_Sel <= CHB_Pword_Sel;
        
    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)
        Mode_SelA <= 0;
    else if(Mode_SelA_posedge)
        Mode_SelA <= Mode_SelA + 1'd1;
    else
        Mode_SelA <= Mode_SelA;
        
    always@(posedge CLK125M or negedge Reset_n)    
    if(!Reset_n)
        `ifdef sim
            Mode_SelB <= 1;
        `else
            Mode_SelB <= 0;
        `endif
    else if(Mode_SelB_posedge)
        Mode_SelB <= Mode_SelB + 1'd1;
    else
        Mode_SelB <= Mode_SelB;

//Ƶ�ʿ�����
//���������������һ�����εȷֳ�2��32�η��ݣ���ʱ��Ƶ��Ϊ125M��/���������,
//���ϣ��1�������һ����ɵ����ڣ���ôÿһ�ĵݽ����ٷݣ�
    always@(*)
        case(CHA_Fword_Sel)   
            0:FwordA = 34;//2**32 / 1250000000;     3.435  
            1:FwordA = 344;//2**32 / 125000000;
            2:FwordA = 3436;//2**32 / 12500000;
            3:FwordA = 34360;//2**32 / 1250000;
            4:FwordA = 343597;//2**32 / 125000;
            5:FwordA = 3435974;//2**32 / 12500;
            6:FwordA = 34359738;//2**32 / 1250;
            7:FwordA = 343597384;//2**32 / 125;
        endcase
        
    always@(*)
        case(CHB_Fword_Sel)   
            0:FwordB = 34;//2**32 / 1250000000;     3.435
            1:FwordB = 344;//2**32 / 125000000;
            2:FwordB = 3436;//2**32 / 12500000;
            3:FwordB = 34360;//2**32 / 1250000;
            4:FwordB = 343597;//2**32 / 125000;
            5:FwordB = 3435974;//2**32 / 12500;
            6:FwordB = 34359738;//2**32 / 1250;
            7:FwordB = 343597384;//2**32 / 125;
        endcase  
        
    always@(*)
        case(CHA_Pword_Sel)
            0:PwordA = 0;   //0
            1:PwordA = 341; //30
            2:PwordA = 683; //60
            3:PwordA = 1024;    //90
            4:PwordA = 1707;    //150
            5:PwordA = 2048;    //180
            6:PwordA = 3072;    //270
            7:PwordA = 3641;    //320
        endcase 

    always@(*)
        case(CHB_Pword_Sel)
            0:PwordB = 0;   //0
            1:PwordB = 341; //30
            2:PwordB = 683; //60
            3:PwordB = 1024;    //90
            4:PwordB = 1707;    //150
            5:PwordB = 2048;    //180
            6:PwordB = 3072;    //270
            7:PwordB = 3641;    //320
        endcase
endmodule
