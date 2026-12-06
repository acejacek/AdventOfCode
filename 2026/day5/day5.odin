package day5

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:math"
import "core:slice"

Kind :: enum {
    Normal,
    Multiply,
    Divide,
    Replace,
    Octal,
    Backspace,
}

Button :: struct {
    type: Kind,
    valA: int,
    valB: int,
    token: string,
}

// read file
prepare :: proc(filepath: string) -> [dynamic]Button {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file", filepath)
        os.exit(1)
    }
    defer delete(data, context.allocator)
    
    inp := string(data)

    buttons: [dynamic]Button
    for field in strings.fields_iterator(&inp) {
        // multiply button?
        if field[1] == '*' {
            value, _ := strconv.digit_to_int(rune(field[2]))
            button: Button = {
                type = Kind.Multiply,
                valA = value,
                token = strings.clone(field),
            }
            append(&buttons, button)
            continue
        }

        // divide button?
        if field[1] == '/' {
            value, _ := strconv.digit_to_int(rune(field[2]))
            button: Button = {
                type = Kind.Divide,
                valA = value,
                token = strings.clone(field),
            }
            append(&buttons, button)
            continue
        }
        // octal button?
        if field[1] == 'o' {
            button: Button = {
                type = Kind.Octal,
                token = strings.clone(field),
            }
            append(&buttons, button)
            continue
        }
        // backspace button?
        if field[1] == 'b' {
            button: Button = {
                type = Kind.Backspace,
                token = strings.clone(field),
            }
            append(&buttons, button)
            continue
        }
        // replace button?
        if field[2] == '-' {
            value1, _ := strconv.digit_to_int(rune(field[1]))
            value2, _ := strconv.digit_to_int(rune(field[4]))
            button: Button = {
                type = Kind.Replace,
                valA = value1,
                valB = value2,
                token = strings.clone(field),
            }
            append(&buttons, button)
            continue
        }
        // normal button?
        if field[2] == ']' {
            value, _ := strconv.digit_to_int(rune(field[1]))
            button: Button = {
                type = Kind.Normal,
                valA = value,
                token = strings.clone(field),
            }
            append(&buttons, button)
            continue
        }
    }

    return buttons
}

toOctal :: proc(val: int) -> int {
    octal := 0
    power := 0.0
    for v := val; v > 0 ; v /= 8 {
        octal += (v % 8) * int(math.pow10(power))
        power += 1.0
    }
    return octal
}

replaceAtoB :: proc(val: int, a: int, b: int) -> int {

    if val == a do return b // fix problem with val=0, a=0 b=n 

    result := 0
    power := 0.0
    for v := val; v > 0; v /= 10 {
        digit := v % 10
        if digit == a do digit = b
        result += digit * int(math.pow10(power))
        power += 1.0
    }
    return result
}

processButton :: proc(state: int, button: Button) -> int {
    result := state
    switch button.type {
    case .Multiply:
        result *= button.valA
    case .Divide:
        result /= button.valA
    case .Replace:
        result = replaceAtoB(result, button.valA, button.valB)
    case .Normal:
        result *= 10
        result += button.valA
    case .Backspace:
        result /= 10
    case .Octal:
        result = toOctal(result)
    }
    return result
}

solve1 :: proc(filename: string) -> int {

    buttons := prepare(filename)
    defer delete(buttons)

    sum_numbers := 0
    
    results: [dynamic]int
    defer delete(results)

    // single press:
    for button in buttons {
        state: = processButton(0, button)
        if !slice.contains(results[:], state) {
            sum_numbers += state
            append(&results, state)
            fmt.println(button.token,":",state, sum_numbers)
        }
    }

    // two button press:
    for button1 in buttons {
        for button2 in buttons {
            state := processButton(processButton(0, button1), button2)
            if !slice.contains(results[:], state) {
                sum_numbers += state
                append(&results, state)
                fmt.println(button1.token, button2.token,":",state, sum_numbers)
            }
        }
    }
    // three button press:
    for button1 in buttons {
        for button2 in buttons {
            for button3 in buttons {
                state := processButton(processButton(processButton(0, button1), button2), button3)
                if !slice.contains(results[:], state) {
                    sum_numbers += state
                    append(&results, state)
                    fmt.println(button1.token,button2.token,button3.token,":",state, sum_numbers)
                }
            }
        }
    }


    fmt.println(sum_numbers)
     
    return sum_numbers
}


solve2 :: proc(filename: string) -> int {

    buttons := prepare(filename)
    defer delete(buttons)

    sum_numbers := 0
    
    results: [dynamic]int
    defer delete(results)

    // single press:
    for button in buttons {
        state: = processButton(0, button)
        if state / 10000 == 0 && !slice.contains(results[:], state) {
            sum_numbers += state
            append(&results, state)
            fmt.println(button.token,":",state, sum_numbers)
        }
    }

    // two button press:
    for button1 in buttons {
        for button2 in buttons {
            state := processButton(processButton(0, button1), button2)
            if state / 10000 == 0 && !slice.contains(results[:], state) {
                sum_numbers += state
                append(&results, state)
                fmt.println(button1.token, button2.token,":",state, sum_numbers)
            }
        }
    }
    // three button press:
    for button1 in buttons {
        for button2 in buttons {
            for button3 in buttons {
                state := processButton(processButton(processButton(0, button1), button2), button3)
                if state / 10000 == 0 && !slice.contains(results[:], state) {
                    sum_numbers += state
                    append(&results, state)
                    fmt.println(button1.token,button2.token,button3.token,":",state, sum_numbers)
                }
            }
        }
    }

    for button1 in buttons {
        for button2 in buttons {
            for button3 in buttons {
                for button4 in buttons {
                    state := processButton(processButton(processButton(processButton(0, button1), button2), button3), button4)
                    if state / 10000 == 0 && !slice.contains(results[:], state) {
                        sum_numbers += state
                        append(&results, state)
                        //                    fmt.println(button1.token,button2.token,button3.token,":",state, sum_numbers)
                    }
                }
            }
        }
    }

    fmt.println(sum_numbers)
     
    return sum_numbers
}


main :: proc() {

  if solve1("test.txt") == 4268 {
      fmt.println("Part 1:", solve1("input.txt"))
  }
    if solve2("test.txt") == 35332647 {
        fmt.println("Part 2:", solve2("input.txt"))
    }
}

