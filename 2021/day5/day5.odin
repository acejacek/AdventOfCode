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

    playfield := make([]int, (maxX + 1) * (maxY + 1))
    defer delete(playfield)

    for line in lines {
        // check vertical lines (.x are equal)
        if line[0].x == line[1].x {
            from := line[0].y
            to := line[1].y
            if from > to {
                from, to = to, from
            }
            for y in from..=to {
                playfield[(maxX + 1) * y + line[0].x] += 1
            }
            continue
        }
        // check vertical lines (.x are equal)
        if line[0].y == line[1].y {
            from := line[0].x
            to := line[1].x
            if from > to {
                from, to = to, from
            }
            for x in from..=to {
                playfield[x + line[0].y * (maxX + 1)] += 1
            }
            continue
        }
    }

//    showPlayfield(playfield, maxX, maxY)

    count := 0
    for i in playfield {
        if i > 1 {
            count += 1
        }
    }

    return count
}

showPlayfield :: proc(playfield: []int, x: int, y: int) {

    fmt.println("Size x:", x, "y:", y)
    for i, idx in playfield {
        if idx != 0 && idx % (x + 1) == 0 {
            fmt.println()
        }
        fmt.print(i)
    }
    fmt.println()
}

solve2 :: proc(filepath: string) -> int {


    return 0
}

main :: proc() {

    context.logger = log.create_console_logger()

//    fmt.println(solve2("day5.test.txt"))

    if solve1("day5.test.txt") == 5 {
        fmt.println("Part 1: ", solve1("day5.input.txt"))
    }
    
    if solve2("day5.test.txt") == 12 {
        fmt.println("Part 2: ", solve2("day5.input.txt"))
    }
   
}
