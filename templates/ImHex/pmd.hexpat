#pragma name "PMD Model Descriptor"
#pragma description "PMD (Prism3D Model Descriptor)"
#pragma category "Game Assets/3D"
#pragma version "1.0"
#pragma file_extensions pmd
#pragma magic [ 04 00 00 00 ] @ 0x00
#pragma array_limit 0xFFFFFF
#pragma pattern_limit 0xFFFFFFF

struct PMDheader {
    le u32 format_version  [[color("FF557F"), name("Version"),                  comment("PMD format version")]];
    le u32 mat_per_var     [[color("C3B882"), name("Materials / Variant"),      comment("Number of materials per one variant")]];
    le u32 variant_count   [[color("6A56B3"), name("Variants"),                 comment("Number of variants: size of the variant name table")]];
    le u32 parts_count     [[color("FFAA00"), name("Parts"),                    comment("Number of parts: matches the parts count in PMG")]];
    le u32 look_count      [[color("FFD166"), name("Looks"),                    comment("Number of looks: size of the look name table")]];
    le u32 matrix_count    [[color("AAFF7F"), name("Ranges"),                   comment("Number of slot ranges: matches the look count in PMG")]];
    le u32 slots           [[color("808080"), name("Slots"),                    comment("Number of slots: always 2 * ranges")]];
    le u32 slots_size      [[color("808080"), name("Slots Size"),               comment("Size of the slots block")]];
    le u32 string_size     [[color("808080"), name("Strings Size"),             comment("Size of the material paths block")]];
};

struct Offset {
    le u32 mat_name_ofs  [[color("FF557F"), name("Variants Offset"),            comment("Offset to variant names")]];
    le u32 look_name_ofs [[color("C3B882"), name("Looks Offset"),               comment("Offset to look names")]];
    le u32 slots_ofs     [[color("6A56B3"), name("Slots Offset"),               comment("Offset to slot ranges")]];
    le u32 matrix_ofs    [[color("FFAA00"), name("Matrix Offset"),              comment("Offset to the looks matrix")]];
    le u32 attr_ofs      [[color("AAFF7F"), name("Attributes Offset"),          comment("Offset to slot attributes")]];
    le u32 mat_ofs_ofs   [[color("FFD166"), name("Material Offsets Offset"),    comment("Offset to the material path offsets table")]];
    le u32 string_ofs    [[color("808080"), name("Strings Offset"),             comment("Offset to material paths")]];
};

struct Variants {
    le u64 variant_name_token [[color("C3B882"), name("Name"), comment("Variant name: 64-bit base-38 token")]];
};

struct Looks {
    le u64 look_name_token    [[color("C3B882"), name("Name"), comment("Look name: 64-bit base-38 token; label of one matrix row")]];
};

struct Slots {
    le u32 first [[color("6A56B3"), name("First Slot"), comment("First slot of the range: always 2 * range index")]];
    le u32 end   [[color("6A56B3"), name("End Slot"),   comment("End slot: always 2 * index + 2, not included")]];
};

struct Attributes {
    le u64 name   [[color("AAFF7F"), name("Name"),     comment("VISIBLE (even slot) or COLLIDE (odd slot)")]];
    le u32 zero   [[color("808080"), name("Zero"),     comment("Always 0")]];
    le u32 index4 [[color("AAFF7F"), name("Index x4"), comment("Always 4 * slot index; this is NOT a file offset")]];
};

struct PMDLookRow {
    le u32 slots[parent.header.slots] [[color("AAFF00"), name("Cells"), comment("1 = slot is active in this look, 0 = disabled")]];
};

struct Offsets {
    le u32 start [[color("FFD166"), name("Start"), comment("Offset of the path start")]];
    le u32 end   [[color("FFD166"), name("End"),   comment("Offset of the path end")]];
};

struct MaterialPath {
    char path[] [[color("0000FF"), name("Path"), comment("Latin-1; read until NUL; length = end - start offset")]];
};

struct PMDFile {
    PMDheader header  [[name("Header")]];
    Offset    offset  [[name("Offsets")]];
    Variants variant [header.variant_count] [[color("C3B882"), name("Variants"), comment("One skin name per entry: AFRICA, DEFAULT, BUCK ...")]];
    Looks loooks [header.look_count] [[color("FFD166"), name("Looks"),           comment("Look i = label of matrix row i: BUCK, DOE, DEFAULT ...")]];
    Slots slots [header.slots/2] [[color("6A56B3"), name("Slot Ranges"),         comment("Range i covers slots 2*i and 2*i+1")]];
    Attributes attributes [header.slots] [[color("AAFF7F"), name("Slot Attributes"), comment("Alternating: VISIBLE, COLLIDE, VISIBLE, COLLIDE ...")]];
    PMDLookRow matrix[header.look_count] [[name("Looks Matrix"),                 comment("Row i = loooks[i]; inside the row — one cell per slot")]];
    Offsets offsets [(header.mat_per_var * header.variant_count) / 2] [[color("FFD166"), name("Material Offsets"), comment("start/end pairs; the difference = path length")]];
    MaterialPath materials [header.mat_per_var * header.variant_count] [[color("0000FF"), name("Material Paths"), comment("Packed tightly, in order: variant * mat_per_var + n")]];
};

PMDFile PMD @ 0x00;
