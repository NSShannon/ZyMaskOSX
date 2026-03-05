//
//
// ResultSplitViewController.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface ResultSplitViewController : NSSplitViewController

@property (weak) IBOutlet NSSplitViewItem *resultTableViewItem;
@property (weak) IBOutlet NSSplitViewItem *resultOpcodesViewItem;

@end

NS_ASSUME_NONNULL_END
