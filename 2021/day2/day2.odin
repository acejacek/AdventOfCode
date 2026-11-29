
package day2

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:testing"

solve1 :: proc(filepath: string) -> i64 {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return 0
    }
    defer delete(data, context.allocator)

    it := string(data)

    horizontal: i64 = 0
    depth: i64 = 0

    for line in strings.split_lines_iterator(&it) {

        tokens := strings.fields(line)

        val, _ := strconv.parse_i64_of_base(tokens[1], 10)

        switch tokens[0] {
        case "forward":
            horizontal += val
        case "up":
            depth -= val
        case "down":
            depth += val
        }
    }

    return horizontal * depth
}

solve2 :: proc(filepath: string) -> i64 {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return 0
    }
    defer delete(data, context.allocator)

    it := string(data)

    horizontal: i64 = 0
    depth: i64 = 0
    aim: i64 = 0
    

    for line in strings.split_lines_iterator(&it) {

        tokens := strings.fields(line)

        val, _ := strconv.parse_i64_of_base(tokens[1], 10)

        switch tokens[0] {
        case "forward":
            horizontal += val
            depth += aim * val
        case "up":
            aim -= val
        case "down":
            aim += val
        }
    }

    return horizontal * depth
}

@(test)
test :: proc(t: ^testing.T) {
    result1 := solve1("day2.test.txt")
    result2 := solve2("day2.test.txt")
    testing.expect_value(t, result1, 150)
    testing.expect_value(t, result2, 900)
}

main :: proc() {

    fmt.println("Part 1: ", solve1("day2.input.txt"))
    fmt.println("Part 2: ", solve2("day2.input.txt"))
}
