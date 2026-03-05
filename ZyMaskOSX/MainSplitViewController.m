//
//
// MainSplitViewController.m
// ZyMaskOSX
//
// Created by Shannon
        

#import "MainSplitViewController.h"
#import "OpcodeViewController.h"
#import "ResultTableViewController.h"
#import "ResultSplitViewController.h"
#import "ResultViewController.h"

@interface MainSplitViewController ()

@end

@implementation MainSplitViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do view setup here.
    
    OpcodeViewController *opcodeVC = (OpcodeViewController *)self.opcodeSplitViewItem.viewController;
    ResultSplitViewController *resultSplitVC = (ResultSplitViewController *)self.resultSplitViewItem.viewController;
    ResultTableViewController *resultTableVC = (ResultTableViewController *)resultSplitVC.resultTableViewItem.viewController;
    
    opcodeVC.delegate = resultTableVC;
}

- (void)hideOpcodeBar:(id)sender
{
    self.isBarCollapsed = !self.isBarCollapsed;
    [[[[self splitViewItems] firstObject] animator] setCollapsed:self.isBarCollapsed];
}

@end
