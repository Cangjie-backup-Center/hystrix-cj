# 仓颉语言熔断降级库

## 兼容性

适配仓颉1.0.0版本  

## 使用方法

使用为分两步  

1. 定义规则  
   定义规则有两种方式：代码定义和导入配置文件

2. 标记被保护的资源  
   标记被保护的资源有两种方式： 属性宏和SDK的方式

### 使用代码的方式定义规则

1. 根据并发数限制

对于当前的并发请求，超出maxThreads配置数量的部分进行限制。

导入包

```
import hystrix_cj.valve.manager.RuleManager
import hystrix_cj.valve.processors.threads.ThreadsRule
```

 规则配置

```
let rule:ThreadsRule = ThreadsRule()   //根据线程数限流
rule.resource="default"                //被保护的资源名
rule.maxThreads=2                      //最多两个线程
RuleManager.putRule(rule)              //添加到管理器中
```

2. 根据TPS限制

对statisticalSecond参数配置的时长范围内的请求进行统计。如果请求数量超出count值，则对之后的请求进行限制。当实时统计的时间窗口内的请求数小于count值时，后续请求会继续执行。

导入包

```
import hystrix_cj.valve.manager.RuleManager
import hystrix_cj.valve.processors.tps.TpsRule
```

规则配置

```
let rule:TpsRule = TpsRule()           //根据TPS限流
rule.resource="default"                //被保护的资源名
rule.statisticalSecond=1               //统计最近1秒的TPS
rule.count=50                          //限制1秒内tps不超过
RuleManager.putRule(rule)              //添加到管理器中
```

3. 根据平均响应时间限制

对statisticalSecond参数配置的时长范围内的请求进行统计，如果已经执行完成的请求的平均响应时间大于avgTimeMillisecond配置的值时。后续请求会熔断。与线程数熔断和TPS熔断不同，此规则发生熔断后会一直持续。如果配置了durationSecond参数。则会在配置时间后重新检查是恢复还是继续熔断

导入包

```
import hystrix_cj.valve.manager.RuleManager
import hystrix_cj.valve.processors.average_response_time.AverageResponseTimeRule
```

规则配置

```
let rule: AverageResponseTimeRule = AverageResponseTimeRule()
rule.resource = "default"              //被保护的资源名
rule.statisticalSecond = 10            //统计最近10秒
rule.avgTimeMillisecond = 1000         //平均响应时间毫秒
rule.minRequest = 10                   //小于10条请求不进行熔断判断
rule.durationSecond=30                 //熔断持续时间，单位秒。
RuleManager.putRule(rule)              //添加到管理器中
```

4.根据异常数限制

对statisticalSecond参数配置的时长范围内的请求进行统计，如果发生的异常数大于count参数配置的数量。后续请求会熔断。与线程数熔断和TPS熔断不同，此规则发生熔断后会一直持续。如果配置了durationSecond参数。则会在配置时间后重新检查是恢复还是继续熔断。统计异常时会排除hystrix-cj自身产生的BlockException异常

导入包

```
import hystrix_cj.valve.manager.RuleManager
import hystrix_cj.valve.processors.call_exception.CallExceptionRule
```

规则配置

```
let rule:CallExceptionRule = CallExceptionRule() 
rule.resource="default"             //被保护的资源名
rule.statisticalSecond = 10         //统计最近10秒
rule.count=3                        //最大异常数
rule.durationSecond=30              //熔断持续时间，单位秒。
RuleManager.putRule(rule)           //添加到管理器中
```

### 使用配置文件的方式定义规则
在工程中，配置文件方式和代码方式使用任意一种即可  
如果同时使用了配置文件和代码配置，配置会同时生效，并且相同的resource和规则类型，后加载的会覆盖前加载的   

配置文件示例
使用json文件配置，根节点为rules,同一个资源下tpsRule、threadsRule、callExceptionRule、averageResponseTimeRule各一个。属性含义参考用代码方式定义规则中的内容

```
{
    "rules": [{
        "resource" : "default",
        "threadsRule" : {
            "maxThreads" : 2
        },"callExceptionRule":{
            "statisticalSecond" : 300,
            "count" : 1000,
            "durationSecond" : 50
        },"averageResponseTimeRule" : {
            "statisticalSecond" : 300,
            "avgTimeMillisecond" : 1000,
            "minRequest" : 50,
            "durationSecond" : 50
        },"tpsRule" : {
            "statisticalSecond" : 300,
            "count" : 1000
        }
    }]
}
```

配置文件加载方式

```
//此示例展示了在silo工程中读取resources目录下rules.json配置文件
RuleManager.loadFromConfigFile("./resources/hystrix-rules.json") 
```

### 配置被保护的资源

1. 宏方式配置熔断
   
    将@ProtectedResrouce宏添加到被保护的函数上
   
    @ProtectedResrouce为仓颉语言的宏，故该配置并不依赖silo框架。
   
    需要注意@ProtectedResrouce不支持配置到接口的成员函数上。只支持配置到函数上。

```
import hystrix_cj.valve.surround.ProtectedResrouce
import hystrix_cj.valve.limiter.ResourceLimiter
import hystrix_cj.valve.exception.BlockException

...

@ProtectedResrouce[resource="default"]    //resource为资源名称
public func breakdown():String{
    return "hello"
}
```

2. SDK方式配置熔断
   
    使用ResourceLimiter类定义一段被保护资源。  
    在需要被保护的业务代码前后分别调用ResourceLimiter类对象的begin()和end()函数  
    当触发熔断时会抛出BlockException异常

```
import hystrix_cj.valve.limiter.ResourceLimiter
import hystrix_cj.valve.exception.BlockException

...
public func faultFunction():Unit{
    var limiter = ResourceLimiter("default")   //传入的参数为资源名称
    try { 
        limiter.begin() 
        //原业务代码
    } catch(e: BlockException) {     //发生熔断会抛出BlockException异常
        throw e 
    } catch(otherException: Exception) {   //如果不需要根据根据异常数进行限制，可以不写这个catch块
        limiter.fail(otherException)
        throw otherException
    } finally { 
        limiter.end() 
    } 
}
```

注：仓颉1.0.0 不要使用 Try-With-Resources 表达式的方式调用 ResourceLimiter。计数器回收存在问题，正在与仓颉团队沟通

1. 宏方式配置降级
   
    与熔断配置方式类似，只需要在宏的属性里增加fallback参数指定降级调用的函数名
   
    fallback指定的函数需要无参数，并且返回值与@ProtectedResrouce宏绑定的函数相同。
   
    fallback指定的函数所在位置，可与@ProtectedResrouce宏绑定的函数在相同的类中或者位于顶层都可以。

```
import hystrix_cj.valve.surround.ProtectedResrouce
import hystrix_cj.valve.limiter.ResourceLimiter
import hystrix_cj.valve.exception.BlockException

@ProtectedResrouce[resource="fallback",fallback="def"]  //指定降级函数
public func fallback():String{
    return "normal"
}

//降级函数，需要无参数并且返回值与原函数相同
public func def():String{
    return "default"
}
```

2. SDK方式配置降级
   
    与SDK方式配置熔断的方式基本一致，只需要在接收到BlockException异常时手动调用一下降级函数即可

```
import hystrix_cj.valve.limiter.ResourceLimiter
import hystrix_cj.valve.exception.BlockException

public func fallback():String{
    var limiter = ResourceLimiter("default")   //传入的参数为资源名称
    try { 
        limiter.begin() 
        //原业务代码
    } catch(e: BlockException) {     //发生熔断会抛出BlockException异常
        return def()                             //调用降级函数
    } finally { 
        limiter.end() 
    } 
}

public func def():String{
    return "default"
}     ```
```

## 日志

hystrix-cj内部使用 stdx.log.Logger 输出日志  
如果想输出详细日志,参考以下示例注册全局日志记录器即可

```
let tl = SimpleLogger(getStdOut())
tl.level = LogLevel.DEBUG
setGlobalLogger(tl)
```