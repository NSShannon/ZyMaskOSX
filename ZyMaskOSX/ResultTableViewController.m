//
//
// ResultTableViewController.m
// ZyMaskOSX
//
// Created by Shannon
        

#import "ResultTableViewController.h"
#import "ZyMaskOSX-Swift.h"

@interface ResultTableViewController ()

@property (nonatomic, strong) SyntaxHighlighter *highlighter;

@end

@implementation ResultTableViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do view setup here.
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.instructions = @[];
    self.highlighter = [[SyntaxHighlighter alloc] init];
    
    NSAssert([self.view isKindOfClass:[SceneRootView class]], @"Root view is not SceneRootView - check storyboard for custom class");
    SceneRootView *rootView = (SceneRootView *)self.view;
    rootView.delegate = self;
    
    NSAppearanceName bestMatch = [self.view.effectiveAppearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]];
    [self applyThemeForDarkMode:[bestMatch isEqualToString:NSAppearanceNameDarkAqua]];
}

#pragma mark NSDataSource
-(NSInteger)numberOfRowsInTableView:(NSTableView *)tableView
{
    return self.instructions.count;
}

#pragma mark NSTableViewDelegate
-(NSView *)tableView:(NSTableView *)tableView viewForTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row
{
    NSString *identifier = tableColumn.identifier;
    
    NSTableCellView *cellView = [tableView makeViewWithIdentifier:identifier owner:self];
    
    //NSString *rowData = self.ogOpcodes;
    ZyInstructionInfo *info = self.instructions[row];
    
    // TODO: use a map instead
    if([identifier isEqualToString:@"OpcodeColumn"])
    {
        cellView.textField.stringValue = info.opcodes;
    }
    else if([identifier isEqualToString:@"InstructionColumn"])
    {
        NSAttributedString *highlighted = [self.highlighter highlight:info.mnemonic language:@"x86asm"];
        cellView.textField.attributedStringValue = highlighted;
        //cellView.textField.stringValue = info.mnemonic;
    }
    else if([identifier isEqualToString:@"MaskedColumn"])
    {
        cellView.textField.stringValue = info.maskedOpcodes;
    }
    
    return cellView;
}


#pragma mark SceneRootViewDelegate

-(void)sceneRootViewDidChangeTheme:(BOOL)isDark
{
    [self applyThemeForDarkMode: isDark];
}

#pragma mark Helpers

-(void)applyThemeForDarkMode:(BOOL)isDark
 {
     [self.highlighter setTheme: isDark ? @"dark" : @"default"];
     //self.tableView.backgroundColor = self.highlighter.themeBackgroundColor ?: NSColor.controlBackgroundColor;
     [self.tableView reloadData];
 }


#pragma mark Public API

-(void)updateWithInstructions:(NSArray<ZyInstructionInfo *> * _Nullable)instructions
{
    if (instructions == nil)
    {
        self.instructions = @[];
        [self.tableView reloadData];
        return;
    }

    self.instructions = instructions;
    [self.tableView reloadData];
}

@end
