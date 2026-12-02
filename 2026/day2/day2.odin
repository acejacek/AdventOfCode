package test
import "core:fmt"
import "core:os"
import "core:unicode/utf8"

// reorganize program to reach maximal distance
rebuildProgram :: proc(program: string) -> string {

    long_program: [dynamic]rune
    defer delete(long_program)

    // best sequence of moves assume start from 'r'
    for best in "rvbgyo" {
        for p in program {
            if p == best {
                append(&long_program, p)
            }
        }
    }

    return utf8.runes_to_string(long_program[:])
}

// execute program, return traveled distance
runProgram :: proc(program: string) -> int {

    waypoints :: "roygbv"
    position := 0
    distance := 0

    for p in program {
        step := len(waypoints) - position
        switch p {
            case 'r':
                position = 0
            case 'o':
                position = 1
            case 'y':
                position = 2
            case 'g':
                position = 3
            case 'b':
                position = 4
            case 'v':
                position = 5
        }

        step += position
        if step > 6 do step %= 6
        distance += step
    }

    return distance
}

main :: proc() {
    
    program, err := os.read_entire_file("input.txt", context.allocator)
    if err != nil {
        fmt.println("Can't read input file input.txt")
        return
    }
    defer delete(program, context.allocator)

    if runProgram("obbvb") == 16 {
        fmt.println("Part 1:", runProgram(string(program)))
    }

    if runProgram(rebuildProgram("vrvbvg")) == 33 {
        fmt.println("Part 2:", runProgram(rebuildProgram(string(program))))
    }
}

