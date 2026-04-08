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
}





- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do view setup here.
    [self.formatOptions setTarget:self];
    [self.formatOptions setAction:@selector(popUpSelectionChanged:)];
    _lastFormatOption = self.formatOptions.indexOfSelectedItem;
}



-(void)popUpSelectionChanged:(NSPopUpButton *)sender
{
    ExportFormatOptions currentFormat = sender.indexOfSelectedItem;
    
    if ( currentFormat == _lastFormatOption )
        return;
    
    _lastFormatOption = currentFormat;
    
    switch(currentFormat)
    {
        case ExportFormatOptionsHexUnspaced:
            NSLog(@"ExportFormatOptionsHexUnspaced");
            break;
        case ExportFormatOptionsHexSpaced:
            NSLog(@"ExportFormatOptionsHexSpaced");
            break;
        case ExportFormatOptionsCArrayHex:
            NSLog(@"ExportFormatOptionsCArrayHex");
            break;
        case ExportFormatOptionsCArrayDecimal:
            NSLog(@"ExportFormatOptionsCArrayDecimal");
            break;
    }
}

@end
