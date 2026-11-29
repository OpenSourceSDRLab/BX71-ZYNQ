

proc generate {drv_handle} {
	xdefine_include_file $drv_handle "xparameters.h" "Digital_Tube_8Bits" "NUM_INSTANCES" "DEVICE_ID"  "C_S00_AXI_BASEADDR" "C_S00_AXI_HIGHADDR"
}
