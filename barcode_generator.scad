/* [Barcode] */

// Render "bars" (dark stripes) of barcode
Render_Bars = true;
// Render "spaces" (light stripes) of barcode
Render_Spaces = true;

// Barcode size (width x height x thickness)
Barcode_Size = [65, 15, 0.4]; // .01

// Barcode code to create, excluding start/stop characters
Barcode_Code = "010101";

/* [Card] */

// Generate a card around the barcode
Generate_Card = true;

// Card size (width x height x thickness). Width and height must be larger than barcode. Default is approximately standard credit card size
Card_Size = [85, 54, 0.8]; // .01

// Radius of card's rounded corners. Set to 0 for square corners. Default is standard credit card size
Card_Rounded_Corner_Radius = 3.18;

// Offset of the barcode within the card, from the lower left corner
Barcode_Offset = [0, 3, 0.4]; // .01

// Automatically align the barcode to the centre of the card (widthways), overriding the width offset in "Barcode Offset"
Barcode_Align_Card_Centre = true;

/* Barcode type definitions
 *
 * Each barcode type is an Object, which must have two members:
 * "bits_per_char": An integer specifying the number of bits per character
 * "chars": An Object, where each member is a character in the barcode's character set. The member name is a single-character string identifying the character, and the member value is the binary-encoded stripe pattern of the character
 */

/* https://embeddedengineeringgroup.com/embeddedengineeringgroup/ESE/code39.html */
Code_39 = object(
    [
        ["bits_per_char", 12],
        ["chars", object([
            ["1", 0xD2B],
            ["2", 0xB2B],
            ["3", 0xD95],
            ["4", 0xA6B],
            ["5", 0xD35],
            ["6", 0xB35],
            ["7", 0xA5B],
            ["8", 0xD2D],
            ["9", 0xB2D],
            ["0", 0xA6D],
            ["*", 0x96D]
        ])]
    ]
);

/* Generic helper modules */

/**
 * @brief Apply a fillet (corner rounding)
 *
 * @param r(Number): Fillet radius
 */
module fillet(r) {
   offset(r = r) {
     offset(delta = -r) {
       children();
     }
   }
}

/**
 * @brief Make a barcode stripe (single line of colour)
 *
 * @param color(String | Vector): Color of the stripe
 * @param size(Vector[3]): Size of the stripe (XYZ)
 */
module make_stripe(color, size)
{
    color(color)
    {
        cube(size);
    }
}

/**
 * @brief Make a barcode character
 *
 * @param char_set(Object): Character set for a barcode type. Must conform to requirements of "Barcode type definitions"
 * @param char(String[1]): Character to make. Must exist in the given char_set
 * @param stripe_size(Vector[3]): Size of the stripe (XYZ)
 * @param bars(Boolean): Optionally render bars (dark stripes)
 * @param spaces(Boolean): Optionally render spaces (light stripes)
 */
module make_barcode_character(char_set, char, stripe_size, bars, spaces)
{
    for (stripe = [ 0 : char_set["bits_per_char"] - 1 ])
    {
        // Stripe is a bar if the bit is set, otherwise a space
        Bar = (char_set["chars"][char] >> (11 - stripe)) & 0x1;
            
        if((Bar && bars) || (!Bar && spaces))
        {
            translate([stripe_size[0] * stripe, 0, 0])
            {
                make_stripe(Bar ? "black" : "white", stripe_size);
            }
        }
    }
}

/* Barcode type-specific modules */

/**
 * @brief Make a Code 39 barcode
 *
 * @param code(String): Barcode code to generate. All characters in the string must exist in the character set
 * @param bars(Boolean): Optionally render bars (dark stripes)
 * @param spaces(Boolean): Optionally render spaces (light stripes)
 */
module make_barcode_code_39(code, bars, spaces)
{
    char_bits = Code_39["bits_per_char"];
    offset_per_char = char_bits + 1;
    
    /* Num stripes is stripes per char * number of chars
     * Stripes per char includes the space after the char
     * Number of chars is length of code + 2 start/stop chars
     * Finally, subtract trailing space (stripes per char includes
     * space, but the last char shouldn't have a trailing space)
     */
    num_stripes = (offset_per_char * (len(code) + 2) - 1);
    stripe_size = [Barcode_Size[0] / num_stripes, Barcode_Size[1], Barcode_Size[2]];

    make_barcode_character(Code_39, "*", stripe_size, bars, spaces);
    if(spaces)
    {
        translate([stripe_size[0] * char_bits, 0, 0])
        {
            make_stripe("white", stripe_size);
        }
    }
    translate([stripe_size[0] * offset_per_char, 0, 0])
    {
        for(i = [0 : len(code) - 1])
        {
            translate([stripe_size[0] * offset_per_char * i, 0, 0])
            {
                make_barcode_character(Code_39, code[i], stripe_size, bars, spaces);
                if(spaces)
                {
                    translate([stripe_size[0] * char_bits, 0, 0])
                    {
                        make_stripe("white", stripe_size);
                    }
                }
            }
        }
    }
    translate([stripe_size[0] * offset_per_char * (len(code) + 1), 0, 0])
    {
        make_barcode_character(Code_39, "*", stripe_size, bars, spaces);
    }
}

/* Main barcode and card modules */

/**
 * @brief Make a barcode
 *
 * @param bars(Boolean): Optionally render bars (dark stripes)
 * @param spaces(Boolean): Optionally render spaces (light stripes)
 *
 * @note Currently only one type of barcode (Code 39) is supported.
 * If more barcode types are added, this will be the generic module
 * that calls the type-specific generation module.
 */
module make_barcode(bars, spaces)
{
    resolved_barcode_offset =
        !Barcode_Align_Card_Centre ? Barcode_Offset
        : [(Card_Size[0] - Barcode_Size[0]) / 2, Barcode_Offset[1], Barcode_Offset[2]];

    translate(resolved_barcode_offset)
    {
        make_barcode_code_39(Barcode_Code, bars, spaces);
    }
}

/**
 * @brief Make a card
 */
module make_card()
{
    color("white")
    {
        linear_extrude(height = Card_Size[2])
        {
            fillet(Card_Rounded_Corner_Radius)
            {
                square([Card_Size[0], Card_Size[1]]);
            }
        }
    }
}

/* main */

if(Generate_Card)
{
    difference()
    {
        make_card();
        make_barcode(true, true);
    }
}

make_barcode(Render_Bars, Render_Spaces);
