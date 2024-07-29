package valve.processors.threads

import valve.standard.AbstractRule

public class ThreadsRule <: AbstractRule {
    private var _maxThreads: Option<Int64>   //最大线程数
    public init() {
        _maxThreads = -1
        _ruleKey = ThreadsProcessor.THREADS_RULE_KEY
    }
    public mut prop maxThreads: Option<Int64> {
        get() {
            return _maxThreads
        }
        set(value) {
            this._maxThreads = value
        }
    }
    public func toString():String{
        return "{resource:\"${_resource}\", mainSwitch:${_mainSwitch}, maxThreads:${_maxThreads}}"
    }
}
