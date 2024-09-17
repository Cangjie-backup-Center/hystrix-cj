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
 
package valve.processors.average_response_time

from std import collection.*
from std import unittest.*
from std import time.*
from std import sync.*
from hystrix_cj import valve.limiter.*
from hystrix_cj import valve.manager.RuleManager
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
