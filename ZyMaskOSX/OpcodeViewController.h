//
//
// OpcodeViewController.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface OpcodeViewController : NSViewController<NSTextViewDelegate>

@property (weak)IBOutlet NSTextView *opcodeTextView;

@end

NS_ASSUME_NONNULL_END
