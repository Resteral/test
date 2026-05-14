import sys

def check_brackets(filepath):
    try:
        with open(filepath, 'r') as f:
            content = f.read()
            open_braces = content.count('{')
            close_braces = content.count('}')
            print(f"File: {filepath}")
            print(f"Open braces: {open_braces}")
            print(f"Close braces: {close_braces}")
            if open_braces != close_braces:
                print("BRACKET MISMATCH DETECTED")
            else:
                print("Brackets balanced.")
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    check_brackets(r"c:\Users\Sean\Desktop\server\resources\[ox]\ox_inventory\data\items.lua")
