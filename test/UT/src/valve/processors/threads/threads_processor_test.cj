package valve.processors.threads

from std import unittest.*
from std import time.*
from std import sync.*
from std import collection.*
from hystrix_cj import valve.limiter.*
from hystrix_cj import valve.standard.RuleManager
from hystrix_cj import valve.surround.ProtectedResrouce
from hystrix_cj import valve.processors.threads.*
from hystrix_cj import valve.exception.*

@Test
class ThreadsProcessorTest{
    @TestCase
    func circuitBreaker():Unit{
        println("根据线程数熔断")
        let rule:ThreadsRule = ThreadsRule()   //根据线程数限流
        rule.resource="circuitBreaker"  //被保护的资源名
        rule.maxThreads = 2            //线程数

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
            threadList.append(fut)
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
            threadList.append(fut)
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
