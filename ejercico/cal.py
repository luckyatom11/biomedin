#calcular calificacione y promedio de un estudiante

exam_Math = float (input("input your math exam score:"))
homework_Math = int (input ("input your number of math homework scores:"))
grade_Math = (exam_Math * 0.9) + (homework_Math * (1/3))

exam_Physics = float (input ("input your physics exam score:"))
homework_Physics = int (input ("input your number of physics homework scores:"))
grade_Physics = (exam_Physics * 0.8) + (homework_Physics * (2/2))

exam_Chemistry = float (input ("input your chemistry exam score:"))
homework_Chemistry = int (input ("input your number of chemistry homework scores:"))
grade_Chemistry = (exam_Chemistry * 0.85) + (homework_Chemistry * (1.5/3))

average_grade = (grade_Math + grade_Physics + grade_Chemistry) / 3

print (f"your math grade is: {grade_Math}")
print (f"your physics grade is: {grade_Physics:.2f}")
print (f"your chemistry grade is: {grade_Chemistry:.2f}")
print (f"your average grade is: {average_grade:.2f}")

