module combo( input logic [1:0] KEY, input logic [9:0] SW, input logic MAX10_CLK1_50,
					output logic [9:0] LEDR, output logic [7:0] HEX0,
					output logic [7:0] HEX1, output logic [7:0] HEX2,
					output logic [7:0] HEX3, output logic [7:0] HEX4, output logic [7:0] HEX5 );
					
	enum int unsigned { S1=0, S2=1, S3=2, S4=3, S5=4, S6=5, S7=6, S8=7 }
	PS, NS;
	
	logic [7:0] H0, H1, H2, H3, H4, H5;
	logic [5:0] Hin0, Hin1, Hin2, Hin3, Hin4, Hin5;
	logic [23:0] PASS;
	logic [23:0] ATTEM;
	
	//outputs
	logic isLock, savePW, saveIn, display;
		
	//inputs
	logic isValid, clear, enter, match, max, inReset;
	logic [2:0] count;
	
	
	//delays
	logic save_delay;
	
	always_comb begin
		if( display )begin
			HEX0 = H0;
			HEX1 = H1;
			HEX2 = H2;
			HEX3 = H3;
			HEX4 = H4;
			HEX5 = H5;
		end
		else if( isLock )
			{HEX5, HEX4, HEX3, HEX2, HEX1, HEX0} = 48'hC7_C0_C6_89_86_A1; //LOCKED
		else
			{HEX5, HEX4, HEX3, HEX2, HEX1, HEX0} = 48'hF7_C0_8C_86_AB_F7; //OPEN
	end
	
	always_ff @( posedge MAX10_CLK1_50 ) begin
		save_delay <= saveIn;
		
		if( saveIn && !save_delay )begin
			case (count)
				3'b000: begin
					Hin5[3:0] <= SW[3:0];
					{Hin5[4], Hin4[4], Hin3[4], Hin2[4], Hin1[4], Hin0[4]} <= 6'b100000;
					{Hin5[5], Hin4[5], Hin3[5], Hin2[5], Hin1[5], Hin0[5]} <= 6'b010000;
				end
				3'b001: begin
					Hin4[3:0] <= SW[3:0];
					{Hin5[4], Hin4[4], Hin3[4], Hin2[4], Hin1[4], Hin0[4]} <= 6'b110000;
					{Hin5[5], Hin4[5], Hin3[5], Hin2[5], Hin1[5], Hin0[5]} <= 6'b001000;
				end
				3'b010: begin
					Hin3[3:0] <= SW[3:0];
					{Hin5[4], Hin4[4], Hin3[4], Hin2[4], Hin1[4], Hin0[4]} <= 6'b111000;
					{Hin5[5], Hin4[5], Hin3[5], Hin2[5], Hin1[5], Hin0[5]} <= 6'b000100;
				end
				3'b011: begin
					Hin2[3:0] <= SW[3:0];
					{Hin5[4], Hin4[4], Hin3[4], Hin2[4], Hin1[4], Hin0[4]} <= 6'b111100;
					{Hin5[5], Hin4[5], Hin3[5], Hin2[5], Hin1[5], Hin0[5]} <= 6'b000010;
				end
				3'b100: begin
					Hin1[3:0] <= SW[3:0];
					{Hin5[4], Hin4[4], Hin3[4], Hin2[4], Hin1[4], Hin0[4]} <= 6'b111110;
					{Hin5[5], Hin4[5], Hin3[5], Hin2[5], Hin1[5], Hin0[5]} <= 6'b000001;
				end
				3'b101: begin
					Hin0[3:0] <= SW[3:0];
					{Hin5[4], Hin4[4], Hin3[4], Hin2[4], Hin1[4], Hin0[4]} <= 6'b111111;
					{Hin5[5], Hin4[5], Hin3[5], Hin2[5], Hin1[5], Hin0[5]} <= 6'b000000;
					if( ~isLock )
						PASS <= {Hin5[3:0], Hin4[3:0], Hin3[3:0], Hin2[3:0], Hin1[3:0], SW[3:0]};
					else if( isLock )
						ATTEM <= {Hin5[3:0], Hin4[3:0], Hin3[3:0], Hin2[3:0], Hin1[3:0], SW[3:0]};
				end
				default: begin
					{Hin5[4], Hin4[4], Hin3[4], Hin2[4], Hin1[4], Hin0[4]} <= 6'b000000;
				end
			endcase
			
			if( clear )
				count <= 0;
			else if( count < 3'b101 ) begin
				count <= count + 1;
				max <= 0;
			end
			else begin
				count <= 0;
				max <= 1;
			end
		end
		
		if( ~display ) begin
			count <= 0;
			{Hin0[4], Hin1[4], Hin2[4], Hin3[4], Hin4[4], Hin5[4]} <= 6'b000000;
		end
	end
	
	sevenseg disp0 ( .data(Hin0), .segments(H0) );
	sevenseg disp1 ( .data(Hin1), .segments(H1) );
	sevenseg disp2 ( .data(Hin2), .segments(H2) );
	sevenseg disp3 ( .data(Hin3), .segments(H3) );
	sevenseg disp4 ( .data(Hin4), .segments(H4) );
	sevenseg disp5 ( .data(Hin5), .segments(H5) );
	
	assign LEDR[9:7] = PS;
	assign LEDR[3:0] = SW[3:0];
	assign isValid = !KEY[1];
	assign clear = !KEY[0];
	
	always_comb begin
		if( SW[3:0] == 4'b1110  && isValid )
			enter = 1;
		else
			enter = 0;
		if( SW[3:0] == 4'b1111  && isValid )
			inReset = 1;
		else
			inReset = 0;
		if( PASS == ATTEM )
			match = 1;
		else
			match = 0;
	end
	
	always_comb begin // combinational block to generate outputs
		case(PS)
			S1: begin isLock = 0; saveIn= 0; display = 0; end
			S2: begin isLock = 0; saveIn= 1; display = 1; end
			S3: begin isLock = 0; saveIn= 0; display = 1; end
			S4: begin isLock = 0; saveIn= 0; display = 1; end
			S5: begin isLock = 1; saveIn= 0; display = 0; end
			S6: begin isLock = 1; saveIn= 1; display = 1; end
			S7: begin isLock = 1; saveIn= 0; display = 1; end
			S8: begin isLock = 1; saveIn= 0; display = 1; end
			default: begin isLock = 0; saveIn= 0; display = 0; end
		endcase
	end

	always_comb begin // combinational block to generate next_state
		NS = PS;
		case(PS)
			S1: begin
				if( isValid ) NS = S2;
			end
			S2: begin
				if( ~isValid ) NS = S3;
				else if( clear || inReset ) NS = S1;
			end
			S3: begin
				if( isValid && ~max ) NS = S2;
				else if( clear ) NS = S1;
				else if( enter && max )  NS = S4;
			end
			S4: begin
				if( ~isValid ) NS = S5;
			end
			S5: begin
				if( isValid ) NS = S6;
			end
			S6: begin
				if( ~isValid ) NS = S7;
				else if( clear ) NS = S4;
			end
			S7: begin
				if( isValid && ~max ) NS = S6;
				else if( clear ) NS = S4;
				else if( enter && max && match ) NS = S8;
				else if( (enter && max && ~match) || inReset ) NS = S4;
			end
			S8: begin
				if( ~isValid ) NS = S1;
				else if( clear ) NS = S4;
			end
		endcase
	end

	always_ff @(posedge MAX10_CLK1_50) begin // updates only present_state
		if( ~KEY[0] )
			PS <= S1;
		else
			PS <= NS;
	end
	
	
endmodule

module sevenseg( input logic [5:0] data,
					  output logic [7:0] segments );
	
	always_comb begin
		case (data[5])
			1'b0: begin
				case (data[4])
					1'b1: begin
						case (data[3:0])
							4'h0: segments = 8'b11000000;
							4'h1: segments = 8'b11111001;
							4'h2: segments = 8'b10100100;
							4'h3: segments = 8'b10110000;
							4'h4: segments = 8'b10011001;
							4'h5: segments = 8'b10010010;
							4'h6: segments = 8'b10000010;
							4'h7: segments = 8'b11111000;
							4'h8: segments = 8'b10000000;
							4'h9: segments = 8'b10011000;
							4'hA: segments = 8'b10001000;
							4'hB: segments = 8'b10000011;
							4'hC: segments = 8'b10100111;
							4'hD: segments = 8'b10100001;
							4'hE: segments = 8'b10000110;
							4'hF: segments = 8'b10001110;
							default: segments = 8'b11111111;
						endcase
					end
					1'b0: segments = 8'b11111111;
				endcase
			end
			1'b1: segments = 8'b11110111;
		endcase
	end
			
endmodule