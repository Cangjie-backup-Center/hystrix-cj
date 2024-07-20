package valve.statistics

from std import sync.*

/**
用于限流判定的统计数据
*/
public class Storage {
    private var _threadCounter: HashMap<String, Any>   // 用于存储有效范围为本线程当前资源的数据，例如函数进入的时间戳
    private var _resourceCounter: HashMap<String, Any>   // 用于存储有效范围为当前资源的数据

    public static const DEFAULT_KEY = "DEFAULT_KEY"

    public init(resourceName: String,ruleKey:String) {
        _threadCounter = HashMap<String, Any>()
        _resourceCounter = ResourceStorage.getResourceCounter(resourceName,ruleKey)
    }

    public mut prop threadCounter: HashMap<String, Any> {
        get() {
            return this._threadCounter
        }
        set(value) {
            this._threadCounter = value
        }
    }

    public mut prop resourceCounter: HashMap<String, Any> {
        get() {
            return this._resourceCounter
        }
        set(value) {
            this._resourceCounter = value
        }
    }

    public mut prop threadDefaultCounter: Option<Any> {
        get() {
            return this._threadCounter.get(DEFAULT_KEY)
        }
        set(value) {
            this._threadCounter.put(DEFAULT_KEY, value)
        }
    }

    public mut prop resourceDefaultCounter: Option<Any> {
        get() {
            return this._resourceCounter.get(DEFAULT_KEY)
        }
        set(value) {
            this._resourceCounter.put(DEFAULT_KEY, value)
        }
    }

    public func getResourceSimpleIntCounter(defaultValue!: AtomicInt64 = AtomicInt64(0)): AtomicInt64 {
        var optionValue = this._resourceCounter.get(DEFAULT_KEY)
        if (optionValue.isNone()) {
            this._resourceCounter.put(DEFAULT_KEY, defaultValue)
            return defaultValue
        } else {
            let value = (optionValue.getOrThrow() as AtomicInt64)
            return value.getOrThrow()
        }
    }

    public func getResourceSimpleSlidingWindow(defaultValue!: SlidingWindow = SlidingWindow()): SlidingWindow {
        var optionValue = this._resourceCounter.get(DEFAULT_KEY)
        if (optionValue.isNone()) {
            this._resourceCounter.put(DEFAULT_KEY, defaultValue)
            return defaultValue
        } else {
            let value = (optionValue.getOrThrow() as SlidingWindow)
            return value.getOrThrow()
        }
    }
}
