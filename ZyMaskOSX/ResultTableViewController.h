//
//
// ResultTableViewController.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Cocoa/Cocoa.h>
#import "SceneRootView.h"
#import "../ZyMask/ZyMaskBridge.h"

NS_ASSUME_NONNULL_BEGIN

@interface ResultTableViewController : NSViewController<NSTableViewDelegate, NSTableViewDataSource, SceneRootViewDelegate>

@property (weak) IBOutlet NSTableView *tableView;
//@property (nonatomic, strong) NSString *ogOpcodes;
//@property (nonatomic, strong) NSArray<NSString *> *instructions;
//@property (nonatomic, strong) NSArray<NSString *> *maskedOpcodes;


@property (nonatomic, copy) NSArray<ZyInstructionInfo *> *instructions;

-(void)updateWithInstructions:(nullable NSArray<ZyInstructionInfo *> *)instructions;

@end

NS_ASSUME_NONNULL_END
