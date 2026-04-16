TOPLEVEL=async_fifo
SRC_FOLDER=../../../src/$(TOPLEVEL)
SIM=1
SDF=0
DDEBUG=0
DATA_WIDTH=8
FIFO_DEPTH=8
TESTNAME?=multiple_packets
# single_packet or multiple_packets
RAND_SEED?=42
NUM_PACKETS?=20

#Build up a list of verilog define statements to be used by vcs

VERILOG_DEFINES := DATA_WIDTH=$(DATA_WIDTH)+FIFO_DEPTH=$(FIFO_DEPTH)
ifeq ($(SIM), 1)
		VERILOG_DEFINES := $(VERILOG_DEFINES)+SIM=1
endif
ifeq ($(SDF), 1)
		VERILOG_DEFINES := $(VERILOG_DEFINES)+SDF=1
endif
ifeq ($(DDEBUG), 1)
		VERILOG_DEFINES := $(VERILOG_DEFINES)+DEBUG=1
endif

.DEFAULT_GOAL := vcs

# Move all the verilog files from the source directory over to this simulation directory
link_src:
	find $(SRC_FOLDER) -name '*.include' -exec ln -s -f {} ';'
	find $(SRC_FOLDER) -name '*.v' -exec ln -s -f {} ';'
	find $(SRC_FOLDER) -name '*.sv' -exec ln -s -f {} ';'
	find $(SRC_FOLDER) -name '*.svh' -exec ln -s -f {} ';'

vcs:$(TOPLEVEL).include
	vcs -f $(TOPLEVEL).include +v2k -R +lint=all -sverilog -full64 \
		-timescale=1ns/10ps -debug_acc+pp+dmptf -debug_region+cell+encrypt \
		-debug_access -l $(TOPLEVEL).log +define+$(VERILOG_DEFINES) \
		+testname=$(TESTNAME) +ntb_random_seed=$(RAND_SEED) +num_packets=$(NUM_PACKETS) \
		-cm fsm+line+cond+tgl+assert \
		-lca -kdb

vrd:
	verdi -dbdir ./simv.daidir/ &

urg:
	urg -dir simv.vdb -format text -report cover_report

wipe:
	rm -rf $(TOPLEVEL).include
	rm -rf alib-52
	rm -rf $(TOPLEVEL)
	rm -rf simv.daidir
	rm -rf DVEfiles
	rm -rf *.log
	rm -rf *.vpd
	rm -rf ucli.key
	rm -rf default.svf
	rm -rf simv
	rm -rf *.sv *.v *.svh
	rm -rf csrc
	rm -rf *.fsdb
	rm -rf simv.vdb
	rm -rf cover_report
	rm -rf .fsm.sch.verilog.xml
	rm -rf vc_hdrs.h


clean:
	rm -rf DVEfiles
	rm -rf *.log
	rm -rf *.vpd
	rm -rf ucli.key
	rm -rf alib-52
	rm -rf $(TOPLEVEL)
	rm -rf simv.daidir
	rm -rf csrc
	rm -rf simv
