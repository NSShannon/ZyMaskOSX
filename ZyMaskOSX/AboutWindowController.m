//
//
// AboutWindowController.m
// ZyMaskOSX
//
// Created by Shannon


#import "AboutWindowController.h"

static NSString *const kRepositoryURL = @"https://github.com/NSShannon/ZyMaskOSX";

@implementation AboutWindowController

- (instancetype)init
{
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 300, 260)
                                                   styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
                                                     backing:NSBackingStoreBuffered
                                                       defer:YES];
    window.titlebarAppearsTransparent = YES;
    window.titleVisibility = NSWindowTitleHidden;
    window.releasedWhenClosed = NO;

    self = [super initWithWindow:window];
    if (self)
        [self buildContent];

    return self;
}

- (void)showWindow:(id)sender
{
    if (!self.window.isVisible)
        [self.window center];

    [super showWindow:sender];
    [self.window makeKeyAndOrderFront:sender];
}

-(void)openRepository:(id)sender
{
    [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:kRepositoryURL]];
}

#pragma mark Private Helpers

-(void)buildContent
{
    NSBundle *bundle = NSBundle.mainBundle;
    NSString *appName = [bundle objectForInfoDictionaryKey:@"CFBundleName"] ?: @"ZyMaskOSX";
    NSString *version = [bundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"";

    NSImageView *iconView = [NSImageView imageViewWithImage:NSApp.applicationIconImage];
    [iconView.widthAnchor constraintEqualToConstant:96].active = YES;
    [iconView.heightAnchor constraintEqualToConstant:96].active = YES;

    NSTextField *nameLabel = [NSTextField labelWithString:appName];
    nameLabel.font = [NSFont boldSystemFontOfSize:17];

    NSTextField *versionLabel = [NSTextField labelWithString:[NSString stringWithFormat:@"Version %@", version]];
    versionLabel.font = [NSFont systemFontOfSize:NSFont.smallSystemFontSize];
    versionLabel.textColor = NSColor.secondaryLabelColor;

    NSTextField *descriptionLabel = [NSTextField labelWithString:@"Masked byte patterns from x86-64 opcodes"];
    descriptionLabel.font = [NSFont systemFontOfSize:NSFont.smallSystemFontSize];
    descriptionLabel.textColor = NSColor.secondaryLabelColor;

    NSImage *githubImage = [NSImage imageNamed:@"github-mark"];
    githubImage.size = NSMakeSize(64, 64);
    githubImage.template = YES;

    NSButton *githubButton = [NSButton buttonWithTitle:@"GitHub" image:githubImage target:self action:@selector(openRepository:)];
    githubButton.imagePosition = NSImageOnly;
    githubButton.bordered = NO;
    githubButton.toolTip = kRepositoryURL;
    [githubButton.widthAnchor constraintEqualToConstant:72].active = YES;
    [githubButton.heightAnchor constraintEqualToConstant:72].active = YES;

    NSStackView *stack = [NSStackView stackViewWithViews:@[iconView, nameLabel, versionLabel, descriptionLabel, githubButton]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.alignment = NSLayoutAttributeCenterX;
    stack.spacing = 6;
    [stack setCustomSpacing:12 afterView:iconView];
    [stack setCustomSpacing:16 afterView:descriptionLabel];
    stack.edgeInsets = NSEdgeInsetsMake(28, 32, 24, 32);

    self.window.contentView = stack;
}

@end
