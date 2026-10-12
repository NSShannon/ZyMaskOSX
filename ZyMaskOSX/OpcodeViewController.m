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

    [self restoreCheckBoxStates];
}

-(void)checkBoxToggled:(NSButton *)sender
{
    [self saveCheckBoxStates];
}

#pragma mark NSTextViewDelegate

-(BOOL)textView:(NSTextView *)textView shouldChangeTextInRange:(NSRange)affectedCharRange replacementString:(NSString *)replacementString
{
    if (!replacementString)
        return YES;

    if ([self isValidHexInput:replacementString])
        return YES;

    //
    // invalid typing
    //
    if (replacementString.length <= 1)
        return NO;

    NSString *normalized = [self normalizedHexFromPastedText:replacementString];
    if (normalized)
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            [textView insertText:normalized replacementRange:affectedCharRange];
        });
        //
        // gotta reject the original paste
        //
        return NO;
    }

    NSAlert *alert = [[NSAlert alloc] init];
    alert.messageText = @"Invalid characters in clipboard";
    alert.informativeText = @"Accepted formats: raw hex (48 8B 05), 0x-prefixed lists (0x48, 0x8B), and \\x escapes (\\x48\\x8B)";
    [alert runModal];

    return NO;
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

-(NSDictionary<NSString *, NSButton *> *)checkBoxesByDefaultsKey
{
    return @{
        @"MaskSIB": self.sibCheckBox,
        @"MaskModRM": self.modrmCheckBox,
        @"MaskImm": self.immCheckBox,
        @"MaskDisp": self.dispCheckBox,
        @"MaskREX": self.rexCheckBox,
        @"MaskVEX": self.vexCheckBox,
        @"MaskEVEX": self.evexCheckBox,
        @"MaskLegacyPrefix": self.legacyPrefixCheckBox,
    };
}

-(void)saveCheckBoxStates
{
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [[self checkBoxesByDefaultsKey] enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSButton *checkBox, BOOL *stop) {
        [defaults setBool:checkBox.state == NSControlStateValueOn forKey:key];
    }];
}

-(void)restoreCheckBoxStates
{
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [[self checkBoxesByDefaultsKey] enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSButton *checkBox, BOOL *stop) {
        if ([defaults objectForKey:key])
            checkBox.state = [defaults boolForKey:key] ? NSControlStateValueOn : NSControlStateValueOff;

        checkBox.target = self;
        checkBox.action = @selector(checkBoxToggled:);
    }];
}

-(BOOL)isValidHexInput:(NSString *)text
{
    NSCharacterSet *notAllowed = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789ABCDEFabcdef \n"] invertedSet];
    return [text rangeOfCharacterFromSet:notAllowed].location == NSNotFound;
}

-(nullable NSString *)normalizedHexFromPastedText:(NSString *)text
{
    //
    // (?![0-9A-Fa-f]) next char CANNOT be hex
    //
    NSRegularExpression *prefixedByte = [NSRegularExpression regularExpressionWithPattern:@"(?:0[xX]|\\\\x)([0-9A-Fa-f]{1,2})(?![0-9A-Fa-f])" options:0 error:nil];
    NSArray<NSTextCheckingResult *> *matches = [prefixedByte matchesInString:text options:0 range:NSMakeRange(0, text.length)];

    NSString *normalized = nil;
    if (matches.count > 0)
    {
        NSMutableArray<NSString *> *bytes = [NSMutableArray arrayWithCapacity:matches.count];
        for (NSTextCheckingResult *match in matches)
        {
            NSString *byte = [text substringWithRange:[match rangeAtIndex:1]];
            [bytes addObject:byte.length == 1 ? [@"0" stringByAppendingString:byte] : byte];
        }
        normalized = [bytes componentsJoinedByString:@" "];
    }
    else
    {
        NSCharacterSet *separators = [NSCharacterSet characterSetWithCharactersInString:@",;\t\r"];
        normalized = [[text componentsSeparatedByCharactersInSet:separators] componentsJoinedByString:@" "];
    }

    return [self isValidHexInput:normalized] ? normalized : nil;
}



@end
