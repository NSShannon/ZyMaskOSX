//
//
// MainSplitViewController.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface MainSplitViewController : NSSplitViewController


@property (weak) IBOutlet NSSplitViewItem *opcodeSplitViewItem;
@property (weak) IBOutlet NSSplitViewItem *resultSplitViewItem;




@property (nonatomic) BOOL isBarCollapsed;

-(IBAction)hideOpcodeBar:(id)sender;

@end

NS_ASSUME_NONNULL_END
