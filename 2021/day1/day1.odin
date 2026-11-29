package day1

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:testing"

solve1 :: proc(filepath: string) -> int {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return 0
    }
    defer delete(data, context.allocator)

    it := string(data)

    increases := 0
    prev: i64 = 0

    for line in strings.split_lines_iterator(&it) {

        val, _ := strconv.parse_i64_of_base(line, 10)

        if prev != 0 && prev < val do increases += 1

        prev = val
    }
    return increases
}

solve2 :: proc(filepath: string) -> int {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return 0
    }
    defer delete(data, context.allocator)

    it := string(data)

    previous: i64 = 0
    increases := 0
    measurements: [dynamic]i64
    defer delete(measurements)

    for line in strings.split_lines_iterator(&it) {

        val, _ := strconv.parse_i64_of_base(line, 10)
        append(&measurements, val)
    }
    
    for i in 0..<len(measurements) - 2  {
        measure := measurements[i:][:3]  // slice len 3
        slice_sum: i64 = 0 
        for j in measure {
            slice_sum += j
        }
        if previous != 0 && slice_sum > previous do increases += 1

        previous = slice_sum
    }

    return increases
}

@(test)
test :: proc(t: ^testing.T) {
    result1 := solve1("day1.test.txt")
    result2 := solve2("day1.test.txt")
    testing.expect_value(t, result1, 7)
    testing.expect_value(t, result2, 5)
}

main :: proc() {

    fmt.println("Part 1: ", solve1("day1.input.txt"))
    fmt.println("Part 2: ", solve2("day1.input.txt"))
}
