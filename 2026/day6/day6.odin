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
    x: int,
    y: int,
    visited: bool,
}

Grid :: struct {
    x: int,
    y: int,
}

Direction :: enum {
    right,
    down,
    left,
    up,
    LOOP,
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
        // [TODO] there is map_insert()
        if id not_in lights {
            lights[id] = Light{connections_count = 0}
        }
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

//    fmt.println(lights)
    return lights
}

// peel the onion
solve1 :: proc(filename: string) -> int {

    lights := prepare(filename)
    defer delete(lights)
   
    // remove outer lights until only one left 
    for len(lights) > 1 {
        // find outer lights
        outerLights := make([dynamic]int)
        defer delete(outerLights)
        for id in lights {
            // outies are with less that 4 neighbours
            if lights[id].connections_count < 4 {
                append(&outerLights, id)
            }
        }

        // remove outer lights
        for outer in outerLights {
            removeLight(&lights, outer)
        }
    }

    // [TODO] is there a better method to find last element in map?
    for id in lights {
        return id
    }

    return 0 // unreachable()
}

removeLight :: proc(lights: ^map[int]Light, lightID:int) {
    // indicate in connected lights that there is one less neighbour
    for n in lights[lightID].connections {
        if n in lights {
            l := &lights[n]
            // in connected light remove link back to light which is about to be removed
            for r, idx in l.connections {
                if r == lightID {
  //                  fmt.println("remove", lightID,"from",n,"->",l)
                    l.connections[idx] = -1  // -1 is placeholder for former connection
                    l.connections_count -= 1
                    break;
                }
            }
        }
    }
    delete_key(lights, lightID)
}

/* slice the cheese
       current. start at corner and follow next with 3 or less neighbours
       | next
       v v 
                <- at next corner light wil have only 2 connections = change direction
   o x x x x x
   x x x x x x
   x x x x x x
   x x x x x x
 */

solve2 :: proc(filename: string) -> int {

    lights := prepare(filename)
    defer delete(lights)

    // first corner
    corner: int
    for l in &lights {
        if lights[l].connections_count == 2 {
            corner = l
            break;
        }
    }

    fmt.println("corner:", lights[corner])

    

    direction: Direction = .left
    x := 0
    y := 0

    grid[corner] = Grid{x, y}

    for len(lights) > 0 {
        for next in lights[corner].connections {
            if next > 0 {
                if lights[next].connections_count < 4 {
                    fmt.println("my next node", next, lights[next])
                    #partial switch direction {
                    case .left: 
                        x += 1
                    case .down:
                        y += 1
                    case .right:
                        x -= 1
                    case .up:
                        y -= 1
                    }
                    grid[next] = Grid{x, y}
                    removeLight(&lights, corner)
                    corner = next;
                    break;
                }
            }
        }
    }
    

    return 0
}
main :: proc() {

  if solve1("test.txt") == 6 {
      fmt.println("Part 1:", solve1("input.txt"))
  }
  if solve2("test.txt") == 35332647 {
      fmt.println("Part 2:", solve2("input.txt"))
  }
}

