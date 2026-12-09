package day6

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:math"
import "core:slice"
import "core:testing"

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
        defer delete(dat)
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
            // probably totally unnecesarry
            for r, idx in l.connections {
                if r == lightID {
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
       v v     <- at next corner light wil have only 2 connections step 2
   o x x x x x
   x x x x x x
   x x x x x x
   x x x x x x
 */

solve2 :: proc(filename: string, test: bool = false) -> (f64, f64) {

    lights := prepare(filename)
    defer delete(lights)

    // find first corner
    corner: int
    for l, &v in &lights {
        if v.connections_count == 2 { // 2 connections only
            v.x = 0
            v.y = 0
            v.visited = true
            corner = l
            break;
        }
    }

    current := corner

    // initiate first row, y=0
    endOfRow: bool = false
    for x := 0; !endOfRow; {
        for next in lights[current].connections {
            if !lights[next].visited && lights[next].connections_count < 4 {
                x += 1
                l := &lights[next]
                l.x = x
                l.y = 0
                l.visited = true
                if l.connections_count == 2 do endOfRow = true // end of row
                current = next
                break;
            }
        }
    }
/*  
   select 1 cell from corner of previous pass
   | seach for next node which has 2 visited heighbours. will olways be the next horizontal
   v v    
   o x x x x x <- last one has no neighboures with 2 visited nodes = next line
   x x x x x x
   x x x x x x
   x x x x x x
 */
    for y := 1; ; y += 1{
        x := 0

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
            break // done!
        }

        // mark first element of line
        c := &lights[corner]
        c.visited = true
        c.x = 0
        c.y = y

        current = corner
        endOfRow = false
        for !endOfRow {
            endOfRow = true // assume it's end of row
            for next in lights[current].connections {
                if next not_in lights || lights[next].visited do continue

                // check if has 2 visited neighbours 2
                sumOfVisitedN := 0
                for n in lights[next].connections {
                    if lights[n].visited do sumOfVisitedN += 1
                }
                if sumOfVisitedN < 2 do continue

                x += 1
                l := &lights[next]
                l.x = x
                l.y = y
                l.visited = true
                current = next
                endOfRow = false;  // node with 2 visited neihbours has been found
                break;
            }
        }
    }

    x1 := f64(lights[1].x)
    x2 := f64(lights[2].x)
    x3 := f64(lights[3].x)
    y1 := f64(lights[1].y)
    y2 := f64(lights[2].y)
    y3 := f64(lights[3].y)
    xn := f64(lights[2026].x)
    yn := f64(lights[2026].y)
    
    x1p : f64 = 47
    y1p : f64 = 30
    x2p : f64 = 29
    y2p : f64 = 59
    x3p : f64 = 56
    y3p : f64 = 35

    when ODIN_TEST {
        assert(testSquare(lights))
        assert(testCollision(lights))
        assert(testDistance(lights))
        if test { // in case of test run overwrite input with test data
            xn = f64(lights[7].x)
            yn = f64(lights[7].y)
            x1p = 11
            y1p = 20
            x2p = 10
            y2p = 22
            x3p = 12
            y3p = 20
        }
    }
    // Barycentric coordinates
    // denominator M
    m: f64 = (y2-y3)*(x1-x3)+(x3-x2)*(y1-y3)
    // weights
    lambda1: f64 = ((y2 - y3) * (xn - x3) + (x3 - x2) * (yn - y3)) / m
    lambda2: f64 = ((y3 - y1) * (xn - x3) + (x1 - x3) * (yn - y3)) / m
    lambda3: f64 = 1 - lambda1 - lambda2
    // map to new coordinates
    xnp := lambda1 * x1p + lambda2 * x2p + lambda3 * x3p
    ynp := lambda1 * y1p + lambda2 * y2p + lambda3 * y3p

    return xnp, ynp
}

when ODIN_TEST {
    // is result square?
    testSquare :: proc(lights: map[int]Light) -> bool {
        maxX := 0
        maxY := 0
        for light, v in lights {
            if maxX < v.x do maxX = v.x
            if maxY < v.y do maxY = v.y
        }
        if maxX != maxY {
            fmt.println("Light grid is not square:", maxX, maxY)
            return false
        }
        return true
    }
    // collision test - two lights with same coordinates
    testCollision :: proc(lights: map[int]Light) -> bool {
        for light, v in lights {
            for otherLight, w in lights {
                if light != otherLight && v.x == w.x && v.y == w.y {
                    fmt.println("collision:", lights[light], lights[otherLight])
                    return false;
                }
            }
        }
        return true
    }

    // distance test - is connected lights have coords too far apart
    testDistance :: proc(lights: map[int]Light) -> bool {
        for l, v in lights {
            for c in v.connections {
                if c in lights && (abs(lights[c].x - v.x) > 1 || abs(lights[c].y - v.y) > 1) {
                    fmt.println("too far apart:", lights[l], lights[c])
                    return false
                }
            }
        }
        return true
    }
}

@(test)
test :: proc(t: ^testing.T) {
    id := solve1("test.txt")
    testing.expect_value(t, id, 6)
    x, y := solve2("test.txt", true)
    testing.expect_value(t, x, 12)
    testing.expect_value(t, y, 22)
}

main :: proc() {
    fmt.println("Part 1:", solve1("input.txt"))
    fmt.printfln("Part 2: %v,%v", solve2("input.txt"))
}

