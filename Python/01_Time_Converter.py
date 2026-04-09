def convert_minutes(total_minutes):
    if total_minutes < 0:
        return "Invalid input: minutes cannot be negative."

    hours           = total_minutes // 60   
    remaining_mins  = total_minutes % 60      

    if hours == 0:
        return f"{remaining_mins} minutes"
    elif remaining_mins == 0:
        return f"{hours} hrs"
    else:
        return f"{hours} hrs {remaining_mins} minutes"
result = convert_minutes(int(input("Enter total minutes: ")))
print(result)