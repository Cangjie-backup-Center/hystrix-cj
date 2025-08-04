/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package hystrix_cj.valve.processors.tps

import std.collection.*
import std.sync.*
import std.time.*
import std.random.Random

import hystrix_cj.valve.standard.*
import hystrix_cj.valve.exception.BlockException
import hystrix_cj.valve.statistics.*

public class TPSProcessor <: ProcessorInterface {
    public static const RULE_KEY_TPS="RULE_KEY_TPS"
    //private static let _mtx = ReentrantMutex()
    private static var _processor: TPSProcessor = TPSProcessor()

    private init() {
    }
    public static func instance(): TPSProcessor {
        return _processor
    }

    public func begin(storage:Storage, abstractRule: AbstractRule): Unit {
        var tpsRule: TpsRule = (abstractRule as TpsRule).getOrThrow()

        var default:SlidingWindow = SlidingWindow()
        if(tpsRule.statisticalSecond.isSome()){             //如果规则类里配置了统计时长
            default.windowSize = tpsRule.statisticalSecond.getOrThrow() * 1000
        }

        var slidingWindow:SlidingWindow = storage.getResourceSimpleSlidingWindow(defaultValue:default)
        slidingWindow.putValue(1)
    }

    public func execute(storage:Storage, abstractRule: AbstractRule): Unit {
         if(!abstractRule.mainSwitch){                              //如果总开关为flase 直接抛出异常
            throw BlockException("The main switch is off")
        }
        var tpsRule: TpsRule = (abstractRule as TpsRule).getOrThrow()

        var slidingWindow:SlidingWindow = storage.getResourceSimpleSlidingWindow()
        
        //规则的count不为None, 并且配置的count值小于统计和tps数值
        if(tpsRule.count.isSome() && tpsRule.count.getOrThrow() < slidingWindow.getTotal()){
            throw BlockException("Maximum number of tps limit")
        }
        
    }
    public func fail(storage:Storage,abstractRule: AbstractRule,e:Exception):Unit{

    }

    public func recovery(storage:Storage): Unit {
        //滑动窗口会在putValue()和getTotal()中维护窗口数据，不需要在这里做什么
    }
}
