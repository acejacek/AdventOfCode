package day6

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:math"
import "core:slice"

Light :: struct {
    connections_count: int,
    connections: [4]int,
}

// read file
prepare :: proc(filepath: string) -> map[int]Light {

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Can't read input file", filepath)
        os.exit(1)
    }
    defer delete(data, context.allocator)
    
    inp := string(data)

    // this array will hold all lights
    lights: map[int]Light

    for line in strings.split_lines_iterator(&inp) {
        dat := strings.split_multi(line, {"-"})
        id, _ := strconv.parse_int(dat[0], 10)
        lights[id] = Light{connections_count = 0}
        for c in strings.split_multi_iterate(&dat[1], {","}) {
            new_conn, _ := strconv.parse_int(c, 10)
            if light, ok := &lights[new_conn]; ok {      
                light := &lights[new_conn]
                light.connections[light.connections_count] = id
                light.connections_count += 1
            } else {
                lights[new_conn] = Light{connections_count = 1, connections = {id, 0, 0, 0}}
            }

            if light, ok := &lights[id]; ok {      
                light.connections[light.connections_count] = new_conn
                light.connections_count += 1
            }
        }
    }

    fmt.println(lights)

    for id, light in lights
        for connected in light.connections {
            if c_id, c_light := &lights[connected] ; ok {

            }
        }
    return lights
}

solve1 :: proc(filename: string) -> int {

    lights := prepare(filename)
    defer delete(lights)

    return len(lights);
}


main :: proc() {

  if solve1("test.txt") == 6 {
      fmt.println("Part 1:", solve1("input.txt"))
  }
//  if solve2("test.txt") == 35332647 {
//      fmt.println("Part 2:", solve2("input.txt"))
//  }
}

