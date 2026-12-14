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
#import "BinaryScanViewController.h"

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

-(void)openBinary:(id)sender
{
    [self.scanViewController openBinary:sender];
}

#pragma mark OpcodeInputDelegate

-(void)didReceiveInstructions:(NSArray<ZyInstructionInfo *> * _Nullable)instructions
{
    ResultSplitViewController *resultSplitVC = (ResultSplitViewController *)self.resultSplitViewItem.viewController;
    ResultTableViewController *resultTableVC = (ResultTableViewController *)resultSplitVC.resultTableViewItem.viewController;

    [resultTableVC updateWithInstructions:instructions];
    [[self resultViewController] updateWithInstructions:instructions];
    [self.scanViewController updateWithInstructions:instructions];
}

#pragma mark Private Helpers

-(ResultViewController *)resultViewController
{
    ResultSplitViewController *resultSplitVC = (ResultSplitViewController *)self.resultSplitViewItem.viewController;
    return (ResultViewController *)resultSplitVC.resultOpcodesViewItem.viewController;
}

@end
