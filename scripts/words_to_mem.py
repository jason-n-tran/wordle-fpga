path = ""

with open(path + "words.txt", "r") as txtFile:
    lines = txtFile.readlines()
    with open(path + "words.mem", "w") as memFile:
        for word in lines:
            memFile.write("1")
            for c in word.strip():
                b = '{0:05b}'.format(ord(c)-96)
                # print(word, c, b)
                memFile.write(b)
            memFile.write("000000\n")

# b = '{0:05b}'.format(ord('s')-96)
# print(b)
