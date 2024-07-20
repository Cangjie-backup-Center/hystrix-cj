package valve.processors.tps

from std import unittest.*
from std import time.*
from std import sync.*
from std import collection.*
from hystrix_cj import valve.limiter.*
from hystrix_cj import valve.standard.RuleManager
from hystrix_cj import valve.surround.ProtectedResrouce
from hystrix_cj import valve.processors.tps.*
from hystrix_cj import valve.exception.*

@Test
class TPSProcessorTest{
    @TestCase
    func circuitBreakerTest():Unit{
        println("TPS 熔断测试")
        let rule:TpsRule = TpsRule()   //根据事务数限流
        rule.resource="circuitBreaker"  //被保护的资源名
        rule.statisticalSecond = 2   //统计最近2秒
        rule.count=2                 //最大tps
        RuleManager.putRule(rule)
        let threadList:ArrayList<Future<Unit>> = ArrayList<Future<Unit>>()
        for(i in 0..100){
            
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
    func fallBackTest():Unit{
        println("TPS 降级测试")
        let rule:TpsRule = TpsRule()   //根据事务数限流
        rule.resource="fallBack"  //被保护的资源名
        rule.statisticalSecond = 1   //统计最近1秒
        rule.count=5                 //最大tps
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
        sleep(1000*Duration.millisecond)   //等一秒，看是否能恢复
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
    sleep(500*Duration.millisecond)
    return "normal"
}

@ProtectedResrouce[resource="fallBack",fallback="defaultFunction"]
public func fallBackFunction():String{
    sleep(500*Duration.millisecond)
    return "normal"
}

public func defaultFunction():String{
    sleep(500*Duration.millisecond)
    return "default"
}