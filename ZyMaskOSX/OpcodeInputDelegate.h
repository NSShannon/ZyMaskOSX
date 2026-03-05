//
//
// OpcodeInputDelegate.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Foundation/Foundation.h>
#import "Constants.h"

NS_ASSUME_NONNULL_BEGIN

@protocol OpcodeInputDelegate <NSObject>

-(void)didReceiveOpcodeString:(NSString *)opcodes options:(OpcodeMaskOptions)options;

@end

NS_ASSUME_NONNULL_END
