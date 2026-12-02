package test
import "core:fmt"
import "core:unicode/utf8"

// reorganize program to reach maximal distance
rebuildProgram :: proc(program: string) -> string {

    long_program: [dynamic]rune
    defer delete(long_program)

    // best sequence of moves assume start from 'r'
    for best in "rvbgyo" {
        for i in program {
            if i == best {
                append(&long_program, i)
            }
        }
    }

    return utf8.runes_to_string(long_program[:])
}

// execute program, return traveled distance
runProgram :: proc(program: string) -> int {

    waypoints := "roygbv"
    position := 0
    distance := 0

    for p in program {
        step := 6 - position
        switch p {
            case 'r':
                position = 0
            case 'o':
                position = 1
            case 'y':
                position = 2
            case 'g':
                position = 3
            case 'b':
                position = 4
            case 'v':
                position = 5
        }

        step += position
        if step > 6 do step %= 6
        distance += step
    }

    return distance
}

main :: proc() {
    
    program := "ggyogrvoogvorryrvgogovvggrggogoogoyvgggyggyyvoorggogovgggoovyrgvgrgvygvggyggogrorrogovvovoyvgoogvogygovygovovrvgyvooyooggvrgvogvroovgoggooygygrogooyvooygygogyyoyoorgvvvggorygoogggogovvyroggoggoggyggogrggyvggvvggoorggogvggorvrgvvoogoyrggyyyyyorrrvvvogygyvrvgovrgygyvgoovorgoyggvoygyrgggggyggogvoyggrgyggvogooorgvyogyoorgygggovgrvyooygoyorogggygyroororroygroyroygoryyogooggyygggyovgggoygyvrovvgrvgovoooorgggyvogvvvorvooggovoyyovyvgovvggovgvooooogorogogooygyovyvorgvoooooyoygvyyggggyogrvoyogogvgyrrvggygggyvgvggyggvggyyorrrgogogogvyyvvogyvoygyvyvvoyrrgvgvgggrgoyyoyygooggorooyrgorvooyrrygoogyroogggrorgggygogyoovgyrgyovgrvgovogryyvgygvgyvoggyrygyrgvooyoygvyrorvyoogrooyvyogogyyoggvgoorovovrgggoggvgyrggoygyggyrrgygvyoyooygrgvvgovgygoogvyrrgoovgvgryoggoggrogoyyrrvggogogoogrorovoooooyoyooooogrvgororyvoggrovrooogyvggrgorgygryvogvgogvooovoovggrggvgyvgyvyogoyovgvgogorvgvyovyryyggyggvgrovrvgvrgroyyrvrgyggygoygyvggrygoygogoggyvroygvgooryrgyyygyroygyovgo"

    if runProgram("obbvb") == 16 {
        fmt.println("Part 1:", runProgram(program))
    }

    if runProgram(rebuildProgram("vrvbvg")) == 33 {
        fmt.println("Part 2:", runProgram(rebuildProgram(program)))
    }
}

