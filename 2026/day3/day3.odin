package day3

import "core:fmt"
import "core:os"
import "core:strings"

part1 :: proc(forest: ^[dynamic]string) -> int {

    counter:= 0

    // check all possible square sizes that start at x, y
    for size in 1..<len(forest) {  // square size 
        for y in 0..<len(forest) - size {
            for x in 0..<len(forest[0]) - size {
                if (forest[y]       [x]        == '#' &&
                    forest[y]       [x + size] == '#' &&
                    forest[y + size][x]        == '#' &&
                    forest[y + size][x + size] == '#') {
                    counter += 1
                }
            }
        }
    }
    return counter
}

// point at x, y is out of bounds, or not a tree=#
notValid :: proc(forest: ^[dynamic]string, x: int, y: int) -> bool {

    return x < 0 || x >= len(forest[0]) ||  
           y < 0 || y >= len(forest)    ||
           forest[y][x] != '#'
}

part2 :: proc(forest: ^[dynamic]string) -> int {
/*
   keep constant voronoi distance between vertices
x   x      x          x             x
              x                 x          
                    x   x                     
          x                          x     
x   x        x        x          x          
*/
    counter:= 0

    for size in 1..=len(forest) {  // square size
        for y in 0..<len(forest) {
            for x in 0..<len(forest[0]) {
                // first corner, always in the same spot
                if (forest[y][x] != '#') do continue

                // check thre other corners in different positions (rotated)
                // modify by adding dx,dy where dx+dy=size is constans
                for dx, dy := size, 0; dx > 0; dx, dy = dx - 1, dy + 1 {
                    //second corner
                    newX := x + dx
                    newY := y + dy
                    if notValid(forest, newX, newY) do continue

                    // third
                    newX -= dy
                    newY += dx
                    if notValid(forest, newX, newY) do continue

                    // fourth
                    newX -= dx
                    newY -= dy
                    if notValid(forest, newX, newY) do continue

                    // all criterias fulfilled
                    counter += 1
                }
            }
        }
    }
    return counter
}

main :: proc() {
    
    //input, err := os.read_entire_file("test.txt", context.allocator)
    input, err := os.read_entire_file("input.txt", context.allocator)
    if err != nil {
        fmt.println("Can't read input file input.txt")
        return
    }
    defer delete(input, context.allocator)

    inp := string(input)

    forest: [dynamic]string
    defer delete(forest)
    for line in strings.split_multi_iterate(&inp, {"\n"}) {
        append(&forest, line)
    }

    fmt.println("Part 1:", part1(&forest))
    fmt.println("Part 2:", part2(&forest))
}
