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


#pragma mark OpcodeInputDelegate

//- (void)didReceiveOpcodeString:(nonnull NSString *)opcodes options:(OpcodeMaskOptions)options
//{
//    //self.ogOpcodes = opcodes;
//    NSError *error = nil;
//    NSArray<ZyInstructionInfo *> *results = ZyMaskInstructionsFromHexString( opcodes, options, &error );
//    
//    if ( results == nil )
//    {
//        // oh boy...
//    }
//    
//    self.instructions = results;
//    
//    [self.tableView reloadData];
//}

-(void)didReceiveInstructions:(NSArray<ZyInstructionInfo *> *)instructions
{
    
    self.instructions = instructions;
    [self.tableView reloadData];
}

@end
