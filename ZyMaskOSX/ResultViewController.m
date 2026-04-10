//
//
// ResultViewController.m
// ZyMaskOSX
//
// Created by Shannon
        

#import "ResultViewController.h"
#import "Constants.h"

@interface ResultViewController ()

@end

@implementation ResultViewController
{
    ExportFormatOptions _lastFormatOption;
    NSArray<ZyInstructionInfo *> *_currentInstructions;
}


- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do view setup here.
    [self.formatOptions setTarget:self];
    [self.formatOptions setAction:@selector(popUpSelectionChanged:)];
    _lastFormatOption = self.formatOptions.indexOfSelectedItem;
    self.resultTextView.string = @"";
    _currentInstructions = @[];
}



-(void)popUpSelectionChanged:(NSPopUpButton *)sender
{
    ExportFormatOptions currentFormat = sender.indexOfSelectedItem;
    if (currentFormat == _lastFormatOption)
        return;

    _lastFormatOption = currentFormat;
    [self renderCurrentInstructions];
}

-(void)updateWithInstructions:(NSArray<ZyInstructionInfo *> *)instructions
{
    _currentInstructions = instructions ?: @[];
    [self renderCurrentInstructions];
}

#pragma mark Private Helpers

-(NSArray<NSString *> *)maskedByteTokensFromInstructions:(NSArray<ZyInstructionInfo *> *)instructions
{
    NSMutableArray<NSString *> *tokens = [NSMutableArray array];
    NSCharacterSet *separators = [NSCharacterSet whitespaceAndNewlineCharacterSet];

    for (ZyInstructionInfo *info in instructions)
    {
        NSString *row = info.maskedOpcodes ?: @"";
        NSArray<NSString *> *opbytes = [row componentsSeparatedByCharactersInSet:separators];
        for (NSString *opbyte in opbytes)
        {
            if (opbyte.length > 0)
                [tokens addObject:opbyte];
        }
    }

    return tokens;
}

-(NSString *)formattedHexCArrayFromTokens:(NSArray<NSString *> *)tokens
{
    NSMutableArray<NSString *> *hexTokens = [NSMutableArray arrayWithCapacity: tokens.count];
    for (NSString *token in tokens)
    {
        if([token isEqualToString:@"??"])
            [hexTokens addObject:@"0xCC"];
        else
            [hexTokens addObject:[NSString stringWithFormat: @"0x%@", token]];
    }

    NSString *joined = [hexTokens componentsJoinedByString: @", "];
    NSMutableString *output = [NSMutableString stringWithString: @"unsigned char zymask_chars[] =\n{\n  "];
    [output appendString: joined];
    [output appendString: @"\n"];
    [output appendString: @"};"];
    return output;
}

-(NSString *)formattedDecimalCArrayFromTokens:(NSArray<NSString *> *)tokens
{
    NSMutableArray<NSString *> *decimalTokens = [NSMutableArray arrayWithCapacity: tokens.count];
    for (NSString *token in tokens)
    {
        unsigned int value = 0;
        NSScanner *scanner = [NSScanner scannerWithString:token];
        if ([scanner scanHexInt:&value] && scanner.isAtEnd)
            [decimalTokens addObject:[NSString stringWithFormat: @"%u", value]];
        else
            [decimalTokens addObject:@"204"];
    }

    NSString *joined = [decimalTokens componentsJoinedByString: @", "];
    NSMutableString *output = [NSMutableString stringWithString: @"unsigned char zymask_chars[] =\n{\n  "];
    [output appendString:joined];
    [output appendString:@"\n"];
    [output appendString:@"};"];
    return output;
}

-(NSString *)formatttedPythonBytesFromTokens:(NSArray<NSString *> *)tokens
{
    NSMutableArray<NSString *> *byteTokens = [NSMutableArray arrayWithCapacity:tokens.count];
    
    for(NSString *token in tokens)
    {
        if ([token isEqualToString: @"??"])
            [byteTokens addObject: @"\\xCC"];
        else
            [byteTokens addObject: [NSString stringWithFormat: @"\\x%@", token]];
    }
    
    NSString *joined = [byteTokens componentsJoinedByString: @""];
    return [NSString stringWithFormat:@"b\"%@\"", joined];
}

-(void)renderCurrentInstructions
{
    NSArray<NSString *> *tokens = [self maskedByteTokensFromInstructions: _currentInstructions];
    if (tokens.count == 0)
    {
        self.resultTextView.string = @"";
        return;
    }

    switch (_lastFormatOption)
    {
        case ExportFormatOptionsHexUnspaced:
            self.resultTextView.string = [tokens componentsJoinedByString: @""];
            break;
        case ExportFormatOptionsHexSpaced:
            self.resultTextView.string = [tokens componentsJoinedByString: @" "];
            break;
        case ExportFormatOptionsCArrayHex:
            self.resultTextView.string = [self formattedHexCArrayFromTokens: tokens];
            break;
        case ExportFormatOptionsCArrayDecimal:
            self.resultTextView.string = [self formattedDecimalCArrayFromTokens: tokens];
            break;
        case ExportFormatOptionsPythonBytes:
            self.resultTextView.string = [self formatttedPythonBytesFromTokens: tokens];
            break;
    }
    
    self.resultTextView.font = [NSFont fontWithName:@"SFMono-Regular" size:13];
    self.resultTextView.textColor = NSColor.textColor;
}

@end
