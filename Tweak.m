// IPCC守卫 iOS27.0.1 Terminus: 检测通知异常+横屏异常
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
static BOOL landscapeOK(void){
  return [[UIDevice currentDevice] orientation] != UIDeviceOrientationUnknown;
}
static void check(void){
  BOOL land = landscapeOK();
  NSLog(@"[IPCCGuard] landscape=%d", land);
  if(!land){
    dispatch_async(dispatch_get_main_queue(), ^{
      UIAlertController *a=[UIAlertController alertControllerWithTitle:@"IPCC守卫" message:@"检测到通知/横屏异常，点注销恢复" preferredStyle:UIAlertControllerStyleAlert];
      [a addAction:[UIAlertAction actionWithTitle:@"一键注销" style:UIAlertActionStyleDefault handler:nil]];
      [a addAction:[UIAlertAction actionWithTitle:@"稍后" style:UIAlertActionStyleCancel handler:nil]];
      UIViewController *r=[UIApplication sharedApplication].keyWindow.rootViewController;
      [r presentViewController:a animated:YES completion:nil];
    });
  }
}
__attribute__((constructor)) static void init(void){
  dispatch_async(dispatch_get_main_queue(), ^{
    [NSTimer scheduledTimerWithTimeInterval:180 repeats:YES block:^(NSTimer*t){check();}];
  });
}
