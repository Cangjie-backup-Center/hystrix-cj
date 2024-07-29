package valve.limiter

from std import collection.*

import valve.processors.ProcessingCenter
import valve.constants.*
import valve.standard.AbstractRule
import valve.manager.RuleManager

/**
资源限制的关键入口
本类实现了Resource接口，支持 try-with-resources方式调用
*/
public class ResourceLimiter <: Resource {
    private var _resource: String                 //资源名
    private var _resourceIsClosed: Bool = false   //此变量是为了实现 Resource接口的isClosed()函数
    private var _processingCenter: Option<ProcessingCenter>  //规则执行器，同一个资源可以配置多条限制规则
    public init() {
        this(DefaultConstants.DEFAULT_RESOURCE_NAME)
    }
    public init(resourceName: String) {
        this._resource = resourceName
        _processingCenter = None
    }
    public func setResource(resourceName: String): Unit {
        this._resource = resourceName
    }

    public func isClosed(): Bool {
        return this._resourceIsClosed
    }
    public func close(): Unit {
        end()
    }

    public func begin(): ResourceLimiter {
        var ruleList: ?ArrayList<AbstractRule> = RuleManager.getRuleList(this._resource)        //获得所有限制规则
        this._processingCenter = ProcessingCenter.instance(this._resource, ruleList)
            //this._processingCenter = Some(ProcessingCenter(this._resource, ruleList))                 //新建一个执行器

        if(this._processingCenter.isSome()){
            this._processingCenter.getOrThrow().begin()                    //执行 计数器
            this._processingCenter.getOrThrow().execute()                 //执行 资源限制规则
        }
        
        return this
    }
    public func fail(e:Exception):Unit{                      //用于统计发生的异常,统计时会排除熔断异常
        if(this._processingCenter.isSome()){
            this._processingCenter.getOrThrow().fail(e)
        }
    }
    public func end(): Unit {
        if(this._processingCenter.isSome()){
            this._processingCenter.getOrThrow().end()      //主要进行一些回收计数器操作
        }   
        this._resourceIsClosed = true          
    }
}
