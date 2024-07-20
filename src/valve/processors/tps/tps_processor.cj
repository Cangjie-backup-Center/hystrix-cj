package valve.processors.tps

from std import collection.*
from std import sync.*
from std import time.*
from std import random.Random

import valve.standard.*
import valve.exception.BlockException
import valve.statistics.*

public class TPSProcessor <: ProcessorInterface {
    public static const RULE_KEY_TPS="RULE_KEY_TPS"
    private static let _mtx = ReentrantMutex()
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
