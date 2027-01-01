#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// Swipe back: swipe left from the right screen edge to pop / dismiss.
@interface UIViewController (SwipeBack)
- (void)swipeBack_handleEdgePan:(UIScreenEdgePanGestureRecognizer *)gesture;
@end

@implementation UIViewController (SwipeBack)

+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Method original = class_getInstanceMethod(self, @selector(viewDidAppear:));
        Method swizzled = class_getInstanceMethod(self, @selector(swipeBack_viewDidAppear:));
        method_exchangeImplementations(original, swizzled);
    });
}

- (void)swipeBack_viewDidAppear:(BOOL)animated {
    [self swipeBack_viewDidAppear:animated];
    [self swipeBack_installGestureIfNeeded];
}

- (void)swipeBack_installGestureIfNeeded {
    for (UIGestureRecognizer *recognizer in self.view.gestureRecognizers) {
        if ([recognizer isKindOfClass:[UIScreenEdgePanGestureRecognizer class]] &&
            ((UIScreenEdgePanGestureRecognizer *)recognizer).edges == UIRectEdgeRight) {
            return;
        }
    }
    UIScreenEdgePanGestureRecognizer *edgePan =
        [[UIScreenEdgePanGestureRecognizer alloc] initWithTarget:self
                                                          action:@selector(swipeBack_handleEdgePan:)];
    edgePan.edges = UIRectEdgeRight;
    [self.view addGestureRecognizer:edgePan];
}

- (void)swipeBack_handleEdgePan:(UIScreenEdgePanGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateEnded) {
        return;
    }
    CGPoint translation = [gesture translationInView:self.view];
    if (translation.x > -50.0) {
        return; // Not swiped left far enough.
    }
    if (self.navigationController && self.navigationController.viewControllers.count > 1) {
        [self.navigationController popViewControllerAnimated:YES];
    } else if (self.presentingViewController) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}

@end
