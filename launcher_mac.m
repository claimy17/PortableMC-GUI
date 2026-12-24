#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#import <sys/stat.h>
#import <math.h>
#import "modrinth.h"

static void mkdir_p_mac(const char *path) {
    char tmp[1024];
    snprintf(tmp, sizeof(tmp), "%s", path);
    size_t len = strlen(tmp);
    if (len > 0 && tmp[len - 1] == '/') tmp[len - 1] = 0;
    for (char *p = tmp + 1; *p; p++) {
        if (*p == '/') {
            *p = 0;
            mkdir(tmp, 0755);
            *p = '/';
        }
    }
    mkdir(tmp, 0755);
}

@interface FuturisticBackgroundView : NSView
@property (assign) BOOL showIntro;
@property (assign) float introProgress;
@property (assign) float ambTime;
@property (assign) BOOL isDark;
@end

@implementation FuturisticBackgroundView

- (BOOL)isFlipped { return YES; }

- (void)drawIsometricQuadInContext:(CGContextRef)ctx
                                p0:(CGPoint)p0 c0:(NSColor *)c0
                                p1:(CGPoint)p1 c1:(NSColor *)c1
                                p2:(CGPoint)p2 c2:(NSColor *)c2
                                p3:(CGPoint)p3 c3:(NSColor *)c3
                             alpha:(CGFloat)alpha {
    CGContextSaveGState(ctx);
    CGContextBeginPath(ctx);
    CGContextMoveToPoint(ctx, p0.x, p0.y);
    CGContextAddLineToPoint(ctx, p1.x, p1.y);
    CGContextAddLineToPoint(ctx, p2.x, p2.y);
    CGContextAddLineToPoint(ctx, p3.x, p3.y);
    CGContextClosePath(ctx);
    CGContextClip(ctx);

    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    NSColor *s0 = [c0 colorUsingColorSpace:[NSColorSpace deviceRGBColorSpace]];
    NSColor *s2 = [c2 colorUsingColorSpace:[NSColorSpace deviceRGBColorSpace]];
    CGFloat comps[8] = {
        [s0 redComponent], [s0 greenComponent], [s0 blueComponent], alpha,
        [s2 redComponent], [s2 greenComponent], [s2 blueComponent], alpha
    };
    CGGradientRef grad = CGGradientCreateWithColorComponents(cs, comps, NULL, 2);
    CGContextDrawLinearGradient(ctx, grad, p0, p2, 0);
    CGGradientRelease(grad);
    CGColorSpaceRelease(cs);
    CGContextRestoreGState(ctx);
}
- (void)drawRect:(NSRect)dirtyRect {
    CGContextRef ctx = [[NSGraphicsContext currentContext] CGContext];
    NSRect b = [self bounds];
    CGFloat w = b.size.width;
    CGFloat h = b.size.height;

    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGFloat topComps[4] = self.isDark ? (CGFloat[]){38/255.0, 38/255.0, 42/255.0, 0.96}
                                      : (CGFloat[]){252/255.0, 252/255.0, 255/255.0, 0.96};
    CGFloat botComps[4] = self.isDark ? (CGFloat[]){18/255.0, 18/255.0, 20/255.0, 0.96}
                                      : (CGFloat[]){228/255.0, 232/255.0, 240/255.0, 0.96};
    CGFloat allComps[8] = {
        topComps[0], topComps[1], topComps[2], topComps[3],
        botComps[0], botComps[1], botComps[2], botComps[3]
    };
    CGGradientRef bgGrad = CGGradientCreateWithColorComponents(cs, allComps, NULL, 2);
    CGContextDrawLinearGradient(ctx, bgGrad, CGPointMake(0, 0), CGPointMake(0, h), 0);
    CGGradientRelease(bgGrad);
    CGColorSpaceRelease(cs);

    if (self.showIntro) {
        CGFloat cx = w * 0.5;
        CGFloat cy = h * 0.5 - 12.0;
        float t = self.introProgress;
        float globalAlpha = (t < 0.82f) ? 1.0f : (1.0f - (t - 0.82f) / 0.18f);
        if (globalAlpha < 0.0f) globalAlpha = 0.0f;

        if (t < 0.52f) {
            float pT = t / 0.52f;
            float spread = sinf(pT * 3.14159265f);
            float easeSpread = 1.0f - (1.0f - spread) * (1.0f - spread);
            for (int i = 0; i < 12; i++) {
                float angle = (6.2831853f / 12.0f) * i + pT * 2.2f;
                float dist = easeSpread * (55.0f + (i % 3) * 18.0f);
                CGFloat dx = cx + cosf(angle) * dist;
                CGFloat dy = cy + sinf(angle) * dist;
                CGFloat dotR = 5.0 + 4.0 * (1.0 - easeSpread);
                NSColor *col = (i % 2 == 0)
                    ? [NSColor colorWithDeviceRed:0.0 green:140/255.0 blue:1.0 alpha:globalAlpha]
                    : [NSColor colorWithDeviceRed:52/255.0 green:199/255.0 blue:110/255.0 alpha:globalAlpha];
                [col setFill];
                CGContextFillEllipseInRect(ctx, CGRectMake(dx - dotR, dy - dotR, dotR * 2, dotR * 2));
            }
        }

        if (t > 0.28f) {
            float cT = (t - 0.28f) / 0.30f;
            if (cT > 1.0f) cT = 1.0f;
            float easeScale = (cT < 0.5f) ? (2.0f * cT * cT) : (1.0f - powf(-2.0f * cT + 2.0f, 2.0f) / 2.0f);
            CGFloat S = 48.0 * easeScale;
            CGFloat dx = S * 0.8660254;
            CGFloat dy = S * 0.5;

            CGPoint pCenter = CGPointMake(cx, cy);
            CGPoint pTop    = CGPointMake(cx, cy - S);
            CGPoint pTopR   = CGPointMake(cx + dx, cy - dy);
            CGPoint pBotR   = CGPointMake(cx + dx, cy + dy);
            CGPoint pBot    = CGPointMake(cx, cy + S);
            CGPoint pBotL   = CGPointMake(cx - dx, cy + dy);
            CGPoint pTopL   = CGPointMake(cx - dx, cy - dy);

            [self drawIsometricQuadInContext:ctx
                p0:pTop    c0:[NSColor colorWithDeviceRed:80/255.0 green:230/255.0 blue:120/255.0 alpha:1]
                p1:pTopR   c1:[NSColor colorWithDeviceRed:40/255.0 green:205/255.0 blue:165/255.0 alpha:1]
                p2:pCenter c2:[NSColor colorWithDeviceRed:30/255.0 green:185/255.0 blue:185/255.0 alpha:1]
                p3:pTopL   c3:[NSColor colorWithDeviceRed:52/255.0 green:215/255.0 blue:130/255.0 alpha:1]
                alpha:globalAlpha];

            [self drawIsometricQuadInContext:ctx
                p0:pTopL   c0:[NSColor colorWithDeviceRed:45/255.0 green:200/255.0 blue:150/255.0 alpha:1]
                p1:pCenter c1:[NSColor colorWithDeviceRed:25/255.0 green:175/255.0 blue:210/255.0 alpha:1]
                p2:pBot    c2:[NSColor colorWithDeviceRed:0.0 green:110/255.0 blue:1.0 alpha:1]
                p3:pBotL   c3:[NSColor colorWithDeviceRed:10/255.0 green:135/255.0 blue:240/255.0 alpha:1]
                alpha:globalAlpha];

            [self drawIsometricQuadInContext:ctx
                p0:pCenter c0:[NSColor colorWithDeviceRed:25/255.0 green:175/255.0 blue:210/255.0 alpha:1]
                p1:pTopR   c1:[NSColor colorWithDeviceRed:35/255.0 green:190/255.0 blue:175/255.0 alpha:1]
                p2:pBotR   c2:[NSColor colorWithDeviceRed:15/255.0 green:95/255.0 blue:205/255.0 alpha:1]
                p3:pBot    c3:[NSColor colorWithDeviceRed:0.0 green:110/255.0 blue:1.0 alpha:1]
                alpha:globalAlpha];
        }

        NSDictionary *attrs = @{
            NSFontAttributeName: [NSFont systemFontOfSize:19 weight:NSFontWeightSemibold],
            NSForegroundColorAttributeName: self.isDark
                ? [NSColor colorWithDeviceWhite:1.0 alpha:globalAlpha]
                : [NSColor colorWithDeviceRed:28/255.0 green:28/255.0 blue:30/255.0 alpha:globalAlpha]
        };
        NSSize txtSz = [@"PortableMC" sizeWithAttributes:attrs];
        [@"PortableMC" drawAtPoint:NSMakePoint(cx - txtSz.width * 0.5, cy + 62.0) withAttributes:attrs];
        return;
    }

    float cx = (float)w * 0.5f;
    float cy = (float)h * 0.5f;
    float cosA = cosf(self.ambTime * 0.65f);
    float sinA = sinf(self.ambTime * 0.65f);
    float morph = (sinf(self.ambTime * 0.25f) + 1.0f) * 0.5f;

    for (int gx = 14; gx < (int)w - 5; gx += 20) {
        for (int gy = 14; gy < (int)h - 5; gy += 20) {
            float nx = ((float)gx - cx) / 190.0f;
            float ny = ((float)gy - cy) / 190.0f;

            float rx = nx * cosA - ny * sinA;
            float ry = nx * sinA + ny * cosA;
            float dist3D = sqrtf(rx * rx + ry * ry);

            float ring = 1.0f - fabsf(dist3D - (0.55f + 0.2f * sinf(self.ambTime * 0.9f))) * 2.6f;
            if (ring < 0.0f) ring = 0.0f;

            float wave3D = (sinf(rx * 4.2f + self.ambTime * 1.4f) * cosf(ry * 4.2f - self.ambTime * 1.1f) + 1.0f) * 0.5f;

            float strength = ring * (1.0f - morph) + wave3D * morph;
            if (strength < 0.0f) strength = 0.0f;
            if (strength > 1.0f) strength = 1.0f;

            CGFloat rDot = 0.85 + strength * 2.65;
            CGFloat alpha = 0.35 + strength * 0.65;

            if (self.isDark) {
                CGFloat r = (110.0 + strength * 135.0) / 255.0;
                CGFloat g = (160.0 + strength * 90.0) / 255.0;
                CGContextSetRGBFillColor(ctx, r, g, 1.0, alpha);
            } else {
                CGFloat r = (95.0 - strength * 85.0) / 255.0;
                CGFloat g = (110.0 - strength * 95.0) / 255.0;
                CGFloat bCol = (145.0 - strength * 115.0) / 255.0;
                CGContextSetRGBFillColor(ctx, r, g, bCol, alpha);
            }

            CGContextFillEllipseInRect(ctx, CGRectMake(gx - rDot, gy - rDot, rDot * 2.0, rDot * 2.0));
        }
    }
}
@end

@interface GlowButton : NSButton
@property (assign) BOOL isPrimary;
@property (assign) BOOL isToggleButton;
@property (assign) BOOL isToggleOn;
@property (assign) BOOL isDark;
@property (assign) BOOL isHovered;
@property (assign) BOOL isSpawnGlowing;
@property (assign) CGPoint mousePt;
@property (assign) float spawnAngle;
@property (assign) BOOL isDownloading;
@property (assign) int downloadPercent;
@property (strong) NSTrackingArea *trackArea;
- (void)triggerSpawnGlow;
@end

@implementation GlowButton

- (void)updateTrackingAreas {
    [super updateTrackingAreas];
    if (self.trackArea) [self removeTrackingArea:self.trackArea];
    self.trackArea = [[NSTrackingArea alloc] initWithRect:[self bounds]
                                                  options:(NSTrackingMouseEnteredAndExited | NSTrackingMouseMoved | NSTrackingActiveAlways)
                                                    owner:self
                                                 userInfo:nil];
    [self addTrackingArea:self.trackArea];
}

- (void)mouseEntered:(NSEvent *)event {
    self.isHovered = YES;
    self.mousePt = [self convertPoint:[event locationInWindow] fromView:nil];
    [self setNeedsDisplay:YES];
}

- (void)mouseMoved:(NSEvent *)event {
    self.mousePt = [self convertPoint:[event locationInWindow] fromView:nil];
    [self setNeedsDisplay:YES];
}

- (void)mouseExited:(NSEvent *)event {
    self.isHovered = NO;
    [self setNeedsDisplay:YES];
}

- (void)triggerSpawnGlow {
    self.isSpawnGlowing = YES;
    self.spawnAngle = 0.0f;
    __weak GlowButton *weakSelf = self;
    NSTimer *t = [NSTimer scheduledTimerWithTimeInterval:0.012 repeats:YES block:^(NSTimer * _Nonnull timer) {
        weakSelf.spawnAngle += 0.28f;
        [weakSelf setNeedsDisplay:YES];
        if (weakSelf.spawnAngle >= 6.2831853f) {
            weakSelf.isSpawnGlowing = NO;
            [weakSelf setNeedsDisplay:YES];
            [timer invalidate];
        }
    }];
    [[NSRunLoop mainRunLoop] addTimer:t forMode:NSRunLoopCommonModes];
}

- (void)drawRect:(NSRect)dirtyRect {
    CGContextRef ctx = [[NSGraphicsContext currentContext] CGContext];
    NSRect b = [self bounds];
    CGFloat w = b.size.width;
    CGFloat h = b.size.height;
    CGFloat radius = self.isPrimary ? 18.0 : 10.0;

    if (self.isPrimary && self.isDownloading) {
        NSBezierPath *clip = [NSBezierPath bezierPathWithRoundedRect:b xRadius:radius yRadius:radius];
        [clip addClip];

        NSColor *track = self.isDark ? [NSColor colorWithDeviceWhite:0.28 alpha:1] : [NSColor colorWithDeviceWhite:0.78 alpha:1];
        [track setFill];
        NSRectFill(b);

        CGFloat fillW = (w * self.downloadPercent) / 100.0;
        if (fillW > 0) {
            [[NSColor colorWithDeviceRed:52/255.0 green:199/255.0 blue:89/255.0 alpha:1] setFill];
            NSRectFill(NSMakeRect(0, 0, fillW, h));
        }

        NSDictionary *attrs = @{
            NSFontAttributeName: [NSFont systemFontOfSize:13 weight:NSFontWeightSemibold],
            NSForegroundColorAttributeName: [NSColor whiteColor]
        };
        NSSize sz = [[self title] sizeWithAttributes:attrs];
        [[self title] drawAtPoint:NSMakePoint((w - sz.width) * 0.5, (h - sz.height) * 0.5) withAttributes:attrs];
        return;
    }

    BOOL activeAccent = self.isPrimary || (self.isToggleButton && self.isToggleOn);
    BOOL hasGlow = (self.isHovered || self.isSpawnGlowing) && [self isEnabled];

    if (hasGlow) {
        CGContextSaveGState(ctx);
        NSBezierPath *outerPath = [NSBezierPath bezierPathWithRoundedRect:b xRadius:radius + 2 yRadius:radius + 2];
        [outerPath addClip];

        CGPoint target = self.isHovered
            ? self.mousePt
            : CGPointMake(w * 0.5 + cosf(self.spawnAngle) * w * 0.45, h * 0.5 + sinf(self.spawnAngle) * h * 0.45);

        CGFloat bx = fmax(3.0, fmin(w - 3.0, target.x));
        CGFloat by = fmax(3.0, fmin(h - 3.0, target.y));

        CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
        CGFloat comps[12];
        if (activeAccent) {
            CGFloat c[12] = {
                220/255.0, 245/255.0, 1.0, 1.0,
                56/255.0,  189/255.0, 248/255.0, 0.95,
                168/255.0, 85/255.0,  247/255.0, 0.0
            };
            memcpy(comps, c, sizeof(c));
        } else {
            CGFloat c[12] = {
                210/255.0, 1.0,       250/255.0, 1.0,
                0.0,       170/255.0, 1.0,       0.95,
                52/255.0,  235/255.0, 130/255.0, 0.0
            };
            memcpy(comps, c, sizeof(c));
        }
        CGFloat locs[3] = { 0.0, 0.42, 1.0 };
        CGGradientRef radGrad = CGGradientCreateWithColorComponents(cs, comps, locs, 3);
        CGContextDrawRadialGradient(ctx, radGrad, CGPointMake(bx, by), 0, CGPointMake(bx, by), h + 32.0, kCGGradientDrawsAfterEndLocation);
        CGGradientRelease(radGrad);
        CGColorSpaceRelease(cs);
        CGContextRestoreGState(ctx);
    }

    CGFloat inset = hasGlow ? 2.5 : 0.5;
    NSRect innerRect = NSInsetRect(b, inset, inset);
    NSBezierPath *bodyPath = [NSBezierPath bezierPathWithRoundedRect:innerRect xRadius:radius yRadius:radius];

    NSColor *bgCol;
    NSColor *fgCol;
    if (activeAccent) {
        bgCol = self.isDark ? [NSColor colorWithDeviceRed:10/255.0 green:132/255.0 blue:1.0 alpha:1]
                            : [NSColor colorWithDeviceRed:0.0 green:122/255.0 blue:1.0 alpha:1];
        fgCol = [NSColor whiteColor];
    } else {
        bgCol = self.isDark ? [NSColor colorWithDeviceWhite:0.23 alpha:1]
                            : [NSColor colorWithDeviceRed:225/255.0 green:228/255.0 blue:235/255.0 alpha:1];
        fgCol = self.isDark ? [NSColor colorWithDeviceWhite:0.96 alpha:1]
                            : [NSColor colorWithDeviceRed:28/255.0 green:28/255.0 blue:30/255.0 alpha:1];
    }
    [bgCol setFill];
    [bodyPath fill];

    NSDictionary *attrs = @{
        NSFontAttributeName: [NSFont systemFontOfSize:(self.isPrimary ? 13 : 11.5) weight:NSFontWeightSemibold],
        NSForegroundColorAttributeName: fgCol
    };
    NSSize sz = [[self title] sizeWithAttributes:attrs];
    [[self title] drawAtPoint:NSMakePoint((w - sz.width) * 0.5, (h - sz.height) * 0.5) withAttributes:attrs];
}
@end
@interface AppDelegate : NSObject <NSApplicationDelegate>
@property (strong) NSWindow *window;
@property (strong) FuturisticBackgroundView *bgView;
@property (strong) NSPopUpButton *popTheme;
@property (strong) NSPopUpButton *popAuth;
@property (strong) NSTextField *txtUser;
@property (strong) GlowButton *btnLogin;
@property (strong) NSPopUpButton *popLoader;
@property (strong) NSPopUpButton *popVersion;
@property (strong) GlowButton *btnSnap;
@property (strong) GlowButton *btnBeta;
@property (strong) NSTextField *txtDir;
@property (strong) GlowButton *btnIsolated;
@property (strong) GlowButton *btnAutoClose;
@property (strong) NSTextView *txtLog;
@property (strong) NSProgressIndicator *progressBar;
@property (strong) GlowButton *btnLaunch;
@property (strong) NSTask *activeTask;
@property (strong) NSMutableArray<NSView *> *uiControls;
@property (assign) BOOL isRunning;
@property (assign) BOOL isDarkTheme;
@end

@implementation AppDelegate

- (NSString *)configPath {
    NSString *appSupport = [NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES) firstObject];
    NSString *dir = [appSupport stringByAppendingPathComponent:@"PortableMC-GUI"];
    mkdir_p_mac([dir UTF8String]);
    return [dir stringByAppendingPathComponent:@"config.plist"];
}

- (void)saveConfig {
    NSDictionary *dict = @{
        @"dark": @(self.isDarkTheme),
        @"auth": @([self.popAuth indexOfSelectedItem]),
        @"user": [self.txtUser stringValue] ?: @"",
        @"loader": @([self.popLoader indexOfSelectedItem]),
        @"dir": [self.txtDir stringValue] ?: @"",
        @"isolated": @(self.btnIsolated.isToggleOn),
        @"autoclose": @(self.btnAutoClose.isToggleOn)
    };
    [dict writeToFile:[self configPath] atomically:YES];
}

- (void)loadConfig {
    NSDictionary *dict = [NSDictionary dictionaryWithContentsOfFile:[self configPath]];
    if (!dict) return;
    if (dict[@"dark"]) self.isDarkTheme = [dict[@"dark"] boolValue];
    [self.popTheme selectItemAtIndex:self.isDarkTheme ? 1 : 0];
    if (dict[@"auth"]) [self.popAuth selectItemAtIndex:[dict[@"auth"] integerValue]];
    if (dict[@"user"]) [self.txtUser setStringValue:dict[@"user"]];
    if (dict[@"loader"]) [self.popLoader selectItemAtIndex:[dict[@"loader"] integerValue]];
    if (dict[@"dir"] && [dict[@"dir"] length] > 0) [self.txtDir setStringValue:dict[@"dir"]];
    if (dict[@"isolated"]) self.btnIsolated.isToggleOn = [dict[@"isolated"] boolValue];
    if (dict[@"autoclose"]) self.btnAutoClose.isToggleOn = [dict[@"autoclose"] boolValue];
}

- (void)applyTheme {
    self.window.appearance = [NSAppearance appearanceNamed:(self.isDarkTheme ? NSAppearanceNameDarkAqua : NSAppearanceNameAqua)];
    self.bgView.isDark = self.isDarkTheme;
    [self.bgView setNeedsDisplay:YES];

    for (NSView *v in self.uiControls) {
        if ([v isKindOfClass:[GlowButton class]]) {
            ((GlowButton *)v).isDark = self.isDarkTheme;
            [v setNeedsDisplay:YES];
        }
    }
    self.txtLog.textColor = self.isDarkTheme ? [NSColor whiteColor] : [NSColor blackColor];
}

- (void)themeChanged:(id)sender {
    self.isDarkTheme = ([self.popTheme indexOfSelectedItem] == 1);
    [self applyTheme];
    [self saveConfig];
}

- (void)rebuildVersions {
    char list[1024][64];
    int count = FetchMojangVersions(list, 1024, self.btnSnap.isToggleOn ? 1 : 0, self.btnBeta.isToggleOn ? 1 : 0);
    [self.popVersion removeAllItems];
    if (count > 0) {
        for (int i = 0; i < count; i++) {
            [self.popVersion addItemWithTitle:[NSString stringWithUTF8String:list[i]]];
        }
    } else {
        [self.popVersion addItemsWithTitles:@[@"26.3", @"26.2", @"26.1", @"1.21.5", @"1.21.4", @"1.20.1", @"1.16.5", @"1.12.2", @"1.8.9"]];
    }
    [self.popVersion selectItemAtIndex:0];
}
- (NSString *)effectiveGameDir {
    NSString *base = [[self.txtDir stringValue] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    while ([base hasSuffix:@"/"]) base = [base substringToIndex:[base length] - 1];
    if (self.btnIsolated.isToggleOn && [base length] > 0) {
        NSString *ver = [self.popVersion titleOfSelectedItem] ?: @"latest";
        return [NSString stringWithFormat:@"%@/instances/%@", base, ver];
    }
    return base;
}

- (void)showAlert:(NSString *)title message:(NSString *)msg folder:(NSString *)folderPath {
    NSAlert *alert = [[NSAlert alloc] init];
    [alert setMessageText:title];
    [alert setInformativeText:msg];
    [alert addButtonWithTitle:@"OK"];
    if (folderPath) [alert addButtonWithTitle:@"Open Folder"];
    if ([alert runModal] == NSAlertSecondButtonReturn && folderPath) {
        [[NSWorkspace sharedWorkspace] openURL:[NSURL fileURLWithPath:folderPath]];
    }
}

- (void)importWorld:(id)sender {
    NSString *baseDir = [self effectiveGameDir];
    if ([baseDir length] == 0) {
        [self showAlert:@"Missing Game Folder" message:@"Please select a destination game folder first." folder:nil];
        return;
    }

    NSOpenPanel *panel = [NSOpenPanel openPanel];
    [panel setCanChooseFiles:YES];
    [panel setCanChooseDirectories:YES];
    [panel setAllowedFileTypes:@[@"zip"]];
    [panel setMessage:@"Select a world archive (.zip) or world folder"];

    if ([panel runModal] == NSModalResponseOK) {
        NSURL *srcUrl = [[panel URLs] firstObject];
        NSString *savesDir = [baseDir stringByAppendingPathComponent:@"saves"];
        mkdir_p_mac([savesDir UTF8String]);

        BOOL isDir = NO;
        [[NSFileManager defaultManager] fileExistsAtPath:[srcUrl path] isDirectory:&isDir];

        if (isDir) {
            NSString *dstPath = [savesDir stringByAppendingPathComponent:[srcUrl lastPathComponent]];
            [[NSFileManager defaultManager] removeItemAtPath:dstPath error:nil];
            if ([[NSFileManager defaultManager] copyItemAtPath:[srcUrl path] toPath:dstPath error:nil]) {
                [self showAlert:@"World Imported" message:@"The world folder was copied to your saves folder!" folder:savesDir];
            } else {
                [self showAlert:@"Import Error" message:@"Failed to copy the world folder." folder:nil];
            }
        } else {
            NSTask *unzip = [[NSTask alloc] init];
            [unzip setExecutableURL:[NSURL fileURLWithPath:@"/usr/bin/unzip"]];
            [unzip setArguments:@[@"-o", [srcUrl path], @"-d", savesDir]];
            [unzip launch];
            [unzip waitUntilExit];
            if ([unzip terminationStatus] == 0) {
                [self showAlert:@"World Imported" message:@"The world archive was extracted to your saves folder!" folder:savesDir];
            } else {
                [self showAlert:@"Import Error" message:@"Failed to extract the .zip world archive." folder:nil];
            }
        }
    }
}

- (void)importMod:(id)sender {
    NSString *baseDir = [self effectiveGameDir];
    if ([baseDir length] == 0) {
        [self showAlert:@"Missing Game Folder" message:@"Please select a destination game folder first." folder:nil];
        return;
    }
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    [panel setAllowedFileTypes:@[@"jar"]];
    if ([panel runModal] == NSModalResponseOK) {
        NSURL *srcUrl = [[panel URLs] firstObject];
        NSString *modsDir = [baseDir stringByAppendingPathComponent:@"mods"];
        mkdir_p_mac([modsDir UTF8String]);
        NSString *dstPath = [modsDir stringByAppendingPathComponent:[srcUrl lastPathComponent]];
        [[NSFileManager defaultManager] removeItemAtPath:dstPath error:nil];
        if ([[NSFileManager defaultManager] copyItemAtPath:[srcUrl path] toPath:dstPath error:nil]) {
            [self showAlert:@"Mod Imported" message:[NSString stringWithFormat:@"Mod installed to:\n%@", dstPath] folder:modsDir];
        }
    }
}
- (void)importSkinOrCape:(BOOL)isCape {
    if ([self.popAuth indexOfSelectedItem] == 1) {
        [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:@"https://minecraft.net"]];
        return;
    }
    if ([self.popLoader indexOfSelectedItem] == 0) {
        [self showAlert:@"Vanilla Not Supported" message:@"Please select Fabric, Forge, NeoForge, or Quilt for offline skins/capes." folder:nil];
        return;
    }
    NSString *baseDir = [self effectiveGameDir];
    if ([baseDir length] == 0) return;

    NSString *user = [[self.txtUser stringValue] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if ([user length] == 0) user = @"Steve";

    NSOpenPanel *panel = [NSOpenPanel openPanel];
    [panel setAllowedFileTypes:@[@"png"]];
    if ([panel runModal] == NSModalResponseOK) {
        NSURL *srcUrl = [[panel URLs] firstObject];
        NSString *sub = isCape ? @"capes" : @"skins";
        NSString *targetDir = [NSString stringWithFormat:@"%@/CustomSkinLoader/LocalSkin/%@", baseDir, sub];
        mkdir_p_mac([targetDir UTF8String]);

        NSString *dstPath = [targetDir stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.png", user]];
        [[NSFileManager defaultManager] removeItemAtPath:dstPath error:nil];
        if ([[NSFileManager defaultManager] copyItemAtPath:[srcUrl path] toPath:dstPath error:nil]) {
            NSString *ver = [self.popVersion titleOfSelectedItem] ?: @"1.21.4";
            NSString *loader = [[self.popLoader titleOfSelectedItem] lowercaseString];
            DownloadModFromModrinth("customskinloader", [baseDir UTF8String], [loader UTF8String], [ver UTF8String]);
            [self showAlert:(isCape ? @"Cape Imported" : @"Skin Imported")
                    message:[NSString stringWithFormat:@"Texture applied for '%@'!", user]
                     folder:targetDir];
        }
    }
}

- (void)skinClicked:(id)sender { [self importSkinOrCape:NO]; }
- (void)capeClicked:(id)sender { [self importSkinOrCape:YES]; }

- (void)boostFpsClicked:(id)sender {
    if ([self.popLoader indexOfSelectedItem] == 0) {
        [self showAlert:@"Select a Mod Loader" message:@"Boost FPS requires Fabric, Forge, NeoForge, or Quilt." folder:nil];
        return;
    }
    NSString *baseDir = [self effectiveGameDir];
    mkdir_p_mac([baseDir UTF8String]);
    NSString *ver = [self.popVersion titleOfSelectedItem] ?: @"1.21.4";
    NSString *loader = [[self.popLoader titleOfSelectedItem] lowercaseString];
    int count = InstallBoostFPSPack([baseDir UTF8String], [loader UTF8String], [ver UTF8String]);
    [self showAlert:@"Boost FPS Ready"
            message:[NSString stringWithFormat:@"Installed %d optimization mods for %@!", count, ver]
             folder:[baseDir stringByAppendingPathComponent:@"mods"]];
}

- (void)searchModsClicked:(id)sender {
    if ([self.popLoader indexOfSelectedItem] == 0) {
        [self showAlert:@"Select a Mod Loader" message:@"Select Fabric, Forge, NeoForge, or Quilt first." folder:nil];
        return;
    }

    NSAlert *inputAlert = [[NSAlert alloc] init];
    [inputAlert setMessageText:@"Search Modrinth"];
    [inputAlert setInformativeText:@"Enter mod name (e.g. sodium, iris, jei):"];
    [inputAlert addButtonWithTitle:@"Search"];
    [inputAlert addButtonWithTitle:@"Cancel"];
    NSTextField *input = [[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, 260, 24)];
    [inputAlert setAccessoryView:input];

    if ([inputAlert runModal] == NSAlertFirstButtonReturn) {
        NSString *q = [[input stringValue] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if ([q length] == 0) return;

        NSString *ver = [self.popVersion titleOfSelectedItem] ?: @"1.21.4";
        NSString *loader = [[self.popLoader titleOfSelectedItem] lowercaseString];
        char slugs[8][64] = {{0}}, titles[8][128] = {{0}};
        int found = SearchModrinthProjects([q UTF8String], [loader UTF8String], [ver UTF8String], slugs, titles, 8);
        if (found <= 0) {
            [self showAlert:@"No Results" message:@"No compatible mods found on Modrinth." folder:nil];
            return;
        }
        NSAlert *pick = [[NSAlert alloc] init];
        [pick setMessageText:@"Select a Mod to Install"];
        NSPopUpButton *pop = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(0, 0, 280, 26)];
        for (int i = 0; i < found; i++) [pop addItemWithTitle:[NSString stringWithUTF8String:titles[i]]];
        [pick setAccessoryView:pop];
        [pick addButtonWithTitle:@"Install"];
        [pick addButtonWithTitle:@"Cancel"];
        if ([pick runModal] == NSAlertFirstButtonReturn) {
            NSInteger idx = [pop indexOfSelectedItem];
            NSString *baseDir = [self effectiveGameDir];
            mkdir_p_mac([baseDir UTF8String]);
            if (DownloadModFromModrinth(slugs[idx], [baseDir UTF8String], [loader UTF8String], [ver UTF8String])) {
                [self showAlert:@"Mod Installed"
                        message:[NSString stringWithFormat:@"'%s' installed!", titles[idx]]
                         folder:[baseDir stringByAppendingPathComponent:@"mods"]];
            }
        }
    }
}

- (void)appendLog:(NSString *)text {
    dispatch_async(dispatch_get_main_queue(), ^{
        NSAttributedString *attr = [[NSAttributedString alloc] initWithString:text
            attributes:@{
                NSFontAttributeName: [NSFont fontWithName:@"Menlo" size:11] ?: [NSFont systemFontOfSize:11],
                NSForegroundColorAttributeName: self.isDarkTheme ? [NSColor whiteColor] : [NSColor blackColor]
            }];
        [[self.txtLog textStorage] appendAttributedString:attr];
        [self.txtLog scrollRangeToVisible:NSMakeRange([[self.txtLog string] length], 0)];
    });
}

- (NSString *)findCliBinary {
    NSString *bundleDir = [[[NSBundle mainBundle] bundlePath] stringByDeletingLastPathComponent];
    NSArray *candidates = @[
        [bundleDir stringByAppendingPathComponent:@"portablemc-cli"],
        [bundleDir stringByAppendingPathComponent:@"portablemc"],
        @"/usr/local/bin/portablemc",
        @"/opt/homebrew/bin/portablemc"
    ];
    for (NSString *p in candidates) {
        if ([[NSFileManager defaultManager] isExecutableFileAtPath:p]) return p;
    }
    return nil;
}

- (void)runCliArgs:(NSArray<NSString *> *)args isGameLaunch:(BOOL)isGameLaunch {
    NSString *bin = [self findCliBinary];
    if (!bin) {
        [self appendLog:@"[ERROR] portablemc binary not found next to app or in PATH.\n"];
        return;
    }

    [self.txtLog setString:@""];
    self.isRunning = YES;
    self.btnLaunch.isDownloading = YES;
    self.btnLaunch.downloadPercent = 0;
    [self.btnLaunch setTitle:@"LAUNCHING...  (Cancel)"];
    [self.btnLaunch setNeedsDisplay:YES];

    [self.progressBar setIndeterminate:NO];
    [self.progressBar setMinValue:0.0];
    [self.progressBar setMaxValue:100.0];
    [self.progressBar setDoubleValue:0.0];
    [self.progressBar setHidden:NO];

    NSTask *task = [[NSTask alloc] init];
    [task setExecutableURL:[NSURL fileURLWithPath:bin]];
    [task setArguments:args];

    NSMutableDictionary *env = [[[NSProcessInfo processInfo] environment] mutableCopy];
    env[@"PYTHONUNBUFFERED"] = @"1";
    [task setEnvironment:env];

    NSPipe *pipe = [NSPipe pipe];
    [task setStandardOutput:pipe];
    [task setStandardError:pipe];
    self.activeTask = task;

    __weak AppDelegate *weakSelf = self;
    NSFileHandle *fh = [pipe fileHandleForReading];
    fh.readabilityHandler = ^(NSFileHandle *handle) {
        NSData *data = [handle availableData];
        if ([data length] > 0) {
            NSString *str = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
            if (str) {
                [weakSelf appendLog:str];

                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"(\\d+(?:\\.\\d+)?)%" options:0 error:nil];
                NSArray<NSTextCheckingResult *> *matches = [regex matchesInString:str options:0 range:NSMakeRange(0, [str length])];
                if ([matches count] > 0) {
                    NSTextCheckingResult *last = [matches lastObject];
                    double pct = [[str substringWithRange:[last rangeAtIndex:1]] doubleValue];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [weakSelf.progressBar setDoubleValue:pct];
                        weakSelf.btnLaunch.downloadPercent = (int)round(pct);
                        [weakSelf.btnLaunch setTitle:[NSString stringWithFormat:@"DOWNLOADING... %d%%  (Cancel)", (int)round(pct)]];
                        [weakSelf.btnLaunch setNeedsDisplay:YES];
                    });
                }

                if (isGameLaunch && ([str containsString:@"Launching "] || [str containsString:@"Setting user:"])) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if (weakSelf.btnAutoClose.isToggleOn) {
                            [weakSelf saveConfig];
                            [NSApp terminate:nil];
                        }
                    });
                }
            }
        }
    };

    task.terminationHandler = ^(NSTask *t) {
        fh.readabilityHandler = nil;
        dispatch_async(dispatch_get_main_queue(), ^{
            weakSelf.isRunning = NO;
            weakSelf.activeTask = nil;
            weakSelf.btnLaunch.isDownloading = NO;
            [weakSelf.progressBar setHidden:YES];
            [weakSelf.btnLaunch setTitle:@"LAUNCH MINECRAFT"];
            [weakSelf.btnLaunch setNeedsDisplay:YES];
        });
    };

    [task launchAndReturnError:nil];
}

- (void)authChanged:(id)sender {
    BOOL isMs = ([self.popAuth indexOfSelectedItem] == 1);
    [self.btnLogin setHidden:!isMs];
    [self.txtUser setFrame:isMs ? NSMakeRect(175, 405, 230, 26) : NSMakeRect(175, 405, 315, 26)];
    [self.txtUser setPlaceholderString:isMs ? @"Optional Microsoft nickname..." : @"Enter offline username..."];
}

- (void)toggleSnap:(id)sender {
    self.btnSnap.isToggleOn = !self.btnSnap.isToggleOn;
    [self.btnSnap setNeedsDisplay:YES];
    [self rebuildVersions];
}

- (void)toggleBeta:(id)sender {
    self.btnBeta.isToggleOn = !self.btnBeta.isToggleOn;
    [self.btnBeta setNeedsDisplay:YES];
    [self rebuildVersions];
}

- (void)toggleIsolated:(id)sender {
    self.btnIsolated.isToggleOn = !self.btnIsolated.isToggleOn;
    [self.btnIsolated setNeedsDisplay:YES];
}

- (void)toggleAutoClose:(id)sender {
    self.btnAutoClose.isToggleOn = !self.btnAutoClose.isToggleOn;
    [self.btnAutoClose setNeedsDisplay:YES];
}

- (void)browseClicked:(id)sender {
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    [panel setCanChooseFiles:NO];
    [panel setCanChooseDirectories:YES];
    if ([panel runModal] == NSModalResponseOK) {
        [self.txtDir setStringValue:[[[panel URLs] firstObject] path]];
    }
}

- (void)loginClicked:(id)sender {
    NSString *dir = [[self.txtDir stringValue] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSMutableArray *args = [NSMutableArray array];
    if ([dir length] > 0) {
        mkdir_p_mac([dir UTF8String]);
        [args addObjectsFromArray:@[@"--main-dir", dir]];
    }
    [args addObjectsFromArray:@[@"auth", @"login", @"--no-browser"]];
    [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:@"https://microsoft.com"]];
    [self runCliArgs:args isGameLaunch:NO];
}

- (void)launchClicked:(id)sender {
    if (self.isRunning && self.activeTask) {
        [self.activeTask terminate];
        [self appendLog:@"\n[CANCELLED] Operation aborted by user.\n"];
        return;
    }

    NSString *loader = [self.popLoader titleOfSelectedItem];
    NSString *ver = [self.popVersion titleOfSelectedItem] ?: @"26.3";
    NSString *target = [loader isEqualToString:@"Vanilla"] ? ver : [NSString stringWithFormat:@"%@:%@", [loader lowercaseString], ver];
    NSString *dir = [self effectiveGameDir];
    NSString *user = [[self.txtUser stringValue] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];

    NSMutableArray *args = [NSMutableArray array];
    if ([dir length] > 0) {
        mkdir_p_mac([dir UTF8String]);
        [args addObjectsFromArray:@[@"--main-dir", dir]];
    }
    [args addObjectsFromArray:@[@"start", target]];

    if ([self.popAuth indexOfSelectedItem] == 1) {
        [args addObject:@"-a"];
        if ([user length] > 0) [args addObjectsFromArray:@[@"-u", user]];
    } else if ([user length] > 0) {
        [args addObjectsFromArray:@[@"--username", user]];
    }

    [self saveConfig];
    [self runCliArgs:args isGameLaunch:YES];
}
- (GlowButton *)makeButton:(NSString *)title frame:(NSRect)r action:(SEL)sel {
    GlowButton *b = [[GlowButton alloc] initWithFrame:r];
    [b setTitle:title];
    [b setBordered:NO];
    [b setTarget:self];
    [b setAction:sel];
    [self.bgView addSubview:b];
    [self.uiControls addObject:b];
    return b;
}

- (NSTextField *)makeLabel:(NSString *)text frame:(NSRect)r size:(CGFloat)sz bold:(BOOL)bold {
    NSTextField *lbl = [[NSTextField alloc] initWithFrame:r];
    [lbl setStringValue:text];
    [lbl setBezeled:NO];
    [lbl setDrawsBackground:NO];
    [lbl setEditable:NO];
    [lbl setSelectable:NO];
    [lbl setFont:[NSFont systemFontOfSize:sz weight:(bold ? NSFontWeightSemibold : NSFontWeightRegular)]];
    [self.bgView addSubview:lbl];
    [self.uiControls addObject:lbl];
    return lbl;
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    self.uiControls = [NSMutableArray array];

    NSRect frame = NSMakeRect(0, 0, 525, 495);
    self.window = [[NSWindow alloc] initWithContentRect:frame
                                              styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable)
                                                backing:NSBackingStoreBuffered
                                                  defer:NO];
    [self.window setTitle:@"PortableMC v1.4.0"];
    [self.window center];
    [self.window setOpaque:NO];
    [self.window setBackgroundColor:[NSColor clearColor]];

    self.bgView = [[FuturisticBackgroundView alloc] initWithFrame:frame];
    self.bgView.wantsLayer = YES;
    self.bgView.showIntro = YES;
    self.bgView.introProgress = 0.0f;
    [self.window setContentView:self.bgView];

    [self makeLabel:@"PortableMC" frame:NSMakeRect(25, 446, 150, 28) size:21 bold:YES];

    self.popTheme = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(365, 446, 125, 28) pullsDown:NO];
    [self.popTheme addItemsWithTitles:@[@"Light Theme", @"Dark Theme"]];
    [self.popTheme setTarget:self];
    [self.popTheme setAction:@selector(themeChanged:)];
    [self.bgView addSubview:self.popTheme];
    [self.uiControls addObject:self.popTheme];

    self.popAuth = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(25, 405, 140, 26) pullsDown:NO];
    [self.popAuth addItemsWithTitles:@[@"Username", @"Microsoft"]];
    [self.popAuth setTarget:self];
    [self.popAuth setAction:@selector(authChanged:)];
    [self.bgView addSubview:self.popAuth];
    [self.uiControls addObject:self.popAuth];

    self.txtUser = [[NSTextField alloc] initWithFrame:NSMakeRect(175, 405, 315, 26)];
    [self.txtUser setPlaceholderString:@"Enter offline username..."];
    [self.bgView addSubview:self.txtUser];
    [self.uiControls addObject:self.txtUser];

    self.btnLogin = [self makeButton:@"Login" frame:NSMakeRect(415, 405, 75, 26) action:@selector(loginClicked:)];
    [self.btnLogin setHidden:YES];

    [self makeLabel:@"Mod Loader" frame:NSMakeRect(25, 365, 140, 24) size:14 bold:NO];
    self.popLoader = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(175, 365, 315, 26) pullsDown:NO];
    [self.popLoader addItemsWithTitles:@[@"Vanilla", @"Fabric", @"Forge", @"NeoForge", @"Quilt"]];
    [self.bgView addSubview:self.popLoader];
    [self.uiControls addObject:self.popLoader];

    [self makeLabel:@"Version" frame:NSMakeRect(25, 325, 140, 24) size:14 bold:NO];
    self.popVersion = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(175, 325, 165, 26) pullsDown:NO];
    [self.bgView addSubview:self.popVersion];
    [self.uiControls addObject:self.popVersion];

    self.btnSnap = [self makeButton:@"Snapshot" frame:NSMakeRect(346, 325, 76, 26) action:@selector(toggleSnap:)];
    self.btnSnap.isToggleButton = YES;

    self.btnBeta = [self makeButton:@"Beta" frame:NSMakeRect(428, 325, 62, 26) action:@selector(toggleBeta:)];
    self.btnBeta.isToggleButton = YES;

    [self makeLabel:@"Game folder" frame:NSMakeRect(25, 285, 140, 24) size:14 bold:NO];
    NSString *defaultMc = [NSHomeDirectory() stringByAppendingPathComponent:@"Library/Application Support/minecraft"];
    self.txtDir = [[NSTextField alloc] initWithFrame:NSMakeRect(175, 285, 147, 26)];
    [self.txtDir setStringValue:defaultMc];
    [self.bgView addSubview:self.txtDir];
    [self.uiControls addObject:self.txtDir];

    [self makeButton:@"Browse" frame:NSMakeRect(327, 285, 52, 26) action:@selector(browseClicked:)];
    [self makeButton:@"+ Skin" frame:NSMakeRect(384, 285, 50, 26) action:@selector(skinClicked:)];
    [self makeButton:@"+ Cape" frame:NSMakeRect(439, 285, 51, 26) action:@selector(capeClicked:)];

    [self makeButton:@"+ Mod" frame:NSMakeRect(25, 247, 56, 26) action:@selector(importMod:)];
    [self makeButton:@"+ World" frame:NSMakeRect(85, 247, 64, 26) action:@selector(importWorld:)];
    [self makeButton:@"Search Mods" frame:NSMakeRect(153, 247, 90, 26) action:@selector(searchModsClicked:)];
    [self makeButton:@"Boost FPS" frame:NSMakeRect(247, 247, 76, 26) action:@selector(boostFpsClicked:)];

    self.btnIsolated = [self makeButton:@"Isolated" frame:NSMakeRect(327, 247, 64, 26) action:@selector(toggleIsolated:)];
    self.btnIsolated.isToggleButton = YES;

    self.btnAutoClose = [self makeButton:@"Auto-Close" frame:NSMakeRect(395, 247, 95, 26) action:@selector(toggleAutoClose:)];
    self.btnAutoClose.isToggleButton = YES;
    self.btnAutoClose.isToggleOn = YES;

    NSScrollView *scroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(25, 108, 465, 126)];
    [scroll setHasVerticalScroller:YES];
    [scroll setBorderType:NSBezelBorderType];
    self.txtLog = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 465, 126)];
    [self.txtLog setEditable:NO];
    [self.txtLog setString:@"Ready.\n"];
    [scroll setDocumentView:self.txtLog];
    [self.bgView addSubview:scroll];
    [self.uiControls addObject:scroll];

    self.progressBar = [[NSProgressIndicator alloc] initWithFrame:NSMakeRect(25, 86, 465, 12)];
    [self.progressBar setStyle:NSProgressIndicatorStyleBar];
    [self.progressBar setHidden:YES];
    [self.bgView addSubview:self.progressBar];

    self.btnLaunch = [self makeButton:@"LAUNCH MINECRAFT" frame:NSMakeRect(25, 32, 465, 44) action:@selector(launchClicked:)];
    self.btnLaunch.isPrimary = YES;

    [self loadConfig];
    [self rebuildVersions];
    [self authChanged:nil];
    [self applyTheme];

    for (NSView *v in self.uiControls) [v setHidden:YES];

    [self.window makeKeyAndOrderFront:nil];

    __block int frameIdx = 0;
    [NSTimer scheduledTimerWithTimeInterval:0.016 repeats:YES block:^(NSTimer * _Nonnull timer) {
        frameIdx++;
        self.bgView.introProgress = (float)frameIdx / 90.0f;
        [self.bgView setNeedsDisplay:YES];

        if (frameIdx >= 90) {
            [timer invalidate];
            self.bgView.showIntro = NO;
            [self.bgView setNeedsDisplay:YES];

            [NSTimer scheduledTimerWithTimeInterval:0.016 repeats:YES block:^(NSTimer * _Nonnull bgT) {
                self.bgView.ambTime += 0.032f;
                [self.bgView setNeedsDisplay:YES];
            }];

            __block NSInteger idx = 0;
            [NSTimer scheduledTimerWithTimeInterval:0.055 repeats:YES block:^(NSTimer * _Nonnull seqT) {
                if (idx < (NSInteger)[self.uiControls count]) {
                    NSView *target = self.uiControls[idx++];
                    if (target == self.btnLogin && [self.popAuth indexOfSelectedItem] != 1) return;
                    [target setHidden:NO];
                    if ([target isKindOfClass:[GlowButton class]]) {
                        [(GlowButton *)target triggerSpawnGlow];
                    }
                } else {
                    [seqT invalidate];
                }
            }];
        }
    }];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender { return YES; }

@end

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        AppDelegate *delegate = [[AppDelegate alloc] init];
        [app setDelegate:delegate];
        [app run];
    }
    return 0;
}
