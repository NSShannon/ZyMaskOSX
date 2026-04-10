//
//
// SceneRootView.m
// ZyMaskOSX
//
// Created by Shannon
        

#import "SceneRootView.h"

@implementation SceneRootView

- (void)drawRect:(NSRect)dirtyRect
{
    [super drawRect:dirtyRect];
    
    // Drawing code here.
}

-(void)viewDidChangeEffectiveAppearance
{
    [super viewDidChangeEffectiveAppearance];
    
    NSAppearanceName bestMatch = [self.effectiveAppearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]];
    
    BOOL isDark = [bestMatch isEqualToString:NSAppearanceNameDarkAqua];
    
    if ([self.delegate respondsToSelector:@selector(sceneRootViewDidChangeTheme:)])
        [self.delegate sceneRootViewDidChangeTheme:isDark];
}

@end
