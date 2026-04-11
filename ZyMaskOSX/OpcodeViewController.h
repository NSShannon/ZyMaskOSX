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

@property (weak) IBOutlet NSButton *sibCheckBox;
@property (weak) IBOutlet NSButton *modrmCheckBox;
@property (weak) IBOutlet NSButton *immCheckBox;
@property (weak) IBOutlet NSButton *rexCheckBox;
@property (weak) IBOutlet NSButton *vexCheckBox;
@property (weak) IBOutlet NSButton *evexCheckBox;
@property (weak) IBOutlet NSButton *dispCheckBox;
@property (weak) IBOutlet NSButton *legacyPrefixCheckBox;


-(IBAction)maskOpcode:(id)sender;

@end

NS_ASSUME_NONNULL_END
