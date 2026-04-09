def remove_duplicates(input_string):
    result = ""

    for char in input_string:
        if char not in result:
            result = result + char   # keep first occurrence only

    return result
input_str = input("Enter a string: ")
output_str = remove_duplicates(input_str)
print("String after removing duplicates:", output_str)

