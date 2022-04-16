addi $r25, $r0, 2147483648  # $r25 = 100000000...0 (2^31)
addi $r20, $r0, 1           # $r20 = 1
addi $r21, $r0, 2           # $r21 = 2
addi $r22, $r0, 3           # $r22 = 3
addi $r23, $r0, 4           # $r23 = 4
addi $r24, $r0, 5           # $r24 = 5
addi $guess, $r0, 0         # guess = 0
addi $guess_count $r0, 0    # guess_count = 0

main:
    letter_5:
        wait_for_keyboard:
            blt $letter, $r25, wait_for_keyboard
        addi $letter_count, $letter_count, 1        # increase letter count
        # start beq guesses
        beq $guess_count, $r0, guess0_1
        beq $guess_count, $r20, guess0_2
        beq $guess_count, $r21, guess0_3
        beq $guess_count, $r22, guess0_4
        beq $guess_count, $r23, guess0_5
        beq $guess_count, $r24, guess0_6
        guess0_1:
            sll $letter, $letter, 26
            add $guess, $guess, $letter
            addi $word1, $guess, 0
            j beq_guess0
        guess0_2:
            sll $letter, $letter, 21
            add $guess, $guess, $letter
            addi $word2, $guess, 0
            j beq_guess0
        guess0_3:
            sll $letter, $letter, 16
            add $guess, $guess, $letter
            addi $word3, $guess, 0
            j beq_guess0
        guess0_4:
            sll $letter, $letter, 11
            add $guess, $guess, $letter
            addi $word4, $guess, 0
            j beq_guess0
        guess0_5:
            sll $letter, $letter, 6
            add $guess, $guess, $letter
            addi $word5, $guess, 0
            j beq_guess0
        guess0_6:
            sll $letter, $letter, 1
            add $guess, $guess, $letter
            addi $word6, $guess, 0
            j beq_guess0
        # end beq guess0
    beq_guess0:
        addi $letter, $r0, 0                        # reset letter
        blt $letter_count, $r24, letter_5           # branch while letter count < 5
    # 5 letters have been entered
    # beq guesses 2
    beq $guess_count, $r0, guess1_1
    beq $guess_count, $r20, guess1_2
    beq $guess_count, $r21, guess1_3
    beq $guess_count, $r22, guess1_4
    beq $guess_count, $r23, guess1_5
    beq $guess_count, $r24, guess1_6
    guess1_1:
        addi $word1, $guess, 0
        j beq_guess1
    guess1_2:
        addi $word2, $guess, 0
        j beq_guess1
    guess1_3:
        addi $word3, $guess, 0
        j beq_guess1
    guess1_4:
        addi $word4, $guess, 0
        j beq_guess1
    guess1_5:
        addi $word5, $guess, 0
        j beq_guess1
    guess1_6:
        addi $word6, $guess, 0
        j beq_guess1
    # end beq guess
    beq_guess1:

        # spell checking could happen here, if not in dictionary do not increment guess_count and reset

        addi $right, $r0, 12946         # end of memfile
        addi $left, $r0, 0              # start of memfile
        addi $search_res, $r0, 0        # init search_res = 0

        while: 
            add $mid, $left, $right      
            sra $mid, $mid, 1           
            lw  $search, 0($mid)        
            beq $guess, $search, found  # found
            beq $left, $right, invalid_guess
            # search
            blt $guess, $search, left_half
            right_half:
                addi $left, $mid, 1 # left = mid
                j end_half  
            left_half:
                addi $right, $mid, -1 # right = mid 
            end_half:
            j while           
        # end while
        j invalid_guess      
        found:
            addi $search_res, $search_res, 1 
            j valid_guess  
        invalid_guess:                      # not found
            addi $guess, $r0, 0                 # guess = 0
            # beq guesses2: reset word for invalid guess
            beq $guess_count, $r0, guess2_1
            beq $guess_count, $r20, guess2_2
            beq $guess_count, $r21, guess2_3
            beq $guess_count, $r22, guess2_4
            beq $guess_count, $r23, guess2_5
            beq $guess_count, $r24, guess2_6
            guess2_1:
                addi $word1, $guess, 0
                j beq_guess2
            guess2_2:
                addi $word2, $guess, 0
                j beq_guess2
            guess2_3:
                addi $word3, $guess, 0
                j beq_guess2
            guess2_4:
                addi $word4, $guess, 0
                j beq_guess2
            guess2_5:
                addi $word5, $guess, 0
                j beq_guess2
            guess2_6:
                addi $word6, $guess, 0
                j beq_guess2
            beq_guess2:
                j main
        valid_guess:
            addi $guess, $r0, 0                 # guess = 0
            addi $guess_count, $guess_count, 1          # guess_count += 1
            beq $guess, $actual, win                    # actual == guess -> win
            addi $letter_count, $r0, 0                  # reset letter_count = 0
        j main
win:
    nop