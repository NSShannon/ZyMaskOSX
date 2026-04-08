//
//
// ResultTableViewController.m
// ZyMaskOSX
//
// Created by Shannon
        

#import "ResultTableViewController.h"

@interface ResultTableViewController ()

@end

@implementation ResultTableViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do view setup here.
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.instructions = @[];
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
        cellView.textField.stringValue = info.mnemonic;
    }
    else if([identifier isEqualToString:@"MaskedColumn"])
    {
        cellView.textField.stringValue = info.maskedOpcodes;
    }
    
    return cellView;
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
