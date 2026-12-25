# Benchmark constraints in ns. No board or package delays are modeled.
create_clock -name reference -period 10.000
set inputs [all_inputs]
set_input_delay -clock reference -max 1.000 $inputs
set_input_delay -clock reference -min 0.000 $inputs
set_output_delay -clock reference -max 1.000 [all_outputs]
set_output_delay -clock reference -min 0.000 [all_outputs]
