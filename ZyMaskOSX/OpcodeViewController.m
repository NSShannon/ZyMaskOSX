//
//
// OpcodeViewController.m
// ZyMaskOSX
//
// Created by Shannon
        

#import "OpcodeViewController.h"
#import "ZyMaskBridge.h"

@interface OpcodeViewController ()

@end

@implementation OpcodeViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.opcodeTextView.delegate = self;
    NSFont *monoFont = [NSFont monospacedSystemFontOfSize:13 weight:NSFontWeightRegular];
    self.opcodeTextView.font = monoFont;
    self.opcodeTextView.textColor = NSColor.textColor;
    self.opcodeTextView.typingAttributes =
    @{
        NSFontAttributeName: monoFont,
        NSForegroundColorAttributeName: NSColor.textColor
    };
}

#pragma mark NSTextViewDelegate

// TODO: accept CSV i.e  0x67, 0x8b, 0x43, 0x10,
-(BOOL)textView:(NSTextView *)textView shouldChangeTextInRange:(NSRange)affectedCharRange replacementString:(NSString *)replacementString
{
    if (!replacementString)
        return YES;

    NSCharacterSet *allowed = [NSCharacterSet characterSetWithCharactersInString:@"0123456789ABCDEFabcdef \n"];
    NSCharacterSet *notAllowed = [allowed invertedSet];

    NSRange range = [replacementString rangeOfCharacterFromSet:notAllowed];
    BOOL valid = range.location == NSNotFound;

    if (!valid && replacementString.length > 1)
    {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = @"Invalid characters in clipboard";
        alert.informativeText = @"Only hex digits, spaces, and newlines are accepted";
        [alert runModal];
    }

    return valid;
}

-(void)maskOpcode:(id)sender
{
    //NSLog(@"got: %@", self.opcodeTextView.string );
    
    OpcodeMaskOptions options = OpcodeMaskOptionsNone;
    
    if(self.sibCheckBox.state == NSControlStateValueOn)
        options |= OpcodeMaskOptionSIB;
    
    if(self.modrmCheckBox.state == NSControlStateValueOn)
        options |= OpcodeMaskOptionMODRM;
    
    if(self.immCheckBox.state == NSControlStateValueOn)
        options |= OpcodeMaskOptionImm;
    
    if(self.dispCheckBox.state == NSControlStateValueOn)
        options |= OpcodeMaskOptionDisp;
    
    if(self.rexCheckBox.state == NSControlStateValueOn)
        options |= OpcodeMaskOptionREX;
    
    if(self.vexCheckBox.state == NSControlStateValueOn)
        options |= OpcodeMaskOptionVEX;

    if(self.evexCheckBox.state == NSControlStateValueOn)
        options |= OpcodeMaskOptionEVEX;

    if(self.legacyPrefixCheckBox.state == NSControlStateValueOn)
        options |= OpcodeMaskOptionLegacyPrefix;

    if(options == OpcodeMaskOptionsNone)
    {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = @"You must select at least one mask!";
        
        [alert runModal];
        return;
    }
    
    NSError *error = nil;

    NSArray<ZyInstructionInfo *> *results = ZyMaskInstructionsFromHexString(self.opcodeTextView.string, options, &error);

    if (error)
    {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = @"Failed to parse opcodes";
        alert.informativeText = error.localizedDescription;
        [alert runModal];
        return;
    }

    [self.delegate didReceiveInstructions:results ?: @[]];
}


#pragma mark Private Helpers



@end
