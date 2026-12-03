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
    maxX := 0
    maxY := 0
    for line in strings.split_lines_iterator(&s) {

        temp: []string = strings.split_multi(line, {",", " -> "})
        line: [2]Vector
        line[0].x, _ = strconv.parse_int(temp[0])
        line[0].y, _ = strconv.parse_int(temp[1])
        line[1].x, _ = strconv.parse_int(temp[2])
        line[1].y, _ = strconv.parse_int(temp[3])
        append(&lines, line)

        if maxX < line[0].x do maxX = line[0].x
        if maxX < line[1].x do maxX = line[1].x
        if maxY < line[0].y do maxY = line[0].y
        if maxY < line[1].y do maxY = line[1].y
    }

    fmt.println(lines)

    playfield := make([]int, (maxX + 1) * (maxY + 1))
    defer delete(playfield)

    for line in lines {
        if line[0].x == line[1].x {
            fmt.print(line[0], line[1])
            for y in line[0].y..=line[1].y {
                playfield[(maxX + 1) * y + line[0].x] += 1
            }
            continue
        }
        if line[0].y == line[1].y {
            for x in line[0].x..=line[1].x {
//                playfield[x + line[0].y * (maxX + 1)] += 1
            }
            continue
        }
    }

    showPlayfield(playfield, maxX, maxY)

    return 0
}

showPlayfield :: proc(playfield: []int, x: int, y: int) {

    for i, idx in playfield {
        fmt.print(i)
        if idx % (x + 1) == 0 {
            fmt.println()
        }
    }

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
