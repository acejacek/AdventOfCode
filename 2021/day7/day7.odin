package day7

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:math"

// read file
prepare :: proc(filepath: string) -> [dynamic]int {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file", filepath)
        os.exit(1)
    }
    defer delete(data, context.allocator)
    
    imp := string(data)

    positions: [dynamic]int
    for d in strings.split_multi_iterate(&imp, {","}) {
        value, _ := strconv.parse_int(d, 10)
        append(&positions, value)
    }
    return positions
}

calculateCost :: proc(positions: [dynamic]int, idx: int) -> int {

    cost := 0
    for point in positions {
        cost += abs(idx - point)
    }
    return cost
}

solve1 :: proc(filename: string) -> int {

    positions := prepare(filename)
    defer delete(positions)

    average := math.sum(positions[:]) / len(positions)
    idx := average
    cost := calculateCost(positions, average)

    for {
        if idx + 1 < len(positions){ 
            newCost := calculateCost(positions, idx + 1)
            if newCost < cost {
                cost = newCost
                idx += 1
                continue
            }
        }
        if idx - 1 >= 0{ 
            newCost := calculateCost(positions, idx - 1)
            if newCost < cost {
                cost = newCost
                idx -= 1
                continue
            }
        }
        break // can't make cost lower; local minimum?
    }
    return cost
}


main :: proc() {

//    solve1("test.txt")
    if solve1("test.txt") == 37 {
        fmt.println("Part 1:", solve1("input.txt"))
    }
//    
//    if solve2("test.txt") == 168 {
//        fmt.println("Part 2:", solve2("input.txt"))
//    }
}

