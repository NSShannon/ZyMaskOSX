//
//
// BinaryScanViewController.h
// ZyMaskOSX
//
// Created by Shannon


#import <Cocoa/Cocoa.h>
#import "../ZyMask/ZyMaskBridge.h"

NS_ASSUME_NONNULL_BEGIN

@interface BinaryScanViewController : NSViewController

-(void)updateWithInstructions:(nullable NSArray<ZyInstructionInfo *> *)instructions;
-(IBAction)openBinary:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
