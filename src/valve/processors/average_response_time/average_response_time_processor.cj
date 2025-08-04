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

package hystrix_cj.valve.processors.average_response_time

import std.collection.*
import std.sync.*
import std.time.*
import std.random.Random
import hystrix_cj.valve.statistics.*
import hystrix_cj.valve.standard.*
import hystrix_cj.valve.exception.BlockException
import hystrix_cj.valve.standard.ProcessorInterface

public class AverageResponseTimeProcessor <: ProcessorInterface {
    public static const RULE_KEY_AVERAGE_RESPONSE_TIME = "RULE_KEY_AVERAGE_RESPONSE_TIME"
    private static const BLOCKTIME_KEY = "blockTime"
    //private static let _mtx = ReentrantMutex()
    private static var _processor: AverageResponseTimeProcessor = AverageResponseTimeProcessor()

    private init() {
    }
    public static func instance(): AverageResponseTimeProcessor {
        return _processor
    }

    public func begin(storage: Storage, abstractRule: AbstractRule): Unit {
        var averageResponseTimeRule: AverageResponseTimeRule = (abstractRule as AverageResponseTimeRule).getOrThrow()

        var default: SlidingWindow = SlidingWindow()
        if (averageResponseTimeRule.statisticalSecond.isSome()) { //如果规则类里配置了统计时长
            default.windowSize = averageResponseTimeRule.statisticalSecond.getOrThrow() * 1000
        }

        var slidingWindow: SlidingWindow = storage.getResourceSimpleSlidingWindow(defaultValue: default)

        storage.threadCounter.add(BLOCKTIME_KEY, DateTime.now())
    }

    public func execute(storage: Storage, abstractRule: AbstractRule): Unit {
        if (!abstractRule.mainSwitch) { //如果总开关为flase 直接抛出异常
            throw BlockException("The main switch is off")
        }
        var exceptionRule: AverageResponseTimeRule = (abstractRule as AverageResponseTimeRule).getOrThrow()

        var blockTimeOption = storage.resourceCounter.get(BLOCKTIME_KEY)
        if (blockTimeOption.isSome()) {
            if (exceptionRule.durationSecond.isNone()) {
                throw BlockException("average response time limit")
            }
            var blockTime: DateTime = (blockTimeOption.getOrThrow() as DateTime).getOrThrow()
            var duration: Duration = DateTime.now() - blockTime
            var durationSeconds = duration.toSeconds()
            if (durationSeconds < exceptionRule.durationSecond.getOrThrow()) {
                throw BlockException("average response time limit")
            } else {
                storage.resourceCounter.remove(BLOCKTIME_KEY)
            }
        }

        var exceptionSlidingWindow = storage.getResourceSimpleSlidingWindow()
        var average: Int64 = exceptionSlidingWindow.getAverage()
        var count: Int64 = exceptionSlidingWindow.getCount()

        if (exceptionRule.avgTimeMillisecond.isSome()) {
            if (exceptionRule.avgTimeMillisecond.getOrThrow() < average && exceptionRule.minRequest < count) {
                storage.resourceCounter.add(BLOCKTIME_KEY, DateTime.now())
                throw BlockException("average response time limit")
            }
        }
    }

    public func fail(storage: Storage, abstractRule: AbstractRule, e: Exception): Unit {
    }

    public func recovery(storage: Storage): Unit {
        var beginTime: DateTime = (storage.threadCounter.get(BLOCKTIME_KEY).getOrThrow() as DateTime).getOrThrow()
        var nowTime: DateTime = DateTime.now()
        var duration: Duration = nowTime - beginTime
        
        var slidingWindow: SlidingWindow = storage.getResourceSimpleSlidingWindow()
        slidingWindow.putValue(duration.toMilliseconds())

    }
}
