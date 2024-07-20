package valve.processors.call_exception

from std import unittest.*
from std import time.*
from std import sync.*
from hystrix_cj import valve.limiter.*
from hystrix_cj import valve.standard.RuleManager
from hystrix_cj import valve.exception.*
from hystrix_cj import valve.surround.ProtectedResrouce
from hystrix_cj import valve.processors.call_exception.*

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