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
    OpcodeMaskOptionsNone       = 1 << 0,
    OpcodeMaskOptionSIB         = 1 << 1,
    OpcodeMaskOptionMODRM       = 1 << 2,
    OpcodeMaskOptionImm         = 1 << 3,
    OpcodeMaskOptionREX         = 1 << 4,
    OpcodeMaskOptionVEX         = 1 << 5
    //OpcodeMaskOptionEVEX        = 1 << 6,
};

#endif /* Constants_h */
