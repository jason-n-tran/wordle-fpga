$r1 is the guess
$r2 is result[guess]
    result = 10 10 10 10 10 = 682 is correct
$r3 is the current letter
$r4 is the current keyboard buffer
$r10-15 are the words

actual = "board"
guess = 0
letter = 0
word = [0,0,0,0,0] (1 register)
while true
    while letter < 5
        wait for keyboard input
        store keyboard -> word[letter] (custom instruction)
            (the most siginificant bit should be 1 when enabled for the vga to operate)
        letter += 1
    letter = 0 (reset letter)
    if(word in dictionary)
        r[10+guess] = word
        if (word == actual)
            finish -> you win
        elif (guess == 6)
            finish -> you lose
        else
            guess += 1
    word = 0 (reset word)


word in dictionary:
    maybe use a binary search through the memfile
        
    
    