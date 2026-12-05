package day8

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:math"

// read file
prepare :: proc(filepath: string) -> ([dynamic][]string, [dynamic][]string) {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file", filepath)
        os.exit(1)
    }
    defer delete(data, context.allocator)
    
    imp := string(data)

    signals: [dynamic][]string
    outputs: [dynamic][]string

    for line in strings.split_lines_iterator(&imp) {
        data := strings.split_multi(line, {"|"})
        append(&signals, strings.fields(data[0]))
        append(&outputs, strings.fields(data[1]))
    }

//    for s in signals {
//        fmt.println(s)
//    }
//    for s in outputs {
//        fmt.println(s)
//    }
    return signals, outputs
}

solve1 :: proc(filename: string) -> int {

    signals, outputs := prepare(filename)
    defer delete(signals)
    defer delete(outputs)

    easy_digits := 0
    for digits in outputs {
        for dig in digits {
            l := len(dig)
            if l <= 4 || l == 7 {
                easy_digits += 1
            }
        }
    }

    return easy_digits
}

solve2 :: proc(filename: string) -> int {

    signals, outputs := prepare(filename)
    defer delete(signals)
    defer delete(outputs)


    return 0
}

main :: proc() {

    if solve1("test.txt") == 26  {
        fmt.println("Part 1:", solve1("input.txt"))
    }
    if solve2("test.txt") == 61229 {
        fmt.println("Part 2:", solve2("input.txt"))
    }
}

