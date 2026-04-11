//
//
// ZyMaskBridge.h
// ZyMaskOSX
//
// Created by Shannon
        

#ifndef ZyMaskBridge_h
#define ZyMaskBridge_h

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSErrorDomain const ZyMaskErrorDomain;

typedef NS_ENUM(NSInteger, ZyMaskErrorCode)
{
    ZyMaskErrorCodeEmptyInput     = 1,
    ZyMaskErrorCodeOddLengthToken = 2,
    ZyMaskErrorCodeInvalidHexByte = 3,
};

typedef NS_OPTIONS(NSUInteger, OpcodeMaskOptions)
{
    OpcodeMaskOptionsNone       = 0,
    OpcodeMaskOptionSIB         = 1 << 0,
    OpcodeMaskOptionMODRM       = 1 << 1,
    OpcodeMaskOptionImm         = 1 << 2,
    OpcodeMaskOptionDisp        = 1 << 3,
    OpcodeMaskOptionREX         = 1 << 4,
    OpcodeMaskOptionVEX         = 1 << 5,
    OpcodeMaskOptionEVEX        = 1 << 6,
    OpcodeMaskOptionLegacyPrefix = 1 << 7,
};

@interface ZyInstructionInfo : NSObject

@property (nonatomic, copy) NSString *mnemonic;
@property (nonatomic, copy) NSString *opcodes;
@property (nonatomic, copy) NSString *maskedOpcodes;

@end


FOUNDATION_EXPORT NSArray<ZyInstructionInfo *> * _Nullable ZyMaskInstructionsFromHexString(NSString *input, OpcodeMaskOptions options, NSError **error);

NS_ASSUME_NONNULL_END


#endif /* ZyMaskBridge_h */
