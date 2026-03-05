//
//
// OpcodeViewController.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Cocoa/Cocoa.h>
#import "OpcodeInputDelegate.h"

NS_ASSUME_NONNULL_BEGIN

@interface OpcodeViewController : NSViewController<NSTextViewDelegate>

@property (weak)IBOutlet NSTextView *opcodeTextView;
@property (nonatomic, weak) id<OpcodeInputDelegate> delegate;

-(IBAction)maskOpcode:(id)sender;

@end

NS_ASSUME_NONNULL_END
