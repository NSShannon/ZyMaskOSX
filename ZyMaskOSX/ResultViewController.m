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

-(NSString *)formatCArrayBody:(NSArray<NSString *> *)tokens
{
    NSMutableString *output = [NSMutableString stringWithString:@"unsigned char zymask_chars[] =\n{\n"];
    for (NSUInteger i = 0; i < tokens.count; i += 8)
    {
        NSUInteger end = MIN(i + 8, tokens.count);
        NSArray *line = [tokens subarrayWithRange:NSMakeRange(i, end - i)];
        [output appendString:@"  "];
        [output appendString:[line componentsJoinedByString:@", "]];
        if (end < tokens.count)
            [output appendString:@",\n"];
    }
    [output appendString:@"\n};"];
    return output;
}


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

    return [self formatCArrayBody:hexTokens];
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

    return [self formatCArrayBody:decimalTokens];
}

-(NSString *)formattedPythonBytesFromTokens:(NSArray<NSString *> *)tokens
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

-(NSString *)collapsedWildcardsStringFromTokens:(NSArray<NSString *> *)tokens
{
    NSMutableArray<NSString *> *parts = [NSMutableArray array];
    NSUInteger i = 0;
    while (i < tokens.count)
    {
        if ([tokens[i] isEqualToString:@"??"])
        {
            NSUInteger runStart = i;
            while (i < tokens.count && [tokens[i] isEqualToString:@"??"])
                i++;
            [parts addObject:[NSString stringWithFormat:@"[%lu]", (unsigned long)(i - runStart)]];
        }
        else
        {
            [parts addObject:tokens[i]];
            i++;
        }
    }

    return [parts componentsJoinedByString:@" "];
}

-(NSString *)idaPatternFromTokens:(NSArray<NSString *> *)tokens
{
    NSMutableArray<NSString *> *idaTokens = [NSMutableArray arrayWithCapacity:tokens.count];
    for (NSString *token in tokens)
        [idaTokens addObject:[token isEqualToString:@"??"] ? @"?" : token];

    return [idaTokens componentsJoinedByString:@" "];
}

-(NSString *)byteArrayWithMaskFromTokens:(NSArray<NSString *> *)tokens
{
    NSMutableString *pattern = [NSMutableString string];
    NSMutableString *mask = [NSMutableString string];
    for (NSString *token in tokens)
    {
        BOOL wildcard = [token isEqualToString:@"??"];
        [pattern appendFormat:@"\\x%@", wildcard ? @"00" : token];
        [mask appendString:wildcard ? @"?" : @"x"];
    }

    return [NSString stringWithFormat:@"const char *pattern = \"%@\";\nconst char *mask = \"%@\";", pattern, mask];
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
            self.resultTextView.string = [tokens componentsJoinedByString:@""];
            break;
        case ExportFormatOptionsHexSpaced:
            self.resultTextView.string = [tokens componentsJoinedByString:@" "];
            break;
        case ExportFormatOptionsCArrayHex:
            self.resultTextView.string = [self formattedHexCArrayFromTokens: tokens];
            break;
        case ExportFormatOptionsCArrayDecimal:
            self.resultTextView.string = [self formattedDecimalCArrayFromTokens: tokens];
            break;
        case ExportFormatOptionsPythonBytes:
            self.resultTextView.string = [self formattedPythonBytesFromTokens: tokens];
            break;
        case ExportFormatOptionsHexCollapsedWildcards:
            self.resultTextView.string = [self collapsedWildcardsStringFromTokens: tokens];
            break;
        case ExportFormatOptionsIDAPattern:
            self.resultTextView.string = [self idaPatternFromTokens: tokens];
            break;
        case ExportFormatOptionsByteArrayWithMask:
            self.resultTextView.string = [self byteArrayWithMaskFromTokens: tokens];
            break;
    }
    
    self.resultTextView.font = [NSFont monospacedSystemFontOfSize:13 weight:NSFontWeightRegular];
    self.resultTextView.textColor = NSColor.textColor;
}


#pragma mark Defunct

-(NSString *)joinTokens:(NSArray<NSString *> *)tokens separator:(NSString *)separator lineBreakAfter:(NSUInteger)count
{
   NSMutableString *output = [NSMutableString string];
   for (NSUInteger i = 0; i < tokens.count; ++i)
   {
       if (i > 0 && i % count == 0)
           [output appendString:@"\n"];
       else if (i > 0) 
           [output appendString:separator];
       [output appendString:tokens[i]];
   }
   return output;
}

@end
