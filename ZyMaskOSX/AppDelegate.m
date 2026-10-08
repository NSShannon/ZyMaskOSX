//
//
// AppDelegate.m
// ZyMaskOSX
//
// Created by Shannon
        

#import "AppDelegate.h"
#import "AboutWindowController.h"

@interface AppDelegate ()

@property (nonatomic, strong) AboutWindowController *aboutWindowController;

@end

@implementation AppDelegate

-(IBAction)showAboutWindow:(id)sender
{
    if (!self.aboutWindowController)
        self.aboutWindowController = [[AboutWindowController alloc] init];

    [self.aboutWindowController showWindow:sender];
}

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
    // Insert code here to initialize your application
}


- (void)applicationWillTerminate:(NSNotification *)aNotification
{
    // Insert code here to tear down your application
}


- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app
{
    return YES;
}

-(BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender
{
    return YES;
}


@end
