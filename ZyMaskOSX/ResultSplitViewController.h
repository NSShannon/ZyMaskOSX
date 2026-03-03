//
//
// ResultSplitViewController.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface ResultSplitViewController : NSSplitViewController

@property (weak) NSSplitViewItem *resultTable;
@property (weak) NSSplitViewItem *resultOpcodes;

@end

NS_ASSUME_NONNULL_END
