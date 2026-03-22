//
//
// ZyMaskBridge.h
// ZyMaskOSX
//
// Created by Shannon
        

#ifndef ZyMaskBridge_h
#define ZyMaskBridge_h

#import <Foundation/Foundation.h>
#include "../ZyMaskOSX/Constants.h"

NS_ASSUME_NONNULL_BEGIN

@interface ZyInstructionInfo : NSObject

@property (nonatomic, copy) NSString *mnemonic;
@property (nonatomic, copy) NSString *opcodes;
@property (nonatomic, copy) NSString *maskedOpcodes;

@end

//FOUNDATION_EXPORT NSArray<NSString *> *ZyMaskInstructionsFromHexString(NSString *input, NSError **error);

FOUNDATION_EXPORT NSArray<ZyInstructionInfo *> * _Nullable ZyMaskInstructionsFromHexString(NSString *input, OpcodeMaskOptions options, NSError **error);

NS_ASSUME_NONNULL_END


#endif /* ZyMaskBridge_h */
