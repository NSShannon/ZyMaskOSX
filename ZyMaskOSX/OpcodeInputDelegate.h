//
//
// OpcodeInputDelegate.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Foundation/Foundation.h>

@class ZyInstructionInfo;

NS_ASSUME_NONNULL_BEGIN

@protocol OpcodeInputDelegate <NSObject>

-(void)didReceiveInstructions:(nullable NSArray<ZyInstructionInfo*> *)instructions;

@end

NS_ASSUME_NONNULL_END
