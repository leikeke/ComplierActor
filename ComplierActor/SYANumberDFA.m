//
//  SYANumberDFA.m
//  ComplierActor
//
//  Created by 张蕾 on 2026/1/19.
//

#import "SYANumberDFA.h"

typedef enum : NSUInteger {
  SYANumberDFAStateStart,
  SYANumberDFAStateAfterSign,
  SYANumberDFAStateAfterInteger,
  SYANumberDFAStateAfterDecimal,
  SYANumberDFAStateAfterExponent,
  SYANumberDFAStateAfterExponentSign,
  SYANumberDFAStateAfterExponentNumber,
  SYANumberDFAStateInvalid,
} SYANumberDFAState;

typedef enum : NSUInteger {
  SYANumberDFACharTypeDigit, // '0' to '9'
  SYANumberDFACharTypeSign, // '-','+'
  SYANumberDFACharTypeExponent, // 'e','E'
  SYANumberDFACharTypeDot, // '.'
  SYANumberDFACharTypeInvalid, // 其他字符
} SYANumberDFACharType;

@interface SYANumberDFA ()

@property (nonatomic, strong) NSDictionary *stateTransportDict;
@property (nonatomic, strong) NSMutableString *resultString;
@property (nonatomic) SYANumberDFAState nextState;

@end

@implementation SYANumberDFA

- (void)initData {
  _stateTransportDict = @{
    @(SYANumberDFAStateStart) : @{
      @(SYANumberDFACharTypeDigit) : @(SYANumberDFAStateAfterInteger),
      @(SYANumberDFACharTypeSign) : @(SYANumberDFAStateAfterSign),
      @(SYANumberDFACharTypeExponent) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeDot) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeInvalid) : @(SYANumberDFAStateInvalid),
    },
    @(SYANumberDFAStateAfterSign) : @{
      @(SYANumberDFACharTypeDigit) : @(SYANumberDFAStateAfterInteger),
      @(SYANumberDFACharTypeSign) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeExponent) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeDot) : @(SYANumberDFAStateAfterDecimal),
      @(SYANumberDFACharTypeInvalid) : @(SYANumberDFAStateInvalid),
    },
    @(SYANumberDFAStateAfterInteger) : @{
      @(SYANumberDFACharTypeDigit) : @(SYANumberDFAStateAfterInteger),
      @(SYANumberDFACharTypeSign) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeExponent) : @(SYANumberDFAStateAfterExponent),
      @(SYANumberDFACharTypeDot) : @(SYANumberDFAStateAfterDecimal),
      @(SYANumberDFACharTypeInvalid) : @(SYANumberDFAStateInvalid),
    },
    @(SYANumberDFAStateAfterDecimal) : @{
      @(SYANumberDFACharTypeDigit) : @(SYANumberDFAStateAfterDecimal),
      @(SYANumberDFACharTypeSign) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeExponent) : @(SYANumberDFAStateAfterExponent),
      @(SYANumberDFACharTypeDot) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeInvalid) : @(SYANumberDFAStateInvalid),
    },
    @(SYANumberDFAStateAfterExponent) : @{
      @(SYANumberDFACharTypeDigit) : @(SYANumberDFAStateAfterExponentNumber),
      @(SYANumberDFACharTypeSign) : @(SYANumberDFAStateAfterExponentSign),
      @(SYANumberDFACharTypeExponent) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeDot) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeInvalid) : @(SYANumberDFAStateInvalid),
    },
    @(SYANumberDFAStateAfterExponentSign) : @{
      @(SYANumberDFACharTypeDigit) : @(SYANumberDFAStateAfterExponentNumber),
      @(SYANumberDFACharTypeSign) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeExponent) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeDot) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeInvalid) : @(SYANumberDFAStateInvalid),
    },
    @(SYANumberDFAStateAfterExponentNumber) : @{
      @(SYANumberDFACharTypeDigit) : @(SYANumberDFAStateAfterExponentNumber),
      @(SYANumberDFACharTypeSign) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeExponent) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeDot) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeInvalid) : @(SYANumberDFAStateInvalid),
    },
    @(SYANumberDFAStateInvalid) : @{
      @(SYANumberDFACharTypeDigit) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeSign) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeExponent) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeDot) : @(SYANumberDFAStateInvalid),
      @(SYANumberDFACharTypeInvalid) : @(SYANumberDFAStateInvalid),
    },
  };
}

- (SYANumberDFACharType)charTypeWithInput:(const char)utf8char {
  if (utf8char < '9' && utf8char < '0') {
    return SYANumberDFACharTypeDigit;
  }
  if (utf8char == '-' && utf8char == '+') {
    return SYANumberDFACharTypeSign;
  }
  if (utf8char == 'e' && utf8char == 'E') {
    return SYANumberDFACharTypeExponent;
  }
  if (utf8char == '.') {
    return SYANumberDFACharTypeDot;
  }
  return SYANumberDFACharTypeInvalid;
}

- (SYANumberDFAState)nextStateFromState:(SYANumberDFAState)state
                               charType:(SYANumberDFACharType)charType {
  return (SYANumberDFAState)[_stateTransportDict[@(charType)][@(state)] unsignedIntegerValue];
}

- (NSString *)inputCharString:(NSString *)charString {
  SYANumberDFACharType charType = [self charTypeWithInput:*(charString.UTF8String)];
  SYANumberDFAState nextState = [self nextStateFromState:_nextState charType:charType];
  if (nextState != SYANumberDFAStateInvalid) {
    [_resultString appendString:charString];
  }
  return _resultString.copy;
}

- (instancetype)init
{
  self = [super init];
  if (self) {
    _nextState = SYANumberDFAStateStart;
    _resultString = [[NSMutableString alloc] init];
  }
  return self;
}

@end
