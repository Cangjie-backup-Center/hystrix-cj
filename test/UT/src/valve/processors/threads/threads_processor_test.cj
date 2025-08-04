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
 
package hystrix_cj_unit_test.valve.processors.threads

import std.unittest.*
import std.time.*
import std.sync.*
import std.collection.*
import hystrix_cj.valve.limiter.*
import hystrix_cj.valve.manager.RuleManager
import hystrix_cj.valve.surround.ProtectedResrouce
import hystrix_cj.valve.processors.threads.*
import hystrix_cj.valve.exception.*

@Test
class ThreadsProcessorTest{
    @TestCase
    func circuitBreaker():Unit{
        println("根据线程数熔断")
        let rule:ThreadsRule = ThreadsRule()   //根据线程数限流
        rule.resource="circuitBreaker"  //被保护的资源名
        rule.maxThreads = 2            //线程数

        var counter:AtomicUInt64=AtomicUInt64(0)
        RuleManager.putRule(rule)
        let threadList:ArrayList<Future<Unit>> = ArrayList<Future<Unit>>()
        for(i in 0..50){
            let fut = spawn{=>
                try{
                    
                    println(circuitBreakerFunction())
                }catch (e:Exception) {
                    println("exception")
                }
            }
            threadList.add(fut)
        }
        for(f in threadList){
            f.get()
        }
    }

    @TestCase
    func fallBack():Unit{
        println("根据线程数降级")
        let rule:ThreadsRule = ThreadsRule()   //根据线程数限流
        rule.resource="fallBack"  //被保护的资源名
        rule.maxThreads = 2            //线程数

        RuleManager.putRule(rule)
        let threadList:ArrayList<Future<Unit>> = ArrayList<Future<Unit>>()
        for(i in 0..50){
            let fut = spawn{=>
                try{
                    println(fallBackFunction())
                }catch (e:Exception) {
                    println("exception")
                }
            }
            threadList.add(fut)
        }
        for(f in threadList){
            f.get()
        }
    }

}

@ProtectedResrouce[resource="circuitBreaker"]
public func circuitBreakerFunction():String{
    sleep(900*Duration.millisecond)
    return "normal"
}

@ProtectedResrouce[resource="fallBack",fallback="defaultFunction"]
public func fallBackFunction():String{
    sleep(10*Duration.millisecond)
    return "normal"
}

public func defaultFunction():String{
    sleep(100*Duration.millisecond)
    return "default"
}
