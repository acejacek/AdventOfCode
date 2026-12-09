package day6

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:math"
import "core:slice"
import "core:testing"

At :: struct {
    x: int,
    y: int,
}

Between :: struct {
    a: string,
    b: string,
}

From :: struct {
    location: string,
    dx: int,
    dy: int,
}

Instruction :: union {
    At,
    Between,
    From,
}



// read file
prepare :: proc(filepath: string) -> map[string]Instruction {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file", filepath)
        os.exit(1)
    }
//    defer delete(data, context.allocator)
    
    inp := string(data)

    instructions := make(map[string]Instruction)

    for line in strings.split_lines_iterator(&inp) {
        dat := strings.split_multi(line, {" is "})
//        defer delete(dat)
        if strings.contains(dat[1], "from") {
            params := strings.split_multi(dat[1], {" ",","})
//            defer delete(params)
            dx, _ := strconv.parse_int(params[0],10)
            dy, _ := strconv.parse_int(params[1],10)
            instructions[dat[0]] = From {
                location = params[3],
                dx = dx,
                dy = dy}

            fmt.println("From:",dat[0], instructions[dat[0]])
            continue;
        }
        if strings.contains(dat[1], "at") {
            params := strings.split_multi(dat[1], {" ",","})
//            defer delete(params)
            x, _ := strconv.parse_int(params[1],10)
            y, _ := strconv.parse_int(params[2],10)
            instructions[dat[0]] = At {
                x = x,
                y = y}

            fmt.println("At:",dat[0], instructions[dat[0]])
            continue;
        }
        if strings.contains(dat[1], "between") {

            params := strings.split_multi(dat[1], {" "," and "})
//            defer delete(params)
            instructions[dat[0]] = Between {
                a = params[1],
                b = params[3]}

            fmt.println("Between:",dat[0], instructions[dat[0]])
            continue;
        }
        fmt.println("Unknown line", dat)
    }


    // this array will hold instructions
    return instructions
}

processInstruction :: proc(instructions: map[string]Instruction, i: string) -> (int, int) {

    fmt.println("->")

    switch v in instructions[i] {
    case At:
        fmt.println("instr:",i,v)
        fmt.println("at:",v.x, v.y)
        return v.x, v.y

    case From:
        x, y := processInstruction(instructions, v.location)
        fmt.println("instr:",i,v)
        fmt.println("from", x,v.dx,y,v.dy,"=", x + v.dx, y + v.dy)
        return x + v.dx, y + v.dy

    case Between:
        ax, ay := processInstruction(instructions, v.a)
        bx, by := processInstruction(instructions, v.b)
        fmt.println("instr:",i,v)
        fmt.println("between", ax, ay, "and", bx, by, "=", (ax + bx) / 2, (ay + by) / 2)
        return (ax + bx / 2), (ay + by) / 2
    }
    fmt.println("no match")
    return 0,0
}

// peel the onion
solve1 :: proc(filename: string) -> (int, int){

    instructions := prepare(filename)
    defer delete(instructions)


    x, y :=  processInstruction(instructions, "SHOVEL")
    fmt.println(instructions)
    return x, y
}

/*
@(test)
test :: proc(t: ^testing.T) {
    id := solve1("test.txt")
    testing.expect_value(t, id, 6)
    x, y := solve2("test.txt", true)
    testing.expect_value(t, x, 12)
    testing.expect_value(t, y, 22)
}
*/

main :: proc() {
    fmt.println("Part 1:", solve1("test.txt"))
//    fmt.printfln("Part 2: %v,%v", solve2("input.txt"))
}

