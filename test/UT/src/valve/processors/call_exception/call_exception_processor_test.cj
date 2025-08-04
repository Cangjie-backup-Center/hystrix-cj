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
 
package hystrix_cj_unit_test.valve.processors.call_exception

import std.unittest.*
import std.time.*
import std.sync.*
import hystrix_cj.valve.limiter.*
import hystrix_cj.valve.manager.RuleManager
import hystrix_cj.valve.exception.*
import hystrix_cj.valve.surround.ProtectedResrouce
import hystrix_cj.valve.processors.call_exception.*

@Test
class CallExceptionProcessorTest{
    @TestCase
    func fallBackTest():Unit{
        println("异常 熔断测试")
        let rule:CallExceptionRule = CallExceptionRule()   //根据异常数限流
        rule.resource="fallBack"      //被保护的资源名
        rule.statisticalSecond = 2          //统计最近2秒
        rule.count=3                        //最大异常数
        RuleManager.putRule(rule)
        
        for(i in 0..100){
            try{
                println(fallBackFunction(i))
            }catch(e:Exception){
                println("exception")
            }
        }
        sleep(5000 * Duration.millisecond) 
    }

    @TestCase
    func fallBackTestDelay():Unit{
        println("异常 熔断测试 加延时恢复")
        let rule:CallExceptionRule = CallExceptionRule()   //根据异常数限流
        rule.resource="fallBack"      //被保护的资源名
        rule.statisticalSecond = 2          //统计最近2秒
        rule.count=3                        //最大异常数
        rule.durationSecond = 3
        
        RuleManager.putRule(rule)
        for(i in 0..100){
            try{
                println(fallBackFunction(i))
            }catch(e:Exception){
                println("exception")
            } 
        }
    }
}


@ProtectedResrouce[resource="fallBack",fallback="defaultFunction"]
public func fallBackFunction(i:Int):String{
    //sleep(100*Duration.millisecond)
    if(i%2 == 0){
        throw Exception()
    }
    return "normal"
}

public func defaultFunction():String{
    sleep(100*Duration.millisecond)
    return "default"
}