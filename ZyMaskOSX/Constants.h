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
    OpcodeMaskOptionREX         = 1 << 3,
    OpcodeMaskOptionVEX         = 1 << 4
    //OpcodeMaskOptionEVEX        = 1 << 5,
};

#endif /* Constants_h */
