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

solve2 :: proc(filename: string) -> (int, int) {

    lights := prepare(filename)
    defer delete(lights)

    x := 0
    y := 0
    // first corner
    corner: int
    for l, &v in &lights {
        if v.connections_count == 2 {
            v.x = x
            v.y = y
            v.visited = true
            corner = l
            break;
        }
    }

    fmt.println("corner:", corner, lights[corner])

    current := corner

    // initiate first row
row: for {
        for next in lights[current].connections {
            if !lights[next].visited && lights[next].connections_count < 4 {
                fmt.println("my next will be",next)
                x += 1
                l := &lights[next]
                l.x = x
                l.y = y
                l.visited = true
                if l.connections_count == 2 do break row
                current = next
                break;
            }
        }
    }
   
    // iterate next rows 
    for {
        fmt.println("next line")
        x = 0
        y += 1

        // check if corner from where we started next line is connected to remaining unvisited one
        last := true
        for next in lights[corner].connections {
            if next in lights && !lights[next].visited {
                corner = next // we have new corner light
                last = false
                break;
            }
        }
        if last {
            fmt.println("Cant find next corners")
            break
        }

        // mark first element of line
        c := &lights[corner]
        c.visited = true
        c.x = 0
        c.y = y

        current = corner

row2:   for {
            for next in lights[current].connections {
                if next not_in lights || lights[next].visited do continue

                fmt.println("checking", next)
                // check if has 2 visited neighbours 2
                sumOfVisitedN := 0
                for n in lights[next].connections {
                    if lights[n].visited do sumOfVisitedN += 1
                }
                fmt.println("visited", sumOfVisitedN)
                if sumOfVisitedN < 2 do continue
                fmt.println("my next will be",next)
                x += 1
                l := &lights[next]
                l.x = x
                l.y = y
                l.visited = true
                if l.connections_count <= 3 do break row2
                current = next
                break;

            }
        }
    }

    for light, v in lights {
        fmt.println(light,":",v.x, v.y)
    }

    return 0, 0
}

main :: proc() {

  if solve1("test.txt") == 6 {
      fmt.println("Part 1:", solve1("input.txt"))
  }
  if x, y := solve2("test.txt") ; x == 12 && y == 22 {
      fmt.println("Part 2:", solve2("input.txt"))
  }
}

