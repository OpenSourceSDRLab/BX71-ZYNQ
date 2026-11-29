`timescale 1ns/1ns

/*ע�⣬ʹ�����Ϸ����ʱ���޸���
sin_12bit.txt���ݺ�Ҳ��ǵ����¸���modelsim�µ�sin_12bit.txt�ļ�
*/
`define sin_data_file "./sin_12bit.txt"

module adc128s102_tb;

	reg Clk;
	reg Rst_n;
	reg [2:0]Channel;
	wire [11:0]Data;
	
	reg En_Conv;
	wire Conv_Done;
	wire ADC_State;
	wire [7:0]DIV_PARAM;
	
	wire ADC_SCLK;
	wire ADC_CS_N;
	reg  ADC_DOUT;
	wire ADC_DIN;
	
	assign DIV_PARAM = 13;
	
	reg[11:0]  memory[4095:0];//���Բ������ݴ.�ռ�
	
	reg[11:0] address;//�.����ַ 

	adc128s102 adc128s102(
		.Clk(Clk),
		.Rst_n(Rst_n),
		.Channel(Channel),
		.Data(Data),
		.En_Conv(En_Conv),
		.Conv_Done(Conv_Done),
		.ADC_State(ADC_State),
		.DIV_PARAM(DIV_PARAM),
		.ADC_SCLK(ADC_SCLK),
		.ADC_DOUT(ADC_DOUT),
		.ADC_DIN(ADC_DIN),
		.ADC_CS_N(ADC_CS_N)
	);

	initial Clk = 1'b1;
	always #10 Clk = ~Clk;
	
	//��ԭʼ�������ݴ��ļ���ȡ������Ĵ.����
	initial $readmemh(`sin_data_file,memory);//��ȡԭʼ�������ݶ���memory��

	integer i;
	
	initial begin
		Rst_n = 0;
		Channel = 0;
		En_Conv = 0;
		ADC_DOUT = 0;
		address = 0;
		#101;
		Rst_n = 1;
		#100;
		Channel = 5;
		for(i=0;i<3;i=i+1)begin
			for(address=0;address<4095;address=address+1)begin
				En_Conv = 1;
				#20;
				En_Conv = 0;
				gene_DOUT(memory[address]);	//���ν��buffer�Ĳ��ζ���������ADC��ת����������ʽ�͵�DOUT�ź�����
				@(posedge Conv_Done);	//�ȴ�ת������ź�
				#200;
			end
		end
		#20000;
		$stop;
	end	
	
	//���������ݰ���ADC�����������ʽ���͵�DOUT�ź����ϣ�������ģ��ɼ���ȡ
	task gene_DOUT;
		input [15:0]vdata;
		reg [4:0]cnt;
		begin
			cnt = 0;
			wait(!ADC_CS_N);
			while(cnt<16)begin
				@(negedge ADC_SCLK) ADC_DOUT = vdata[15-cnt];
				cnt = cnt + 1'b1;
			end
		end
	endtask
	
endmodule
