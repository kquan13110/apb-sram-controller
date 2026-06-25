SIM ?= iverilog
VVP ?= vvp
GTKWAVE ?= gtkwave

RTL_SRCS := rtl/apb_slave.v rtl/apb_master.v
TB_SRCS := tb/tb.v
SRAM_MODEL := macros/sky130_sram_256x4_1r1w/sky130_sram_256x4_1r1w.v

BUILD_DIR := build
SIMV := $(BUILD_DIR)/simv
WAVE := $(BUILD_DIR)/apb.vcd

$(SIMV): $(RTL_SRCS) $(TB_SRCS) $(SRAM_MODEL)
	mkdir -p $(BUILD_DIR)
	$(SIM) -g2005-sv -D USE_SIM_MODEL -o $(SIMV) $(RTL_SRCS) $(TB_SRCS) $(SRAM_MODEL)

$(WAVE): $(SIMV)
	cd $(BUILD_DIR) && ../$(SIMV)

sim: $(WAVE)

view: $(WAVE)
	$(GTKWAVE) $(WAVE)

clean:
	rm -rf $(BUILD_DIR)

.PHONY: sim view clean
