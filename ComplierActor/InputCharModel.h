//
//  InputCharModel.h
//  ComplierActor
//
//  Created by 张蕾 on 2026/1/13.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

//typedef enum : NSUInteger {
//    ValueTypeNumber,
//    ValueTypeOperator,
//    ValueTypeSpace,
//    ValueTypeBracket,
//    ValueTypeOther,
//} ValueType;

@interface InputCharModel : NSObject

@property (nonatomic, strong) NSString *value;

//@property (nonatomic) ValueType type;

@end

NS_ASSUME_NONNULL_END
