package day3

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:testing"

solve1 :: proc(filepath: string) -> i64 {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return 0
    }
    defer delete(data, context.allocator)

    it := string(data)

    gamma: i64 = 0
    epsilon: i64 = 0

    measurements: [dynamic]string
    defer delete(measurements)


    for line in strings.split_lines_iterator(&it) {
        append(&measurements, line)
    }

    for i in 0..<len(measurements[0]) {
        most_common := 0
        for m in measurements {
            if m[i] == '1' {
                most_common += 1;
            } else {
                most_common -= 1;
            }
        }
        //fmt.println("bit ", i, "most common is ", most_common)
            gamma <<= 1;
            epsilon <<= 1;
        if most_common > 0 {
            gamma += 1;
        } else {
            epsilon += 1;
        }
    }
    return gamma * epsilon
}

// convert binary number in string to i65
string2int :: proc(val: string) -> i64 {
    result:i64 = 0
    for c in val {
        result <<= 1
        if c == '1' do result += 1
    }
    return result
}

solve2 :: proc(filepath: string) -> i64 {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file ", filepath)
        return 0
    }
    defer delete(data, context.allocator)

    it := string(data)

    gamma: i64 = 0
    epsilon: i64 = 0

    oxygen: [dynamic]string
    defer delete(oxygen)
    for line in strings.split_lines_iterator(&it) {
        append(&oxygen, line)
    }
    // input data for co2 is copy of oxygen input data
    co2 := make([dynamic]string, len(oxygen), cap(oxygen))
    defer delete(co2)
    copy(co2[:], oxygen[:])

    bits := len(oxygen[0])

    for i in 0..<bits {
        most_common := 0
        for m in oxygen {
            if m[i] == '1' {
                most_common += 1;
            } else {
                most_common -= 1;
            }
        }
        removed := true
        for removed {
            removed = false
            if most_common >= 0 { // 1 >= 0
                for m, idx in oxygen {
                    if m[i] != '1' && len(oxygen) > 1 {
                        //                    fmt.println("removing ", m, " at ", idx)
                        unordered_remove(&oxygen, idx)
                        removed = true
                    }
                }
            } else {
                for m, idx in oxygen {
                    if m[i] == '1' && len(oxygen) > 1 {
                        //                    fmt.println("removing ", m, " at ", idx)
                        unordered_remove(&oxygen, idx)
                        removed = true
                    }
                }
            }
        }
        if len(oxygen) == 1 do break
    }

    for i in 0..<bits {
        least_common := 0
        for m in co2 {
            if m[i] == '1' {
                least_common -= 1;
            } else {
                least_common += 1;
            }
        }
        removed := true
        for removed {
            removed = false
            if least_common <= 0 { // 1 >= 0
                for m, idx in co2 {
                    if m[i] != '0' && len(co2) > 1 {
                        unordered_remove(&co2, idx)
                        removed = true
                    }
                }

            } else {
                removed := true
                for removed {
                    removed = false
                    for m, idx in co2 {
                        if m[i] == '0' && len(co2) > 1 {
                            unordered_remove(&co2, idx)
                            removed = true
                        }
                    }
                }
            }
        }
        if len(co2) == 1 do break
    }

    return string2int(oxygen[0]) * string2int(co2[0])

}

@(test)
test :: proc(t: ^testing.T) {
    result1 := solve1("day3.test.txt")
    testing.expect_value(t, result1, 198)
    result2 := solve2("day3.test.txt")
    testing.expect_value(t, result2, 230)
}

main :: proc() {

    fmt.println("Part 1: ", solve1("day3.input.txt"))
    fmt.println("Part 2: ", solve2("day3.input.txt"))
}
