# binary search with registers guess, left, right, mid, search
addi $r2, $r0, 7454               # 1:
lw $guess, 0($r2)               # 2: abhor
# addi $guess, $guess, 1        # fail case
addi $right, $r0, 12946         # 3: end of memfile
addi $left, $r0, 0              # 4: start of memfile
addi $r1, $r0, 1                # 5: init r1 = 1
addi $search_res, $r0, 0        # 6: init search_res = 0

while: 
    add $mid, $left, $right     # 7
    sra $mid, $mid, 1           # 8
    lw  $search, 0($mid)        # 9
    beq $guess, $search, found  # 10: found
    beq $left, $right, end_search       # 11
    # search
    blt $guess, $search, left_half #12
    right_half:
        addi $left, $mid, 1 # left = mid #13
        j end_half                      #14
    left_half:
        addi $right, $mid, -1 # right = mid #15
    end_half:
    j while             # 16
# end while
j end_search           # 17
found:
    addi $search_res, $search_res, 1    #18
    j end_search                        #19
end_search:
    nop                                 #20