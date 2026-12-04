package day4

import "core:fmt"
import "core:os"
import "core:strings"
import "core:slice"
import "core:unicode/utf8"

// find shortest pattern which wil match the barcode. Return pattern length
findPatternLen :: proc(barcode: string) -> int {
    // [FIXME] min pattern should include at least all unique letters
    for pattern_size in 1..<len(barcode) { // max pattern size is length of barcode
        pattern := slice.clone(transmute([]u8)barcode[:pattern_size]) // pattern is first few element from barcode
        defer delete(pattern)
        good := true // assume it is a good pattern
        // compare all other substrings with pattern
n_sub:  for sub_start := pattern_size ; sub_start < len(barcode); sub_start += pattern_size {
            pattern_idx := 0
            for j := sub_start; j < len(barcode) && j < sub_start + pattern_size; j += 1 {
                if pattern[pattern_idx] == barcode[j] ||  // pattern matches letter in barcode
                   barcode[j] == '?' {                    // or barcode accepts anything here
                    pattern_idx += 1
                    continue
                }
                if pattern[pattern_idx] == '?' {
                    pattern[pattern_idx] = barcode[j]  // replace wildcard in pattern, so it won'tt match-all next time
                    pattern_idx += 1
                    continue
                }
                good = false
                break n_sub // no point to investigate this pattern any further
            }
        }
        if good do return pattern_size
    }

    return len(barcode) // worse case scenario
}

main :: proc() {
//    input, err := os.read_entire_file("test.txt", context.allocator)
    input, err := os.read_entire_file("input.txt", context.allocator)
    if err != nil {
        fmt.println("Can't read input file input.txt")
        os.exit(1)
    }
    defer delete(input, context.allocator)

    // part 1
    inp := string(input)
    sum_of_patterns := 0
    for line in strings.split_multi_iterate(&inp, {"\n"}) {
        sum_of_patterns += findPatternLen(line)
    }

    fmt.println("Part 1:", sum_of_patterns)

    // part 2
    inp = string(input)
    inp, _ = strings.remove_all(inp, "\n")
    fmt.println("Part 2:", findPatternLen(inp))
}



