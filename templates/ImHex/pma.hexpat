#pragma name "PMA Animation File"
#pragma description "PMA (Prism3D Model Animation)"
#pragma category "Game Assets/3D"
#pragma version "1.1"
#pragma file_extensions pma
#pragma magic [ 03 00 00 00 ] @ 0x00
#pragma array_limit 0xFFFFFF
#pragma pattern_limit 0xFFFFFFF

struct PMAheader {
    le u32 format_version  [[color("FF557F"), name("Version"),          comment("PMA format version")]];
    le u64 name_token      [[color("C3B882"), name("Name"),             comment("Animation name: 64-bit base-38 token")]];
    le u16 keys_count      [[color("6A56B3"), name("Keys"),             comment("Number of frames")]];
    le u16 has_root        [[color("FFAA00"), name("Flags"),            comment("has_root == 2 — Root Motion block present")]];
    le u32 bones_count     [[color("AAFF7F"), name("Bones"),            comment("Number of bones")]];
    le float duration      [[color("FFD166"), name("Duration"),         comment("Seconds (keys_count-1) * dt")]];
    le u32 keys_off        [[color("808080"), name("KEY Offset"),       comment("Start of Frames block")]];
    le u32 ids_off         [[color("808080"), name("ID Offset"),        comment("Start of Bone IDs block")]];
    le u32 anim_off        [[color("808080"), name("Transform Offset"), comment("Start of Transforms block")]];
    le u32 anim_end        [[color("808080"), name("Motion Offset"),    comment("End of Transform = start of Root Motion")]];
    le u32 eof             [[color("808080"), name("EOF"),              comment("End of file")]];
};

struct BoneTransform {
    le float orientation_w [[color("FF0000"), name("Orientation W")]];
    le float orientation_x [[color("FF0000"), name("Orientation X")]];
    le float orientation_y [[color("FF0000"), name("Orientation Y")]];
    le float orientation_z [[color("FF0000"), name("Orientation Z")]];
    le float rotation_w    [[color("00FF00"), name("Rotation W")]];
    le float rotation_x    [[color("00FF00"), name("Rotation X")]];
    le float rotation_y    [[color("00FF00"), name("Rotation Y")]];
    le float rotation_z    [[color("00FF00"), name("Rotation Z")]];
    le float position_x    [[color("0000FF"), name("Position X")]];
    le float position_y    [[color("0000FF"), name("Position Y")]];
    le float position_z    [[color("0000FF"), name("Position Z")]];
    le float scale_x       [[color("00FFFF"), name("Scale X")]];
    le float scale_y       [[color("00FFFF"), name("Scale Y")]];
    le float scale_z       [[color("00FFFF"), name("Scale Z")]];
};

struct FrameRow {
    BoneTransform bones[parent.header.bones_count] [[name("Bones")]];
};

struct RootMotionKey {
    le float position_x    [[ name("Position X")]];
    le float position_y    [[ name("Position Y")]];
    le float position_z    [[ name("Position Z")]];
};

struct PMAFile {
    PMAheader header [[name("Header")]];
    le float  frame_dt[header.keys_count]  @ header.keys_off [[color("AAFF00"), name("Frames"), comment("Delta time, usually 1/24")]];
    u8        bone_ids[header.bones_count] @ header.ids_off  [[color("5DF087"), name("Bone IDs"), comment("Bone numbers in the PMG skeleton")]];
    FrameRow  frames[header.keys_count]    @ header.anim_off [[color("FF9EC4"), name("Transforms"), comment("Main transformations: frame × bone")]];

    if (header.has_root == 2) {
        RootMotionKey root_motion[header.keys_count] @ header.anim_end [[color("FFD166"), name("Root Motion"), comment("Root Motion - model movement in the world")]];
    }
};

PMAFile PMA @ 0x00;
