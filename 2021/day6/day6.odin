#+feature dynamic-literals
package day5

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"

// read file and extract lines definition
prepare :: proc(filepath: string) -> [dynamic]int {
    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file", filepath)
        os.exit(1)
    }
    defer delete(data, context.allocator)
    
    imp := string(data)

    fish: [dynamic]int
    for d in strings.split_multi_iterate(&imp, {","}) {
        value, _ := strconv.parse_int(d, 10)
        append(&fish, value)
    }
    return fish
}

solve :: proc(filename: string, problem: int = 1) -> int {

    fish := prepare(filename)
    defer delete(fish)

    for day in 0..<80 {
        for &f in fish {
            f -= 1
            if f < 0 {
                f = 6
                append(&fish, 9)
            }
        }
        //fmt.println(fish)
    }

    return len(fish)
}

main :: proc() {

    if solve("test.txt") == 5934 {
        fmt.println("Part 1:", solve("input.txt"))
    }
    
//    if solve("test.txt", 2) == 12 {
//        fmt.println("Part 2:", solve("input.txt", 2))
//    }
   
}

