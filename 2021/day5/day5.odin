package day5

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:log"

Vector :: [2]int

// check vertical lines (.x are equal)
markVertical :: proc(playfield: ^[]int, lines: ^[dynamic][2]Vector, maxX: int) {
    for line in lines {
        if line[0].x == line[1].x {
            from := line[0].y
            to := line[1].y
            if from > to {
                from, to = to, from
            }
            for y in from..=to {
                playfield[maxX * y + line[0].x] += 1
            }
        }
    }
}

// check vertical lines (.x are equal)
markHorizontal :: proc(playfield: ^[]int, lines: ^[dynamic][2]Vector, maxX: int) {
    for line in lines {
        if line[0].y == line[1].y {
            from := line[0].x
            to := line[1].x
            if from > to {
                from, to = to, from
            }
            for x in from..=to {
                playfield[x + line[0].y * maxX] += 1
            }
        }
    }
}

// check diagonal lines (deltaX == deltaY))
markDiaginal :: proc(playfield: ^[]int, lines: ^[dynamic][2]Vector, maxX: int) {
    for line in lines {
        if abs(line[0].x - line[1].x) == abs(line[0].y - line[1].y) {
            delta := abs(line[0].x - line[1].x)
            x := line[0].x
            y := line[0].y
            dx := 1
            dy := 1
            if line[0].x > line[1].x {
                dx = -1
            }
            if line[0].y > line[1].y {
                dy = -1
            }

            for _ in 0..=delta {
                playfield[x + y * maxX] += 1
                x += dx
                y += dy
            }
        }
    }
}

prepareLines :: proc(filepath: string) -> ([dynamic][2]Vector, int, int) {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return nil, 0, 0
    }
    defer delete(data, context.allocator)

    s := string(data)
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

        maxX = max(maxX, line[0].x, line[1].x)
        maxY = max(maxY, line[0].y, line[1].y)
/*
        if maxX < line[0].x do maxX = line[0].x
        if maxX < line[1].x do maxX = line[1].x
        if maxY < line[0].y do maxY = line[0].y
        if maxY < line[1].y do maxY = line[1].y
        */
    }

    return lines, maxX + 1, maxY + 1
}

solve :: proc(filepath: string, problem: int) -> int {

    lines, maxX, maxY := prepareLines(filepath)

    playfield := make([]int, maxX * maxY)
    defer delete(playfield)

    markVertical(&playfield, &lines, maxX)
    markHorizontal(&playfield, &lines, maxX)
    if problem == 2 {
        markDiaginal(&playfield, &lines, maxX)
    }

    //showPlayfield(playfield, maxX, maxY)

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
        if idx != 0 && idx % x == 0 {
            fmt.println()
        }
        fmt.print(i)
    }
    fmt.println()
}

main :: proc() {

    context.logger = log.create_console_logger()

    if solve("day5.test.txt", 1) == 5 {
        fmt.println("Part 1: ", solve("day5.input.txt", 1))
    }
    
    if solve("day5.test.txt", 2) == 12 {
        fmt.println("Part 2: ", solve("day5.input.txt", 2))
    }
   
}
