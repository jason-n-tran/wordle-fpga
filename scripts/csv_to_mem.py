import csv
path = ""
filename = "board"
with open(path + filename + ".csv", "r") as csvFile:
       with open(path + filename + ".mem", "w") as memFile:
            for row in csv.reader(csvFile):
                memFile.write(" ".join(row) + "\n")
