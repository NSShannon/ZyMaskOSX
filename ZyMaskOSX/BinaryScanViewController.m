//
//
// BinaryScanViewController.m
// ZyMaskOSX
//
// Created by Shannon


#import "BinaryScanViewController.h"

static const NSUInteger kMaxScanMatches = 1000;
static const NSUInteger kMaxTooltipAddresses = 50;

@implementation BinaryScanViewController
{
    NSArray<NSString *> *_tokens;
    ZyBinaryImage *_binaryImage;
    NSUInteger _scanGeneration;
    NSPopUpButton *_architecturePopUp;
    NSButton *_codeOnlyCheckBox;
    NSTextField *_scanStatusLabel;
}

- (void)loadView
{
    NSButton *openButton = [NSButton buttonWithTitle:@"Open Binary…" target:self action:@selector(openBinary:)];

    _architecturePopUp = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:NO];
    _architecturePopUp.target = self;
    _architecturePopUp.action = @selector(scanOptionsChanged:);
    _architecturePopUp.hidden = YES;

    _codeOnlyCheckBox = [NSButton checkboxWithTitle:@"Code only" target:self action:@selector(scanOptionsChanged:)];
    _codeOnlyCheckBox.state = NSControlStateValueOn;
    _codeOnlyCheckBox.toolTip = @"Only search sections that contain instructions (__text, __stubs, …)";

    _scanStatusLabel = [NSTextField labelWithString:@"No binary loaded"];
    _scanStatusLabel.textColor = NSColor.secondaryLabelColor;
    _scanStatusLabel.selectable = YES;
    _scanStatusLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    [_scanStatusLabel setContentCompressionResistancePriority:NSLayoutPriorityDefaultLow forOrientation:NSLayoutConstraintOrientationHorizontal];

    NSStackView *controls = [NSStackView stackViewWithViews:@[openButton, _architecturePopUp, _codeOnlyCheckBox]];
    controls.orientation = NSUserInterfaceLayoutOrientationHorizontal;
    controls.spacing = 8;
    controls.detachesHiddenViews = YES;

    NSStackView *content = [NSStackView stackViewWithViews:@[controls, _scanStatusLabel]];
    content.orientation = NSUserInterfaceLayoutOrientationVertical;
    content.alignment = NSLayoutAttributeLeading;
    content.spacing = 6;
    content.translatesAutoresizingMaskIntoConstraints = NO;

    NSBox *separator = [NSBox new];
    separator.boxType = NSBoxSeparator;
    separator.translatesAutoresizingMaskIntoConstraints = NO;

    NSView *view = [NSView new];
    [view addSubview:separator];
    [view addSubview:content];

    [NSLayoutConstraint activateConstraints:@[
        [separator.topAnchor constraintEqualToAnchor:view.topAnchor],
        [separator.leadingAnchor constraintEqualToAnchor:view.leadingAnchor],
        [separator.trailingAnchor constraintEqualToAnchor:view.trailingAnchor],
        [content.topAnchor constraintEqualToAnchor:separator.bottomAnchor constant:8],
        [content.leadingAnchor constraintEqualToAnchor:view.leadingAnchor constant:12],
        [content.trailingAnchor constraintEqualToAnchor:view.trailingAnchor constant:-12],
        [content.bottomAnchor constraintEqualToAnchor:view.bottomAnchor constant:-10],
        [_scanStatusLabel.widthAnchor constraintEqualToAnchor:content.widthAnchor],
    ]];

    self.view = view;
}

-(void)updateWithInstructions:(NSArray<ZyInstructionInfo *> *)instructions
{
    _tokens = ZyMaskedByteTokens(instructions ?: @[]);
    [self rescanBinary];
}

-(IBAction)openBinary:(id)sender
{
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    panel.message = @"Choose a Mach-O binary or app bundle to scan";
    panel.canChooseFiles = YES;
    panel.canChooseDirectories = NO;
    panel.allowsMultipleSelection = NO;

    [panel beginSheetModalForWindow:self.view.window completionHandler:^(NSModalResponse response) {
        if (response == NSModalResponseOK && panel.URL)
            [self loadBinaryAtURL:panel.URL];
    }];
}

-(void)scanOptionsChanged:(id)sender
{
    [self rescanBinary];
}

#pragma mark Private Helpers

-(void)loadBinaryAtURL:(NSURL *)url
{
    NSURL *executableURL = [NSBundle bundleWithURL:url].executableURL ?: url;

    NSError *error = nil;
    ZyBinaryImage *image = [ZyBinaryImage imageWithURL:executableURL error:&error];
    if (!image)
    {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = [NSString stringWithFormat:@"Couldn't open %@", executableURL.lastPathComponent];
        alert.informativeText = error.localizedDescription;
        [alert runModal];
        return;
    }

    _binaryImage = image;

    [_architecturePopUp removeAllItems];
    [_architecturePopUp addItemsWithTitles:image.architectures];
    NSUInteger preferred = [image.architectures indexOfObjectPassingTest:^BOOL(NSString *arch, NSUInteger idx, BOOL *stop) {
        return [arch hasPrefix:@"x86_64"];
    }];
    [_architecturePopUp selectItemAtIndex:preferred == NSNotFound ? 0 : preferred];
    _architecturePopUp.hidden = image.architectures.count < 2;

    [self rescanBinary];
}

-(void)rescanBinary
{
    NSUInteger generation = ++_scanGeneration;

    if (!_binaryImage)
        return;

    NSString *binaryName = _binaryImage.url.lastPathComponent;
    NSArray<NSString *> *tokens = _tokens ?: @[];
    if (tokens.count == 0)
    {
        [self setScanStatus:[NSString stringWithFormat:@"%@: no pattern yet", binaryName] color:NSColor.secondaryLabelColor toolTip:_binaryImage.url.path];
        return;
    }

    [self setScanStatus:[NSString stringWithFormat:@"%@: scanning…", binaryName] color:NSColor.secondaryLabelColor toolTip:_binaryImage.url.path];

    ZyBinaryImage *image = _binaryImage;
    NSUInteger architectureIndex = (NSUInteger)_architecturePopUp.indexOfSelectedItem;
    NSString *architecture = image.architectures[architectureIndex];
    BOOL codeOnly = _codeOnlyCheckBox.state == NSControlStateValueOn;

    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSError *error = nil;
        ZyScanResult *result = [image scanPattern:tokens architectureIndex:architectureIndex codeOnly:codeOnly maxMatches:kMaxScanMatches error:&error];

        dispatch_async(dispatch_get_main_queue(), ^{
            if (generation != self->_scanGeneration)
                return;

            [self showScanResult:result error:error binaryName:[NSString stringWithFormat:@"%@ (%@)", binaryName, architecture]];
        });
    });
}

-(void)showScanResult:(nullable ZyScanResult *)result error:(nullable NSError *)error binaryName:(NSString *)binaryName
{
    if (!result)
    {
        [self setScanStatus:[NSString stringWithFormat:@"%@: %@", binaryName, error.localizedDescription] color:NSColor.systemRedColor toolTip:nil];
        return;
    }

    NSUInteger count = result.addresses.count;
    NSMutableString *toolTip = [NSMutableString stringWithString:_binaryImage.url.path];
    for (NSUInteger i = 0; i < MIN(count, kMaxTooltipAddresses); ++i)
        [toolTip appendFormat:@"\n0x%llX", result.addresses[i].unsignedLongLongValue];
    if (count > kMaxTooltipAddresses)
        [toolTip appendFormat:@"\n… and %lu more", (unsigned long)(count - kMaxTooltipAddresses)];

    if (count == 0)
        [self setScanStatus:[NSString stringWithFormat:@"%@: no matches", binaryName] color:NSColor.systemRedColor toolTip:toolTip];
    else if (count == 1)
        [self setScanStatus:[NSString stringWithFormat:@"%@: unique match at 0x%llX", binaryName, result.addresses[0].unsignedLongLongValue] color:NSColor.systemGreenColor toolTip:toolTip];
    else
        [self setScanStatus:[NSString stringWithFormat:@"%@: %lu%@ matches", binaryName, (unsigned long)count, result.truncated ? @"+" : @""] color:NSColor.systemOrangeColor toolTip:toolTip];
}

-(void)setScanStatus:(NSString *)status color:(NSColor *)color toolTip:(nullable NSString *)toolTip
{
    _scanStatusLabel.stringValue = status;
    _scanStatusLabel.textColor = color;
    _scanStatusLabel.toolTip = toolTip;
}

@end
