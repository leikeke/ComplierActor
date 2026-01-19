//
//  SYAComputer.m
//  ComplierActor
//
//  Created by 张蕾 on 2026/1/13.
//

#import "SYAComputer.h"

typedef enum : NSUInteger {
  SYAComputerElementTypeNumber,
  SYAComputerElementTypeOperator,
  SYAComputerElementTypeLeftBracket,
  SYAComputerElementTypeRightBracket,
  SYAComputerElementTypeReturn,
  SYAComputerElementTypeOther,
} SYAComputerElementType;

typedef enum : NSUInteger {
  SYAComputerDFAStateStart,
  SYAComputerDFAStateAfterNumber,
  SYAComputerDFAStateAfterOperator,
  SYAComputerDFAStateAfterLeftBracket,
  SYAComputerDFAStateAfterRightBracket,
  SYAComputerDFAStateAfterReturn,
  SYAComputerDFAStateInvalid,
} SYAComputerDFAState;

@interface SYAComputer ()

@property(nonatomic, strong) NSMutableArray *outputQueue;
@property(nonatomic, strong) NSMutableArray *operatorQueue;

@property (nonatomic, strong) NSDictionary *stateTransportDict;
@property (nonatomic) SYAComputerDFAState nextState;

@end

@implementation SYAComputer

- (void)initData {
  if (_outputQueue == nil) {
    _outputQueue = [[NSMutableArray alloc] init];
  }
  if (_operatorQueue == nil) {
    _operatorQueue = [[NSMutableArray alloc] init];
  }
  
  _nextState = SYAComputerDFAStateStart;
  _stateTransportDict = @{
    @(SYAComputerDFAStateStart) : @{
      @(SYAComputerElementTypeNumber) : @(SYAComputerDFAStateAfterNumber),
      @(SYAComputerElementTypeOperator) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeLeftBracket) : @(SYAComputerDFAStateAfterLeftBracket),
      @(SYAComputerElementTypeRightBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeReturn) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeOther) : @(SYAComputerDFAStateInvalid),
    },
    @(SYAComputerDFAStateAfterNumber) : @{
      @(SYAComputerElementTypeNumber) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeOperator) : @(SYAComputerDFAStateAfterOperator),
      @(SYAComputerElementTypeLeftBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeRightBracket) : @(SYAComputerDFAStateAfterRightBracket),
      @(SYAComputerElementTypeReturn) : @(SYAComputerDFAStateAfterReturn),
      @(SYAComputerElementTypeOther) : @(SYAComputerDFAStateInvalid),
    },
    @(SYAComputerDFAStateAfterOperator) : @{
      @(SYAComputerElementTypeNumber) : @(SYAComputerDFAStateAfterNumber),
      @(SYAComputerElementTypeOperator) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeLeftBracket) : @(SYAComputerDFAStateAfterLeftBracket),
      @(SYAComputerElementTypeRightBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeReturn) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeOther) : @(SYAComputerDFAStateInvalid),
    },
    @(SYAComputerDFAStateAfterLeftBracket) : @{
      @(SYAComputerElementTypeNumber) : @(SYAComputerDFAStateAfterNumber),
      @(SYAComputerElementTypeOperator) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeLeftBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeRightBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeReturn) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeOther) : @(SYAComputerDFAStateInvalid),
    },
    @(SYAComputerDFAStateAfterRightBracket) : @{
      @(SYAComputerElementTypeNumber) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeOperator) : @(SYAComputerDFAStateAfterOperator),
      @(SYAComputerElementTypeLeftBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeRightBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeReturn) : @(SYAComputerDFAStateAfterReturn),
      @(SYAComputerElementTypeOther) : @(SYAComputerDFAStateInvalid),
    },
    @(SYAComputerDFAStateAfterReturn) : @{
      @(SYAComputerElementTypeNumber) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeOperator) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeLeftBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeRightBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeReturn) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeOther) : @(SYAComputerDFAStateInvalid),
    },
    @(SYAComputerDFAStateInvalid) : @{
      @(SYAComputerElementTypeNumber) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeOperator) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeLeftBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeRightBracket) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeReturn) : @(SYAComputerDFAStateInvalid),
      @(SYAComputerElementTypeOther) : @(SYAComputerDFAStateInvalid),
    },
  };
}

- (void)reset {
  [_outputQueue removeAllObjects];
  [_operatorQueue removeAllObjects];
}

- (void)computeInputString:(NSString *)inputString {
  NSMutableString *inputStrTemp = [[NSMutableString alloc] initWithString:inputString];
  do {
    if (inputStrTemp.length > 0) {
      NSString *firstChar = [inputString substringToIndex:0];
      
    } else {
      break;
    }
  } while (true);
}

@end
