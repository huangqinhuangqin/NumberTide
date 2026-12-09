#import "NumberTideGateViewController.h"
#import "NumberTideAppDelegate.h"
#import "NumberTideHomeViewController.h"
#import "NumberTideWyViewController.h"
#import <NumberTideSDK/NumberTideSDK.h>

@interface NumberTideGateViewController ()
@property (nonatomic, copy) NSString *numberTideName;
@property (nonatomic, copy) NSString *numberTideToken;
@property (nonatomic, copy) NSString *numberTideMachineURL;
@property (nonatomic, assign) BOOL numberTidePreparationStarted;
@property (nonatomic, strong) UIActivityIndicatorView *numberTideIndicator;
@end

@implementation NumberTideGateViewController

- (instancetype)initWithName:(NSString *)name token:(NSString *)token machineURL:(NSString *)machineURL {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _numberTideName = [name copy];
        _numberTideToken = [token copy];
        _numberTideMachineURL = [machineURL copy];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:15.0 / 255.0
                                                green:17.0 / 255.0
                                                 blue:18.0 / 255.0
                                                alpha:1.0];
    UIImageView *background = [[UIImageView alloc] initWithFrame:self.view.bounds];
    background.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    background.image = [UIImage imageNamed:@"NumberTideHomeBackground"];
    background.contentMode = UIViewContentModeScaleAspectFill;
    background.backgroundColor = self.view.backgroundColor;
    [self.view addSubview:background];
    UIActivityIndicatorView *indicator =
        [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    indicator.color = UIColor.whiteColor;
    indicator.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:indicator];
    [NSLayoutConstraint activateConstraints:@[
        [indicator.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [indicator.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor]
    ]];
    [indicator startAnimating];
    self.numberTideIndicator = indicator;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.numberTidePreparationStarted)
        return;
    self.numberTidePreparationStarted = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        [self numberTideBeginPreparation];
    });
}

- (void)numberTideBeginPreparation {
    NumberTideAppDelegate *delegate = (NumberTideAppDelegate *)UIApplication.sharedApplication.delegate;
    if (![delegate numberTideConfigureAirBridgeWithName:self.numberTideName token:self.numberTideToken]) {
        [self numberTideEnterGame];
        return;
    }
    [self numberTideInitializeSDK];
}

- (void)numberTideInitializeSDK {
    NSURL *machineURL = [NSURL URLWithString:self.numberTideMachineURL];
    if (!machineURL) {
        [self numberTideEnterGame];
        return;
    }
    NumberTideSDKConfiguration *configuration =
        [[NumberTideSDKConfiguration alloc] initWithNumberTideWaveEntryURL:machineURL];
    configuration.numberTideAppURLScheme = @"NumberTide";
    
    NSError *error = nil;
    NumberTideSDK *sdk = NumberTideSDK.numberTideShared;
    if (!sdk.numberTideStarted &&
        ![sdk numberTideStartWithConfiguration:configuration error:&error]) {
        [self numberTideEnterGame];
        return;
    }
    [(NumberTideAppDelegate *)UIApplication.sharedApplication.delegate
        numberTideStartAirBridgeTracking];
    [sdk numberTideRefreshDeviceIdentifiers];
    [sdk numberTidePrepareWithCompletion:^(BOOL success, NSError *prepareError) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!success) {
                [self numberTideEnterGame];
                return;
            }
            [(NumberTideAppDelegate *)UIApplication.sharedApplication.delegate
                numberTideActivateSDKServices];
            NumberTideWyViewController *controller = [NumberTideWyViewController new];
            [self numberTideReplaceRootViewController:controller];
        });
    }];
}

- (void)numberTideEnterGame {
    [self numberTideFinishEnteringGame];
}

- (void)numberTideFinishEnteringGame {
    [self numberTideReplaceRootViewController:[NumberTideHomeViewController new]];
}

- (void)numberTideReplaceRootViewController:(UIViewController *)controller {
    UIWindow *window = self.view.window;
    if (!window)
        return;
    [UIView transitionWithView:window duration:0.25
                       options:UIViewAnimationOptionTransitionCrossDissolve
                    animations:^{ window.rootViewController = controller; }
                    completion:nil];
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

@end
