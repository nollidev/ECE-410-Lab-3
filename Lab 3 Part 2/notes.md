# THOUGHTS

## MULTI-CYCLE-CONTROLLER IMPLEMENTATION

- in rearranging the instructions to make each cycle properly perform their role, particularly the 
fetch instruction cycle, we potentially add CPI in exchange for removing overlap

- [x] may need to refactor OPCODE_BEQ and OPCODE_BLT to be one constant, current iteration only benefits with
readability but may not be properly compiled or accepted by the Vivado IDE.

- [x] BLT implementation kinda cheaty i think, would want to look into finding a more technical way to write
the FSM such that the pc_write signal is enabled when a less-than check is done
    - appendix: yeah actually this shouldn't work in theory, there needs to be an actual comparison check