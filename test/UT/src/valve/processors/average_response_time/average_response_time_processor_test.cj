package valve.processors.average_response_time

from std import collection.*
from std import unittest.*
from std import time.*
from std import sync.*
from hystrix_cj import valve.limiter.*
from hystrix_cj import valve.standard.RuleManager
from hystrix_cj import valve.exception.*
from hystrix_cj import valve.processors.average_response_time.*
from hystrix_cj import valve.surround.ProtectedResrouce

@Test
public class AverageResponseTimeProcessorTest {
    @TestCase
    func fallBackTest(): Unit {
        println("平均响应时间 熔断测试")
        let rule: AverageResponseTimeRule = AverageResponseTimeRule()
        rule.resource = "fallBack" //被保护的资源名
        rule.statisticalSecond = 10 //统计最近10秒
        rule.avgTimeMillisecond = 1000           //平均响应时间毫秒
        rule.minRequest = 2   //小于2条请求不进行熔断判断
        RuleManager.putRule(rule)

        for (i in 0..100) {
            println(fallBackFunction(i))
        }
    }

    @TestCase
    func fallBackRecoverTest(): Unit {
        println("平均响应时间 熔断测试")
        let rule: AverageResponseTimeRule = AverageResponseTimeRule()
        rule.resource = "fallBack" //被保护的资源名
        rule.statisticalSecond = 10 //统计最近10秒
        rule.avgTimeMillisecond = 1000           //平均响应时间毫秒
        rule.minRequest = 2   //小于2条请求不进行熔断判断
        RuleManager.putRule(rule)

        for (i in 0..100) {
            println(fallBackFunction(i))
        }
    }
}

@ProtectedResrouce[resource ="fallBack", fallback ="defaultFunction"]
public func fallBackFunction(i: Int): String {
    sleep(1300 * Duration.millisecond)
    return "normal"
}

public func defaultFunction(): String {
    sleep(100*Duration.millisecond)
    return "default"
}
