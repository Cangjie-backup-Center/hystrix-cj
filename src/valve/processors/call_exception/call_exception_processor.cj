package valve.processors.call_exception

from std import collection.*
from std import sync.*
from std import time.*
from std import random.Random
import valve.statistics.*
import valve.exception.BlockException
import valve.standard.ProcessorInterface

public class CallExceptionProcessor <: ProcessorInterface {
    public static const RULE_KEY_CALL_EXCEPTION = "RULE_KEY_CALL_EXCEPTION"
    private static const BLOCKTIME_KEY = "blockTime"
    private static let _mtx = ReentrantMutex()
    private static var _processor: CallExceptionProcessor = CallExceptionProcessor()

    private init() {
    }
    public static func instance(): CallExceptionProcessor {
        return _processor
    }

    public func begin(storage: Storage, abstractRule: AbstractRule): Unit {
    }

    public func execute(storage: Storage, abstractRule: AbstractRule): Unit {
        if (!abstractRule.mainSwitch) { //如果总开关为flase 直接抛出异常
            throw BlockException("The main switch is off")
        }
        var exceptionRule: CallExceptionRule = (abstractRule as CallExceptionRule).getOrThrow()

        var blockTimeOption = storage.resourceCounter.get(BLOCKTIME_KEY)
        if (blockTimeOption.isSome()) {
            if (exceptionRule.durationSecond.isNone()) {
                throw BlockException("Maximum number of exception limit")
            }
            var blockTime: DateTime = (blockTimeOption.getOrThrow() as DateTime).getOrThrow()
            var duration: Duration = DateTime.now() - blockTime
            var durationSeconds = duration.toSeconds()
            if (durationSeconds < exceptionRule.durationSecond.getOrThrow()) {
                throw BlockException("Maximum number of exception limit")
            } else {
                storage.resourceCounter.remove(BLOCKTIME_KEY)
            }
        }

        var default: SlidingWindow = SlidingWindow()
        if (exceptionRule.statisticalSecond.isSome()) { //如果规则类里配置了统计时长
            default.windowSize = exceptionRule.statisticalSecond.getOrThrow() * 1000
        }

        var exceptionSlidingWindow = storage.getResourceSimpleSlidingWindow(defaultValue: default)
        let totalException = exceptionSlidingWindow.getTotal()
        
        if (exceptionRule.count.isSome() && exceptionRule.count.getOrThrow() < totalException) {
            storage.resourceCounter.put(BLOCKTIME_KEY, DateTime.now())
            throw BlockException("Maximum number of exception limit")
        }
    }

    public func fail(storage: Storage, abstractRule: AbstractRule, e: Exception): Unit {
        if (e is BlockException) {
            return
        }
        var exceptionRule: CallExceptionRule = (abstractRule as CallExceptionRule).getOrThrow()
        var default: SlidingWindow = SlidingWindow()
        if (exceptionRule.statisticalSecond.isSome()) { //如果规则类里配置了统计时长
            default.windowSize = exceptionRule.statisticalSecond.getOrThrow() * 1000
        }
        var slidingWindow: SlidingWindow = storage.getResourceSimpleSlidingWindow(defaultValue: default)
        slidingWindow.putValue(1)
    }

    public func recovery(storage: Storage): Unit {
    }
}
