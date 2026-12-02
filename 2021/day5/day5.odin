package day5

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:log"

solve1 :: proc(filepath: string) -> int {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return 0
    }
    defer delete(data, context.allocator)

    s := string(data)
    Vector :: [2]int
    lines: [dynamic][2]Vector
    for line in strings.split_lines_iterator(&s) {

        temp: []string = strings.split_multi(line, {",", " -> "})
        line: [2]Vector
        line[0].x, _ = strconv.parse_int(temp[0])
        line[0].y, _ = strconv.parse_int(temp[1])
        line[1].x, _ = strconv.parse_int(temp[2])
        line[1].y, _ = strconv.parse_int(temp[3])

        append(&lines, line)
    }

        fmt.println(lines)
    return 0
}

main :: proc() {

    context.logger = log.create_console_logger()

    fmt.println(solve1("day5.test.txt"))

/*
    if solve1("day4.test.txt") == 4512 {
        fmt.println("Part 1: ", solve1("day4.input.txt"))
    }
    if solve2("day4.test.txt") == 1924 {
        fmt.println("Part 2: ", solve2("day4.input.txt"))
    }
    */
}
