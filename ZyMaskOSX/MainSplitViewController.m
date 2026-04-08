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
    
    opcodeVC.delegate = self;
}

- (void)hideOpcodeBar:(id)sender
{
    self.isBarCollapsed = !self.isBarCollapsed;
    [[[[self splitViewItems] firstObject] animator] setCollapsed:self.isBarCollapsed];
}

#pragma mark OpcodeInputDelegate

-(void)didReceiveInstructions:(NSArray<ZyInstructionInfo *> * _Nullable)instructions
{
    ResultSplitViewController *resultSplitVC = (ResultSplitViewController *)self.resultSplitViewItem.viewController;
    ResultTableViewController *resultTableVC = (ResultTableViewController *)resultSplitVC.resultTableViewItem.viewController;
    ResultViewController *resultVC = (ResultViewController *)resultSplitVC.resultOpcodesViewItem.viewController;

    [resultTableVC updateWithInstructions:instructions];
    [resultVC updateWithInstructions:instructions];
}

@end
