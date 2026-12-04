package day6

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:slice"
import "core:math"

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

// brute-force method, inline with visualization
solve1 :: proc(filename: string) -> int {

    fish := prepare(filename)
    defer delete(fish)

    days := 80

    for _ in 0..<days {
        for &f in fish {
            f -= 1
            if f < 0 {
                f = 6
                append(&fish, 9) // 9, because it will be processed same day
            }
        }
    }

    return len(fish)
}

// use a frequency table, rotate it and repopulate 6-day generation
solve2 :: proc(filename: string) -> uint {

    fish := prepare(filename)
    defer delete(fish)

    days := 256
    population: [9]uint
    for f in fish {
        population[f] += 1
    }

    /* population is array with number of fishes in different cycle
       <----------------
       0 1 2 3 4 5 6 7 8
       ------------^---^
       rotate array left, add overflow to generation 6
     */

    for _ in 0..<days {
        slice.rotate_left(population[:], 1)
        population[6] += population[8]  // add fishes back to 6th cycle too
    }

    return math.sum(population[:])
}

main :: proc() {

    if solve1("test.txt") == 5934 {
        fmt.println("Part 1:", solve1("input.txt"))
    }
    
    if solve2("test.txt") == 26984457539 {
        fmt.println("Part 2:", solve2("input.txt"))
    }
}

