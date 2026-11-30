package day4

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
    lines := strings.split_lines(it)

    //fmt.println(lines)
    moves := strings.split_multi(lines[0], {" ", ","})
//    fmt.println("moves:", moves)

//    for line in strings.split_lines_iterator(&it) {
//        fmt.println(line)

    boards : [dynamic][5][]string

    for current_line := 2; current_line < len(lines) ; current_line += 6 {

//        bingo := make([5][5]int, 5, 5)

        bingo : [5][]string
        for i in 0..<5 {
            bingo[i] = strings.fields(lines[current_line + i])
        }

        append(&boards, bingo)

    }

    for val in moves {
        for &board, idx in boards {
            if checkBoard(&board, val) {
                return calculateScore(&board, val)
            }
        }
    }

    fmt.println("error")
    return 0
}

checkBoard :: proc(board: ^[5][]string, val: string) -> bool {

//    fmt.println("Bingo board :", board^)
    // find if val is in board
    found: bool = false
    for line, row in board {
        for point, col in line {
            if point == val {
//                fmt.println("hit at col ", col, " row ", row)
                board[row][col] = "*"
                found = true
            }
        }
    }
    if !found do return false
//    fmt.println("Bingo board :", board^)

    // check, if bingo criteria is fulfill
    // all in row?
    for line in board {
        full: bool = true
        for point in line {
            if point != "*" {
                full = false
                break
            }
        }
        if full do return true
    }
    // all in column?
    for col in 0..<5 {
        full: bool = true
        for row in 0..<5 {
            if board[row][col] != "*" {
                full = false
                break
            }
        }
        if full do return true
    }

    return false
}

calculateScore :: proc(board: ^[5][]string, val: string) -> int {

    val, _ := strconv.parse_int(val, 10)

    sum := 0
    for line in board {
        for data in line {
            if data != "*" {
                conv, _ := strconv.parse_int(data, 10)
                sum += conv
            }
        }
    }

    return val * sum
}

main :: proc() {

    if solve1("day4.test.txt") == 4512 {
        fmt.println("Part 1: ", solve1("day4.input.txt"))
    }
}
