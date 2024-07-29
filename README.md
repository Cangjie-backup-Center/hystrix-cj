# 仓颉语言熔断降级库

## 使用方法

### 使用代码的方式定义规则

1. 根据并发数限制

对于当前的并发请求，超出maxThreads配置数量的部分进行限制。

导入包
```
from hystrix_cj import valve.manager.RuleManager
from hystrix_cj import valve.processors.threads.*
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
from hystrix_cj import valve.manager.RuleManager
from hystrix_cj import valve.processors.tps.*
```

规则配置

```
let rule:TpsRule = TpsRule()           //根据TPS限流
rule.resource="default"                //被保护的资源名
rule.statisticalSecond=1               //统计最近1秒的TPS
rule.count=50                          //限制1秒内tps不超过50
RuleManager.putRule(rule)              //添加到管理器中
```

3. 根据平均响应时间限制

对statisticalSecond参数配置的时长范围内的请求进行统计，如果已经执行完成的请求的平均响应时间大于avgTimeMillisecond配置的值时。后续请求会熔断。与线程数熔断和TPS熔断不同，此规则发生熔断后会一直持续。如果配置了durationSecond参数。则会在配置时间后重新检查是恢复还是继续熔断

导入包

```
from hystrix_cj import valve.manager.RuleManager
from hystrix_cj import valve.processors.average_response_time.*

```

规则配置

```
let rule: AverageResponseTimeRule = AverageResponseTimeRule()
rule.resource = "default" 				//被保护的资源名
rule.statisticalSecond = 10 			//统计最近10秒
rule.avgTimeMillisecond = 1000          //平均响应时间毫秒
rule.minRequest = 10   					//小于10条请求不进行熔断判断
rule.durationSecond=30                  //熔断持续时间，单位秒。
```

4.根据异常数限制

对statisticalSecond参数配置的时长范围内的请求进行统计，如果发生的异常数大于count参数配置的数量。后续请求会熔断。与线程数熔断和TPS熔断不同，此规则发生熔断后会一直持续。如果配置了durationSecond参数。则会在配置时间后重新检查是恢复还是继续熔断。统计异常时会排除BlockException异常

导入包

```
from hystrix_cj import valve.manager.RuleManager
from hystrix_cj import valve.processors.call_exception.*
```

规则配置

```
let rule:CallExceptionRule = CallExceptionRule() 
rule.resource="default"             //被保护的资源名
rule.statisticalSecond = 10          //统计最近10秒
rule.count=3                        //最大异常数
rule.durationSecond=30              //熔断持续时间，单位秒。
```

### 使用配置文件的方式定义规则
配置文件方式配置规则和代码方式在工程中使用一种即可  
如果同时使用了配置文件和代码配置，配置会同时生效，并且相同的resource和规则类型，后加载的会覆盖前加载的 

配置文件示例
使用xml文件配置，根节点为rules,其下可以配置任意多个tpsRule、threadsRule、callExceptionRule、averageResponseTimeRule节点。属性参考用代码的方式定义规则中的内容
```
<rules>
    <tpsRule resource="tpsResource" mainSwitch="false" statisticalSecond="30" count="100" />
    <threadsRule resource="thread" mainSwitch="true" maxThreads="1" />
    <callExceptionRule resource="callExceptionResource" mainSwitch="false" statisticalSecond="30" count="100" durationSecond="5" />
    <averageResponseTimeRule resource="responseResource" mainSwitch="false" statisticalSecond="30" avgTimeMillisecond="100" minRequest="5" durationSecond="5" />
</rules>
```

配置文件加载方式
```
//此示例展示了在silo工程中读取resources目录下rules.xml配置文件
RuleManager.loadFromConfigFile("./resources/rules.xml") 
```

### 配置被保护的资源

1. SDK方式配置熔断

    使用ResourceLimiter类定义一段被保护资源。  
    在需要被保护的业务代码前后分别调用ResourceLimiter类对象的begin()和end()函数  
    当触发熔断时会抛出BlockException异常

    ```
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
    ```
    
    也支持try-with-resource方式调用
    
    注:异常数熔断不支持此调用方式
    
    ```
    try(rs = ResourceLimiter("default").begin()){   //资源保护
        println("code 2")
    }
    ```
    
    如果不传资源名称，会使用默认名称"default"
    
    所以sdk方式的最简调用方式为
    
    ```
    try(rs = ResourceLimiter().begin()){   //资源保护
        println("code 2")
    }
    ``` 


2. 宏方式配置熔断

    将@ProtectedResrouce宏添加到被保护的函数上

    @ProtectedResrouce为仓颉语言的宏，故该配置并不依赖silo框架。

    需要注意@ProtectedResrouce不支持配置到接口的成员函数上。只支持配置到函数上。

     ```
     @ProtectedResrouce[resource="default"]    //resource为资源名称
     public func breakdown():String{
         return "hello"
     }
     ```

    

3. SDK方式配置降级

    与SDK方式配置熔断的方式基本一致，只需要在接收到BlockException异常时手动调用一下降级函数即可

     ```
     
     public func fallback():String{
         var limiter = ResourceLimiter("default")   //传入的参数为资源名称
         try { 
             limiter.begin() 
             //原业务代码
         } catch(e: BlockException) {     //发生熔断会抛出BlockException异常
             return def()    						 //调用降级函数
         } finally { 
             limiter.end() 
         } 
     }
     
     public func def():String{
         return "default"
     }     ```

    

4. 宏方式配置降级

    与熔断配置方式类似，只需要在宏的属性里增加fallback参数指定降级调用的函数名

    fallback指定的函数需要无参数，并且返回值与@ProtectedResrouce宏绑定的函数相同。

    fallback指定的函数所在位置，可与@ProtectedResrouce宏绑定的函数在相同的类中或者位于顶层都可以。

    ```
    @ProtectedResrouce[resource="fallback",fallback="def"]  //指定降级函数
    public func fallback():String{
        return "normal"
    }
    
    //降级函数，需要无参数并且返回值与原函数相同
    public func def():String{
        return "default"
    }
    ```

    

     

