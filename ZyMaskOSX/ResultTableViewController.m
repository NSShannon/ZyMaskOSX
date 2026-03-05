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
    self.ogOpcodes = @"";
}

#pragma mark NSDataSource
-(NSInteger)numberOfRowsInTableView:(NSTableView *)tableView
{
    return 1;
}

#pragma mark NSTableViewDelegate
-(NSView *)tableView:(NSTableView *)tableView viewForTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row
{
    NSString *identifier = tableColumn.identifier;
    
    NSTableCellView *cellView = [tableView makeViewWithIdentifier:identifier owner:self];
    
    NSString *rowData = self.ogOpcodes;
    
    // TODO: use a map instead
    if([identifier isEqualToString:@"OpcodeColumn"])
    {
        cellView.textField.stringValue = rowData;
    }
    else if([identifier isEqualToString:@"InstructionColumn"])
    {
        cellView.textField.stringValue = rowData;
    }
    else if([identifier isEqualToString:@"MaskedColumn"])
    {
        cellView.textField.stringValue = rowData;
    }
    
    return cellView;
}


#pragma mark OpcodeInputDelegate

- (void)didReceiveOpcodeString:(nonnull NSString *)opcodes options:(OpcodeMaskOptions)options
{
    self.ogOpcodes = opcodes;
    [self.tableView reloadData];
    
    NSLog(@"tableView: %@", self.tableView);
    NSLog(@"dataSource: %@", self.tableView.dataSource);
    
}



@end
