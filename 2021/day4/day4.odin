package day4

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"

solve1 :: proc(filepath: string) -> int {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return 0
    }
    defer delete(data, context.allocator)

    lines := strings.split_lines(string(data))
    moves := strings.split_multi(lines[0], {","})
    boards: [dynamic][5][]string

    // generate boards, from 2nd line until groups of lines end
    for current_line := 2; current_line < len(lines) ; current_line += 6 {

        bingo: [5][]string
        for i in 0..<5 {
            bingo[i] = strings.fields(lines[current_line + i])
        }
        append(&boards, bingo)
    }

    for move in moves {
        for &board, idx in boards {
        
            if checkBoard(&board, move) {
                return calculateScore(&board, move)
            }
        }
    }

    fmt.println("error")
    return 0
}

solve2 :: proc(filepath: string) -> int {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return 0
    }
    defer delete(data, context.allocator)

    lines := strings.split_lines(string(data))
    moves:= strings.split_multi(lines[0], {" ", ","})
    boards: [dynamic][5][]string
    defer delete(boards)

    for current_line := 2; current_line < len(lines) ; current_line += 6 {

        bingo: [5][]string
        for i in 0..<5 {
            bingo[i] = strings.fields(lines[current_line + i])
        }
        append(&boards, bingo)
    }

    // I indicate here which boards won
    win_marker := make([]bool, len(boards))
    defer delete(win_marker)
    remain := len(boards)

    for move in moves {
        for &board, idx in boards {
            if !win_marker[idx] && checkBoard(&board, move) {
                if remain == 1 { 
                    // last one!
                    return calculateScore(&board, move)
                } else {
                    win_marker[idx] = true
                    remain -= 1
                }   
            }
        }
    }

    fmt.println("error")
    return 0
}

// check if move winns board
checkBoard :: proc(board: ^[5][]string, move: string) -> bool {

    // does move exist in board?
    found: bool = false
    for line, row in board {
        for value, col in line {
            if value == move {
                board[row][col] = "*"
                found = true
            }
        }
    }
    if !found do return false

    // check, if bingo criteria is fulfill
    // all in row?
    for line in board {
        full: bool = true
        for value in line {
            if value != "*" {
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

// sum all remaining values and multiply by winning number
calculateScore :: proc(board: ^[5][]string, winning_number: string) -> int {
    winning_number, _ := strconv.parse_int(winning_number, 10)

    sum := 0
    for line in board {
        for value in line {
            if value != "*" {
                conv, _ := strconv.parse_int(value, 10)
                sum += conv
            }
        }
    }

    return winning_number * sum
}

main :: proc() {

    if solve1("day4.test.txt") == 4512 {
        fmt.println("Part 1: ", solve1("day4.input.txt"))
    }
    if solve2("day4.test.txt") == 1924 {
        fmt.println("Part 2: ", solve2("day4.input.txt"))
    }
}
