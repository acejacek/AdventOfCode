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
    duplicated := make(map[string]int)

    for line in strings.split_lines_iterator(&inp) {
        dat := strings.split_multi(line, {" is "})
//        defer delete(dat)
        key := dat[0]

       if strings.contains(dat[1], "from") {
            params := strings.split_multi(dat[1], {" ",","})
//            defer delete(params)
            dx, _ := strconv.parse_int(params[0],10)
            dy, _ := strconv.parse_int(params[1],10)
            instructions[key] = From {
                location = params[3],
                dx = dx,
                dy = dy}

            continue;
        }
        if strings.contains(dat[1], "at") {
            params := strings.split_multi(dat[1], {" ",","})
//            defer delete(params)
            x, _ := strconv.parse_int(params[1],10)
            y, _ := strconv.parse_int(params[2],10)
            instructions[key] = At {
                x = x,
                y = y}

            continue;
        }
        if strings.contains(dat[1], "between") {

            params := strings.split_multi(dat[1], {" "," and "})
//            defer delete(params)
            instructions[key] = Between {
                a = params[1],
                b = params[3]}

            continue;
        }
        fmt.println("Unknown line", dat)
    }
    // this map will hold instructions
    return instructions
}

processInstruction :: proc(instructions: map[string]Instruction, i: string) -> (int, int) {
    
    switch v in instructions[i] {
    case At:
        return v.x, v.y

    case From:
        x, y := processInstruction(instructions, v.location)
        return x + v.dx, y + v.dy

    case Between:
        ax, ay := processInstruction(instructions, v.a)
        bx, by := processInstruction(instructions, v.b)
        return (ax + bx) / 2, (ay + by) / 2
    }
//    newKey := strings.concatenate({i,"x"})
//    fmt.println("no match", i, instructions[i], "searching for", newKey)
//    return processInstruction(instructions, newKey)
    fmt.println("no match", i)
    return 0,0
}

solve1 :: proc(filename: string) -> (int, int){

    instructions := prepare(filename)
    defer delete(instructions)

    return processInstruction(instructions, "SHOVEL")
}

solve2 :: proc(filename: string) -> (int, int){

    instructions := prepare(filename)
    defer delete(instructions)

/*
   all instruction sneeds to be converted to matrix and silved as one equasion

      A

     ABC  DEF GHI ... X ... DER   solX solY
   |  1    0   2      -1     3  | 1234  2345
   |  0    1   1      0      1  | 123  443
   |.                           |
   |.                           |
   |       ... . . . .          | 


   Solve matrix to single diaonal using Gauss Jordan Elimination. There will be only 1 in diagonal
   xolution will be in augmented part where column X is 1

 */

    return processInstruction(instructions, "X")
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
    if x, y := solve1("test.txt"); x == 10185 && y == 13797 {
        fmt.printfln("Part 1: %v,%v", solve1("input.txt"))
    }
//    fmt.printfln("Part 2: %v,%v", solve2("input.txt"))
}
