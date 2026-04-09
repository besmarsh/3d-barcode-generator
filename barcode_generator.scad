// Render "bars" (dark stripes) of barcode
Render_Bars = true;
// Render "spaces" (light stripes) of barcode
Render_Spaces = true;

// Width of each stripe
Stripe_Width = 1; // [0.1:0.1:10]

// Height of stripes
Stripe_Height = 15; // [1:0.1:30]

// Thickness of barcode
Barcode_Thickness = 1; // [0.1:0.1:5]

// Barcode code to create, excluding start/stop characters
Barcode_Code = "010101";

// Generate a card around the barcode
Generate_Card = true;

// Card size (width x height x thickness). Width and height must be larger than barcode. Default is approximately standard credit card size
Card_Size = [85, 54, 0.8];

// Offset of the barcode within the card, from the lower left corner
Barcode_Offset = [0, 0, 0];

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

module make_stripe(color)
{
    color(color)
    {
        cube([Stripe_Width, Stripe_Height, Barcode_Thickness]);
    }
}

module make_barcode_character(char_set, char)
{
    for (stripe = [ 0 : char_set["bits_per_char"] - 1 ])
    {
        // Stripe is a bar if the bit is set, otherwise a space
        Bar = (char_set["chars"][char] >> (11 - stripe)) & 0x1;
            
        if((Bar && Render_Bars) || (!Bar && Render_Spaces))
        {
            translate([Stripe_Width * stripe, 0, 0])
            {
                make_stripe(Bar ? "black" : "white");
            }
        }
    }
}

module make_barcode_code_39(code)
{
    char_bits = Code_39["bits_per_char"];
    offset_per_char = char_bits + 1;

    make_barcode_character(Code_39, "*");
    translate([Stripe_Width * char_bits, 0, 0])
    {
        make_stripe("white");
    }
    translate([Stripe_Width * offset_per_char, 0, 0])
    {
        for(i = [0 : len(code) - 1])
        {
            translate([Stripe_Width * offset_per_char * i, 0, 0])
            {
                make_barcode_character(Code_39, code[i]);
                translate([Stripe_Width * char_bits, 0, 0])
                {
                    make_stripe("white");
                }
            }
        }
    }
    translate([Stripe_Width * offset_per_char * (len(code) + 1), 0, 0])
    {
        make_barcode_character(Code_39, "*");
    }
}

module make_barcode()
{
    translate(Barcode_Offset)
    {
        make_barcode_code_39(Barcode_Code);
    }
}

module make_card()
{
    color("white")
    {
        cube(Card_Size);
    }
}

if(Generate_Card)
{
    difference()
    {
        make_card();
        make_barcode();
    }
}

make_barcode();
