SBY ?= sby

TARGETS := logarithmic_shifter alu

.PHONY: all clean $(TARGETS)

all: $(TARGETS)

$(TARGETS): %: %.sby
	$(SBY) -f $<

clean:
	rm -rf $(foreach t,$(TARGETS),$(t)_bmc $(t)_cover)
