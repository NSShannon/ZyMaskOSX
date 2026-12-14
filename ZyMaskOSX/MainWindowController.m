//
//
// MainWindowController.m
// ZyMaskOSX
//
// Created by Shannon
        

#import "MainWindowController.h"
#import "MainSplitViewController.h"
#import "BinaryScanViewController.h"

@interface MainWindowController ()

@end

@implementation MainWindowController

- (void)windowDidLoad
{
    [super windowDidLoad];
    [self embedScanBar];
}

#pragma mark Private Helpers

-(void)embedScanBar
{
    if (![self.contentViewController isKindOfClass:MainSplitViewController.class])
        return;

    MainSplitViewController *splitVC = (MainSplitViewController *)self.contentViewController;
    BinaryScanViewController *scanVC = [BinaryScanViewController new];
    NSRect windowFrame = self.window.frame;

    NSViewController *containerVC = [NSViewController new];
    containerVC.view = [[NSView alloc] initWithFrame:splitVC.view.frame];
    [containerVC addChildViewController:splitVC];
    [containerVC addChildViewController:scanVC];

    NSView *splitView = splitVC.view;
    NSView *scanView = scanVC.view;
    splitView.translatesAutoresizingMaskIntoConstraints = NO;
    scanView.translatesAutoresizingMaskIntoConstraints = NO;
    [containerVC.view addSubview:splitView];
    [containerVC.view addSubview:scanView];
    [scanView setContentHuggingPriority:NSLayoutPriorityRequired forOrientation:NSLayoutConstraintOrientationVertical];

    [NSLayoutConstraint activateConstraints:@[
        [splitView.topAnchor constraintEqualToAnchor:containerVC.view.topAnchor],
        [splitView.leadingAnchor constraintEqualToAnchor:containerVC.view.leadingAnchor],
        [splitView.trailingAnchor constraintEqualToAnchor:containerVC.view.trailingAnchor],
        [scanView.topAnchor constraintEqualToAnchor:splitView.bottomAnchor],
        [scanView.leadingAnchor constraintEqualToAnchor:containerVC.view.leadingAnchor],
        [scanView.trailingAnchor constraintEqualToAnchor:containerVC.view.trailingAnchor],
        [scanView.bottomAnchor constraintEqualToAnchor:containerVC.view.bottomAnchor],
    ]];

    splitVC.scanViewController = scanVC;
    self.contentViewController = containerVC;
    [self.window setFrame:windowFrame display:NO];
}

#pragma mark NSWindowDelegate

//-(void)windowDidResize:(NSNotification *)notification
//{
//    NSWindow *resizedWindow = notification.object;
//    NSSize newSize = resizedWindow.frame.size;
//    [self.window setTitle:[NSString stringWithFormat:@"%.0fx%.0f", newSize.width, newSize.height]];
//}

@end
