//
//
// MainSplitViewController.m
// ZyMaskOSX
//
// Created by Shannon
        

#import "MainSplitViewController.h"

@interface MainSplitViewController ()

@end

@implementation MainSplitViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do view setup here.
}

- (void)hideOpcodeBar:(id)sender
{
    self.isBarCollapsed = !self.isBarCollapsed;
    [[[[self splitViewItems] firstObject] animator] setCollapsed:self.isBarCollapsed];
}

@end
