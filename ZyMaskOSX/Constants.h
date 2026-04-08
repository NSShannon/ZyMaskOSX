//
//
// Constants.h
// ZyMaskOSX
//
// Created by Shannon
        

#ifndef Constants_h
#define Constants_h


typedef NS_OPTIONS(NSUInteger, OpcodeMaskOptions)
{
    OpcodeMaskOptionsNone       = 0,
    OpcodeMaskOptionSIB         = 1 << 0,
    OpcodeMaskOptionMODRM       = 1 << 1,
    OpcodeMaskOptionImm         = 1 << 2,
    OpcodeMaskOptionDisp        = 1 << 3,
    OpcodeMaskOptionREX         = 1 << 4,
    OpcodeMaskOptionVEX         = 1 << 5
    //OpcodeMaskOptionEVEX        = 1 << 6,
};

typedef NS_ENUM(NSUInteger, ExportFormatOptions)
{
    ExportFormatOptionsHexUnspaced,
    ExportFormatOptionsHexSpaced,
    ExportFormatOptionsCArrayHex,
    ExportFormatOptionsCArrayDecimal,
    ExportFormatOptionsPythonBytes
};

#endif /* Constants_h */
