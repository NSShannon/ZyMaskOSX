//
//
// ResultTableViewController.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Cocoa/Cocoa.h>
#import "OpcodeInputDelegate.h"

NS_ASSUME_NONNULL_BEGIN

@interface ResultTableViewController : NSViewController<NSTableViewDelegate, NSTableViewDataSource, OpcodeInputDelegate>

@property (weak) IBOutlet NSTableView *tableView;
@property (nonatomic, strong) NSString *ogOpcodes;
@property (nonatomic, strong) NSArray<NSString *> *instructions;
@property (nonatomic, strong) NSArray<NSString *> *maskedOpcodes;


@end

NS_ASSUME_NONNULL_END
