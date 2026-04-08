//
//
// ResultViewController.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Cocoa/Cocoa.h>
#import "../ZyMask/ZyMaskBridge.h"

NS_ASSUME_NONNULL_BEGIN

@interface ResultViewController : NSViewController

@property (weak) IBOutlet NSPopUpButton *formatOptions;
@property (unsafe_unretained) IBOutlet NSTextView *resultTextView;

-(void)updateWithInstructions:(nullable NSArray<ZyInstructionInfo *> *)instructions;

@end

NS_ASSUME_NONNULL_END
