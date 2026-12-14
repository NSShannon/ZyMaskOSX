//
//
// MainSplitViewController.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Cocoa/Cocoa.h>
#import "OpcodeInputDelegate.h"

@class BinaryScanViewController;

NS_ASSUME_NONNULL_BEGIN

@interface MainSplitViewController : NSSplitViewController <OpcodeInputDelegate>


@property (weak) IBOutlet NSSplitViewItem *opcodeSplitViewItem;
@property (weak) IBOutlet NSSplitViewItem *resultSplitViewItem;

@property (nonatomic) BOOL isBarCollapsed;
@property (nonatomic, weak, nullable) BinaryScanViewController *scanViewController;

-(IBAction)hideOpcodeBar:(id)sender;
-(IBAction)openBinary:(id)sender;

@end

NS_ASSUME_NONNULL_END
