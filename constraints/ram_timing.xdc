
# Assumed 18 ns clock period
create_clock -name ram_clk -period 18.000 [get_ports clk]

# Input timing assumptions
set_input_delay -clock ram_clk -max 4.000 \
[get_ports {cs we oe addr[*] data[*]}]

set_input_delay -clock ram_clk -min 3.500 \
[get_ports {cs we oe addr[*] data[*]}]

# Output timing assumptions
set_output_delay -clock ram_clk -max 2.000 \
[get_ports {data[*]}]

set_output_delay -clock ram_clk -min 0.000 \
[get_ports {data[*]}]