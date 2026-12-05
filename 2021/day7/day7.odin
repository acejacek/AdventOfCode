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

// sum up all distances between points and idx
calculateCost1 :: proc(positions: [dynamic]int, idx: int) -> int {

    cost := 0
    for point in positions {
        cost += abs(idx - point)
    }
    return cost
}

// calculation progressive cost of travel between point position and idx
calculateCost2 :: proc(positions: [dynamic]int, idx: int) -> int {

    cost := 0
    for point in positions {
        for i in 1..=abs(idx - point) {
            cost += i
        }
    }
    return cost
}

solve :: proc(filename: string, part: int = 1) -> int {

    positions := prepare(filename)
    defer delete(positions)

    calculateCost: proc([dynamic]int, int) -> int  // function pointer!
    if part == 1 {
        calculateCost = calculateCost1
    } else {
        calculateCost = calculateCost2
    }

    average := math.sum(positions[:]) / len(positions)
    idx := average
    cost := calculateCost(positions, idx)

    /*[TODO] this can be smarter:
      - check if initial idx is on raising slope or falling
      - progress only in one direction -> downwards cost curve
      - stop when at the bottom
      - (avoid checking both directions at each step)
     */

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
        break // can't make cost lower
    }
    return cost
}


main :: proc() {

    if solve("test.txt") == 37 {
        fmt.println("Part 1:", solve("input.txt"))
    }
    if solve("test.txt", 2) == 168 {
        fmt.println("Part 2:", solve("input.txt", 2))
    }
}

