# Wordle Final: Reset, Backspace, Win/Loss logic
addi $r25, $r0, 1           
sll  $r25, $r25, 31         # r25 = 0x80000000 (sentinel)

# Key codes
addi $r17, $r0, 10          # r17 = 10 (Enter)
addi $r18, $r0, 127         # r18 = 127 (Backspace)
addi $r19, $r0, 32          # r19 = 32 (Space/Reset)

total_reset:
    addi $guess_count, $r0, 0
    addi $word1, $r0, 0
    addi $word2, $r0, 0
    addi $word3, $r0, 0
    addi $word4, $r0, 0
    addi $word5, $r0, 0
    addi $word6, $r0, 0

main:
    addi $letter_count, $r0, 0
    addi $guess, $r0, 0
    # Clear temp letter registers
    addi $r20, $r0, 0
    addi $r21, $r0, 0
    addi $r22, $r0, 0
    addi $r23, $r0, 0
    addi $r24, $r0, 0

    letter_loop:
        wait_for_key:
            beq $letter, $r0, wait_for_key
        
        # Check for control keys
        beq $letter, $r19, total_reset
        beq $letter, $r18, do_backspace
        
        # If we have 5 letters, ONLY accept Enter (10)
        addi $r3, $r0, 5
        beq $letter_count, $r3, check_enter_only
        
        # Ignore accidental Enter if word is empty
        beq $letter_count, $r0, filter_enter
        j do_pack
        filter_enter:
            beq $letter, $r17, skip_key
            j do_pack

        check_enter_only:
            beq $letter, $r17, do_spell_check
            j skip_key

        do_pack:
            addi $letter_count, $letter_count, 1
            addi $r3, $r0, 1
            beq $letter_count, $r3, pack_1
            addi $r3, $r0, 2
            beq $letter_count, $r3, pack_2
            addi $r3, $r0, 3
            beq $letter_count, $r3, pack_3
            addi $r3, $r0, 4
            beq $letter_count, $r3, pack_4
            addi $r3, $r0, 5
            beq $letter_count, $r3, pack_5
            j skip_key

        pack_1:
            sll $r20, $letter, 26
            add $guess, $guess, $r25 # sentinel
            add $guess, $guess, $r20
            j pack_done
        pack_2:
            sll $r21, $letter, 21
            add $guess, $guess, $r21
            j pack_done
        pack_3:
            sll $r22, $letter, 16
            add $guess, $guess, $r22
            j pack_done
        pack_4:
            sll $r23, $letter, 11
            add $guess, $guess, $r23
            j pack_done
        pack_5:
            sll $r24, $letter, 6
            add $guess, $guess, $r24

        pack_done:
            jal update_display
            j skip_key

    do_backspace:
        beq $letter_count, $r0, skip_key
        # Identify last packed letter and remove it
        addi $r3, $r0, 1
        beq $letter_count, $r3, remove_1
        addi $r3, $r0, 2
        beq $letter_count, $r3, remove_2
        addi $r3, $r0, 3
        beq $letter_count, $r3, remove_3
        addi $r3, $r0, 4
        beq $letter_count, $r3, remove_4
        addi $r3, $r0, 5
        beq $letter_count, $r3, remove_5
        j skip_key

        remove_1: 
            sub $guess, $guess, $r20
            sub $guess, $guess, $r25 # remove sentinel too
            addi $r20, $r0, 0
            j remove_done
        remove_2:
            sub $guess, $guess, $r21
            addi $r21, $r0, 0
            j remove_done
        remove_3:
            sub $guess, $guess, $r22
            addi $r22, $r0, 0
            j remove_done
        remove_4:
            sub $guess, $guess, $r23
            addi $r23, $r0, 0
            j remove_done
        remove_5:
            sub $guess, $guess, $r24
            addi $r24, $r0, 0
        
        remove_done:
            addi $letter_count, $letter_count, -1
            jal update_display
            j skip_key

    do_spell_check:
        addi $letter, $r0, 0
        addi $right, $r0, 12946
        addi $left, $r0, 0

    search_while:
        add $mid, $left, $right
        sra $mid, $mid, 1
        lw  $search, 0($mid)
        nop 
        beq $guess, $search, search_ok
        beq $left, $right, search_fail
        blt $right, $left, search_fail
        blt $guess, $search, s_left
        s_right:
            addi $left, $mid, 1
            j search_while
        s_left:
            addi $right, $mid, -1
            j search_while

    search_ok:
        addi $r3, $r0, 1
        add  $guess, $guess, $r3 # Set bit 0 (submitted)
        jal  update_display
        
        # Check Win
        sub  $r3, $guess, $r3 # strip bit 0
        beq  $r3, $actual, game_win
        
        # Check Loss (6th row)
        addi $r3, $r0, 5
        beq $guess_count, $r3, game_loss

        addi $guess_count, $guess_count, 1
        j main

    search_fail:
        # Invalid word. Clear row but keep letter_count? 
        # No, clear whole row for retry
        addi $guess, $r0, 0
        addi $letter_count, $r0, 0
        jal update_display
        j main

    update_display:
        addi $r3, $r0, 0
        beq $guess_count, $r3, u_1
        addi $r3, $r0, 1
        beq $guess_count, $r3, u_2
        addi $r3, $r0, 2
        beq $guess_count, $r3, u_3
        addi $r3, $r0, 3
        beq $guess_count, $r3, u_4
        addi $r3, $r0, 4
        beq $guess_count, $r3, u_5
        addi $r3, $r0, 5
        beq $guess_count, $r3, u_6
        jr  $r31
        u_1: addi $word1, $guess, 0
            jr $r31
        u_2: addi $word2, $guess, 0
            jr $r31
        u_3: addi $word3, $guess, 0
            jr $r31
        u_4: addi $word4, $guess, 0
            jr $r31
        u_5: addi $word5, $guess, 0
            jr $r31
        u_6: addi $word6, $guess, 0
            jr $r31

    skip_key:
        addi $letter, $r0, 0
        j letter_loop

    game_win:
        # Loop forever or wait for reset (Space)
        wait_restart:
            beq $letter, $r19, total_reset
            j wait_restart

    game_loss:
        # Same as win, just wait for reset
        j wait_restart