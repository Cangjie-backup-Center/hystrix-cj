package valve.processors.average_response_time

from std import collection.*
from std import sync.*
from std import time.*
from std import random.Random
import valve.statistics.*
import valve.exception.BlockException
import valve.standard.ProcessorInterface

public class AverageResponseTimeProcessor <: ProcessorInterface {
    public static const RULE_KEY_AVERAGE_RESPONSE_TIME = "RULE_KEY_AVERAGE_RESPONSE_TIME"
    private static const BLOCKTIME_KEY = "blockTime"
    private static let _mtx = ReentrantMutex()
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

        storage.threadCounter.put(BLOCKTIME_KEY, DateTime.now())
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
                storage.resourceCounter.put(BLOCKTIME_KEY, DateTime.now())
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
