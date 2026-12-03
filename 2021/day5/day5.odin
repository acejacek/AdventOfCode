package day5

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"

VectorPair :: [2][2]int

// check vertical lines (.x are equal)
markVertical :: proc(playfield: ^[]uint, lines: ^[dynamic]VectorPair, width: int) {
    for line in lines {
        if line[0].x == line[1].x {
            from := line[0].y
            to := line[1].y
            if from > to {
                from, to = to, from
            }
            for y in from..=to {
                playfield[width * y + line[0].x] += 1
            }
        }
    }
}

// check vertical lines (.x are equal)
markHorizontal :: proc(playfield: ^[]uint, lines: ^[dynamic]VectorPair, width: int) {
    for line in lines {
        if line[0].y == line[1].y {
            from := line[0].x
            to := line[1].x
            if from > to {
                from, to = to, from
            }
            for x in from..=to {
                playfield[x + line[0].y * width] += 1
            }
        }
    }
}

// check diagonal lines (deltaX == deltaY), diagonals are 45 deg
markDiaginal :: proc(playfield: ^[]uint, lines: ^[dynamic]VectorPair, width: int) {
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
            // start at x,y and draw by dx,dy delta times
            for _ in 0..=delta {
                playfield[x + y * width] += 1
                x += dx
                y += dy
            }
        }
    }
}

// read file and extract lines definition
prepareLines :: proc(filepath: string) -> ([dynamic]VectorPair, int, int) {
    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file", filepath)
        os.exit(1)
    }
    defer delete(data, context.allocator)

    s := string(data)
    lines: [dynamic]VectorPair
    width := 0
    height := 0
    for line in strings.split_lines_iterator(&s) {

        temp: []string = strings.split_multi(line, {",", " -> "})
        line: VectorPair
        line[0].x, _ = strconv.parse_int(temp[0])
        line[0].y, _ = strconv.parse_int(temp[1])
        line[1].x, _ = strconv.parse_int(temp[2])
        line[1].y, _ = strconv.parse_int(temp[3])
        append(&lines, line)

        width = max(width, line[0].x, line[1].x)
        height = max(height, line[0].y, line[1].y)
    }

    return lines, width + 1, height + 1
}

solve :: proc(filepath: string, problem: int = 1) -> int {
    lines, width, height := prepareLines(filepath)

    playfield := make([]uint, width * height)
    defer delete(playfield)

    markVertical(&playfield, &lines, width)
    markHorizontal(&playfield, &lines, width)
    if problem == 2 {
        markDiaginal(&playfield, &lines, width)
    }

    //showPlayfield(playfield, width, height)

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
        if idx % x == 0 {
            fmt.println()
        }
        fmt.print(i)
    }
    fmt.println()
}

main :: proc() {

    if solve("day5.test.txt") == 5 {
        fmt.println("Part 1:", solve("day5.input.txt"))
    }
    
    if solve("day5.test.txt", 2) == 12 {
        fmt.println("Part 2:", solve("day5.input.txt", 2))
    }
   
}

