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
}

#pragma mark NSTextViewDelegate

// TODO: maybe alert the user when an invalid input is given
// TODO: accept CSV i.e  0x67, 0x8b, 0x43, 0x10, 
-(BOOL)textView:(NSTextView *)textView shouldChangeTextInRange:(NSRange)affectedCharRange replacementString:(NSString *)replacementString
{
    if (!replacementString)
        return YES;
    
    NSCharacterSet *allowed = [NSCharacterSet characterSetWithCharactersInString:@"0123456789ABCDEFabcdef \n"];
    NSCharacterSet *notAllowed = [allowed invertedSet];
    
    NSRange range = [replacementString rangeOfCharacterFromSet:notAllowed];
    
    return range.location == NSNotFound;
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
    
    if(self.rexCheckBox.state == NSControlStateValueOn)
        options |= OpcodeMaskOptionREX;
    
    if(self.vexCheckBox.state == NSControlStateValueOn)
        options |= OpcodeMaskOptionVEX;
    
    if(options == OpcodeMaskOptionsNone)
    {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = @"You must select at least one mask!";
        
        [alert runModal];
        return;
    }
    
    NSError *error = nil;
    //NSArray<NSString *> *results = ZyMaskInstructionsFromHexString(self.opcodeTextView.string, &error);
    NSArray<ZyInstructionInfo *>  *results = ZyMaskInstructionsFromHexString(self.opcodeTextView.string, options, &error);
    
    //
    [self.delegate didReceiveOpcodeString:self.opcodeTextView.string options:options];
}


#pragma mark Private Helpers



@end
