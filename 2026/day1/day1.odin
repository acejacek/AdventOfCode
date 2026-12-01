package day1

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"

solve1 :: proc(filepath: string) -> (int, int) {
 
    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return 0, 0
    }
    defer delete(data, context.allocator)

    lines := strings.split_lines(string(data))
    defer delete(lines)

    freq_table := make([]int, 1001)
    defer delete(freq_table)

    for line in lines {
        value, ok := strconv.parse_int(line, 10)
        if ok { 
            freq_table[value] += 1
        }
    }

    // single pass to find 3 most frequent ids
    Extreme :: [2]int
    a: Extreme
    b: Extreme
    c: Extreme
    for freq, id in freq_table {
        if freq >= a.y {
            c = b
            b = a
            a.y = freq
            a.x = id
            continue
        }
        if freq >= b.y {
            c = b
            b.y = freq
            b.x = id
            continue
        }
        if freq > c.y {
            c.y = freq
            c.x = id
        }
    }

    // single pass to find 3 least common ids
    r: Extreme = {0, a.y}  // set max freq as already discovered top freq
    s: Extreme = {0, a.y}
    t: Extreme = {0, a.y}
    for freq, id in freq_table {
        if freq == 0 do continue
        if freq <= r.y {
            t = s
            s = r
            r.y = freq
            r.x = id
            continue
        }
        if freq <= s.y {
            t = s
            s.y = freq
            s.x = id
            continue
        }
        if freq < t.y {
            t.y = freq
            t.x = id
        }
    }

    return a.x * b.x * c.x, r.x * s.x * t.x 
}

main :: proc() {

    
    if part1, part2 := solve1("day1.test.txt"); part1 == 186276 && part2 == 193050 {
        part1, part2 := solve1("day1.input.txt")
        fmt.println("Part 1:", part1)
        fmt.println("Part 2:", part2)
    }
}
