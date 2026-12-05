package day8

import "core:os"
import "core:strings"
import "core:fmt"
import "core:slice"

Task :: struct {
    signals: []string,
    outputs: []string,
}

// read file
prepare :: proc(filepath: string) -> ([dynamic]Task) {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file", filepath)
        os.exit(1)
    }
    
    imp := string(data)
    tasks: [dynamic]Task

    for line in strings.split_lines_iterator(&imp) {
        data := strings.split_multi(line, {"|"})

        task: Task = {signals = strings.fields(data[0]),
                      outputs = strings.fields(data[1])}
        append(&tasks, task)
    }

    // sort it, will be easier to compare later
    // segments in signals and outputs can be in different order
    for task in tasks {
        for signal in task.signals {
            slice.sort(transmute([]u8)signal)
        }
        for output in task.outputs {
            slice.sort(transmute([]u8)output)
        }
    }

    return tasks
}

solve1 :: proc(filename: string) -> int {

    tasks := prepare(filename)
    defer delete(tasks)

    easy_digits := 0
    for task in tasks {
        for output in task.outputs {
            l := len(output)
            if l <= 4 || l == 7 {
                easy_digits += 1
            }
        }
    }

    return easy_digits
}
/*
  order of solving : find qunique
  1  unique = len 2
  7  unique = len 3
  4  unique = len 4 
  8  unique = len 7

  9  only len 6 with all signals from 4
  0  next len 6 with all signals from 7
  6  last len 6

  3  len 5 with its all signals inside 9 ans all signals from 1 in 3
  5  len 5 with its all signals inside 6
  2  last len 2
 */

solve2 :: proc(filename: string) -> int {

    tasks := prepare(filename)
    defer delete(tasks)

    result := 0

    for task in tasks { 

        // this will hold decoded values. index == decoded signal value
        decoded: [10]string

        // find unique
        for signal in task.signals {
            switch len(signal) {
            case 2:
                decoded[1] = signal
            case 3:
                decoded[7] = signal
            case 4:
                decoded[4] = signal
            case 7:
                decoded[8] = signal
            }
        }
        //9 is only len 6 with all signals from 4
        for signal in task.signals {
            if len(signal) == 6 && isAinB(decoded[4], signal) {
                decoded[9] = signal
                break
            }
        }
        // 0 is next len 6 (not 9) with all signals from 7
        for signal in task.signals {
            if len(signal) != 6 do continue
            if  isAinB(decoded[7], signal) && signal != decoded[9] {
                decoded[0] = signal
                break
            }
        }
        //6 is last len 6, not 9, not 0
        for signal in task.signals {
            if len(signal) != 6 do continue
            if signal != decoded[9] && signal != decoded[0] {
                decoded[6] = signal
                break
            }
        }
        //3 is len 5 with all its signals inside 9 and all 1 in it
        for signal in task.signals {
            if len(signal) != 5 do continue
            if isAinB(signal, decoded[9]) && isAinB(decoded[1], signal) {
                decoded[3] = signal
                break
            }
        }
        //5 is len 5 with all signals inside 6
        for signal in task.signals {
            if len(signal) != 5 do continue
            if isAinB(signal, decoded[6]) {
                decoded[5] = signal
                break
            }
        }
        // 2 is len 5, not 5, not 3
        for signal in task.signals {
            if len(signal) != 5 do continue
            if signal != decoded[3] && signal != decoded[5]{ 
                decoded[2] = signal
                break
            }
        }

        value := 0
        for output in task.outputs {
            for digit, idx in decoded {
                if output == digit {
                    value *= 10
                    value += idx
                }
            }
        }
        result += value
    }
    return result
}

// check, if segments from A are in segments from B
isAinB :: proc(a: string, b: string) -> bool {

    for letter in a {
        if !strings.contains_rune(b, letter) {
            return false
        }
    }
    return true
}

main :: proc() {

    if solve1("test.txt") == 26  {
        fmt.println("Part 1:", solve1("input.txt"))
    }
    if solve2("test.txt") == 61229 {
        fmt.println("Part 2:", solve2("input.txt"))
    }
}

